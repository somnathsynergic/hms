from datetime import date
from typing import Literal

from pydantic import BaseModel, Field

from ...shared.models import Trimmed


# ---------------- Unit, Category, Subcategory, Group ----------------
class NameIn(Trimmed):
    name: str = Field(min_length=1, max_length=100)
    is_active: bool = True


class SubcategoryIn(NameIn):
    category_id: int


class GroupIn(NameIn):
    subcategory_id: int


# ---------------- Product ----------------
class MedicineAttrs(Trimmed):
    generic_name: str | None = Field(default=None, max_length=255)
    strength: str = Field(min_length=1, max_length=50)
    dosage_form: Literal["", "Tablet", "Capsule", "Syrup", "Suspension", "Injection", "IV fluid", "Ointment", "Cream", "Drops", "Inhaler", "Powder", "Other"] = ""
    route: Literal["Oral", "IV", "IM", "SC", "Topical", "Inhalation", "Other", ""] = ""
    drug_schedule: Literal["None", "H", "H1", "X", "G", "Narcotic"] = "None"
    storage: Literal["Room temperature", "Cool place", "2-8 °C", "Frozen"] = "Room temperature"
    prescription_required: bool = False
    high_alert: bool = False


class InstrumentAttrs(Trimmed):
    model_number: str | None = Field(default=None, max_length=100)
    catalogue_number: str | None = Field(default=None, max_length=100)
    size_spec: str | None = Field(default=None, max_length=100)
    material: str | None = Field(default=None, max_length=100)
    usage: Literal["Reusable", "Single-use"] = "Reusable"
    sterilisation: Literal["Autoclave", "ETO", "Gamma", "Plasma", "Not applicable"] = "Not applicable"
    risk_class: Literal["A", "B", "C", "D", ""] = ""
    warranty_months: int | None = Field(default=None, ge=0, le=240)
    calibration_months: int | None = Field(default=None, ge=1, le=120)  # empty = no calibration
    serial_tracked: bool = False
    batch_tracked: bool = False
    implant: bool = False


class Pack(Trimmed):
    name: str = Field(min_length=1, max_length=50)     # Strip, Box
    qty: float = Field(gt=1, le=1_000_000)             # base units in one pack


class ProductIn(Trimmed):
    product_type: Literal["medicine", "instrument"]
    name: str = Field(min_length=2, max_length=255)
    short_name: str | None = Field(default=None, max_length=100)
    manufacturer_id: int | None = None
    vendor_id: int | None = None
    category_id: int | None = None
    subcategory_id: int | None = None
    group_id: int | None = None
    unit_id: int | None = None
    pack_size: str = Field(min_length=1, max_length=50)
    hsn_code: str | None = Field(default=None, max_length=20)
    gst_rate: float = Field(ge=0, le=100)
    mrp: float | None = Field(default=None, ge=0, lt=1e12)
    reorder_level: int | None = Field(default=None, ge=0, le=1_000_000_000)
    barcode: str | None = Field(default=None, max_length=50)
    description: str | None = None
    attributes: dict = {}
    is_active: bool = True
    packs: list[Pack] = Field(default=[], max_length=5)


# ---------------- Stock in ----------------
# An entry is saved as a draft (td_stock_in + td_stock_in_item). Finalizing it creates the batches,
# writes the transactions and increases the balances; a finalized entry cannot be changed.
MAX_ITEMS = 500


class LineIn(Trimmed):
    product_id: int
    batch_no: str | None = Field(default=None, max_length=50)
    expiry_date: date | None = None
    unit_id: int | None = None      # the product's unit; chosen here only if the product has none
    quantity: float = Field(gt=0, le=1_000_000, multiple_of=0.001)  # in the pack named, else in the base unit
    pack_name: str | None = Field(default=None, max_length=50)
    free_quantity: float = Field(default=0, ge=0, le=1_000_000, multiple_of=0.001)
    purchase_rate: float | None = Field(default=None, ge=0, lt=1e10)   # of one pack or unit, as entered
    mrp: float | None = Field(default=None, gt=0, lt=1e10)             # of one pack or unit, as entered
    mfg_date: date | None = None


class StockIn(Trimmed):
    entry_date: date = Field(default_factory=date.today)
    store_id: int | None = None       # main store when empty
    invoice_no: str | None = Field(default=None, max_length=50)
    vendor_id: int | None = None
    remarks: str | None = None
    items: list[LineIn] = Field(min_length=1, max_length=MAX_ITEMS)


class ReasonIn(Trimmed):
    reason: str = Field(min_length=3, max_length=500)


class BlockIn(Trimmed):
    blocked: bool
    reason: str | None = Field(default=None, max_length=500)


# ---------------- Item sale rate ----------------
# A rate belongs to a batch of a product. batch_id is empty for stock without a batch; such a rate
# also applies to any batch that has no rate of its own.
class SaleRateIn(BaseModel):
    product_id: int
    batch_id: int | None = None
    sale_rate: float = Field(gt=0, lt=1e12)          # price of one unit
    discount_percent: float = Field(default=0, ge=0, le=100)
    gst_inclusive: bool = True
    effective_from: date = Field(default_factory=date.today)


# ---------------- Stock points ----------------
class StoreIn(Trimmed):
    name: str = Field(min_length=2, max_length=100)
    store_type: Literal["Main store", "Pharmacy", "OT", "Ward"]
    ward_id: int | None = None
    is_active: bool = True


class ReorderIn(Trimmed):
    store_id: int
    product_id: int
    reorder_level: float | None = Field(default=None, ge=0, le=1_000_000_000)  # empty removes it


# ---------------- Requisition and transfer ----------------
class ReqLine(Trimmed):
    product_id: int
    quantity: float = Field(gt=0, le=1_000_000, multiple_of=0.001)


class RequisitionIn(Trimmed):
    from_store_id: int        # asked to send
    to_store_id: int          # asking
    remarks: str | None = Field(default=None, max_length=1000)
    items: list[ReqLine] = Field(min_length=1, max_length=200)


class SendLine(Trimmed):
    item_id: int
    batch_id: int | None = None
    quantity: float = Field(gt=0, le=1_000_000, multiple_of=0.001)


class SendIn(Trimmed):
    lines: list[SendLine] = Field(min_length=1, max_length=400)


class ReceiveLine(Trimmed):
    transfer_id: int
    received: float = Field(ge=0, le=1_000_000, multiple_of=0.001)


class ReceiveIn(Trimmed):
    lines: list[ReceiveLine] = Field(min_length=1, max_length=400)


class CloseIn(Trimmed):
    reason: str = Field(min_length=3, max_length=500)


# ---------------- Opening stock, physical count, adjustment ----------------
class CountLine(Trimmed):
    product_id: int
    batch_no: str | None = Field(default=None, max_length=50)
    expiry_date: date | None = None
    counted_qty: float = Field(ge=0, le=1_000_000, multiple_of=0.001)


class CountIn(Trimmed):
    store_id: int
    count_type: Literal["Opening stock", "Physical count", "Adjustment"]
    remarks: str | None = Field(default=None, max_length=1000)
    items: list[CountLine] = Field(min_length=1, max_length=1000)
