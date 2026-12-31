from datetime import date
from typing import Literal

from pydantic import Field

from ...config import constants
from ...shared.models import Trimmed


# ---------------- Manufacturer ----------------
class ManufacturerIn(Trimmed):
    name: str = Field(min_length=2, max_length=100)
    is_active: bool = True


# ---------------- Vendor ----------------
class ContactIn(Trimmed):
    contact_person: str = Field(min_length=1, max_length=100)
    designation: str | None = Field(default=None, max_length=100)
    phone_no: str = Field(min_length=6, max_length=20)
    email: str = Field(max_length=100, pattern=r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
    website: str | None = Field(default=None, max_length=150)
    is_primary: bool = False


class BankingIn(Trimmed):
    bank_name: str = Field(min_length=1, max_length=100)
    account_no: str = Field(min_length=1, max_length=30)
    ifsc_code: str = Field(min_length=1, max_length=11)
    branch_name: str | None = Field(default=None, max_length=100)
    payment_mode_pref: Literal[constants.PAYMENT_MODES] = "NEFT"
    is_primary: bool = False


class VendorIn(Trimmed):
    name: str = Field(min_length=2, max_length=150)
    vendor_type_id: int
    status: Literal[constants.ACTIVE_STATUSES] = "Active"
    onboarding_date: date = Field(default_factory=date.today)
    reg_address_line1: str = Field(min_length=1, max_length=255)
    reg_address_line2: str | None = Field(default=None, max_length=255)
    reg_city: str = Field(min_length=1, max_length=100)
    reg_state: str = Field(min_length=1, max_length=100)
    reg_pincode: str = Field(min_length=1, max_length=10)
    reg_country: str = Field(default=constants.DEFAULT_COUNTRY, min_length=1, max_length=100)
    billing_address_line1: str | None = Field(default=None, max_length=255)
    billing_city: str | None = Field(default=None, max_length=100)
    billing_state: str | None = Field(default=None, max_length=100)
    billing_pincode: str | None = Field(default=None, max_length=10)
    shipping_address_line1: str | None = Field(default=None, max_length=255)
    shipping_city: str | None = Field(default=None, max_length=100)
    shipping_state: str | None = Field(default=None, max_length=100)
    shipping_pincode: str | None = Field(default=None, max_length=10)
    gstin: str | None = Field(default=None, max_length=15)
    pan: str = Field(min_length=1, max_length=10)
    tan: str | None = Field(default=None, max_length=10)
    contacts: list[ContactIn] = []
    banking: list[BankingIn] = []
