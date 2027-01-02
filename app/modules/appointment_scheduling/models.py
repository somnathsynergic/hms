from datetime import date, time

from pydantic import Field, model_validator

from ...config import constants
from ...shared.models import Trimmed


class ScheduleIn(Trimmed):
    doctor_id: int
    weekday: int = Field(ge=1, le=7)  # 1 = Monday
    start_time: time
    end_time: time
    slot_minutes: int = Field(ge=constants.SLOT_MINUTES_MIN, le=constants.SLOT_MINUTES_MAX)
    is_active: bool = True

    @model_validator(mode="after")
    def _times(self):
        length = (self.end_time.hour * 60 + self.end_time.minute) - (self.start_time.hour * 60 + self.start_time.minute)
        if length <= 0:
            raise ValueError("The end time must be after the start time")
        if length < self.slot_minutes:
            raise ValueError("The session is shorter than one slot")
        return self


class SlotIn(Trimmed):
    doctor_id: int
    date: date
    start_time: time


class BookIn(SlotIn):
    patient_id: int


class CancelIn(Trimmed):
    reason: str = Field(min_length=1, max_length=300)
