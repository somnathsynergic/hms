from pydantic import Field, model_validator

from ...config import constants
from ...shared.models import Trimmed


def _limit(name: str):
    low, high = constants.VITAL_LIMITS[name]
    return Field(default=None, ge=low, le=high)


class VitalsIn(Trimmed):
    pulse: int | None = _limit("pulse")
    bp_systolic: int | None = _limit("bp_systolic")
    bp_diastolic: int | None = _limit("bp_diastolic")
    temperature_f: float | None = _limit("temperature_f")
    respiration: int | None = _limit("respiration")
    spo2: int | None = _limit("spo2")
    pain_score: int | None = _limit("pain_score")
    blood_sugar: int | None = _limit("blood_sugar")

    @model_validator(mode="after")
    def _cross(self):
        if all(v is None for v in self.model_dump().values()):
            raise ValueError("Enter at least one reading")
        if (self.bp_systolic is None) != (self.bp_diastolic is None):
            raise ValueError("Enter both blood pressure numbers")
        if self.bp_systolic is not None and self.bp_systolic < self.bp_diastolic:
            raise ValueError("The upper blood pressure number cannot be smaller than the lower one")
        return self


class VitalsCancelIn(Trimmed):
    reason: str = Field(min_length=1, max_length=300)
