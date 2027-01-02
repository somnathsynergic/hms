from datetime import date, datetime

from pydantic import Field, field_validator

from ...config import constants
from ...shared.models import Trimmed


class CheckInIn(Trimmed):
    patient_id: int
    doctor_id: int
    appointment_id: int | None = None
    arrived_at: datetime | None = None  # only for a past visit entered after a system failure; India time


class VisitCancelIn(Trimmed):
    reason: str = Field(min_length=1, max_length=300)


class ConsultationIn(Trimmed):
    complaint: str | None = Field(default=None, max_length=constants.CONSULTATION_TEXT_MAX)
    diagnosis: str | None = Field(default=None, max_length=constants.DIAGNOSIS_MAX)
    advice: str | None = Field(default=None, max_length=constants.CONSULTATION_TEXT_MAX)
    follow_up_date: date | None = None
    updated_at: datetime | None = None  # as read with the visit; None for the first save

    @field_validator("complaint", "diagnosis", "advice")
    @classmethod
    def _blank(cls, v):
        return v or None


class NoteIn(Trimmed):
    note: str = Field(min_length=1, max_length=constants.CONSULTATION_TEXT_MAX)
