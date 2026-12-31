import re
from datetime import date

from pydantic import field_validator, model_validator, BaseModel, Field

from ...config import constants


class Emergency(BaseModel):
    name: str = Field(min_length=1)
    relationship: str = Field(min_length=1)
    mobile: str
    address: str | None = None
    is_primary: bool = False

    @field_validator("mobile")
    @classmethod
    def m(cls, v):
        if not re.fullmatch(r"\d{10}", v):
            raise ValueError("Mobile must be 10 digits")
        return v


class Insurance(BaseModel):
    coverage_type: str          # payment category name (Payment Category master)
    scheme_id: int              # Scheme master
    tpa: str | None = None
    card_no: str = Field(min_length=1)
    member_id: str | None = None
    policy_holder: str | None = None
    holder_relationship: str | None = None
    sum_insured: float | None = None
    valid_from: date | None = None
    valid_till: date | None = None
    card_upload: str | None = Field(default=None, max_length=constants.MAX_DATA_URL_CHARS)


class History(BaseModel):
    condition: str = Field(min_length=1)
    since_year: int | None = Field(default=None, ge=1900, le=2100)
    remarks: str | None = None


class Allergy(BaseModel):
    allergen: str = Field(min_length=1)
    reaction: str | None = None


class PatientIn(BaseModel):
    hospital_uhid: str = Field(min_length=1, max_length=50)
    registration_date: date = Field(default_factory=date.today)
    abha_no: str | None = None
    title: str
    first_name: str = Field(min_length=1)
    middle_name: str | None = None
    last_name: str | None = None
    gender: str
    date_of_birth: date | None = None
    age_years: int | None = Field(default=None, ge=0, le=130)
    age_months: int | None = Field(default=None, ge=0, le=11)
    age_days: int | None = Field(default=None, ge=0, le=30)
    marital_status: str | None = None
    guardian_name: str | None = None
    blood_group: str | None = None
    occupation: str | None = None
    photo: str | None = Field(default=None, max_length=constants.MAX_DATA_URL_CHARS)
    mobile: str
    alt_mobile: str | None = None
    email: str | None = None
    address_line1: str = Field(min_length=1)
    address_line2: str | None = None
    city: str = Field(min_length=1)
    district: str = Field(min_length=1)
    state: str = constants.DEFAULT_STATE
    pin_code: str
    country: str = constants.DEFAULT_COUNTRY
    id_type: str | None = None
    id_number: str | None = None
    id_upload: str | None = Field(default=None, max_length=constants.MAX_DATA_URL_CHARS)
    emergency_contacts: list[Emergency] = Field(min_length=1)
    insurances: list[Insurance] = []
    known_allergies: str
    allergy_details: list[Allergy] = []
    medical_history: list[History] = []
    current_medications: str | None = None
    smoking_alcohol: str | None = None
    referred_by_doctor: str | None = None
    referring_hospital: str | None = None

    @field_validator("title")
    @classmethod
    def _t(cls, v):
        if v not in constants.PATIENT_TITLES:
            raise ValueError("Invalid title")
        return v

    @field_validator("gender")
    @classmethod
    def _g(cls, v):
        if v not in constants.GENDERS:
            raise ValueError("Invalid gender")
        return v

    @field_validator("known_allergies")
    @classmethod
    def _k(cls, v):
        if v not in constants.YES_NO_UNKNOWN:
            raise ValueError("Must be Yes / No / Unknown")
        return v

    @field_validator("mobile")
    @classmethod
    def _m(cls, v):
        if not re.fullmatch(r"\d{10}", v):
            raise ValueError("Mobile must be 10 digits")
        return v

    @field_validator("alt_mobile")
    @classmethod
    def _am(cls, v):
        if v and not re.fullmatch(r"\d{10}", v):
            raise ValueError("Alternate mobile must be 10 digits")
        return v or None

    @field_validator("pin_code")
    @classmethod
    def _p(cls, v):
        if not re.fullmatch(r"\d{6}", v):
            raise ValueError("PIN code must be 6 digits")
        return v

    @field_validator("abha_no")
    @classmethod
    def _a(cls, v):
        if v:
            v = re.sub(r"[\s-]", "", v)
            if not re.fullmatch(r"\d{14}", v):
                raise ValueError("ABHA number must be 14 digits")
        return v or None

    @model_validator(mode="after")
    def _cross(self):
        if not self.date_of_birth and self.age_years is None and self.age_months is None and self.age_days is None:
            raise ValueError("Either Date of Birth or Age is mandatory")
        if self.date_of_birth and self.date_of_birth > date.today():
            raise ValueError("Date of birth cannot be in the future")
        if self.known_allergies == "Yes" and not self.allergy_details:
            raise ValueError("Allergy details are required when Known Allergies is Yes")
        if self.id_type and not self.id_number:
            raise ValueError("ID Number is required when an ID Type is chosen")
        return self


class QuickIn(BaseModel):
    """Emergency registration: name (or "Unknown"), gender and approximate age are enough."""
    hospital_uhid: str | None = Field(default=None, max_length=50)
    first_name: str | None = Field(default=None, max_length=80)
    gender: str
    age_years: int = Field(ge=0, le=130)
    mobile: str | None = None

    @field_validator("hospital_uhid", "first_name", "mobile")
    @classmethod
    def _blank(cls, v):
        return (v or "").strip() or None

    @field_validator("mobile")
    @classmethod
    def _m(cls, v):
        if v and not re.fullmatch(r"\d{10}", v):
            raise ValueError("Mobile must be 10 digits")
        return v


class MergeIn(BaseModel):
    duplicate_id: int
