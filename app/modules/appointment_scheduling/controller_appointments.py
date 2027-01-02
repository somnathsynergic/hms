"""Booking, rescheduling, cancelling and no-show. Every change to a booking is written to td_opd_audit."""
from datetime import date, datetime

from fastapi import HTTPException
from sqlalchemy.orm import Session

from ...config import constants
from ...shared.dates import now_india
from ...shared.db_helpers import _nf, commit, one, rows
from ...shared.opd_audit import log_change
from ...shared.security import CurrentUser
from .controller import day_slots, find_doctor
from .models import BookIn, CancelIn, SlotIn


CHANGED = "This was changed by someone else. Refresh and try again."
APPOINTMENT_SQL = """SELECT a.id, a.patient_id, a.doctor_id, a.appointment_date, a.start_time, a.end_time, a.status, a.cancel_reason,
        e.title || ' ' || e.full_name AS doctor_name, concat_ws(' ', p.title, p.first_name, p.middle_name, p.last_name) AS patient_name,
        p.lsm_patient_id, p.mobile, p.incomplete_registration
    FROM td_appointment a JOIN md_employee e ON e.id=a.doctor_id JOIN td_patient p ON p.id=a.patient_id WHERE a.tenant_id=:t"""


def _get(db, id: int, t: int):
    return one(db, APPOINTMENT_SQL + " AND a.id=:i", t=t, i=id) or _nf()


def appointments(on: date, doctor_id: int | None, status: str | None, t: int, db: Session):
    if status and status not in constants.APPOINTMENT_STATUSES:
        raise HTTPException(400, "Unknown status")
    return rows(db, APPOINTMENT_SQL + " AND a.appointment_date=:on" + (" AND a.doctor_id=:d" if doctor_id else "")
                + (" AND a.status=:s" if status else "") + " ORDER BY a.start_time, e.full_name, a.id",
                t=t, on=on, d=doctor_id, s=status)


def _free_slot(db, b: SlotIn, patient_id: int, t: int, id: int = 0):
    """The end time of the wanted slot, if this patient can have it. Holds the doctor's row until commit,
    so two people cannot both be given it (the unique index alone misses overlaps after a slot length change)."""
    d = find_doctor(db, b.doctor_id, t, lock=True)
    if not d or d["status"] != "Active":
        raise HTTPException(400, "Select an active doctor of this hospital")
    start = b.start_time.replace(second=0, microsecond=0, tzinfo=None)
    end = dict(day_slots(db, b.doctor_id, b.date.isoweekday(), t)).get(start)
    if not end:
        raise HTTPException(400, "This is not a slot of the doctor. Choose a slot from the list.")
    if datetime.combine(b.date, start) <= now_india():
        raise HTTPException(400, "This time has passed. Choose a later slot.")
    p = dict(t=t, d=b.doctor_id, on=b.date, i=id)
    if one(db, """SELECT 1 x FROM td_appointment WHERE tenant_id=:t AND doctor_id=:d AND appointment_date=:on
            AND status IN ('Booked','Checked in') AND id<>:i AND start_time<:e AND end_time>:s LIMIT 1""", s=start, e=end, **p):
        raise HTTPException(409, "This slot has just been booked. Choose another slot.")
    if one(db, """SELECT 1 x FROM td_appointment WHERE tenant_id=:t AND doctor_id=:d AND appointment_date=:on
            AND status='Booked' AND patient_id=:patient AND id<>:i""", patient=patient_id, **p):
        raise HTTPException(409, "This patient already has a booking with this doctor on that day")
    return start, end


def book(b: BookIn, t: int, db: Session, u: CurrentUser):
    if not one(db, "SELECT 1 x FROM td_patient WHERE id=:i AND tenant_id=:t AND merged_into IS NULL", i=b.patient_id, t=t):
        raise HTTPException(400, "Select a patient of this hospital")
    start, end = _free_slot(db, b, b.patient_id, t)
    r = one(db, """INSERT INTO td_appointment(tenant_id,patient_id,doctor_id,appointment_date,start_time,end_time,created_by,updated_by)
        VALUES (:t,:p,:d,:on,:s,:e,:u,:u) RETURNING id""",
            t=t, p=b.patient_id, d=b.doctor_id, on=b.date, s=start, e=end, u=u.user_id)
    commit(db)
    return _get(db, r["id"], t)


def reschedule(id: int, b: SlotIn, t: int, db: Session, u: CurrentUser):
    old = one(db, "SELECT * FROM td_appointment WHERE id=:i AND tenant_id=:t FOR UPDATE", i=id, t=t) or _nf()
    if old["status"] != "Booked":
        raise HTTPException(409, CHANGED)
    if (b.doctor_id, b.date, b.start_time) == (old["doctor_id"], old["appointment_date"], old["start_time"]):
        raise HTTPException(400, "Choose a different date, time or doctor")
    start, end = _free_slot(db, b, old["patient_id"], t, id)
    new = dict(doctor_id=b.doctor_id, appointment_date=b.date, start_time=start, end_time=end)
    one(db, """UPDATE td_appointment SET doctor_id=:doctor_id,appointment_date=:appointment_date,start_time=:start_time,
        end_time=:end_time,updated_by=:u,updated_at=now() WHERE id=:i AND tenant_id=:t AND status='Booked' RETURNING id""",
        i=id, t=t, u=u.user_id, **new)
    for field, value in new.items():
        if value != old[field]:
            log_change(db, u, field, old[field], value, appointment_id=id)
    commit(db)
    return _get(db, id, t)


def _close(db, id: int, t: int, status: str, reason: str | None, u: CurrentUser):
    """Booked to Cancelled or No-show. The old status is in the WHERE, so only one of two changes can win."""
    r = one(db, """UPDATE td_appointment SET status=:s,cancel_reason=:r,updated_by=:u,updated_at=now()
        WHERE id=:i AND tenant_id=:t AND status='Booked' RETURNING id""", i=id, t=t, s=status, r=reason, u=u.user_id)
    if not r:
        _get(db, id, t)
        raise HTTPException(409, CHANGED)
    log_change(db, u, "status", "Booked", status, reason, appointment_id=id)
    commit(db)
    return _get(db, id, t)


def cancel(id: int, b: CancelIn, t: int, db: Session, u: CurrentUser):
    return _close(db, id, t, "Cancelled", b.reason, u)


def no_show(id: int, t: int, db: Session, u: CurrentUser):
    a = _get(db, id, t)
    if datetime.combine(a["appointment_date"], a["start_time"]) > now_india():
        raise HTTPException(400, "A booking can be marked No-show only after its start time")
    return _close(db, id, t, "No-show", None, u)


def history(id: int, t: int, db: Session):
    """Who booked it, and every change since. The end time is left out: it only follows the start time."""
    a = one(db, "SELECT created_by, created_at FROM td_appointment WHERE id=:i AND tenant_id=:t", i=id, t=t) or _nf()
    a["changes"] = rows(db, """SELECT l.id, l.field, coalesce(o.title || ' ' || o.full_name, l.old_value) AS old_value,
            coalesce(n.title || ' ' || n.full_name, l.new_value) AS new_value, l.reason, l.changed_by, l.changed_at
        FROM td_opd_audit l
        LEFT JOIN md_employee o ON l.field='doctor_id' AND o.id::text=l.old_value AND o.tenant_id=:t
        LEFT JOIN md_employee n ON l.field='doctor_id' AND n.id::text=l.new_value AND n.tenant_id=:t
        WHERE l.appointment_id=:i AND l.field<>'end_time' ORDER BY l.id""", i=id, t=t)
    return a
