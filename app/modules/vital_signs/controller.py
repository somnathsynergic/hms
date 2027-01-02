"""Vitals of an OPD visit. A wrong entry is cancelled with a reason and entered again, never changed."""
from fastapi import HTTPException
from sqlalchemy.orm import Session

from ...shared.db_helpers import _nf, commit, one, rows
from ...shared.security import CurrentUser
from .models import VitalsCancelIn, VitalsIn


CLOSED = "This visit is closed, so its vitals cannot be changed"


def of_visit(db, visit_id: int) -> list[dict]:
    """Newest first, cancelled entries included."""
    found = rows(db, "SELECT * FROM td_vitals WHERE visit_id=:v ORDER BY recorded_at DESC, id DESC", v=visit_id)
    for x in found:
        if x["temperature_f"] is not None:
            x["temperature_f"] = float(x["temperature_f"])
    return found


def _open_visit(db, visit_id: int, t: int):
    """Holds the visit until commit, so it cannot be cancelled or signed while the entry is being saved."""
    v = one(db, "SELECT status FROM td_opd_visit WHERE id=:i AND tenant_id=:t FOR UPDATE", i=visit_id, t=t) or _nf()
    if v["status"] not in ("Waiting", "In consultation"):
        raise HTTPException(409, CLOSED)


def record(visit_id: int, b: VitalsIn, t: int, db: Session, u: CurrentUser):
    _open_visit(db, visit_id, t)
    fields = b.model_dump()
    r = one(db, f"""INSERT INTO td_vitals(tenant_id,visit_id,recorded_at,{",".join(fields)},created_by,updated_by)
        VALUES (:t,:v,now(),{",".join(":" + c for c in fields)},:u,:u) RETURNING id""", t=t, v=visit_id, u=u.user_id, **fields)
    commit(db)
    return {"id": r["id"]}


def cancel(id: int, b: VitalsCancelIn, t: int, db: Session, u: CurrentUser):
    old = one(db, "SELECT visit_id FROM td_vitals WHERE id=:i AND tenant_id=:t", i=id, t=t) or _nf()
    _open_visit(db, old["visit_id"], t)
    if not one(db, """UPDATE td_vitals SET is_cancelled=true,cancel_reason=:r,updated_by=:u,updated_at=now()
            WHERE id=:i AND NOT is_cancelled RETURNING id""", i=id, r=b.reason, u=u.user_id):
        raise HTTPException(409, "This entry is already cancelled")
    commit(db)
    return {"id": id}
