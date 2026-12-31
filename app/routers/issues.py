"""Issue items to a patient: this is what takes stock out. Everything here is per tenant."""
from datetime import date

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy import text
from sqlalchemy.orm import Session

from ..shared.database import get_hms
from ..shared.db_helpers import _nf, commit, one, rows
from ..shared.models import Trimmed
from ..shared.numbering import next_number
from ..shared.pricing import price_line
from ..shared.security import CurrentUser, current_user, tenant_id
from ..shared.stock import move, use_store


router = APIRouter(tags=["issue"])
PATIENT = "concat_ws(' ', pt.title, pt.first_name, pt.middle_name, pt.last_name) AS patient_name, pt.lsm_patient_id, pt.hospital_uhid, pt.mobile"


def _rate(db, t: int, product_id: int, batch_id: int | None, today: date) -> dict:
    """The batch's own rate in force today, else the product's rate without a batch."""
    return one(db, """SELECT sale_rate, discount_percent, gst_inclusive FROM td_sale_rate
        WHERE tenant_id=:t AND product_id=:p AND (batch_id=:b OR batch_id IS NULL) AND effective_from<=:d
        ORDER BY batch_id IS NULL, effective_from DESC LIMIT 1""", t=t, p=product_id, b=batch_id, d=today) or \
        dict(sale_rate=None, discount_percent=None, gst_inclusive=None)


@router.get("/issue-products")
def issue_products(include_expired: bool = False, store_id: int | None = None, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """Medicines and instruments together, each with its batches in stock. Expired ones are left out unless asked for (damage)."""
    today = date.today()
    store = use_store(db, t, store_id)
    products = rows(db, f"""SELECT p.id, p.code, p.name, p.product_type, p.pack_size, p.mrp, p.gst_rate, u.name AS unit_name,
          p.attributes->>'drug_schedule' AS drug_schedule,
          COALESCE((p.attributes->>'serial_tracked')::boolean, FALSE) AS serial_tracked,
          COALESCE((p.attributes->>'implant')::boolean, FALSE) AS implant,
          p.attributes->>'strength' AS strength, p.attributes->>'generic_name' AS generic_name,
          p.attributes->>'size_spec' AS size_spec, p.attributes->>'model_number' AS model_number,
          m.name AS manufacturer_name
        FROM md_product p LEFT JOIN md_unit u ON u.id=p.unit_id LEFT JOIN md_manufacturer m ON m.id=p.manufacturer_id
        WHERE p.is_active OR :all ORDER BY p.name, p.id""", all=include_expired)
    batches: dict[int, list] = {}
    for b in rows(db, """SELECT s.product_id, s.batch_id, s.quantity, b.batch_no, b.expiry_date, b.mrp AS batch_mrp
            FROM td_stock s LEFT JOIN td_batch b ON b.id=s.batch_id
            WHERE s.tenant_id=:t AND s.store_id=:s AND s.quantity>0
              AND (:all OR ((b.expiry_date IS NULL OR b.expiry_date>=:today) AND NOT COALESCE(b.is_blocked, FALSE)))
            ORDER BY b.expiry_date, b.batch_no""", t=t, s=store, today=today, all=include_expired):
        pid = b.pop("product_id")
        b.update(_rate(db, t, pid, b["batch_id"], today))
        batches.setdefault(pid, []).append(b)
    for p in products:
        p["batches"] = batches.get(p["id"], [])
    return products


class IssueLine(Trimmed):
    product_id: int
    batch_id: int | None = None      # none for stock received without a batch
    quantity: float = Field(gt=0, le=1_000_000, multiple_of=0.001)
    serial_no: str | None = Field(default=None, max_length=80)
    batch_reason: str | None = Field(default=None, max_length=300)   # why not the batch that expires first


class IssueIn(Trimmed):
    patient_id: int
    store_id: int | None = None          # where the items come from; main store when empty
    prescriber_id: int | None = None     # needed for Schedule H1, X and narcotic medicines
    surgeon_id: int | None = None        # needed for implants
    remarks: str | None = None
    items: list[IssueLine] = Field(min_length=1, max_length=200)


@router.get("/issues")
def list_issues(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return rows(db, f"""SELECT i.*, {PATIENT},
          (SELECT a.ip_number FROM td_admission a WHERE a.id=i.admission_id) AS ip_number,
          (SELECT name FROM md_store WHERE id=i.store_id) AS store_name,
          (SELECT count(*) FROM td_issue_item x WHERE x.issue_id=i.id) AS items_count,
          (SELECT sum(COALESCE(x.net_amount, x.quantity*x.sale_rate)) FROM td_issue_item x WHERE x.issue_id=i.id) AS amount
        FROM td_issue i JOIN td_patient pt ON pt.id=i.patient_id WHERE i.tenant_id=:t ORDER BY i.id DESC""", t=t)


@router.get("/issues/{id}")
def get_issue(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    head = one(db, f"""SELECT i.*, {PATIENT}, (SELECT a.ip_number FROM td_admission a WHERE a.id=i.admission_id) AS ip_number FROM td_issue i JOIN td_patient pt ON pt.id=i.patient_id
        WHERE i.id=:i AND i.tenant_id=:t""", i=id, t=t) or _nf()
    head["items"] = rows(db, """SELECT x.*, p.name AS product_name, u.name AS unit_name, b.batch_no, b.expiry_date
        FROM td_issue_item x JOIN md_product p ON p.id=x.product_id LEFT JOIN md_unit u ON u.id=p.unit_id
        LEFT JOIN td_batch b ON b.id=x.batch_id WHERE x.issue_id=:i ORDER BY x.id""", i=id)
    return head


@router.post("/issues", status_code=201)
def add_issue(b: IssueIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
              u: CurrentUser = Depends(current_user)):
    """Record the issue and reduce stock in one database transaction: all items or none."""
    patient = one(db, "SELECT incomplete_registration FROM td_patient WHERE id=:i AND tenant_id=:t AND merged_into IS NULL", i=b.patient_id, t=t)
    if not patient:
        raise HTTPException(400, "Select a registered patient of this hospital")
    # locked, so the stay cannot be discharged while this is being issued
    stay = one(db, "SELECT id FROM td_admission WHERE tenant_id=:t AND patient_id=:p AND status='Admitted' FOR UPDATE", t=t, p=b.patient_id)
    # the one exception: a quick registration whose first admission has not been entered yet (never after a discharge)
    awaited = patient["incomplete_registration"] and not one(
        db, "SELECT 1 x FROM td_admission WHERE patient_id=:p AND status<>'Cancelled' LIMIT 1", p=b.patient_id)
    if not stay and not awaited:
        raise HTTPException(400, "This patient is not admitted. Enter the admission first")
    store = use_store(db, t, b.store_id)
    for doctor in (b.prescriber_id, b.surgeon_id):
        if doctor and not one(db, """SELECT 1 x FROM md_employee e JOIN md_staff_category c ON c.id=e.staff_category_id
                WHERE e.id=:i AND e.tenant_id=:t AND e.status='Active' AND c.name='Doctor'""", i=doctor, t=t):
            raise HTTPException(400, "Select an active doctor of this hospital")
    head = one(db, """INSERT INTO td_issue(tenant_id,store_id,prescriber_id,surgeon_id,issue_no,patient_id,admission_id,awaiting_admission,remarks,created_by)
        VALUES (:t,:store,:pre,:sur,:no,:p,:a,:w,:r,:u) RETURNING id""", store=store, pre=b.prescriber_id, sur=b.surgeon_id,
               t=t, no=next_number(db, t, "ISSUE"), p=b.patient_id, a=stay and stay["id"], w=not stay, r=b.remarks or None, u=u.user_id)
    today = date.today()
    for n, line in enumerate(b.items, 1):
        product = one(db, "SELECT name, gst_rate, mrp, attributes FROM md_product WHERE id=:p AND is_active", p=line.product_id)
        if not product:
            raise HTTPException(400, f"Item {n}: product is inactive or invalid")
        attrs, name = product["attributes"], product["name"]
        batch = one(db, "SELECT expiry_date, mrp, is_blocked, block_reason FROM td_batch WHERE id=:b AND product_id=:p",
                    b=line.batch_id, p=line.product_id) if line.batch_id else None
        if line.batch_id and not batch:
            raise HTTPException(400, f"Item {n}: this batch does not belong to {name}")
        if batch and batch["expiry_date"] and batch["expiry_date"] < today:
            raise HTTPException(400, f"Item {n}: this batch of {name} has expired")
        if batch and batch["is_blocked"]:
            raise HTTPException(400, f"Item {n}: this batch of {name} is blocked ({batch['block_reason']})")
        reason = None
        if batch and batch["expiry_date"]:
            # earliest expiry first; choosing a later batch needs a reason
            earlier = one(db, """SELECT b.batch_no FROM td_stock s JOIN td_batch b ON b.id=s.batch_id
                WHERE s.store_id=:s AND s.product_id=:p AND s.quantity>0 AND NOT b.is_blocked
                  AND b.expiry_date>=:today AND b.expiry_date<:exp ORDER BY b.expiry_date LIMIT 1""",
                          s=store, p=line.product_id, today=today, exp=batch["expiry_date"])
            if earlier:
                reason = line.batch_reason
                if len(reason or "") < 3:
                    raise HTTPException(400, f"Item {n}: batch {earlier['batch_no']} of {name} expires first. Use it, or give a reason")
        if attrs.get("drug_schedule") in ("H1", "X", "Narcotic") and not b.prescriber_id:
            raise HTTPException(400, f"Item {n}: {name} is a controlled medicine. Select the prescriber")
        implant = bool(attrs.get("implant"))
        serial = (line.serial_no or "").upper() or None
        if implant or attrs.get("serial_tracked"):
            if not serial or line.quantity != 1:
                raise HTTPException(400, f"Item {n}: issue {name} one at a time, with its serial number")
            if one(db, """SELECT 1 x FROM td_issue_item x WHERE x.product_id=:p AND x.serial_no=:s
                    AND x.quantity > COALESCE((SELECT sum(r.quantity) FROM td_return_item r WHERE r.issue_item_id=x.id), 0)""",
                   p=line.product_id, s=serial):
                raise HTTPException(409, f"Item {n}: serial number {serial} of {name} is already issued")
        if implant and not (b.surgeon_id and stay):
            raise HTTPException(400, f"Item {n}: {name} is an implant. It needs an admitted patient and the surgeon")
        move(db, t, store, line.product_id, line.batch_id, -line.quantity, "OUT", u.user_id, issue_id=head["id"],
             short=f"Item {n}: not enough stock of {name} in this batch at this stock point")
        rate = _rate(db, t, line.product_id, line.batch_id, today)
        amounts = dict(taxable_amount=None, gst_amount=None, net_amount=None)
        if rate["sale_rate"] is not None:
            amounts = price_line(line.quantity, rate["sale_rate"], rate["discount_percent"], product["gst_rate"], rate["gst_inclusive"])
            mrp = batch["mrp"] if batch and batch["mrp"] is not None else product["mrp"]
            if mrp is not None and amounts["net_amount"] > float(mrp) * line.quantity + 0.01:
                raise HTTPException(400, f"Item {n}: the sale price of {name} is above the MRP of this batch. Correct the item sale rate")
        db.execute(text("""INSERT INTO td_issue_item(issue_id,product_id,batch_id,quantity,sale_rate,discount_percent,gst_rate,gst_inclusive,
                taxable_amount,gst_amount,net_amount,serial_no,batch_reason,is_implant)
            VALUES (:i,:p,:b,:q,:sale_rate,:discount_percent,:gst_rate,:gst_inclusive,:taxable_amount,:gst_amount,:net_amount,:sn,:br,:imp)"""),
                   dict(i=head["id"], p=line.product_id, b=line.batch_id, q=line.quantity, gst_rate=product["gst_rate"],
                        sn=serial, br=reason, imp=implant, **rate, **amounts))
    commit(db)
    return get_issue(head["id"], t, db)
