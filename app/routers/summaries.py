"""Discharge summary (DIS-3). Draft until finalised; a final one is changed only by amending it, which keeps the old text."""
import json

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy import text
from sqlalchemy.orm import Session

from ..shared.database import get_hms
from ..shared.db_helpers import commit, one, rows
from ..shared.models import Trimmed
from ..shared.security import CurrentUser, current_user, tenant_id
from .admissions import _get, _issued


router = APIRouter(prefix="/admissions/{id}/summary", tags=["discharge summary"])
FIELDS = ("diagnosis", "procedure_done", "course", "medicines", "advice", "follow_up")
REQUIRED = {"diagnosis": "diagnosis", "course": "course in hospital", "advice": "advice"}
Text = Field(default=None, max_length=10000)


class SummaryIn(Trimmed):
    diagnosis: str | None = Text
    procedure_done: str | None = Text
    course: str | None = Text
    medicines: str | None = Text
    advice: str | None = Text
    follow_up: str | None = Text


class AmendIn(Trimmed):
    reason: str = Field(min_length=3, max_length=500)


def _admission(db, id: int, t: int, lock: bool = False) -> dict:
    if lock:  # two users must not finalise or amend the same summary at once
        db.execute(text("SELECT 1 FROM td_admission WHERE id=:i AND tenant_id=:t FOR UPDATE"), dict(i=id, t=t))
    a = _get(db, id, t)
    if a["status"] == "Cancelled":
        raise HTTPException(409, "This admission was cancelled and has no discharge summary")
    return a


def _summary(db, id: int):
    return one(db, "SELECT * FROM td_discharge_summary WHERE admission_id=:i", i=id)


@router.get("")
def get_summary(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    a = _admission(db, id, t)
    given: dict[str, float] = {}
    for x in _issued(db, id):
        if x["product_type"] == "medicine" and x["outstanding"] > 0:
            name = f"{x['product_name']} ({x['unit_name']})" if x["unit_name"] else x["product_name"]
            given[name] = given.get(name, 0) + float(x["outstanding"])
    return dict(
        admission=a,
        hospital=one(db, "SELECT name, address, phone, email FROM md_tenant WHERE id=:t", t=t),
        summary=_summary(db, id) or dict({k: None for k in FIELDS}, diagnosis=a["diagnosis"], is_final=False),
        issued_medicines="\n".join(f"{n}: {q:g}" for n, q in given.items()),
        history=rows(db, "SELECT * FROM td_discharge_summary_history WHERE admission_id=:i ORDER BY id DESC", i=id))


@router.put("")
def save_summary(id: int, b: SummaryIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                 u: CurrentUser = Depends(current_user)):
    _admission(db, id, t, lock=True)
    old = _summary(db, id)
    if old and old["is_final"]:
        raise HTTPException(409, "The summary is final. Use Amend to change it")
    cols = ",".join(FIELDS)
    db.execute(text(f"""INSERT INTO td_discharge_summary(admission_id,{cols},created_by,updated_by)
        VALUES (:i,{",".join(":" + k for k in FIELDS)},:u,:u)
        ON CONFLICT (admission_id) DO UPDATE SET {",".join(f"{k}=excluded.{k}" for k in FIELDS)}, updated_by=:u, updated_at=now()"""),
               dict({k: v or None for k, v in b.model_dump().items()}, i=id, u=u.user_id))
    commit(db)
    return get_summary(id, t, db)


@router.post("/finalise")
def finalise(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    _admission(db, id, t, lock=True)
    s = _summary(db, id)
    if not s:
        raise HTTPException(400, "Save the summary first")
    if s["is_final"]:
        raise HTTPException(409, "The summary is already final")
    missing = [label for k, label in REQUIRED.items() if not s[k]]
    if missing:
        raise HTTPException(400, f"Fill in {', '.join(missing)} before finalising")
    db.execute(text("UPDATE td_discharge_summary SET is_final=TRUE, finalised_by=:u, finalised_at=now() WHERE admission_id=:i"),
               dict(i=id, u=u.user_id))
    commit(db)
    return get_summary(id, t, db)


@router.post("/amend")
def amend(id: int, b: AmendIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
          u: CurrentUser = Depends(current_user)):
    """Keep a copy of the final text, then open the summary for editing."""
    _admission(db, id, t, lock=True)
    s = _summary(db, id)
    if not s or not s["is_final"]:
        raise HTTPException(409, "Only a final summary can be amended")
    db.execute(text("""INSERT INTO td_discharge_summary_history(admission_id,content,finalised_by,finalised_at,reason,reopened_by)
        VALUES (:i,CAST(:c AS jsonb),:fb,:fa,:r,:u)"""),
               dict(i=id, c=json.dumps({k: s[k] for k in FIELDS}), fb=s["finalised_by"], fa=s["finalised_at"], r=b.reason, u=u.user_id))
    db.execute(text("UPDATE td_discharge_summary SET is_final=FALSE, finalised_by=NULL, finalised_at=NULL WHERE admission_id=:i"), dict(i=id))
    commit(db)
    return get_summary(id, t, db)
