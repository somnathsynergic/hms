"""The change log of OPD bookings and visits (td_opd_audit)."""
from sqlalchemy import text

from .security import CurrentUser


def log_change(db, u: CurrentUser, field: str, old, new, reason: str | None = None,
               appointment_id: int | None = None, visit_id: int | None = None):
    """One changed field of one booking or one visit, inside the caller's transaction."""
    db.execute(text("""INSERT INTO td_opd_audit(appointment_id,visit_id,field,old_value,new_value,reason,changed_by)
        VALUES (:a,:v,:f,:o,:n,:r,:u)"""),
               dict(a=appointment_id, v=visit_id, f=field, o=str(old), n=str(new), r=reason, u=u.user_id))
