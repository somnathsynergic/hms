"""Doctor schedules and the slots that come from them. Slots are worked out, never stored."""
from datetime import date, datetime, time, timedelta

from fastapi import HTTPException
from sqlalchemy.orm import Session

from ...config import constants
from ...shared.dates import now_india
from ...shared.db_helpers import _nf, commit, one, rows
from ...shared.security import CurrentUser
from .models import ScheduleIn


DOCTOR_SQL = """FROM md_employee e JOIN md_staff_category c ON c.id=e.staff_category_id
    LEFT JOIN md_department d ON d.id=e.department_id WHERE e.tenant_id=:t AND c.name=:doctor"""
SCHEDULE_SQL = """SELECT s.*, e.title || ' ' || e.full_name AS doctor_name FROM md_doctor_schedule s
    JOIN md_employee e ON e.id=s.doctor_id WHERE s.tenant_id=:t"""


def doctors(t: int, db: Session, u: CurrentUser):
    """`is_me` marks the logged-in doctor, so a screen can choose them to start with."""
    return rows(db, """SELECT e.id, e.title || ' ' || e.full_name AS name, e.status, e.specialty, d.name AS department_name,
        coalesce(e.login_user_id=:u, false) AS is_me """ + DOCTOR_SQL + " ORDER BY e.full_name", t=t, doctor=constants.DOCTOR, u=u.user_id)


def schedules(doctor_id: int | None, t: int, db: Session):
    return rows(db, SCHEDULE_SQL + (" AND s.doctor_id=:d" if doctor_id else "")
                + " ORDER BY e.full_name, s.doctor_id, s.weekday, s.start_time", t=t, d=doctor_id)


def find_doctor(db, doctor_id: int, t: int, lock: bool = False):
    """A doctor of this hospital. `lock` holds the row until commit, so two saves cannot pass the same check."""
    return one(db, "SELECT e.id, e.status " + DOCTOR_SQL + " AND e.id=:i" + (" FOR UPDATE OF e" if lock else ""),
               t=t, i=doctor_id, doctor=constants.DOCTOR)


def _check(db, b: ScheduleIn, t: int, id: int | None, old_doctor: int | None):
    d = find_doctor(db, b.doctor_id, t, lock=True)
    if not d:
        raise HTTPException(400, "Select a doctor of this hospital")
    # a session of a doctor who has left can still be switched off
    if d["status"] != "Active" and (b.is_active or b.doctor_id != old_doctor):
        raise HTTPException(400, "This doctor is not active")
    if b.is_active:
        other = one(db, """SELECT start_time, end_time FROM md_doctor_schedule WHERE tenant_id=:t AND doctor_id=:d AND weekday=:w
            AND is_active AND id<>:i AND start_time<:e AND end_time>:s LIMIT 1""",
                    t=t, d=b.doctor_id, w=b.weekday, s=b.start_time, e=b.end_time, i=id or 0)
        if other:
            raise HTTPException(409, f"This overlaps the doctor's {other['start_time']:%H:%M} to {other['end_time']:%H:%M} session on the same day")


def session_slots(start: time, end: time, minutes: int) -> list[tuple[time, time]]:
    """The slots of one session. The last one ends by the session end time."""
    at, last, step = datetime.combine(date.min, start), datetime.combine(date.min, end), timedelta(minutes=minutes)
    found = []
    while at + step <= last:
        found.append((at.time(), (at + step).time()))
        at += step
    return found


def day_slots(db, doctor_id: int, weekday: int, t: int) -> list[tuple[time, time]]:
    sessions = rows(db, """SELECT start_time, end_time, slot_minutes FROM md_doctor_schedule
        WHERE tenant_id=:t AND doctor_id=:d AND weekday=:w AND is_active ORDER BY start_time""", t=t, d=doctor_id, w=weekday)
    return [x for s in sessions for x in session_slots(s["start_time"], s["end_time"], s["slot_minutes"])]


def slots(doctor_id: int, date: date, t: int, db: Session):
    d = find_doctor(db, doctor_id, t)
    if not d or d["status"] != "Active":
        raise HTTPException(400, "Select an active doctor of this hospital")
    booked = rows(db, """SELECT start_time, end_time FROM td_appointment
        WHERE tenant_id=:t AND doctor_id=:d AND appointment_date=:on AND status IN ('Booked','Checked in')""",
                  t=t, d=doctor_id, on=date)
    now = now_india()

    def state(start, end):
        if any(a["start_time"] < end and a["end_time"] > start for a in booked):
            return "booked"
        return "past" if datetime.combine(date, start) <= now else "free"

    return [{"start_time": f"{s:%H:%M}", "end_time": f"{e:%H:%M}", "state": state(s, e)}
            for s, e in day_slots(db, doctor_id, date.isoweekday(), t)]


def _affected(db, old: dict, t: int):
    """Future bookings made in a session as it was, which are no longer a slot of the doctor. They stay Booked."""
    if not old["is_active"]:
        return []
    now = now_india()
    booked = rows(db, """SELECT a.id, a.appointment_date, a.start_time, a.end_time, p.lsm_patient_id,
            concat_ws(' ', p.title, p.first_name, p.middle_name, p.last_name) AS patient_name
        FROM td_appointment a JOIN td_patient p ON p.id=a.patient_id
        WHERE a.tenant_id=:t AND a.doctor_id=:d AND a.status='Booked' AND extract(isodow FROM a.appointment_date)=:w
            AND a.start_time>=:s AND a.start_time<:e AND (a.appointment_date, a.start_time) > (:today, :time)
        ORDER BY a.appointment_date, a.start_time""",
                  t=t, d=old["doctor_id"], w=old["weekday"], s=old["start_time"], e=old["end_time"],
                  today=now.date(), time=now.time())
    open_slots = set(day_slots(db, old["doctor_id"], old["weekday"], t))
    return [a for a in booked if (a["start_time"], a["end_time"]) not in open_slots]


def _saved(db, id: int, t: int, affected: list):
    return {"session": one(db, SCHEDULE_SQL + " AND s.id=:i", t=t, i=id), "affected": affected}


def add_schedule(b: ScheduleIn, t: int, db: Session, u: CurrentUser):
    _check(db, b, t, None, None)
    r = one(db, """INSERT INTO md_doctor_schedule(tenant_id,doctor_id,weekday,start_time,end_time,slot_minutes,is_active,created_by,updated_by)
        VALUES (:t,:doctor_id,:weekday,:start_time,:end_time,:slot_minutes,:is_active,:u,:u) RETURNING id""", t=t, u=u.user_id, **b.model_dump())
    commit(db)
    return _saved(db, r["id"], t, [])


def edit_schedule(id: int, b: ScheduleIn, t: int, db: Session, u: CurrentUser):
    old = one(db, "SELECT * FROM md_doctor_schedule WHERE id=:i AND tenant_id=:t", i=id, t=t) or _nf()
    find_doctor(db, old["doctor_id"], t, lock=True)
    _check(db, b, t, id, old["doctor_id"])
    one(db, """UPDATE md_doctor_schedule SET doctor_id=:doctor_id,weekday=:weekday,start_time=:start_time,end_time=:end_time,
        slot_minutes=:slot_minutes,is_active=:is_active,updated_by=:u,updated_at=now() WHERE id=:id AND tenant_id=:t RETURNING id""",
        id=id, t=t, u=u.user_id, **b.model_dump())
    affected = _affected(db, old, t)
    commit(db)
    return _saved(db, id, t, affected)
