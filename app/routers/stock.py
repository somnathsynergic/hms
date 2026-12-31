"""Inventory: stock in, current stock and item sale rates. Everything here is per tenant."""
from datetime import date

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy import text
from sqlalchemy.orm import Session

from ..shared.database import get_hms
from ..shared.db_helpers import _nf, commit, one, rows
from ..shared.models import Trimmed
from ..shared.numbering import next_number
from ..shared.pricing import price_line
from ..shared.security import CurrentUser, current_user, tenant_id
from ..shared.stock import move, use_store


router = APIRouter(tags=["inventory"])


# ---------------- Stock in ----------------
# An entry is saved as a draft (td_stock_in + td_stock_in_item). Finalizing it creates the batches,
# writes the transactions and increases the balances; a finalized entry cannot be changed.
MAX_ITEMS = 500


class LineIn(Trimmed):
    product_id: int
    batch_no: str | None = Field(default=None, max_length=50)
    expiry_date: date | None = None
    unit_id: int | None = None      # the product's unit; chosen here only if the product has none
    quantity: float = Field(gt=0, le=1_000_000, multiple_of=0.001)  # in the pack named, else in the base unit
    pack_name: str | None = Field(default=None, max_length=50)
    free_quantity: float = Field(default=0, ge=0, le=1_000_000, multiple_of=0.001)
    purchase_rate: float | None = Field(default=None, ge=0, lt=1e10)   # of one pack or unit, as entered
    mrp: float | None = Field(default=None, gt=0, lt=1e10)             # of one pack or unit, as entered
    mfg_date: date | None = None


class StockIn(Trimmed):
    entry_date: date = Field(default_factory=date.today)
    store_id: int | None = None       # main store when empty
    invoice_no: str | None = Field(default=None, max_length=50)
    vendor_id: int | None = None
    remarks: str | None = None
    items: list[LineIn] = Field(min_length=1, max_length=MAX_ITEMS)


def _check_lines(db, lines: list[LineIn], entry_date: date):
    """Validate the item rows and put batch numbers in capitals."""
    seen, units = {}, {}
    for n, line in enumerate(lines, 1):
        product = one(db, "SELECT product_type, unit_id, packs, attributes FROM md_product WHERE id=:i AND is_active", i=line.product_id)
        if not product:
            raise HTTPException(400, f"Item {n}: product is inactive or invalid")
        if line.unit_id:
            if product["unit_id"] and line.unit_id != product["unit_id"]:
                raise HTTPException(400, f"Item {n}: this product is stocked in a different unit")
            if not product["unit_id"]:
                if not one(db, "SELECT 1 x FROM md_unit WHERE id=:i AND is_active", i=line.unit_id):
                    raise HTTPException(400, f"Item {n}: unit is inactive or invalid")
                if units.setdefault(line.product_id, line.unit_id) != line.unit_id:
                    raise HTTPException(400, f"Item {n}: the same product has two different units")
        line.batch_no = (line.batch_no or "").upper() or None
        _pack_qty(product, line, n)
        if product["product_type"] == "medicine" and not (line.batch_no and line.expiry_date):
            raise HTTPException(400, f"Item {n}: batch number and expiry date are required for medicines")
        if product["attributes"].get("batch_tracked") and not (line.batch_no and line.expiry_date):
            raise HTTPException(400, f"Item {n}: batch number and expiry date are required for this item")
        if line.mfg_date and (line.mfg_date > entry_date or (line.expiry_date and line.mfg_date >= line.expiry_date)):
            raise HTTPException(400, f"Item {n}: manufacturing date must be before the entry and expiry dates")
        if not line.batch_no and (line.mrp or line.mfg_date):
            raise HTTPException(400, f"Item {n}: enter the batch number for the MRP or manufacturing date")
        if not line.batch_no:
            if line.expiry_date:
                raise HTTPException(400, f"Item {n}: enter the batch number for this expiry date")
            continue
        if line.expiry_date and line.expiry_date < entry_date:
            raise HTTPException(400, f"Item {n}: batch {line.batch_no} had expired by the entry date")
        old = one(db, "SELECT expiry_date FROM td_batch WHERE product_id=:p AND batch_no=:b", p=line.product_id, b=line.batch_no)
        had = old["expiry_date"] if old else seen.get((line.product_id, line.batch_no), line.expiry_date)
        if had != line.expiry_date:
            other = had.strftime("%d-%m-%Y") if had else "no expiry date"
            raise HTTPException(400, f"Item {n}: batch {line.batch_no} is already recorded with {other}")
        seen[(line.product_id, line.batch_no)] = line.expiry_date


def _pack_qty(product: dict, line: LineIn, n: int) -> float:
    """Base units in one of the pack the line is entered in."""
    if not line.pack_name:
        return 1
    for pack in product["packs"]:
        if pack["name"].lower() == line.pack_name.lower():
            return float(pack["qty"])
    raise HTTPException(400, f"Item {n}: this product has no pack called {line.pack_name}")


def _check_head(db, b: StockIn):
    if b.entry_date > date.today():
        raise HTTPException(400, "Entry date cannot be in the future")
    if b.vendor_id and not one(db, "SELECT 1 x FROM md_vendor WHERE id=:i AND status='Active'", i=b.vendor_id):
        raise HTTPException(400, "Vendor is inactive or invalid")
    _check_lines(db, b.items, b.entry_date)


def _draft(db, id: int, t: int):
    """Lock a draft entry for this request, so it cannot be finalized twice or changed meanwhile."""
    head = one(db, "SELECT * FROM td_stock_in WHERE id=:i AND tenant_id=:t FOR UPDATE", i=id, t=t) or _nf()
    if head["status"] != "DRAFT":
        raise HTTPException(409, "This entry is already finalized and cannot be changed")
    return head


def _save_lines(db, stock_in_id: int, lines: list[LineIn]):
    db.execute(text("DELETE FROM td_stock_in_item WHERE stock_in_id=:s"), dict(s=stock_in_id))
    for line in lines:
        packs = one(db, "SELECT packs FROM md_product WHERE id=:p", p=line.product_id)
        db.execute(text("""INSERT INTO td_stock_in_item(stock_in_id,product_id,batch_no,expiry_date,unit_id,quantity,
                pack_name,pack_qty,free_quantity,purchase_rate,mrp,mfg_date)
            VALUES (:s,:product_id,:batch_no,:expiry_date,:unit_id,:quantity,:pack_name,:pack_qty,:free_quantity,:purchase_rate,:mrp,:mfg_date)"""),
                   dict(line.model_dump(), s=stock_in_id, pack_qty=_pack_qty(packs, line, 0)))


@router.get("/stock-in")
def list_stock_in(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return rows(db, """SELECT s.*, v.name AS vendor_name, (SELECT name FROM md_store WHERE id=s.store_id) AS store_name,
          (SELECT count(*) FROM td_stock_in_item x WHERE x.stock_in_id=s.id) AS items_count
        FROM td_stock_in s LEFT JOIN md_vendor v ON v.id=s.vendor_id WHERE s.tenant_id=:t ORDER BY s.id DESC""", t=t)


@router.get("/stock-in/{id}")
def get_stock_in(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    head = one(db, """SELECT s.*, v.name AS vendor_name FROM td_stock_in s LEFT JOIN md_vendor v ON v.id=s.vendor_id
        WHERE s.id=:i AND s.tenant_id=:t""", i=id, t=t) or _nf()
    head["items"] = rows(db, """SELECT x.*, p.name AS product_name, u.name AS unit_name FROM td_stock_in_item x
        JOIN md_product p ON p.id=x.product_id LEFT JOIN md_unit u ON u.id=COALESCE(x.unit_id,p.unit_id) WHERE x.stock_in_id=:i ORDER BY x.id""", i=id)
    return head


@router.post("/stock-in", status_code=201)
def add_stock_in(b: StockIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                 u: CurrentUser = Depends(current_user)):
    _check_head(db, b)
    head = one(db, """INSERT INTO td_stock_in(tenant_id,store_id,entry_no,entry_date,invoice_no,vendor_id,remarks,created_by)
        VALUES (:t,:s,:no,:d,:inv,:v,:r,:u) RETURNING id""", s=use_store(db, t, b.store_id),
               t=t, no=next_number(db, t, "STOCK_IN", b.entry_date), d=b.entry_date, inv=b.invoice_no or None, v=b.vendor_id,
               r=b.remarks or None, u=u.user_id)
    _save_lines(db, head["id"], b.items)
    commit(db)
    return get_stock_in(head["id"], t, db)


@router.put("/stock-in/{id}")
def edit_stock_in(id: int, b: StockIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                  u: CurrentUser = Depends(current_user)):
    _draft(db, id, t)
    _check_head(db, b)
    one(db, """UPDATE td_stock_in SET store_id=:s,entry_date=:d,invoice_no=:inv,vendor_id=:v,remarks=:r,updated_by=:u,updated_at=now()
        WHERE id=:i RETURNING id""", s=use_store(db, t, b.store_id), i=id, d=b.entry_date, inv=b.invoice_no or None, v=b.vendor_id, r=b.remarks or None, u=u.user_id)
    _save_lines(db, id, b.items)
    commit(db)
    return get_stock_in(id, t, db)


@router.delete("/stock-in/{id}")
def delete_stock_in(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    _draft(db, id, t)
    db.execute(text("DELETE FROM td_stock_in WHERE id=:i"), dict(i=id))
    commit(db)
    return {"ok": True}


@router.post("/stock-in/{id}/finalize")
def finalize_stock_in(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                      u: CurrentUser = Depends(current_user)):
    """Move the stock: batches, transactions, balances and the status change in one database transaction."""
    head = _draft(db, id, t)
    lines = [LineIn(**{k: r[k] for k in LineIn.model_fields}) for r in
             rows(db, "SELECT * FROM td_stock_in_item WHERE stock_in_id=:i ORDER BY id", i=id)]
    _check_lines(db, lines, head["entry_date"])  # products and batches may have changed since the draft was saved
    for line in lines:
        batch = None
        factor = _pack_qty(one(db, "SELECT packs FROM md_product WHERE id=:p", p=line.product_id), line, 0)
        quantity = round((line.quantity + line.free_quantity) * factor, 3)
        if line.batch_no:
            db.execute(text("INSERT INTO td_batch(product_id,batch_no,expiry_date) VALUES (:p,:b,:e) ON CONFLICT (product_id,batch_no) DO NOTHING"),
                       dict(p=line.product_id, b=line.batch_no, e=line.expiry_date))
            batch = one(db, "SELECT id FROM td_batch WHERE product_id=:p AND batch_no=:b", p=line.product_id, b=line.batch_no)["id"]
            # the latest receipt decides what the batch cost and may be sold for, per base unit
            db.execute(text("""UPDATE td_batch SET mrp=COALESCE(:mrp,mrp), purchase_rate=COALESCE(:rate,purchase_rate),
                mfg_date=COALESCE(:mfg,mfg_date) WHERE id=:i"""), dict(i=batch, mfg=line.mfg_date,
                mrp=line.mrp and line.mrp / factor,
                # free quantity lowers what each unit really cost
                rate=None if line.purchase_rate is None else line.purchase_rate * line.quantity / (line.quantity + line.free_quantity) / factor))
        if line.unit_id:  # a product without a unit takes the one it was first received in
            db.execute(text("UPDATE md_product SET unit_id=:u WHERE id=:p AND unit_id IS NULL"), dict(u=line.unit_id, p=line.product_id))
        move(db, t, head["store_id"], line.product_id, batch, quantity, "IN", u.user_id, stock_in_id=id)
    db.execute(text("UPDATE td_stock_in SET status='FINAL', finalized_by=:u, finalized_at=now() WHERE id=:i"), dict(i=id, u=u.user_id))
    commit(db)
    return get_stock_in(id, t, db)


class ReasonIn(Trimmed):
    reason: str = Field(min_length=3, max_length=500)


@router.post("/stock-in/{id}/reverse")
def reverse_stock_in(id: int, b: ReasonIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                     u: CurrentUser = Depends(current_user)):
    """Take a finalised entry back out. Possible only while all of its stock is still there."""
    head = one(db, "SELECT * FROM td_stock_in WHERE id=:i AND tenant_id=:t FOR UPDATE", i=id, t=t) or _nf()
    if head["status"] != "FINAL":
        raise HTTPException(409, "Only a finalized entry can be reversed")
    for x in rows(db, """SELECT x.store_id, x.product_id, x.batch_id, x.delta, p.name FROM td_stock_txn x
            JOIN md_product p ON p.id=x.product_id WHERE x.stock_in_id=:i AND x.txn_type='IN' ORDER BY x.id""", i=id):
        move(db, t, x["store_id"], x["product_id"], x["batch_id"], -float(x["delta"]), "REVERSAL", u.user_id, stock_in_id=id,
             short=f"Some of {x['name']} from this entry has already been used or moved, so it cannot be reversed")
    db.execute(text("""UPDATE td_stock_in SET status='REVERSED', reversed_by=:u, reversed_at=now(), reverse_reason=:r WHERE id=:i"""),
               dict(i=id, u=u.user_id, r=b.reason))
    commit(db)
    return get_stock_in(id, t, db)


class BlockIn(Trimmed):
    blocked: bool
    reason: str | None = Field(default=None, max_length=500)


@router.post("/batches/{id}/block")
def block_batch(id: int, b: BlockIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                u: CurrentUser = Depends(current_user)):
    """A blocked batch (recall, quality doubt) cannot be issued anywhere until it is released."""
    one(db, "SELECT 1 x FROM td_stock WHERE tenant_id=:t AND batch_id=:b", t=t, b=id) or _nf()
    if b.blocked and len(b.reason or "") < 3:
        raise HTTPException(400, "Enter why the batch is being blocked")
    db.execute(text("UPDATE td_batch SET is_blocked=:x, block_reason=:r WHERE id=:i"),
               dict(i=id, x=b.blocked, r=b.reason if b.blocked else None))
    commit(db)
    return {"ok": True}


# ---------------- Current stock ----------------
@router.get("/stock")
def current_stock(store_id: int | None = None, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    only = " AND s.store_id=:s" if store_id else ""
    return rows(db, f"""SELECT s.id, s.store_id, w.name AS store_name, s.quantity, p.code, p.name AS product_name, p.product_type,
          p.reorder_level, u.name AS unit_name, s.batch_id, b.batch_no, b.expiry_date, b.mrp, b.purchase_rate, b.is_blocked, b.block_reason
        FROM td_stock s JOIN md_product p ON p.id=s.product_id JOIN md_store w ON w.id=s.store_id LEFT JOIN md_unit u ON u.id=p.unit_id
        LEFT JOIN td_batch b ON b.id=s.batch_id WHERE s.tenant_id=:t{only} ORDER BY p.name, b.expiry_date, b.batch_no, w.name""",
                t=t, s=store_id)


# ---------------- Item sale rate ----------------
# A rate belongs to a batch of a product. batch_id is empty for stock without a batch; such a rate
# also applies to any batch that has no rate of its own.
class SaleRateIn(BaseModel):
    product_id: int
    batch_id: int | None = None
    sale_rate: float = Field(gt=0, lt=1e12)          # price of one unit
    discount_percent: float = Field(default=0, ge=0, le=100)
    gst_inclusive: bool = True
    effective_from: date = Field(default_factory=date.today)


@router.get("/sale-rates")
def list_sale_rates(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """One row for each batch in stock or already priced, with the rate in force today."""
    data = rows(db, """
        WITH batches AS (
            SELECT b.id AS batch_id, b.product_id, b.batch_no, b.expiry_date, b.mrp AS batch_mrp FROM td_batch b
            WHERE EXISTS (SELECT 1 FROM td_stock s WHERE s.tenant_id=:t AND s.batch_id=b.id AND s.quantity>0)
               OR EXISTS (SELECT 1 FROM td_sale_rate r WHERE r.tenant_id=:t AND r.batch_id=b.id)),
        items AS (
            SELECT * FROM batches
            UNION ALL
            SELECT NULL, p.id, NULL, NULL, NULL FROM md_product p
            WHERE NOT EXISTS (SELECT 1 FROM batches b WHERE b.product_id=p.id)
               OR EXISTS (SELECT 1 FROM td_stock s WHERE s.tenant_id=:t AND s.product_id=p.id AND s.batch_id IS NULL AND s.quantity>0))
        SELECT p.id, p.code, p.name, p.product_type, COALESCE(i.batch_mrp, p.mrp) AS mrp, p.gst_rate, u.name AS unit_name, i.batch_id, i.batch_no, i.expiry_date,
          cur.sale_rate, cur.discount_percent, cur.gst_inclusive, cur.effective_from,
          (cur.sale_rate IS NOT NULL AND cur.batch_id IS DISTINCT FROM i.batch_id) AS inherited
        FROM items i JOIN md_product p ON p.id=i.product_id LEFT JOIN md_unit u ON u.id=p.unit_id
        LEFT JOIN LATERAL (SELECT * FROM td_sale_rate r WHERE r.tenant_id=:t AND r.product_id=p.id
              AND (r.batch_id=i.batch_id OR r.batch_id IS NULL) AND r.effective_from<=:today
              ORDER BY r.batch_id IS NULL, r.effective_from DESC LIMIT 1) cur ON TRUE
        WHERE p.is_active ORDER BY p.name, p.id, i.expiry_date, i.batch_no""", t=t, today=date.today())
    for r in data:
        r["net_rate"] = None if r["sale_rate"] is None else price_line(
            1, r["sale_rate"], r["discount_percent"], r["gst_rate"], r["gst_inclusive"])["net_amount"]
    return data


@router.get("/sale-rates/{product_id}")
def sale_rate_history(product_id: int, batch_id: int | None = None, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return rows(db, """SELECT * FROM td_sale_rate WHERE tenant_id=:t AND product_id=:p AND batch_id IS NOT DISTINCT FROM :b
        ORDER BY effective_from DESC""", t=t, p=product_id, b=batch_id)


@router.post("/sale-rates", status_code=201)
def set_sale_rate(b: SaleRateIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                  u: CurrentUser = Depends(current_user)):
    product = one(db, "SELECT mrp, gst_rate FROM md_product WHERE id=:i AND is_active", i=b.product_id)
    if not product:
        raise HTTPException(400, "Product is inactive or invalid")
    mrp = product["mrp"]
    if b.batch_id:
        batch = one(db, "SELECT mrp FROM td_batch WHERE id=:b AND product_id=:p", b=b.batch_id, p=b.product_id)
        if not batch:
            raise HTTPException(400, "This batch does not belong to the product")
        mrp = batch["mrp"] if batch["mrp"] is not None else mrp
    # MRP includes all taxes, so compare the price of one unit with GST, before discount
    with_gst = price_line(1, b.sale_rate, 0, product["gst_rate"], b.gst_inclusive)["net_amount"]
    if mrp is not None and with_gst > float(mrp) + 0.005:
        raise HTTPException(400, f"Price with GST is ₹{with_gst}, above the MRP of ₹{float(mrp):.2f}")
    if b.effective_from < date.today():
        raise HTTPException(400, "Effective date cannot be in the past")
    r = one(db, """INSERT INTO td_sale_rate(tenant_id,product_id,batch_id,sale_rate,discount_percent,gst_inclusive,effective_from,created_by)
        VALUES (:t,:product_id,:batch_id,:sale_rate,:discount_percent,:gst_inclusive,:effective_from,:u)
        ON CONFLICT (tenant_id,product_id,batch_id,effective_from) DO UPDATE SET sale_rate=excluded.sale_rate,
          discount_percent=excluded.discount_percent, gst_inclusive=excluded.gst_inclusive, created_by=excluded.created_by, created_at=now()
        RETURNING *""", t=t, u=u.user_id, **b.model_dump())
    commit(db)
    return r
