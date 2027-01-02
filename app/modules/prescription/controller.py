"""Prescription lines. Only the visit's own doctor writes. Before signing a line may be edited or removed;
after signing it can only be stopped, with a reason, and a new line added in its place."""
from fastapi import HTTPException
from sqlalchemy.orm import Session

from ...shared.db_helpers import _nf, commit, one
from ...shared.security import CurrentUser
from ..appointment_scheduling.controller_appointments import CHANGED
from ..opd_management.controller_consultation import SIGNED, own_visit
from . import controller_checks as checks
from .models import CheckIn, ItemIn, StopIn


NEEDS_REASON = "Give a reason for prescribing despite the warning"
COLUMNS = ("product_id", "dose", "route", "frequency", "duration_days", "instructions", "warning_reason")


def _visit(db, visit_id: int, t: int, u: CurrentUser, signed: bool) -> dict:
    """The doctor's visit, held until commit, in the state the action needs: being written, or signed."""
    v = own_visit(db, visit_id, t, u)
    if v["status"] != ("Completed" if signed else "In consultation"):
        raise HTTPException(409, SIGNED if v["status"] == "Completed" else CHANGED)
    v.update(one(db, "SELECT tenant_id, patient_id FROM td_opd_visit WHERE id=:i", i=visit_id))
    return v


def _line(db, id: int, t: int) -> dict:
    return one(db, "SELECT * FROM td_prescription_item WHERE id=:i AND tenant_id=:t", i=id, t=t) or _nf()


def _values(db, b: ItemIn, v: dict, current: int | None = None, skip: int | None = None, before: int | None = None) -> dict:
    """The line as it may be stored: a real medicine, and a reason wherever a warning applies."""
    ok = one(db, "SELECT 1 x FROM md_product WHERE id=:p AND product_type='medicine' AND (is_active OR id=:c)",
             p=b.product_id, c=current)
    if not ok:
        raise HTTPException(400, "Select a medicine from the list")
    warned = checks.warnings(db, b.product_id, v, skip, before)["warnings"]
    if warned and not b.warning_reason:
        raise HTTPException(400, f"{NEEDS_REASON}. {' '.join(warned)}")
    return {**b.model_dump(), "warning_reason": b.warning_reason if warned else None}


def _insert(db, visit_id: int, t: int, values: dict, u: CurrentUser):
    one(db, f"""INSERT INTO td_prescription_item(tenant_id,visit_id,{",".join(COLUMNS)},created_by,updated_by)
        VALUES (:t,:v,{",".join(":" + c for c in COLUMNS)},:u,:u) RETURNING id""", t=t, v=visit_id, u=u.user_id, **values)


def check(id: int, b: CheckIn, t: int, db: Session, u: CurrentUser):
    v = own_visit(db, id, t, u)
    if v["status"] not in ("In consultation", "Completed"):
        raise HTTPException(409, CHANGED)
    v.update(one(db, "SELECT tenant_id, patient_id FROM td_opd_visit WHERE id=:i", i=id))
    if not one(db, "SELECT 1 x FROM md_product WHERE id=:p AND product_type='medicine'", p=b.product_id):
        raise HTTPException(400, "Select a medicine from the list")
    signed = v["status"] == "Completed"  # a named line is being replaced when signed, edited when not
    return checks.warnings(db, b.product_id, v, skip=b.item_id if signed else None, before=None if signed else b.item_id)


def add(id: int, b: ItemIn, t: int, db: Session, u: CurrentUser):
    v = _visit(db, id, t, u, signed=False)
    _insert(db, id, t, _values(db, b, v), u)
    commit(db)
    return checks.of_visit(db, id)


def edit(id: int, b: ItemIn, t: int, db: Session, u: CurrentUser):
    old = _line(db, id, t)
    v = _visit(db, old["visit_id"], t, u, signed=False)
    values = _values(db, b, v, current=old["product_id"], before=id)
    one(db, f"""UPDATE td_prescription_item SET {",".join(f"{c}=:{c}" for c in COLUMNS)},updated_by=:u,updated_at=now()
        WHERE id=:i RETURNING id""", i=id, u=u.user_id, **values)
    commit(db)
    return checks.of_visit(db, old["visit_id"])


def remove(id: int, t: int, db: Session, u: CurrentUser):
    old = _line(db, id, t)
    _visit(db, old["visit_id"], t, u, signed=False)
    one(db, "DELETE FROM td_prescription_item WHERE id=:i RETURNING id", i=id)
    commit(db)
    return checks.of_visit(db, old["visit_id"])


def stop(id: int, b: StopIn, t: int, db: Session, u: CurrentUser):
    """Stops a signed line, and in the same step adds its replacement if the medicine is being changed."""
    old = _line(db, id, t)
    v = _visit(db, old["visit_id"], t, u, signed=True)
    if not one(db, """UPDATE td_prescription_item SET status='Stopped',stop_reason=:r,updated_by=:u,updated_at=now()
            WHERE id=:i AND status='Active' RETURNING id""", i=id, r=b.reason, u=u.user_id):
        raise HTTPException(409, CHANGED)
    if b.replacement:
        _insert(db, v["id"], t, _values(db, b.replacement, v, current=old["product_id"]), u)
    commit(db)
    return checks.of_visit(db, v["id"])
