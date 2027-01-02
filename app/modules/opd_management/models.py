from datetime import datetime

from pydantic import Field

from ...shared.models import Trimmed


class CheckInIn(Trimmed):
    patient_id: int
    doctor_id: int
    appointment_id: int | None = None
    arrived_at: datetime | None = None  # only for a past visit entered after a system failure; India time


class VisitCancelIn(Trimmed):
    reason: str = Field(min_length=1, max_length=300)
