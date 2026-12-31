"""Bed board (BED-1) and the states a free bed moves through (BED-3)."""
from typing import Literal

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy.orm import Session

from ..shared.database import get_hms
from ..shared.db_helpers import _nf, commit, one, rows
from ..shared.models import Trimmed
from ..shared.security import CurrentUser, current_user, tenant_id
from .admissions import set_bed_status


router = APIRouter(prefix="/bed-board")


@router.get("")
def board(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """Every active bed with its state and patient, and the admitted patients who have no bed."""
    beds = rows(db, """SELECT b.id, b.bed_no, b.ward_id, w.name AS ward_name, w.ward_type, c.name AS category_name,
          s.name AS status_name, b.status_since, b.status_note,
          CASE WHEN h.id IS NOT NULL THEN 'Occupied' WHEN s.name='Vacant' THEN 'Free'
               WHEN s.name='Cleaning' THEN 'Cleaning' ELSE 'Blocked' END AS state,
          h.admission_id, h.from_at, a.ip_number, a.admitted_at, concat_ws(' ', p.first_name, p.last_name) AS patient_name,
          d.full_name AS doctor_name
        FROM md_bed b JOIN md_ward w ON w.id=b.ward_id JOIN md_bed_category c ON c.id=b.bed_category_id
        JOIN md_bed_status s ON s.id=b.bed_status_id
        LEFT JOIN td_bed_history h ON h.bed_id=b.id AND h.to_at IS NULL
        LEFT JOIN td_admission a ON a.id=h.admission_id LEFT JOIN td_patient p ON p.id=a.patient_id
        LEFT JOIN md_employee d ON d.id=a.doctor_id
        WHERE b.tenant_id=:t AND b.is_active AND w.is_active ORDER BY w.name, b.bed_no""", t=t)
    waiting = rows(db, """SELECT a.id, a.ip_number, a.admitted_at, concat_ws(' ', p.first_name, p.last_name) AS patient_name
        FROM td_admission a JOIN td_patient p ON p.id=a.patient_id
        WHERE a.tenant_id=:t AND a.status='Admitted'
          AND NOT EXISTS (SELECT 1 FROM td_bed_history h WHERE h.admission_id=a.id AND h.to_at IS NULL)
        ORDER BY a.admitted_at""", t=t)
    return {"beds": beds, "waiting": waiting}


class BedActionIn(Trimmed):
    reason: str | None = Field(default=None, max_length=300)


@router.post("/{bed_id}/{action}")
def bed_action(bed_id: int, action: Literal["ready", "block", "unblock"], b: BedActionIn, t: int = Depends(tenant_id),
               db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    """Cleaning -> free (ready); free or cleaning -> blocked; blocked -> cleaning (unblock)."""
    bed = one(db, """SELECT s.name AS status, EXISTS (SELECT 1 FROM td_bed_history h WHERE h.bed_id=b.id AND h.to_at IS NULL) AS held
        FROM md_bed b JOIN md_bed_status s ON s.id=b.bed_status_id
        WHERE b.id=:b AND b.tenant_id=:t AND b.is_active FOR UPDATE OF b""", b=bed_id, t=t) or _nf()
    if bed["held"]:
        raise HTTPException(409, "A patient is in this bed. Transfer or discharge them first")
    status = bed["status"]
    if action == "ready":
        if status != "Cleaning":
            raise HTTPException(409, "Only a bed waiting for cleaning can be marked ready")
        set_bed_status(db, bed_id, "Vacant", u.user_id)
    elif action == "block":
        if status not in ("Vacant", "Cleaning"):
            raise HTTPException(409, "Only a free or cleaning bed can be blocked")
        if not b.reason or len(b.reason) < 3:
            raise HTTPException(400, "Enter why the bed is being blocked")
        set_bed_status(db, bed_id, "Blocked", u.user_id, note=b.reason)
    else:
        if status in ("Vacant", "Cleaning"):
            raise HTTPException(409, "This bed is not blocked")
        set_bed_status(db, bed_id, "Cleaning", u.user_id)
    commit(db)
    return {"ok": True}
