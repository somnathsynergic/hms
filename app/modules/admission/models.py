from datetime import datetime
from typing import Literal

from pydantic import model_validator, Field

from ...shared.dates import _not_future
from ...shared.models import Trimmed


class AdmissionIn(Trimmed):
    patient_id: int
    ip_number: str | None = Field(default=None, max_length=30)
    admitted_at: datetime
    admission_type: Literal["Emergency", "Planned", "Transfer"]
    source: Literal["OPD", "Emergency", "Ward transfer", "Referral", "Direct"]
    diagnosis: str = Field(min_length=2, max_length=1000)
    doctor_id: int
    nurse_id: int
    payer_type: Literal["Ayushman Bharat", "Medical insurance", "Direct cash"]
    package_id: int | None = None
    approved_limit: float | None = Field(default=None, gt=0, lt=1e12)      # empty = the package's limit
    charge_basis: Literal["Day rate", "Per item", "Fixed amount"] | None = None
    change_reason: str | None = Field(default=None, max_length=500)
    bed_id: int | None = None          # first bed, only when admitting; later moves go through /bed

    @model_validator(mode="after")
    def _check(self):
        self.admitted_at = _not_future(self.admitted_at, "Admission time")
        if self.package_id:
            self.charge_basis = None
        elif not self.charge_basis:
            raise ValueError("Choose a package, or no package with a charge basis")
        else:
            self.approved_limit = None
        return self


class CancelIn(Trimmed):
    reason: str = Field(min_length=3, max_length=500)


class BedMoveIn(Trimmed):
    bed_id: int
    at: datetime


class DischargeIn(Trimmed):
    discharged_at: datetime
    discharge_type: Literal["Normal", "Against advice", "Referred", "Transferred to another department", "Death"]
    note: str | None = Field(default=None, max_length=1000)
    # clearance (DIS-2): all three, or a reason for going ahead without them
    items_returned: bool = False
    issues_closed: bool = False
    equipment_released: bool = False
    override_reason: str | None = Field(default=None, max_length=500)


Text = Field(default=None, max_length=10000)


class SummaryIn(Trimmed):
    diagnosis: str | None = Text
    procedure_done: str | None = Text
    course: str | None = Text
    medicines: str | None = Text
    advice: str | None = Text
    follow_up: str | None = Text


class AmendIn(Trimmed):
    reason: str = Field(min_length=3, max_length=500)
