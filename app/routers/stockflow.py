"""Stock points (INV-4), requisition and transfer (INV-5), counts (INV-7), ledger and alerts (INV-8)."""
from datetime import date, timedelta
from typing import Literal

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy import text
from sqlalchemy.orm import Session

from ..shared.database import get_hms
from ..shared.db_helpers import _nf, commit, one, rows
from ..shared.models import Trimmed
from ..shared.numbering import next_number
from ..shared.security import CurrentUser, current_user, tenant_id
from ..shared.stock import default_store, move, use_store


router = APIRouter(tags=["stock points"])


# ---------------- Stock points ----------------
class StoreIn(Trimmed):
    name: str = Field(min_length=2, max_length=100)
    store_type: Literal["Main store", "Pharmacy", "OT", "Ward"]
    ward_id: int | None = None
    is_active: bool = True


STORE_SQL = "SELECT s.*, w.name AS ward_name FROM md_store s LEFT JOIN md_ward w ON w.id=s.ward_id WHERE s.tenant_id=:t"


@router.get("/stores")
def list_stores(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    default_store(db, t)  # a hospital added later gets its main store here
    commit(db)
    return rows(db, STORE_SQL + " ORDER BY s.is_default DESC, s.name", t=t)


def _store_checks(db, t: int, b: StoreIn):
    if b.ward_id and b.store_type != "Ward":
        raise HTTPException(400, "Only a ward stock point has a ward")
    if b.ward_id and not one(db, "SELECT 1 x FROM md_ward WHERE id=:w AND tenant_id=:t", w=b.ward_id, t=t):
        raise HTTPException(400, "Ward not found for this hospital")


@router.post("/stores", status_code=201)
def add_store(b: StoreIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    default_store(db, t)
    _store_checks(db, t, b)
    r = one(db, """INSERT INTO md_store(tenant_id,name,store_type,ward_id,is_active,created_by,updated_by)
        VALUES (:t,:name,:store_type,:ward_id,:is_active,:u,:u) RETURNING *""", t=t, u=u.user_id, **b.model_dump())
    commit(db)
    return r


@router.put("/stores/{id}")
def edit_store(id: int, b: StoreIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
               u: CurrentUser = Depends(current_user)):
    cur = one(db, "SELECT * FROM md_store WHERE id=:i AND tenant_id=:t", i=id, t=t) or _nf()
    _store_checks(db, t, b)
    if not b.is_active:
        if cur["is_default"]:
            raise HTTPException(400, "The main store cannot be deactivated")
        if one(db, "SELECT 1 x FROM td_stock WHERE store_id=:i AND quantity>0 LIMIT 1", i=id):
            raise HTTPException(400, "This stock point still has stock. Transfer it out first")
    r = one(db, """UPDATE md_store SET name=:name,store_type=:store_type,ward_id=:ward_id,is_active=:is_active,updated_by=:u,
        updated_at=now() WHERE id=:i RETURNING *""", i=id, u=u.user_id, **b.model_dump())
    commit(db)
    return r


class ReorderIn(Trimmed):
    store_id: int
    product_id: int
    reorder_level: float | None = Field(default=None, ge=0, le=1_000_000_000)  # empty removes it


@router.post("/reorder-levels")
def set_reorder(b: ReorderIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    use_store(db, t, b.store_id)
    if b.reorder_level is None:
        db.execute(text("DELETE FROM md_store_reorder WHERE store_id=:store_id AND product_id=:product_id"), b.model_dump())
    else:
        db.execute(text("""INSERT INTO md_store_reorder(store_id,product_id,reorder_level) VALUES (:store_id,:product_id,:reorder_level)
            ON CONFLICT (store_id,product_id) DO UPDATE SET reorder_level=excluded.reorder_level"""), b.model_dump())
    commit(db)
    return {"ok": True}


# ---------------- Alerts and ledger ----------------
@router.get("/stock-alerts")
def alerts(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """Low stock by stock point, and batches expired or expiring within 90 days."""
    default = default_store(db, t)
    low = rows(db, """
        WITH levels AS (
            SELECT r.store_id, r.product_id, r.reorder_level FROM md_store_reorder r JOIN md_store s ON s.id=r.store_id
              WHERE s.tenant_id=:t AND s.is_active
            UNION ALL  -- the product's own level applies to the main store unless it has one of its own
            SELECT :d, p.id, p.reorder_level FROM md_product p WHERE p.is_active AND p.reorder_level>0
              AND NOT EXISTS (SELECT 1 FROM md_store_reorder r WHERE r.store_id=:d AND r.product_id=p.id))
        SELECT l.store_id, s.name AS store_name, p.id AS product_id, p.code, p.name AS product_name, u.name AS unit_name,
          l.reorder_level, COALESCE(sum(k.quantity) FILTER (WHERE b.expiry_date IS NULL OR b.expiry_date>=:today), 0) AS quantity
        FROM levels l JOIN md_store s ON s.id=l.store_id JOIN md_product p ON p.id=l.product_id LEFT JOIN md_unit u ON u.id=p.unit_id
        LEFT JOIN td_stock k ON k.store_id=l.store_id AND k.product_id=l.product_id LEFT JOIN td_batch b ON b.id=k.batch_id
        GROUP BY l.store_id, s.name, p.id, u.name, l.reorder_level
        HAVING COALESCE(sum(k.quantity) FILTER (WHERE b.expiry_date IS NULL OR b.expiry_date>=:today), 0) <= l.reorder_level
        ORDER BY s.name, p.name""", t=t, d=default, today=date.today())
    expiry = rows(db, """SELECT s.name AS store_name, p.code, p.name AS product_name, u.name AS unit_name, b.batch_no, b.expiry_date,
          k.quantity, b.expiry_date - :today AS days
        FROM td_stock k JOIN td_batch b ON b.id=k.batch_id JOIN md_product p ON p.id=k.product_id JOIN md_store s ON s.id=k.store_id
        LEFT JOIN md_unit u ON u.id=p.unit_id
        WHERE k.tenant_id=:t AND k.quantity>0 AND b.expiry_date<=:limit ORDER BY b.expiry_date, p.name""",
                  t=t, today=date.today(), limit=date.today() + timedelta(days=90))
    for x in expiry:
        d = x["days"]
        x["band"] = "Expired" if d < 0 else "Within 30 days" if d <= 30 else "Within 60 days" if d <= 60 else "Within 90 days"
    commit(db)
    return {"low": low, "expiry": expiry}


DOCUMENT = """COALESCE(si.entry_no, i.issue_no, d.damage_no, rt.return_no, rq.req_no, c.count_no)"""


@router.get("/stock-ledger")
def ledger(product_id: int, store_id: int | None = None, batch_id: int | None = None,
           t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """Every movement of one product with its document and the balance after it."""
    where = "".join(f" AND x.{c}=:{c}" for c, v in (("store_id", store_id), ("batch_id", batch_id)) if v)
    return rows(db, f"""SELECT * FROM (
        SELECT x.id, x.created_at, x.created_by, x.txn_type, x.delta, s.name AS store_name, b.batch_no, {DOCUMENT} AS document,
          sum(x.delta) OVER (ORDER BY x.id) AS balance
        FROM td_stock_txn x JOIN md_store s ON s.id=x.store_id LEFT JOIN td_batch b ON b.id=x.batch_id
        LEFT JOIN td_stock_in si ON si.id=x.stock_in_id LEFT JOIN td_issue i ON i.id=x.issue_id
        LEFT JOIN td_damage d ON d.id=x.damage_id LEFT JOIN td_return rt ON rt.id=x.return_id
        LEFT JOIN td_requisition rq ON rq.id=x.requisition_id LEFT JOIN td_count c ON c.id=x.count_id
        WHERE x.tenant_id=:t AND x.product_id=:p{where}) q ORDER BY id DESC""",
                t=t, p=product_id, store_id=store_id, batch_id=batch_id)


# ---------------- Requisition and transfer ----------------
class ReqLine(Trimmed):
    product_id: int
    quantity: float = Field(gt=0, le=1_000_000, multiple_of=0.001)


class RequisitionIn(Trimmed):
    from_store_id: int        # asked to send
    to_store_id: int          # asking
    remarks: str | None = Field(default=None, max_length=1000)
    items: list[ReqLine] = Field(min_length=1, max_length=200)


REQ_SQL = """SELECT r.*, f.name AS from_store, d.name AS to_store,
      (SELECT count(*) FROM td_requisition_item x WHERE x.requisition_id=r.id) AS items_count,
      (SELECT sum(x.sent - x.received) FROM td_transfer_item x JOIN td_requisition_item y ON y.id=x.requisition_item_id
          WHERE y.requisition_id=r.id AND x.received IS NOT NULL) AS shortfall
    FROM td_requisition r JOIN md_store f ON f.id=r.from_store_id JOIN md_store d ON d.id=r.to_store_id WHERE r.tenant_id=:t"""


@router.get("/requisitions")
def list_requisitions(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return rows(db, REQ_SQL + " ORDER BY r.id DESC", t=t)


@router.get("/requisitions/{id}")
def get_requisition(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    head = one(db, REQ_SQL + " AND r.id=:i", t=t, i=id) or _nf()
    head["items"] = rows(db, """SELECT x.id, x.product_id, p.name AS product_name, u.name AS unit_name, x.quantity,
          COALESCE((SELECT sum(sent) FROM td_transfer_item k WHERE k.requisition_item_id=x.id), 0) AS sent,
          COALESCE((SELECT sum(received) FROM td_transfer_item k WHERE k.requisition_item_id=x.id), 0) AS received
        FROM td_requisition_item x JOIN md_product p ON p.id=x.product_id LEFT JOIN md_unit u ON u.id=p.unit_id
        WHERE x.requisition_id=:i ORDER BY x.id""", i=id)
    head["transfers"] = rows(db, """SELECT k.*, p.name AS product_name, b.batch_no, b.expiry_date FROM td_transfer_item k
        JOIN td_requisition_item x ON x.id=k.requisition_item_id JOIN md_product p ON p.id=x.product_id
        LEFT JOIN td_batch b ON b.id=k.batch_id WHERE x.requisition_id=:i ORDER BY k.id""", i=id)
    return head


@router.post("/requisitions", status_code=201)
def raise_requisition(b: RequisitionIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                      u: CurrentUser = Depends(current_user)):
    use_store(db, t, b.from_store_id)
    use_store(db, t, b.to_store_id)
    if b.from_store_id == b.to_store_id:
        raise HTTPException(400, "Choose two different stock points")
    if len({x.product_id for x in b.items}) != len(b.items):
        raise HTTPException(400, "The same product is listed twice")
    head = one(db, """INSERT INTO td_requisition(tenant_id,req_no,from_store_id,to_store_id,remarks,created_by)
        VALUES (:t,:no,:f,:d,:r,:u) RETURNING id""", t=t, no=next_number(db, t, "REQUISITION"), f=b.from_store_id,
               d=b.to_store_id, r=b.remarks or None, u=u.user_id)
    for n, line in enumerate(b.items, 1):
        if not one(db, "SELECT 1 x FROM md_product WHERE id=:p AND is_active", p=line.product_id):
            raise HTTPException(400, f"Item {n}: product is inactive or invalid")
        db.execute(text("INSERT INTO td_requisition_item(requisition_id,product_id,quantity) VALUES (:r,:p,:q)"),
                   dict(r=head["id"], p=line.product_id, q=line.quantity))
    commit(db)
    return get_requisition(head["id"], t, db)


def _locked(db, id: int, t: int) -> dict:
    return one(db, "SELECT * FROM td_requisition WHERE id=:i AND tenant_id=:t FOR UPDATE", i=id, t=t) or _nf()


class SendLine(Trimmed):
    item_id: int
    batch_id: int | None = None
    quantity: float = Field(gt=0, le=1_000_000, multiple_of=0.001)


class SendIn(Trimmed):
    lines: list[SendLine] = Field(min_length=1, max_length=400)


@router.post("/requisitions/{id}/send")
def send(id: int, b: SendIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    """Stock leaves the sender now; it reaches the other side when receipt is confirmed."""
    req = _locked(db, id, t)
    if req["status"] not in ("Raised", "Part sent"):
        raise HTTPException(409, f"Nothing can be sent: the requisition is {req['status'].lower()}")
    for n, line in enumerate(b.lines, 1):
        item = one(db, """SELECT x.product_id, p.name, x.quantity - COALESCE((SELECT sum(sent) FROM td_transfer_item k
              WHERE k.requisition_item_id=x.id), 0) AS pending
            FROM td_requisition_item x JOIN md_product p ON p.id=x.product_id WHERE x.id=:x AND x.requisition_id=:i""",
                   x=line.item_id, i=id)
        if not item:
            raise HTTPException(400, f"Line {n}: not an item of this requisition")
        if line.quantity > float(item["pending"]):
            raise HTTPException(400, f"Line {n}: only {float(item['pending']):g} of {item['name']} is still to be sent")
        if line.batch_id and one(db, "SELECT 1 x FROM td_batch WHERE id=:b AND (is_blocked OR expiry_date<:d)",
                                 b=line.batch_id, d=date.today()):
            raise HTTPException(400, f"Line {n}: this batch of {item['name']} is expired or blocked")
        move(db, t, req["from_store_id"], item["product_id"], line.batch_id, -line.quantity, "TRF_OUT", u.user_id,
             requisition_id=id, short=f"Line {n}: not enough stock of {item['name']} in this batch")
        db.execute(text("INSERT INTO td_transfer_item(requisition_item_id,batch_id,sent,sent_by) VALUES (:x,:b,:q,:u)"),
                   dict(x=line.item_id, b=line.batch_id, q=line.quantity, u=u.user_id))
    short = one(db, """SELECT 1 x FROM td_requisition_item x WHERE x.requisition_id=:i AND x.quantity >
        COALESCE((SELECT sum(sent) FROM td_transfer_item k WHERE k.requisition_item_id=x.id), 0) LIMIT 1""", i=id)
    db.execute(text("UPDATE td_requisition SET status=:s WHERE id=:i"), dict(i=id, s="Part sent" if short else "Sent"))
    commit(db)
    return get_requisition(id, t, db)


class ReceiveLine(Trimmed):
    transfer_id: int
    received: float = Field(ge=0, le=1_000_000, multiple_of=0.001)


class ReceiveIn(Trimmed):
    lines: list[ReceiveLine] = Field(min_length=1, max_length=400)


@router.post("/requisitions/{id}/receive")
def receive(id: int, b: ReceiveIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
            u: CurrentUser = Depends(current_user)):
    """The counter confirms what arrived. A shortfall stays on record and does not come into stock."""
    req = _locked(db, id, t)
    for line in b.lines:
        sent = one(db, """SELECT k.sent, k.batch_id, x.product_id FROM td_transfer_item k
            JOIN td_requisition_item x ON x.id=k.requisition_item_id
            WHERE k.id=:k AND x.requisition_id=:i AND k.received IS NULL""", k=line.transfer_id, i=id)
        if not sent:
            raise HTTPException(409, "This transfer line is not waiting to be received")
        if line.received > float(sent["sent"]):
            raise HTTPException(400, "Received quantity cannot be more than what was sent")
        db.execute(text("UPDATE td_transfer_item SET received=:q, received_by=:u, received_at=now() WHERE id=:k"),
                   dict(k=line.transfer_id, q=line.received, u=u.user_id))
        if line.received > 0:
            move(db, t, req["to_store_id"], sent["product_id"], sent["batch_id"], line.received, "TRF_IN", u.user_id, requisition_id=id)
    waiting = one(db, """SELECT 1 x FROM td_transfer_item k JOIN td_requisition_item x ON x.id=k.requisition_item_id
        WHERE x.requisition_id=:i AND k.received IS NULL LIMIT 1""", i=id)
    if req["status"] == "Sent" and not waiting:
        db.execute(text("UPDATE td_requisition SET status='Received' WHERE id=:i"), dict(i=id))
    commit(db)
    return get_requisition(id, t, db)


class CloseIn(Trimmed):
    reason: str = Field(min_length=3, max_length=500)


@router.post("/requisitions/{id}/close")
def close(id: int, b: CloseIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    """Stop waiting: reject or cancel one nothing was sent against, or settle a part-sent one."""
    req = _locked(db, id, t)
    if req["status"] == "Raised":
        status = "Cancelled" if req["created_by"] == u.user_id else "Rejected"
    elif req["status"] == "Part sent":
        if one(db, """SELECT 1 x FROM td_transfer_item k JOIN td_requisition_item x ON x.id=k.requisition_item_id
                WHERE x.requisition_id=:i AND k.received IS NULL LIMIT 1""", i=id):
            raise HTTPException(409, "Confirm receipt of what was sent before closing")
        status = "Received"
    else:
        raise HTTPException(409, f"The requisition is already {req['status'].lower()}")
    db.execute(text("UPDATE td_requisition SET status=:s, closed_reason=:r WHERE id=:i"), dict(i=id, s=status, r=b.reason))
    commit(db)
    return get_requisition(id, t, db)


# ---------------- Opening stock, physical count, adjustment ----------------
class CountLine(Trimmed):
    product_id: int
    batch_no: str | None = Field(default=None, max_length=50)
    expiry_date: date | None = None
    counted_qty: float = Field(ge=0, le=1_000_000, multiple_of=0.001)


class CountIn(Trimmed):
    store_id: int
    count_type: Literal["Opening stock", "Physical count", "Adjustment"]
    remarks: str | None = Field(default=None, max_length=1000)
    items: list[CountLine] = Field(min_length=1, max_length=1000)


COUNT_SQL = """SELECT c.*, s.name AS store_name, (SELECT count(*) FROM td_count_item x WHERE x.count_id=c.id) AS items_count
    FROM td_count c JOIN md_store s ON s.id=c.store_id WHERE c.tenant_id=:t"""


@router.get("/stock-counts")
def list_counts(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return rows(db, COUNT_SQL + " ORDER BY c.id DESC", t=t)


@router.get("/stock-counts/{id}")
def get_count(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    head = one(db, COUNT_SQL + " AND c.id=:i", t=t, i=id) or _nf()
    head["items"] = rows(db, """SELECT x.*, p.name AS product_name, u.name AS unit_name, x.counted_qty - x.system_qty AS difference
        FROM td_count_item x JOIN md_product p ON p.id=x.product_id LEFT JOIN md_unit u ON u.id=p.unit_id
        WHERE x.count_id=:i ORDER BY x.id""", i=id)
    return head


@router.post("/stock-counts", status_code=201)
def add_count(b: CountIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    """Save the count sheet. The system quantity is noted now; nothing moves until approval."""
    use_store(db, t, b.store_id)
    if b.count_type == "Adjustment" and len(b.remarks or "") < 3:
        raise HTTPException(400, "Enter why the stock is being adjusted")
    head = one(db, """INSERT INTO td_count(tenant_id,count_no,store_id,count_type,remarks,created_by)
        VALUES (:t,:no,:s,:ty,:r,:u) RETURNING id""", t=t, no=next_number(db, t, "COUNT"), s=b.store_id, ty=b.count_type,
               r=b.remarks or None, u=u.user_id)
    seen = set()
    for n, line in enumerate(b.items, 1):
        product = one(db, "SELECT name, product_type, attributes FROM md_product WHERE id=:p AND is_active", p=line.product_id)
        if not product:
            raise HTTPException(400, f"Item {n}: product is inactive or invalid")
        batch_no = (line.batch_no or "").upper() or None
        tracked = product["product_type"] == "medicine" or product["attributes"].get("batch_tracked")
        if tracked and not (batch_no and line.expiry_date):
            raise HTTPException(400, f"Item {n}: batch number and expiry date are required for {product['name']}")
        if (line.product_id, batch_no) in seen:
            raise HTTPException(400, f"Item {n}: {product['name']} is listed twice with the same batch")
        seen.add((line.product_id, batch_no))
        batch = one(db, "SELECT id, expiry_date FROM td_batch WHERE product_id=:p AND batch_no=:b", p=line.product_id, b=batch_no) if batch_no else None
        if batch and line.expiry_date and batch["expiry_date"] != line.expiry_date:
            raise HTTPException(400, f"Item {n}: batch {batch_no} is recorded with a different expiry date")
        stock = one(db, "SELECT quantity FROM td_stock WHERE store_id=:s AND product_id=:p AND batch_id IS NOT DISTINCT FROM :b",
                    s=b.store_id, p=line.product_id, b=batch and batch["id"]) if (batch or not batch_no) else None
        system = float(stock["quantity"]) if stock else 0
        if b.count_type == "Opening stock" and system:
            raise HTTPException(400, f"Item {n}: {product['name']} already has stock here. Use a physical count")
        db.execute(text("""INSERT INTO td_count_item(count_id,product_id,batch_no,expiry_date,system_qty,counted_qty)
            VALUES (:c,:p,:b,:e,:s,:q)"""), dict(c=head["id"], p=line.product_id, b=batch_no,
                   e=(batch["expiry_date"] if batch else line.expiry_date), s=system, q=line.counted_qty))
    commit(db)
    return get_count(head["id"], t, db)


@router.post("/stock-counts/{id}/{action}")
def decide_count(id: int, action: Literal["approve", "cancel"], t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                 u: CurrentUser = Depends(current_user)):
    """Approval posts the difference found at counting time, so later movements are not undone."""
    head = one(db, "SELECT * FROM td_count WHERE id=:i AND tenant_id=:t FOR UPDATE", i=id, t=t) or _nf()
    if head["status"] != "Draft":
        raise HTTPException(409, f"This count is already {head['status'].lower()}")
    if action == "approve":
        for x in rows(db, """SELECT x.*, p.name FROM td_count_item x JOIN md_product p ON p.id=x.product_id
                WHERE x.count_id=:i ORDER BY x.id""", i=id):
            batch = None
            if x["batch_no"]:
                db.execute(text("""INSERT INTO td_batch(product_id,batch_no,expiry_date) VALUES (:p,:b,:e)
                    ON CONFLICT (product_id,batch_no) DO NOTHING"""), dict(p=x["product_id"], b=x["batch_no"], e=x["expiry_date"]))
                batch = one(db, "SELECT id FROM td_batch WHERE product_id=:p AND batch_no=:b", p=x["product_id"], b=x["batch_no"])["id"]
            diff = round(float(x["counted_qty"]) - float(x["system_qty"]), 3)
            if diff:
                move(db, t, head["store_id"], x["product_id"], batch, diff, "COUNT", u.user_id, count_id=id,
                     short=f"{x['name']} has been used since the count; there is not enough left to take off. Count it again")
    db.execute(text("UPDATE td_count SET status=:s, approved_by=:u, approved_at=now() WHERE id=:i"),
               dict(i=id, u=u.user_id, s="Approved" if action == "approve" else "Cancelled"))
    commit(db)
    return get_count(id, t, db)
