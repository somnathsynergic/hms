from typing import Literal

from pydantic import Field

from ...shared.models import Trimmed


class IssueLine(Trimmed):
    product_id: int
    batch_id: int | None = None      # none for stock received without a batch
    quantity: float = Field(gt=0, le=1_000_000, multiple_of=0.001)
    serial_no: str | None = Field(default=None, max_length=80)
    batch_reason: str | None = Field(default=None, max_length=300)   # why not the batch that expires first


class IssueIn(Trimmed):
    patient_id: int
    store_id: int | None = None          # where the items come from; main store when empty
    prescriber_id: int | None = None     # needed for Schedule H1, X and narcotic medicines
    surgeon_id: int | None = None        # needed for implants
    remarks: str | None = None
    items: list[IssueLine] = Field(min_length=1, max_length=200)


Reason = Literal["Expired", "Broken or physically damaged", "Leakage or spillage", "Contaminated or sterility lost",
                 "Storage or cold-chain failure", "Recalled by manufacturer", "Lost or missing", "Others"]


# ---------------- Damage ----------------
class DamageIn(Trimmed):
    reason: Reason
    remarks: str | None = Field(default=None, max_length=2000)
    items: list[IssueLine] = Field(min_length=1, max_length=200)
    store_id: int | None = None
    note: str | None = Field(default=None, max_length=2000)
    photo: str | None = Field(default=None, max_length=3_000_000, pattern=r"^data:(image/|application/pdf)")


# ---------------- Return ----------------
class ReturnLine(Trimmed):
    issue_item_id: int
    quantity: float = Field(gt=0, le=1_000_000, multiple_of=0.001)
    condition: Literal["Resaleable", "Damaged", "Opened or unsealed"] = "Resaleable"
    reason: str | None = Field(default=None, max_length=300)


class ReturnIn(Trimmed):
    issue_id: int
    remarks: str | None = Field(default=None, max_length=2000)
    items: list[ReturnLine] = Field(min_length=1, max_length=200)
