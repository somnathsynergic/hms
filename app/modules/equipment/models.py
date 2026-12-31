from datetime import datetime
from typing import Literal

from pydantic import Field

from ...config import constants
from ...shared.models import Trimmed


class EquipmentIn(Trimmed):
    name: str = Field(min_length=2, max_length=150)
    serial_no: str = Field(min_length=1, max_length=80)
    ward_id: int | None = None
    status: Literal[constants.EQUIPMENT_STATUSES] = "Available"   # "In use" is set only by allotment
    notes: str | None = Field(default=None, max_length=1000)
    is_active: bool = True


class AllotIn(Trimmed):
    admission_id: int
    started_at: datetime
    rate_id: int | None = None


class StopIn(Trimmed):
    stopped_at: datetime
    needs_repair: bool = False
