"""Check-in, token and the live list. A visit is never deleted; a wrong one is cancelled and keeps its token."""
from datetime import date, datetime

from fastapi import HTTPException
from sqlalchemy.orm import Session

from ...shared.dates import age_text, now_india
from ...shared.db_helpers import _nf, commit, one, rows
from ...shared.numbering import next_number
from ...shared.opd_audit import log_change
from ...shared.security import CurrentUser, opd_rights
from ..appointment_scheduling.controller import find_doctor
from ..appointment_scheduling.controller_appointments import CHANGED
from ..prescription import controller_checks
from ..test_orders import controller as test_orders
from ..vital_signs import controller as vital_signs
from . import controller_consultation
from .models import CheckInIn, VisitCancelIn


VISIT_SQL = """SELECT v.id, v.visit_no, v.visit_date, v.token_no, v.status, v.cancel_reason, v.arrived_at, v.patient_id, v.doctor_id,
        v.appointment_id, a.start_time AS booked_time, e.title || ' ' || e.full_name AS doctor_name,
        concat_ws(' ', p.title, p.first_name, p.middle_name, p.last_name) AS patient_name, p.lsm_patient_id, p.hospital_uhid, p.mobile, p.gender,
        p.date_of_birth, p.incomplete_registration,
        EXISTS(SELECT 1 FROM td_vitals s WHERE s.visit_id=v.id AND NOT s.is_cancelled) AS vitals_done,
        (SELECT x.ip_number FROM td_admission x WHERE x.opd_visit_id=v.id AND x.status<>'Cancelled') AS ip_number
    FROM td_opd_visit v JOIN td_patient p ON p.id=v.patient_id JOIN md_employee e ON e.id=v.doctor_id
    LEFT JOIN td_appointment a ON a.id=v.appointment_id WHERE v.tenant_id=:t"""


def _with_age(v: dict) -> dict:
    v["age"] = age_text(v.pop("date_of_birth"))
    return v


def _get(db, id: int, t: int):
    return _with_age(one(db, VISIT_SQL + " AND v.id=:i", t=t, i=id) or _nf())


def queue(on: date, doctor_id: int | None, t: int, db: Session):
    """Each doctor's patients in token order."""
    found = rows(db, VISIT_SQL + " AND v.visit_date=:on" + (" AND v.doctor_id=:d" if doctor_id else "")
                 + " ORDER BY v.doctor_id, v.token_no", t=t, on=on, d=doctor_id)
    return [_with_age(v) for v in found]


def visit(id: int, t: int, db: Session, auth: Session, u: CurrentUser):
    """One visit with the patient's allergies and the vitals taken, and the notes for those who may read them."""
    v = _get(db, id, t)
    v.update(one(db, "SELECT known_allergies, allergy_details FROM td_patient WHERE id=:p AND tenant_id=:t", p=v["patient_id"], t=t))
    v["vitals"] = vital_signs.of_visit(db, id)
    rights = opd_rights(auth, u.user_id, t)
    right = rights.get("CONSULTATION", {})
    mine = v["doctor_id"] == controller_consultation.my_doctor(db, u, t)
    v["mine"] = mine and bool(right.get("add"))
    # a doctor sees the notes of their own patients only; those who may just view (nurse, manager) see all
    v["notes_hidden"] = not right.get("view") or (bool(right.get("add")) and not mine)
    if not v["notes_hidden"]:
        v.update(controller_consultation.notes(db, id, t))
        if rights.get("TEST_ORDERS", {}).get("view"):
            v["tests"] = test_orders.of_visit(db, id)
        if rights.get("PRESCRIPTION", {}).get("view"):
            v["medicines"] = controller_checks.of_visit(db, id)
        v["slip"] = _slip(db, v["doctor_id"], t)
    return v


def for_admission(id: int, t: int, db: Session):
    """What the admission form is filled with. The diagnosis is the only part of the consultation given out here."""
    v = _get(db, id, t)
    if v["status"] != "Completed":
        raise HTTPException(409, "A patient can be admitted from a visit only after the doctor signs it")
    c = one(db, "SELECT diagnosis FROM td_opd_consultation WHERE visit_id=:v", v=id)
    # an admission already made from this visit, or else the one the patient is in now
    a = one(db, """SELECT id, ip_number, opd_visit_id IS NOT DISTINCT FROM :v AS from_this_visit FROM td_admission
        WHERE tenant_id=:t AND status<>'Cancelled' AND (opd_visit_id=:v OR (patient_id=:p AND status='Admitted'))
        ORDER BY opd_visit_id IS NOT DISTINCT FROM :v DESC LIMIT 1""", v=id, t=t, p=v["patient_id"])
    return {**{k: v[k] for k in ("visit_no", "patient_id", "patient_name", "lsm_patient_id", "doctor_id", "doctor_name")},
            "diagnosis": c["diagnosis"] if c else None, "admission": a}


def _slip(db, doctor_id: int, t: int) -> dict:
    """The hospital and doctor lines of the printed prescription."""
    return {"hospital": one(db, "SELECT name, address, phone, email FROM md_tenant WHERE id=:t", t=t),
            "doctor": one(db, """SELECT title || ' ' || full_name AS name, specialty, registration_no
                FROM md_employee WHERE id=:d AND tenant_id=:t""", d=doctor_id, t=t)}


def _arrival(b: CheckInIn) -> tuple[date, datetime | None]:
    """The day of the visit, and the typed arrival time for a past one (None means now)."""
    if not b.arrived_at:
        return now_india().date(), None
    typed = b.arrived_at.replace(tzinfo=None, second=0, microsecond=0)
    if typed > now_india():
        raise HTTPException(400, "The arrival time cannot be in the future")
    return typed.date(), typed


def _booking(db, b: CheckInIn, on: date, t: int) -> dict | None:
    """The booking this check-in is for. A booked patient checked in as a walk-in still uses the booking."""
    if not b.appointment_id:
        return one(db, """SELECT * FROM td_appointment WHERE tenant_id=:t AND patient_id=:p AND doctor_id=:d
            AND appointment_date=:on AND status IN ('Booked','No-show') ORDER BY (status='Booked') DESC, start_time LIMIT 1 FOR UPDATE""",
                   t=t, p=b.patient_id, d=b.doctor_id, on=on)
    a = one(db, "SELECT * FROM td_appointment WHERE id=:i AND tenant_id=:t FOR UPDATE", i=b.appointment_id, t=t) or _nf()
    if a["patient_id"] != b.patient_id or a["doctor_id"] != b.doctor_id:
        raise HTTPException(400, "This booking is for another patient or doctor")
    if a["appointment_date"] != on:
        raise HTTPException(400, "A booking can be checked in only on its own date")
    if a["status"] not in ("Booked", "No-show"):
        raise HTTPException(409, CHANGED)
    return a


def check_in(b: CheckInIn, t: int, db: Session, u: CurrentUser):
    if not one(db, "SELECT 1 x FROM td_patient WHERE id=:i AND tenant_id=:t AND merged_into IS NULL", i=b.patient_id, t=t):
        raise HTTPException(400, "Select a patient of this hospital")
    on, typed = _arrival(b)
    a = _booking(db, b, on, t)
    d = find_doctor(db, b.doctor_id, t, lock=True)  # held until commit, so two check-ins cannot both pass
    if not d or d["status"] != "Active":
        raise HTTPException(400, "Select an active doctor of this hospital")
    if one(db, """SELECT 1 x FROM td_opd_visit WHERE tenant_id=:t AND patient_id=:p AND doctor_id=:d AND visit_date=:on
            AND status IN ('Waiting','In consultation')""", t=t, p=b.patient_id, d=b.doctor_id, on=on):
        raise HTTPException(409, "This patient is already waiting for this doctor")
    token = one(db, """INSERT INTO td_opd_token_counter(doctor_id,visit_date,last_no) VALUES (:d,:on,1)
        ON CONFLICT (doctor_id,visit_date) DO UPDATE SET last_no=td_opd_token_counter.last_no+1 RETURNING last_no""",
                d=b.doctor_id, on=on)["last_no"]
    r = one(db, """INSERT INTO td_opd_visit(tenant_id,visit_no,visit_date,patient_id,doctor_id,appointment_id,token_no,arrived_at,created_by,updated_by)
        VALUES (:t,:no,:on,:p,:d,:a,:token,coalesce(CAST(:typed AS timestamp) AT TIME ZONE 'Asia/Kolkata', now()),:u,:u) RETURNING id""",
            t=t, no=next_number(db, t, "OPD_VISIT", on), on=on, p=b.patient_id, d=b.doctor_id,
            a=a["id"] if a else None, token=token, typed=typed, u=u.user_id)
    if a:
        one(db, "UPDATE td_appointment SET status='Checked in',updated_by=:u,updated_at=now() WHERE id=:i RETURNING id",
            i=a["id"], u=u.user_id)
        log_change(db, u, "status", a["status"], "Checked in", appointment_id=a["id"])
    commit(db)
    return _get(db, r["id"], t)


def cancel(id: int, b: VisitCancelIn, t: int, db: Session, u: CurrentUser):
    """Waiting to Cancelled: a wrong entry, or the patient left. Its booking goes back to Booked."""
    v = one(db, """UPDATE td_opd_visit SET status='Cancelled',cancel_reason=:r,updated_by=:u,updated_at=now()
        WHERE id=:i AND tenant_id=:t AND status='Waiting' RETURNING id, appointment_id""", i=id, t=t, r=b.reason, u=u.user_id)
    if not v:
        _get(db, id, t)
        raise HTTPException(409, CHANGED)
    log_change(db, u, "status", "Waiting", "Cancelled", b.reason, visit_id=id)
    if v["appointment_id"]:
        a = one(db, "SELECT * FROM td_appointment WHERE id=:i FOR UPDATE", i=v["appointment_id"])
        if one(db, """SELECT 1 x FROM td_appointment WHERE patient_id=:p AND doctor_id=:d AND appointment_date=:on
                AND status='Booked' AND id<>:i""", p=a["patient_id"], d=a["doctor_id"], on=a["appointment_date"], i=a["id"]):
            raise HTTPException(409, "The patient has another booking with this doctor on that day. Cancel that booking first.")
        one(db, "UPDATE td_appointment SET status='Booked',updated_by=:u,updated_at=now() WHERE id=:i RETURNING id",
            i=a["id"], u=u.user_id)
        log_change(db, u, "status", "Checked in", "Booked", "Check-in cancelled: " + b.reason, appointment_id=a["id"])
    commit(db)
    return _get(db, id, t)
