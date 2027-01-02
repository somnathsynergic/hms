"""Consultation, signing and added notes. Only the visit's own doctor writes; a signed visit is never changed."""
from fastapi import HTTPException
from sqlalchemy.orm import Session

from ...config import constants
from ...shared.db_helpers import _nf, commit, one, rows
from ...shared.opd_audit import log_change
from ...shared.security import CurrentUser
from ..appointment_scheduling.controller_appointments import CHANGED
from ..prescription import controller_checks
from .models import ConsultationIn, NoteIn


NOT_YOURS = "Only this patient's own doctor can do this"
SIGNED = "This consultation is signed and cannot be changed. Add a note instead."
NOTHING_RECORDED = """SELECT NOT EXISTS(SELECT 1 FROM td_opd_consultation c WHERE c.visit_id=:v
        AND num_nonnulls(c.complaint, c.diagnosis, c.advice, c.follow_up_date) > 0)
    AND NOT EXISTS(SELECT 1 FROM td_prescription_item i WHERE i.visit_id=:v)
    AND NOT EXISTS(SELECT 1 FROM td_test_order o WHERE o.visit_id=:v) AS empty"""


def my_doctor(db, u: CurrentUser, t: int) -> int | None:
    """The staff record of the doctor who is logged in, if this login is one."""
    d = one(db, """SELECT e.id FROM md_employee e JOIN md_staff_category c ON c.id=e.staff_category_id
        WHERE e.tenant_id=:t AND e.login_user_id=:u AND e.status='Active' AND c.name=:doctor""",
            t=t, u=u.user_id, doctor=constants.DOCTOR)
    return d["id"] if d else None


def notes(db, visit_id: int, t: int) -> dict:
    """What only those with the consultation right see: the notes and the history kept at registration."""
    c = one(db, """SELECT c.complaint, c.diagnosis, c.advice, c.follow_up_date, c.signed_at, c.updated_at,
            e.title || ' ' || e.full_name AS signed_by_name
        FROM td_opd_consultation c LEFT JOIN md_employee e ON e.id=c.signed_by WHERE c.visit_id=:v""", v=visit_id)
    p = one(db, """SELECT p.id, p.current_medications, p.smoking_alcohol FROM td_opd_visit v JOIN td_patient p ON p.id=v.patient_id
        WHERE v.id=:v AND v.tenant_id=:t""", v=visit_id, t=t)
    return {
        "consultation": c,
        "addenda": rows(db, "SELECT id, note, created_by, created_at FROM td_opd_addendum WHERE visit_id=:v ORDER BY id", v=visit_id),
        "medical_history": rows(db, "SELECT condition, since_year, remarks FROM td_patient_medical_history WHERE patient_id=:p ORDER BY id", p=p["id"]),
        "current_medications": p["current_medications"],
        "smoking_alcohol": p["smoking_alcohol"],
        "nothing_recorded": one(db, NOTHING_RECORDED, v=visit_id)["empty"],
    }


def own_visit(db, visit_id: int, t: int, u: CurrentUser) -> dict:
    """The visit, held until commit, if the logged-in user is its doctor."""
    v = one(db, "SELECT id, doctor_id, status, visit_date FROM td_opd_visit WHERE id=:i AND tenant_id=:t FOR UPDATE",
            i=visit_id, t=t) or _nf()
    if v["doctor_id"] != my_doctor(db, u, t):
        raise HTTPException(403, NOT_YOURS)
    return v


def _move(db, v: dict, to: str, u: CurrentUser):
    one(db, "UPDATE td_opd_visit SET status=:s,updated_by=:u,updated_at=now() WHERE id=:i RETURNING id", i=v["id"], s=to, u=u.user_id)
    log_change(db, u, "status", v["status"], to, visit_id=v["id"])


def start(id: int, t: int, db: Session, u: CurrentUser):
    v = own_visit(db, id, t, u)
    if v["status"] == "Waiting":
        _move(db, v, "In consultation", u)
        commit(db)
    elif v["status"] != "In consultation":  # already open is fine: a second tap or a second tab
        raise HTTPException(409, CHANGED)
    return {"id": id}


def undo_start(id: int, t: int, db: Session, u: CurrentUser):
    v = own_visit(db, id, t, u)
    if v["status"] != "In consultation":
        raise HTTPException(409, CHANGED)
    if not one(db, NOTHING_RECORDED, v=id)["empty"]:
        raise HTTPException(400, "Something is already recorded, so the patient cannot go back to waiting")
    _move(db, v, "Waiting", u)
    commit(db)
    return {"id": id}


def _write(db, b: ConsultationIn, v: dict, u: CurrentUser):
    """Saves the draft, if nobody saved it after the caller read it."""
    if v["status"] == "Completed":
        raise HTTPException(409, SIGNED)
    if v["status"] != "In consultation":
        raise HTTPException(409, CHANGED)
    if b.follow_up_date and b.follow_up_date < v["visit_date"]:
        raise HTTPException(400, "The follow-up date cannot be before the visit")
    old = one(db, "SELECT updated_at FROM td_opd_consultation WHERE visit_id=:v", v=v["id"])
    if (old["updated_at"] if old else None) != b.updated_at:
        raise HTTPException(409, CHANGED)
    p = dict(v=v["id"], u=u.user_id, **b.model_dump(exclude={"updated_at"}))
    one(db, """INSERT INTO td_opd_consultation(visit_id,complaint,diagnosis,advice,follow_up_date,created_by,updated_by)
        VALUES (:v,:complaint,:diagnosis,:advice,:follow_up_date,:u,:u)
        ON CONFLICT (visit_id) DO UPDATE SET complaint=:complaint,diagnosis=:diagnosis,advice=:advice,
            follow_up_date=:follow_up_date,updated_by=:u,updated_at=clock_timestamp() RETURNING visit_id""", **p)


def save(id: int, b: ConsultationIn, t: int, db: Session, u: CurrentUser):
    v = own_visit(db, id, t, u)
    _write(db, b, v, u)
    commit(db)
    return one(db, "SELECT updated_at FROM td_opd_consultation WHERE visit_id=:v", v=id)


def sign(id: int, b: ConsultationIn, t: int, db: Session, u: CurrentUser):
    """Saves what is on the screen, locks it and completes the visit, all or nothing."""
    v = own_visit(db, id, t, u)
    if not b.complaint or not b.diagnosis:
        raise HTTPException(400, "Enter the complaint and the diagnosis before signing")
    _write(db, b, v, u)
    if allergic := controller_checks.unexplained_allergy(db, id):
        raise HTTPException(400, f"{allergic} matches a recorded allergy. Edit that medicine and give a reason before signing.")
    one(db, "UPDATE td_opd_consultation SET signed_by=:d,signed_at=now() WHERE visit_id=:v RETURNING visit_id", v=id, d=v["doctor_id"])
    _move(db, v, "Completed", u)
    commit(db)
    return {"id": id}


def add_note(id: int, b: NoteIn, t: int, db: Session, u: CurrentUser):
    v = own_visit(db, id, t, u)
    if v["status"] != "Completed":
        raise HTTPException(409, "Notes are added after signing")
    r = one(db, "INSERT INTO td_opd_addendum(visit_id,note,created_by) VALUES (:v,:n,:u) RETURNING id", v=id, n=b.note, u=u.user_id)
    commit(db)
    return r
