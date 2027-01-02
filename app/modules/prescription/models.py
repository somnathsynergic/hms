from typing import Literal

from pydantic import Field, field_validator

from ...config import constants
from ...shared.models import Trimmed


class CheckIn(Trimmed):
    product_id: int
    item_id: int | None = None  # the line being edited or replaced


class ItemIn(Trimmed):
    product_id: int
    dose: str = Field(min_length=1, max_length=50)
    route: Literal[constants.PRESCRIPTION_ROUTES]
    frequency: str = Field(min_length=1, max_length=50)
    duration_days: int | None = Field(default=None, ge=1, le=constants.DURATION_DAYS_MAX)
    instructions: str | None = Field(default=None, max_length=300)
    warning_reason: str | None = Field(default=None, max_length=300)

    @field_validator("instructions", "warning_reason")
    @classmethod
    def _blank(cls, v):
        return v or None


class StopIn(Trimmed):
    reason: str = Field(min_length=2, max_length=300)
    replacement: ItemIn | None = None  # "change medicine": the old line stops and this one is added
