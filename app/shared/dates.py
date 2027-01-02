"""Ages and times as the screens record them."""
from datetime import date, datetime, timedelta
from zoneinfo import ZoneInfo

from ..config import constants


def age_text(dob: date | None):
    if not dob:
        return None
    t = date.today()
    y = t.year - dob.year - ((t.month, t.day) < (dob.month, dob.day))
    if y >= 1:
        return f"{y} Y"
    mo = (t.year - dob.year) * 12 + t.month - dob.month - (t.day < dob.day)
    return f"{mo} M" if mo >= 1 else f"{(t - dob).days} D"


def now_india() -> datetime:
    """The time now in India, without a zone, to compare with slot dates and times."""
    return datetime.now(ZoneInfo(constants.TIMEZONE)).replace(tzinfo=None)


def _minute(v: datetime) -> datetime:
    """Server-local time to the minute, which is what the screens record."""
    if v.tzinfo:
        v = v.astimezone().replace(tzinfo=None)
    return v.replace(second=0, microsecond=0)


def _not_future(v: datetime, what: str) -> datetime:
    v = _minute(v)
    if v > datetime.now() + timedelta(minutes=constants.FUTURE_TIME_MINUTES):
        raise ValueError(f"{what} cannot be in the future")
    return v
