import json
import re
from datetime import date, timedelta

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field, field_validator, model_validator
from sqlalchemy import text
from sqlalchemy.orm import Session

from ..shared.database import get_hms
from ..security import CurrentUser, current_user, tenant_id
from .masters import commit, one, rows, _nf

router = APIRouter(prefix="/patients", tags=["patients"])

MAX_FILE = 3_000_000  # chars of base64 data URL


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
    card_upload: str | None = Field(default=None, max_length=MAX_FILE)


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
    photo: str | None = Field(default=None, max_length=MAX_FILE)
    mobile: str
    alt_mobile: str | None = None
    email: str | None = None
    address_line1: str = Field(min_length=1)
    address_line2: str | None = None
    city: str = Field(min_length=1)
    district: str = Field(min_length=1)
    state: str = "West Bengal"
    pin_code: str
    country: str = "India"
    id_type: str | None = None
    id_number: str | None = None
    id_upload: str | None = Field(default=None, max_length=MAX_FILE)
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
        if v not in ("Mr.", "Mrs.", "Ms.", "Master", "Baby"):
            raise ValueError("Invalid title")
        return v

    @field_validator("gender")
    @classmethod
    def _g(cls, v):
        if v not in ("Male", "Female", "Transgender"):
            raise ValueError("Invalid gender")
        return v

    @field_validator("known_allergies")
    @classmethod
    def _k(cls, v):
        if v not in ("Yes", "No", "Unknown"):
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


def approx_dob(y, m, d) -> date:
    return date.today() - timedelta(days=(y or 0) * 365 + (m or 0) * 30 + (d or 0))


def age_text(dob: date | None):
    if not dob:
        return None
    t = date.today()
    y = t.year - dob.year - ((t.month, t.day) < (dob.month, dob.day))
    if y >= 1:
        return f"{y} Y"
    mo = (t.year - dob.year) * 12 + t.month - dob.month - (t.day < dob.day)
    return f"{mo} M" if mo >= 1 else f"{(t - dob).days} D"


def mask_id(t, n):
    if not n:
        return None
    digits = re.sub(r"\D", "", n)
    return digits[-4:] if t == "Aadhaar" else n


def full(db, pid, t):
    p = one(db, "SELECT * FROM td_patient WHERE id=:i AND tenant_id=:t", i=pid, t=t) or _nf()
    p["age"] = age_text(p["date_of_birth"])
    p["emergency_contacts"] = rows(db, "SELECT * FROM td_patient_emergency_contact WHERE patient_id=:i ORDER BY id", i=pid)
    ins = rows(db, "SELECT * FROM td_patient_insurance WHERE patient_id=:i ORDER BY id", i=pid)
    for i in ins:
        i["status"] = "Expired" if i["valid_till"] and i["valid_till"] < date.today() else "Active"
        i["sum_insured"] = float(i["sum_insured"]) if i["sum_insured"] is not None else None
    p["insurances"] = ins
    p["medical_history"] = rows(db, "SELECT * FROM td_patient_medical_history WHERE patient_id=:i ORDER BY id", i=pid)
    return p


def write_children(db, pid, b: PatientIn):
    kept = {r["scheme_id"] for r in rows(db, "SELECT scheme_id FROM td_patient_insurance WHERE patient_id=:p", p=pid)}  # inactive schemes already on file stay valid
    for tbl in ("emergency_contact", "insurance", "medical_history"):
        db.execute(text(f"DELETE FROM td_patient_{tbl} WHERE patient_id=:i"), dict(i=pid))
    for n, e in enumerate(b.emergency_contacts):
        d = e.model_dump()
        d["is_primary"] = (n == 0) if not any(x.is_primary for x in b.emergency_contacts) else e.is_primary
        db.execute(text("""INSERT INTO td_patient_emergency_contact(patient_id,name,relationship,mobile,address,is_primary)
            VALUES (:p,:name,:relationship,:mobile,:address,:is_primary)"""), dict(p=pid, **d))
    for i in b.insurances:
        sc = one(db, """SELECT s.name, c.name AS cat FROM md_scheme s JOIN md_payment_category c ON c.id=s.payment_category_id
            WHERE s.id=:i""", i=i.scheme_id)
        if not sc or (i.scheme_id not in kept and not one(db, """SELECT 1 x FROM md_scheme s JOIN md_payment_category c ON c.id=s.payment_category_id
                WHERE s.id=:i AND s.is_active AND c.is_active""", i=i.scheme_id)):
            raise HTTPException(422, "Selected scheme is inactive or invalid")
        if sc["cat"] != i.coverage_type:
            raise HTTPException(422, f"Scheme '{sc['name']}' does not belong to coverage type '{i.coverage_type}'")
        db.execute(text("""INSERT INTO td_patient_insurance(patient_id,coverage_type,scheme_id,scheme_name,tpa,card_no,member_id,
            policy_holder,holder_relationship,sum_insured,valid_from,valid_till,card_upload) VALUES
            (:p,:coverage_type,:scheme_id,:scheme_name,:tpa,:card_no,:member_id,:policy_holder,:holder_relationship,
             :sum_insured,:valid_from,:valid_till,:card_upload)"""), dict(p=pid, scheme_name=sc["name"], **i.model_dump()))
    for h in b.medical_history:
        db.execute(text("""INSERT INTO td_patient_medical_history(patient_id,condition,since_year,remarks)
            VALUES (:p,:condition,:since_year,:remarks)"""), dict(p=pid, **h.model_dump()))


def scalar_params(b: PatientIn):
    d = b.model_dump(exclude={"emergency_contacts", "insurances", "medical_history", "allergy_details",
                              "age_years", "age_months", "age_days"})
    est = b.date_of_birth is None
    d["date_of_birth"] = b.date_of_birth or approx_dob(b.age_years, b.age_months, b.age_days)
    d["age_estimated"] = est
    d["id_number"] = mask_id(b.id_type, b.id_number)
    d["allergy_details"] = json.dumps([a.model_dump() for a in b.allergy_details]) if b.known_allergies == "Yes" else "[]"
    return d


COLS = ["hospital_uhid", "registration_date", "abha_no", "title", "first_name", "middle_name", "last_name", "gender",
        "date_of_birth", "age_estimated", "marital_status", "guardian_name", "blood_group", "occupation", "photo",
        "mobile", "alt_mobile", "email", "address_line1", "address_line2", "city", "district", "state", "pin_code",
        "country", "id_type", "id_number", "id_upload", "known_allergies", "allergy_details", "current_medications",
        "smoking_alcohol", "referred_by_doctor", "referring_hospital"]


def find_dups(db, t, d, exclude=0):
    return rows(db, """SELECT id, lsm_patient_id, hospital_uhid, first_name, last_name, mobile, date_of_birth
        FROM td_patient WHERE tenant_id=:t AND id<>:x AND merged_into IS NULL AND mobile=:m
        AND lower(first_name)=lower(:f) AND date_of_birth=:dob""",
                t=t, x=exclude, m=d["mobile"], f=d["first_name"], dob=d["date_of_birth"])


# REG-5: what a search word may match. Aadhaar keeps only its last four digits.
SEARCH = ("lsm_patient_id", "hospital_uhid", "mobile", "alt_mobile", "id_number", "abha_no",
          "concat_ws(' ', first_name, middle_name, last_name)")


@router.get("")
def search(q: str | None = None, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """Every word typed must match one of the fields, so "ram das" finds "Ram Kumar Das"."""
    words = (q or "").split()[:6]
    where = "".join(f" AND ({' OR '.join(f'{c} ILIKE :w{n}' for c in SEARCH)})" for n in range(len(words)))
    like = {f"w{n}": "%" + w.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%" for n, w in enumerate(words)}
    r = rows(db, f"""SELECT id, lsm_patient_id, hospital_uhid, title, first_name, middle_name, last_name, gender,
        date_of_birth, mobile, registration_date, patient_status, incomplete_registration
        FROM td_patient WHERE tenant_id=:t AND merged_into IS NULL{where} ORDER BY id DESC LIMIT 200""", t=t, **like)
    for p in r:
        p["age"] = age_text(p["date_of_birth"])
    return r


@router.get("/{id}")
def get(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return full(db, id, t)


@router.get("/{id}/audit")
def audit(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    full(db, id, t)
    return rows(db, "SELECT * FROM td_patient_audit WHERE patient_id=:i ORDER BY id DESC", i=id)


@router.post("", status_code=201)
def register(b: PatientIn, force: bool = False, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
             u: CurrentUser = Depends(current_user)):
    d = scalar_params(b)
    if one(db, "SELECT 1 x FROM td_patient WHERE tenant_id=:t AND hospital_uhid=:u", t=t, u=d["hospital_uhid"]):
        raise HTTPException(409, "Hospital UHID already exists")
    dups = find_dups(db, t, d)
    if dups and not force:
        raise HTTPException(409, detail={"code": "DUPLICATE_WARNING", "message": "Possible duplicate patient",
                                         "candidates": json.loads(json.dumps(dups, default=str))})
    pid = one(db, f"""INSERT INTO td_patient(tenant_id,lsm_patient_id,{",".join(COLS)},created_by,modified_by)
        VALUES (:t,'LSP-'||lpad(nextval('patient_lsm_seq')::text,6,'0'),{",".join(":" + c for c in COLS)}, :u,:u)
        RETURNING id""", t=t, u=u.user_id, **d)["id"]
    write_children(db, pid, b)
    commit(db)
    return full(db, pid, t)


@router.post("/quick", status_code=201)
def quick(b: QuickIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
          u: CurrentUser = Depends(current_user)):
    if b.gender not in ("Male", "Female", "Transgender"):
        raise HTTPException(422, "Invalid gender")
    if b.hospital_uhid and one(db, "SELECT 1 x FROM td_patient WHERE tenant_id=:t AND hospital_uhid=:u", t=t, u=b.hospital_uhid):
        raise HTTPException(409, "Hospital UHID already exists")
    pid = one(db, """INSERT INTO td_patient(tenant_id,lsm_patient_id,hospital_uhid,first_name,gender,date_of_birth,
        age_estimated,mobile,state,known_allergies,incomplete_registration,created_by,modified_by)
        VALUES (:t,'LSP-'||lpad(nextval('patient_lsm_seq')::text,6,'0'),:uhid,:fn,:g,:dob,TRUE,:m,NULL,'Unknown',TRUE,:u,:u) RETURNING id""",
                t=t, uhid=b.hospital_uhid, fn=b.first_name or "Unknown", g=b.gender,
                dob=approx_dob(b.age_years, 0, 0), m=b.mobile, u=u.user_id)["id"]
    commit(db)
    return full(db, pid, t)


@router.put("/{id}")
def update(id: int, b: PatientIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
           u: CurrentUser = Depends(current_user)):
    old = one(db, "SELECT * FROM td_patient WHERE id=:i AND tenant_id=:t", i=id, t=t) or _nf()
    d = scalar_params(b)
    if one(db, "SELECT 1 x FROM td_patient WHERE tenant_id=:t AND hospital_uhid=:u AND id<>:i", t=t, u=d["hospital_uhid"], i=id):
        raise HTTPException(409, "Hospital UHID already exists")
    for c in COLS:
        a, n = old[c], d[c]
        if c == "allergy_details":
            a, n = json.dumps(a, sort_keys=True), json.dumps(json.loads(n), sort_keys=True)
        if c in ("photo", "id_upload"):
            if a != n:
                db.execute(text("INSERT INTO td_patient_audit(patient_id,field,old_value,new_value,changed_by) VALUES (:p,:f,'[file]','[file]',:u)"),
                           dict(p=id, f=c, u=u.user_id))
            continue
        if str(a if a is not None else "") != str(n if n is not None else ""):
            db.execute(text("INSERT INTO td_patient_audit(patient_id,field,old_value,new_value,changed_by) VALUES (:p,:f,:o,:n,:u)"),
                       dict(p=id, f=c, o=None if a is None else str(a), n=None if n is None else str(n), u=u.user_id))
    sets = ",".join(f"{c}=:{c}" for c in COLS)
    db.execute(text(f"UPDATE td_patient SET {sets}, incomplete_registration=FALSE, modified_by=:u, modified_at=now() WHERE id=:id"),
               dict(id=id, u=u.user_id, **d))
    write_children(db, id, b)
    commit(db)
    return full(db, id, t)


class MergeIn(BaseModel):
    duplicate_id: int


@router.post("/{id}/merge")
def merge(id: int, m: MergeIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
          u: CurrentUser = Depends(current_user)):
    """Merge duplicate (m.duplicate_id) INTO surviving patient (id). Admissions move to the surviving record."""
    if id == m.duplicate_id:
        raise HTTPException(400, "Cannot merge a patient into itself")
    full(db, id, t); full(db, m.duplicate_id, t)
    if one(db, "SELECT count(*) c FROM td_admission WHERE patient_id IN (:a,:b) AND status='Admitted'", a=id, b=m.duplicate_id)["c"] > 1:
        raise HTTPException(409, "Both records have an open admission. Cancel one before merging")
    db.execute(text("UPDATE td_admission SET patient_id=:s WHERE patient_id=:d"), dict(s=id, d=m.duplicate_id))
    db.execute(text("UPDATE td_issue SET patient_id=:s WHERE patient_id=:d"), dict(s=id, d=m.duplicate_id))
    db.execute(text("UPDATE td_patient SET merged_into=:s, patient_status='Merged', modified_by=:u, modified_at=now() WHERE id=:d"),
               dict(s=id, d=m.duplicate_id, u=u.user_id))
    db.execute(text("INSERT INTO td_patient_audit(patient_id,field,old_value,new_value,changed_by) VALUES (:p,'merge',:o,:n,:u)"),
               dict(p=id, o=str(m.duplicate_id), n=str(id), u=u.user_id))
    commit(db)
    return full(db, id, t)
