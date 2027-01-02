import re

from pydantic import field_validator, BaseModel, Field

from ...config import constants


# ---------------- Medical Staff Category master ----------------
class StaffCategoryIn(BaseModel):
    name: str = Field(min_length=2, max_length=60)
    code_prefix: str = Field(pattern=r"^[A-Za-z]{2,4}$", description="Prefix for staff codes, e.g. DR")
    description: str | None = None
    sort_order: int = Field(default=0, ge=0, le=999)
    is_active: bool = True


# ---------------- Designation master ----------------
class DesignationIn(BaseModel):
    staff_category_id: int
    name: str = Field(min_length=2, max_length=100)
    is_active: bool = True


# ---------------- Employee master ----------------


class EmployeeIn(BaseModel):
    staff_category_id: int
    title: str
    full_name: str = Field(min_length=2, max_length=150)
    designation_id: int
    mobile: str | None = None
    registration_no: str | None = Field(default=None, max_length=50)
    status: str = "Active"
    department_id: int | None = None
    specialty: str | None = Field(default=None, max_length=100)
    login_user_id: str | None = Field(default=None, max_length=50)      # usr.td_user.user_id

    @field_validator("specialty", "login_user_id")
    @classmethod
    def _blank(cls, v):
        return (v or "").strip() or None

    @field_validator("title")
    @classmethod
    def _t(cls, v):
        if v not in constants.STAFF_TITLES:
            raise ValueError("Title must be one of " + " / ".join(constants.STAFF_TITLES))
        return v

    @field_validator("status")
    @classmethod
    def _s(cls, v):
        if v not in constants.ACTIVE_STATUSES:
            raise ValueError("Status must be Active or Inactive")
        return v

    @field_validator("mobile")
    @classmethod
    def _m(cls, v):
        if v and not re.fullmatch(r"\d{10}", v):
            raise ValueError("Mobile must be 10 digits")
        return v or None

    @field_validator("registration_no")
    @classmethod
    def _r(cls, v):
        return (v or "").strip() or None
