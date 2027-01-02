"""What merging two patient records does to their bookings and OPD visits (R-16). Imports nothing from the other
OPD code, so patient registration can use it."""
from fastapi import HTTPException

from ...shared.db_helpers import one, rows
from ...shared.opd_audit import log_change
from ...shared.security import CurrentUser


# (table, its date column, the statuses of which a patient may have only one a doctor a day, what to call them)
MOVED = (("td_opd_visit", "visit_date", "('Waiting','In consultation')", "an open OPD visit", "visit_id"),
         ("td_appointment", "appointment_date", "('Booked')", "a booking", "appointment_id"))


def move_records(db, keep: int, gone: int, u: CurrentUser):
    """Moves them to the surviving patient, or refuses. Call inside the merge's transaction."""
    for table, day, statuses, what, _ in MOVED:
        clash = one(db, f"""SELECT a.{day} AS on_date FROM {table} a JOIN {table} b ON b.doctor_id=a.doctor_id AND b.{day}=a.{day}
            WHERE a.patient_id=:a AND b.patient_id=:b AND a.status IN {statuses} AND b.status IN {statuses} LIMIT 1""", a=keep, b=gone)
        if clash:
            raise HTTPException(409, f"Both records have {what} with the same doctor on {clash['on_date']:%d-%m-%Y}. "
                                     "Cancel one before merging")
    for table, *_, key in MOVED:
        for r in rows(db, f"UPDATE {table} SET patient_id=:s,updated_by=:u,updated_at=now() WHERE patient_id=:d RETURNING id",
                      s=keep, d=gone, u=u.user_id):
            log_change(db, u, "patient_id", gone, keep, "Patient records merged", **{key: r["id"]})
