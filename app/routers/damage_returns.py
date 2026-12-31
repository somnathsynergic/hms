"""Damage (takes stock out) and patient returns against an issue (puts stock back). Per tenant."""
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
from ..shared.stock import move, use_store
from .issues import IssueLine, PATIENT


router = APIRouter(tags=["damage and returns"])


Reason = Literal["Expired", "Broken or physically damaged", "Leakage or spillage", "Contaminated or sterility lost",
                 "Storage or cold-chain failure", "Recalled by manufacturer", "Lost or missing", "Others"]


# ---------------- Damage ----------------
class DamageIn(Trimmed):
    reason: Reason
    remarks: str | None = Field(default=None, max_length=2000)
    items: list[IssueLine] = Field(min_length=1, max_length=200)
    store_id: int | None = None
    note: str | None = Field(default=None, max_length=2000)
    photo: str | None = Field(default=None, max_length=3_000_000, pattern=r"^data:(image/|application/pdf)")


DAMAGE_COLS = """d.id, d.damage_no, d.damage_date, d.reason, d.remarks, d.note, d.status, d.created_by, d.approved_by, d.approved_at,
    (SELECT name FROM md_store WHERE id=d.store_id) AS store_name,
    (SELECT sum(x.quantity*x.unit_cost) FROM td_damage_item x WHERE x.damage_id=d.id) AS stock_value"""


@router.get("/damages")
def list_damages(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return rows(db, f"""SELECT {DAMAGE_COLS}, (SELECT count(*) FROM td_damage_item x WHERE x.damage_id=d.id) AS items_count
        FROM td_damage d WHERE d.tenant_id=:t ORDER BY d.id DESC""", t=t)


@router.get("/damages/{id}")
def get_damage(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    head = one(db, f"SELECT {DAMAGE_COLS}, d.photo FROM td_damage d WHERE d.id=:i AND d.tenant_id=:t", i=id, t=t) or _nf()
    head["items"] = rows(db, """SELECT x.*, p.name AS product_name, u.name AS unit_name, b.batch_no, b.expiry_date
        FROM td_damage_item x JOIN md_product p ON p.id=x.product_id LEFT JOIN md_unit u ON u.id=p.unit_id
        LEFT JOIN td_batch b ON b.id=x.batch_id WHERE x.damage_id=:i ORDER BY x.id""", i=id)
    return head


@router.post("/damages", status_code=201)
def add_damage(b: DamageIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
               u: CurrentUser = Depends(current_user)):
    """Record the damage. Stock leaves only when the entry is approved."""
    if b.reason == "Others" and not b.remarks:
        raise HTTPException(400, "Enter remarks to explain the reason")
    store = use_store(db, t, b.store_id)
    head = one(db, """INSERT INTO td_damage(tenant_id,store_id,status,note,photo,damage_no,reason,remarks,created_by)
        VALUES (:t,:s,'Pending',:note,:photo,:no,:reason,:r,:u) RETURNING id""", s=store, note=b.note or None, photo=b.photo,
               t=t, no=next_number(db, t, "DAMAGE"), reason=b.reason, r=(b.remarks or None) if b.reason == "Others" else None, u=u.user_id)
    for n, line in enumerate(b.items, 1):
        if not one(db, """SELECT 1 x FROM td_stock WHERE store_id=:s AND product_id=:p AND batch_id IS NOT DISTINCT FROM :b AND quantity>=:q""",
                   s=store, p=line.product_id, b=line.batch_id, q=line.quantity):
            raise HTTPException(400, f"Item {n}: the quantity is more than the stock of this batch at this stock point")
        _damage_item(db, head["id"], line.product_id, line.batch_id, line.quantity)
    commit(db)
    return get_damage(head["id"], t, db)


def _damage_item(db, damage_id: int, product_id: int, batch_id: int | None, quantity: float):
    """One written-off line, valued at what the batch cost."""
    db.execute(text("""INSERT INTO td_damage_item(damage_id,product_id,batch_id,quantity,unit_cost)
        VALUES (:d,:p,:b,:q,(SELECT purchase_rate FROM td_batch WHERE id=:b))"""), dict(d=damage_id, p=product_id, b=batch_id, q=quantity))


@router.post("/damages/{id}/{action}")
def decide_damage(id: int, action: Literal["approve", "reject"], t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                  u: CurrentUser = Depends(current_user)):
    head = one(db, "SELECT * FROM td_damage WHERE id=:i AND tenant_id=:t FOR UPDATE", i=id, t=t) or _nf()
    if head["status"] != "Pending":
        raise HTTPException(409, f"This entry is already {head['status'].lower()}")
    if action == "approve":
        for x in rows(db, """SELECT x.*, p.name FROM td_damage_item x JOIN md_product p ON p.id=x.product_id
                WHERE x.damage_id=:i ORDER BY x.id""", i=id):
            move(db, t, head["store_id"], x["product_id"], x["batch_id"], -float(x["quantity"]), "DAMAGE", u.user_id, damage_id=id,
                 short=f"There is no longer enough stock of {x['name']} to write off")
    db.execute(text("UPDATE td_damage SET status=:s, approved_by=:u, approved_at=now() WHERE id=:i"),
               dict(i=id, u=u.user_id, s="Approved" if action == "approve" else "Rejected"))
    commit(db)
    return get_damage(id, t, db)


# ---------------- Return ----------------
class ReturnLine(Trimmed):
    issue_item_id: int
    quantity: float = Field(gt=0, le=1_000_000, multiple_of=0.001)
    condition: Literal["Resaleable", "Damaged", "Opened or unsealed"] = "Resaleable"
    reason: str | None = Field(default=None, max_length=300)


class ReturnIn(Trimmed):
    issue_id: int
    remarks: str | None = Field(default=None, max_length=2000)
    items: list[ReturnLine] = Field(min_length=1, max_length=200)


RETURNED = "COALESCE((SELECT sum(r.quantity) FROM td_return_item r WHERE r.issue_item_id=x.id), 0)"


@router.get("/return-bills")
def return_bills(patient_id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """The patient's issues that still have something left to return."""
    return rows(db, f"""SELECT i.id, i.issue_no, i.issue_date,
          (SELECT count(*) FROM td_issue_item x WHERE x.issue_id=i.id) AS items_count
        FROM td_issue i WHERE i.tenant_id=:t AND i.patient_id=:p
          AND EXISTS (SELECT 1 FROM td_issue_item x WHERE x.issue_id=i.id AND x.quantity > {RETURNED})
        ORDER BY i.id DESC""", t=t, p=patient_id)


@router.get("/return-bills/{issue_id}")
def return_bill(issue_id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    head = one(db, "SELECT * FROM td_issue WHERE id=:i AND tenant_id=:t", i=issue_id, t=t) or _nf()
    head["items"] = rows(db, f"""SELECT x.id AS issue_item_id, p.name AS product_name, u.name AS unit_name, b.batch_no, b.expiry_date,
          x.quantity AS issued, {RETURNED} AS returned, x.quantity - {RETURNED} AS returnable
        FROM td_issue_item x JOIN md_product p ON p.id=x.product_id LEFT JOIN md_unit u ON u.id=p.unit_id
        LEFT JOIN td_batch b ON b.id=x.batch_id WHERE x.issue_id=:i ORDER BY x.id""", i=issue_id)
    return head


@router.get("/returns")
def list_returns(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return rows(db, f"""SELECT rt.*, i.issue_no, {PATIENT},
          (SELECT count(*) FROM td_return_item x WHERE x.return_id=rt.id) AS items_count
        FROM td_return rt JOIN td_issue i ON i.id=rt.issue_id JOIN td_patient pt ON pt.id=i.patient_id
        WHERE rt.tenant_id=:t ORDER BY rt.id DESC""", t=t)


@router.get("/returns/{id}")
def get_return(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    head = one(db, f"""SELECT rt.*, i.issue_no, {PATIENT} FROM td_return rt JOIN td_issue i ON i.id=rt.issue_id
        JOIN td_patient pt ON pt.id=i.patient_id WHERE rt.id=:i AND rt.tenant_id=:t""", i=id, t=t) or _nf()
    head["items"] = rows(db, """SELECT r.id, r.quantity, r.condition, r.reason, p.name AS product_name, u.name AS unit_name, b.batch_no, b.expiry_date
        FROM td_return_item r JOIN td_issue_item x ON x.id=r.issue_item_id JOIN md_product p ON p.id=x.product_id
        LEFT JOIN md_unit u ON u.id=p.unit_id LEFT JOIN td_batch b ON b.id=x.batch_id WHERE r.return_id=:i ORDER BY r.id""", i=id)
    return head


@router.post("/returns", status_code=201)
def add_return(b: ReturnIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
               u: CurrentUser = Depends(current_user)):
    """Resaleable items go back to the stock point they came from; the others are written off."""
    # the lock stops two users returning the same items at the same time
    issue = one(db, "SELECT store_id FROM td_issue WHERE id=:i AND tenant_id=:t FOR UPDATE", i=b.issue_id, t=t) or _nf()
    store = issue["store_id"]
    written_off = None
    head = one(db, """INSERT INTO td_return(tenant_id,return_no,issue_id,remarks,created_by)
        VALUES (:t,:no,:i,:r,:u) RETURNING id""",
               t=t, no=next_number(db, t, "RETURN"), i=b.issue_id, r=b.remarks or None, u=u.user_id)
    for n, line in enumerate(b.items, 1):
        item = one(db, f"""SELECT x.product_id, x.batch_id, x.quantity - {RETURNED} AS returnable
            FROM td_issue_item x WHERE x.id=:x AND x.issue_id=:i""", x=line.issue_item_id, i=b.issue_id)
        if not item:
            raise HTTPException(400, f"Item {n}: this item is not on the chosen bill")
        if line.quantity > float(item["returnable"]):
            raise HTTPException(400, f"Item {n}: only {float(item['returnable']):g} can still be returned")
        db.execute(text("INSERT INTO td_return_item(return_id,issue_item_id,quantity,condition,reason) VALUES (:r,:x,:q,:c,:why)"),
                   dict(r=head["id"], x=line.issue_item_id, q=line.quantity, c=line.condition, why=line.reason or None))
        move(db, t, store, item["product_id"], item["batch_id"], line.quantity, "RETURN", u.user_id, return_id=head["id"])
        if line.condition != "Resaleable":
            if written_off is None:  # one damage entry for everything on this return that cannot be used again
                written_off = one(db, """INSERT INTO td_damage(tenant_id,store_id,status,damage_no,reason,note,created_by,approved_by,approved_at)
                    VALUES (:t,:s,'Approved',:no,'Others',:note,:u,:u,now()) RETURNING id""", t=t, s=store, u=u.user_id,
                                  no=next_number(db, t, "DAMAGE"), note="Returned by a patient, not fit for reuse")["id"]
            _damage_item(db, written_off, item["product_id"], item["batch_id"], line.quantity)
            move(db, t, store, item["product_id"], item["batch_id"], -line.quantity, "DAMAGE", u.user_id, damage_id=written_off)
    commit(db)
    return get_return(head["id"], t, db)
