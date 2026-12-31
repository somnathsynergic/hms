from datetime import date
from typing import Literal

from pydantic import model_validator, BaseModel, Field

from ...shared.models import Trimmed


# ---------------- Lookups ----------------
# ---------------- Payment Category master ----------------
class PaymentCategoryIn(BaseModel):
    name: str = Field(min_length=2, max_length=60)
    description: str | None = None
    sort_order: int = Field(default=0, ge=0, le=999)
    is_active: bool = True


# ---------------- Scheme master ----------------
class SchemeIn(BaseModel):
    payment_category_id: int
    name: str = Field(min_length=2, max_length=100)
    description: str | None = None
    is_active: bool = True


class Dated(Trimmed):
    amount: float = Field(gt=0, lt=1e12)
    effective_from: date
    effective_to: date | None = None          # empty = until further notice
    is_active: bool = True

    @model_validator(mode="after")
    def _dates(self):
        if self.effective_to and self.effective_to < self.effective_from:
            raise ValueError("Effective to cannot be before effective from")
        return self


class PackageIn(Dated):
    payer_type: Literal["Ayushman Bharat", "Medical insurance", "Direct cash"]
    code: str = Field(min_length=1, max_length=30)
    name: str = Field(min_length=2, max_length=200)
    upper_limit: float = Field(gt=0, lt=1e12)


class RateIn(Dated):
    charge_type: Literal["Day rate", "Test", "Procedure", "Equipment"]
    ward_type: Literal["ITU", "General", "Executive"] | None = None
    name: str | None = Field(default=None, max_length=200)
    unit: Literal["Per day", "Per hour", "Per test", "Per procedure"] | None = None

    @model_validator(mode="after")
    def _by_type(self):
        """A day rate is for a ward type; the others are for a named item. The unit follows the type."""
        if self.charge_type == "Day rate":
            if not self.ward_type:
                raise ValueError("Select the ward type for a day rate")
            self.name, self.unit = None, "Per day"
            return self
        self.ward_type = None
        if not self.name or len(self.name) < 2:
            raise ValueError("Enter the name of the test, procedure or equipment")
        if self.charge_type == "Equipment":
            if self.unit not in ("Per day", "Per hour"):
                raise ValueError("Equipment is charged per day or per hour")
        else:
            self.unit = "Per test" if self.charge_type == "Test" else "Per procedure"
        return self
