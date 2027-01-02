from pydantic import BaseModel, Field

from ...shared.models import Trimmed


# ---------------- Tenant ----------------
class TenantIn(BaseModel):
    name: str = Field(min_length=2, max_length=150)
    tenant_type: str = "HOSPITAL"
    address: str | None = None
    phone: str | None = None
    email: str | None = None
    is_active: bool = True
    issues_ip_number: bool = False      # we run the whole hospital, so IP numbers are ours
    opd_enabled: bool = False


# ---------------- Department ----------------
class DeptIn(BaseModel):
    name: str = Field(min_length=2, max_length=150)
    description: str | None = None
    is_active: bool = True


class SeriesIn(Trimmed):
    prefix: str = Field(min_length=1, max_length=8, pattern=r"^[A-Za-z0-9\-]+$")
    digits: int = Field(ge=3, le=8)
