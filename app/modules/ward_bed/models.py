from typing import Literal

from pydantic import BaseModel, Field

from ...config import constants
from ...shared.models import Trimmed


# ---------------- Bed Category master ----------------
class BedCategoryIn(BaseModel):
    name: str = Field(min_length=2, max_length=50)
    description: str | None = None
    sort_order: int = Field(default=0, ge=0, le=999)
    is_active: bool = True


# ---------------- Bed Status master ----------------
class BedStatusIn(BaseModel):
    name: str = Field(min_length=2, max_length=30)
    description: str | None = None
    color: str = Field(default="slate", pattern=f"^({'|'.join(constants.BED_COLOURS)})$")
    is_default: bool = False
    is_active: bool = True


# ---------------- Ward ----------------
class WardIn(BaseModel):
    department_id: int
    name: str = Field(min_length=2, max_length=150)
    ward_type: Literal[constants.WARD_TYPES]
    is_active: bool = True


# ---------------- Bed ----------------
class BedIn(BaseModel):
    ward_id: int
    bed_no: str = Field(min_length=1, max_length=20, pattern=r"^[A-Za-z0-9\-/ ]+$")
    bed_category_id: int
    bed_status_id: int | None = None   # defaults to Vacant
    remarks: str | None = None
    is_active: bool = True


class BedActionIn(Trimmed):
    reason: str | None = Field(default=None, max_length=300)
