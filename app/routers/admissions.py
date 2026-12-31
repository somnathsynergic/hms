"""Admissions (IPD). One stay of a patient; later charges, orders and issues attach to it."""
from datetime import datetime, timedelta
from typing import Literal

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field, model_validator
from sqlalchemy import text
from sqlalchemy.orm import Session

from ..shared.database import get_hms
from ..security import CurrentUser, current_user, tenant_id
from .inventory import Trimmed
from .masters import _nf, commit, one, rows
from .numbering import next_number
from .patients import age_text

router = APIRouter(prefix="/admissions", tags=["admissions"])


def _minute(v: datetime) -> datetime:
    """Server-local time to the minute, which is what the screens record."""
    if v.tzinfo:
        v = v.astimezone().replace(tzinfo=None)
    return v.replace(second=0, microsecond=0)


def _not_future(v: datetime, what: str) -> datetime:
    v = _minute(v)
    if v > datetime.now() + timedelta(minutes=5):
        raise ValueError(f"{what} cannot be in the future")
    return v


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


SQL = """SELECT a.*, concat_ws(' ', p.title, p.first_name, p.middle_name, p.last_name) AS patient_name, p.lsm_patient_id,
    p.hospital_uhid, p.gender, p.date_of_birth, p.known_allergies, p.allergy_details, p.incomplete_registration,
    d.full_name AS doctor_name, n.full_name AS nurse_name, k.code AS package_code, k.name AS package_name,
    (SELECT w.name || ' / ' || b.bed_no FROM td_bed_history h JOIN md_bed b ON b.id=h.bed_id JOIN md_ward w ON w.id=b.ward_id
        WHERE h.admission_id=a.id ORDER BY h.to_at IS NULL DESC, h.from_at DESC, h.id DESC LIMIT 1) AS bed_name,
    (SELECT count(*) FROM td_admission x WHERE x.tenant_id=a.tenant_id AND x.patient_id=a.patient_id
        AND x.status<>'Cancelled' AND (x.admitted_at, x.id) <= (a.admitted_at, a.id)) AS admission_count
  FROM td_admission a JOIN td_patient p ON p.id=a.patient_id JOIN md_employee d ON d.id=a.doctor_id
  JOIN md_employee n ON n.id=a.nurse_id LEFT JOIN md_package k ON k.id=a.package_id WHERE a.tenant_id=:t"""

# fields whose changes are logged; the last three decide the bill, so changing them needs a reason
LOGGED = ("patient_id", "ip_number", "admitted_at", "admission_type", "source", "diagnosis", "doctor_id", "nurse_id",
          "payer_type", "package_id", "approved_limit", "charge_basis")
NEEDS_REASON = ("package_id", "approved_limit", "charge_basis")


def _get(db, id: int, t: int) -> dict:
    a = one(db, SQL + " AND a.id=:i", t=t, i=id) or _nf()
    a["age"] = age_text(a["date_of_birth"])
    return a


@router.get("/options")
def options(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """What the admission form chooses from."""
    staff = """SELECT e.id, e.full_name, e.staff_code FROM md_employee e JOIN md_staff_category c ON c.id=e.staff_category_id
        WHERE e.tenant_id=:t AND e.status='Active' AND c.name=:c ORDER BY e.full_name"""
    return dict(
        doctors=rows(db, staff, t=t, c="Doctor"), nurses=rows(db, staff, t=t, c="Nurse"),
        packages=rows(db, """SELECT id, code, name, payer_type, amount, upper_limit, effective_from, effective_to FROM md_package
            WHERE tenant_id=:t AND is_active ORDER BY name""", t=t),
        beds=rows(db, """SELECT b.id, b.bed_no, w.name AS ward_name, w.ward_type FROM md_bed b JOIN md_ward w ON w.id=b.ward_id
            JOIN md_bed_status s ON s.id=b.bed_status_id
            WHERE b.tenant_id=:t AND b.is_active AND w.is_active AND s.name='Vacant'
              AND NOT EXISTS (SELECT 1 FROM td_bed_history h WHERE h.bed_id=b.id AND h.to_at IS NULL)
            ORDER BY w.name, b.bed_no""", t=t),
        issues_ip_number=one(db, "SELECT issues_ip_number FROM md_tenant WHERE id=:t", t=t)["issues_ip_number"])


@router.get("")
def list_admissions(patient_id: int | None = None, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    only = " AND a.patient_id=:p" if patient_id else ""
    data = rows(db, SQL + only + " ORDER BY a.admitted_at DESC, a.id DESC", t=t, p=patient_id)
    for a in data:
        a["age"] = age_text(a["date_of_birth"])
    return data


@router.get("/{id}")
def get_admission(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    a = _get(db, id, t)
    a["beds"] = rows(db, """SELECT h.id, h.from_at, h.to_at, h.created_by, b.bed_no, w.name AS ward_name FROM td_bed_history h
        JOIN md_bed b ON b.id=h.bed_id JOIN md_ward w ON w.id=b.ward_id WHERE h.admission_id=:i ORDER BY h.from_at, h.id""", i=id)
    a["history"] = rows(db, "SELECT * FROM td_admission_audit WHERE admission_id=:i ORDER BY id DESC", i=id)
    return a


def _values(db, b: AdmissionIn, t: int, old: dict | None) -> dict:
    """Check the choices and work out what is stored."""
    old = old or {}
    patient = one(db, "SELECT id FROM td_patient WHERE id=:i AND tenant_id=:t AND merged_into IS NULL", i=b.patient_id, t=t)
    if not patient:
        raise HTTPException(400, "Select a registered patient of this hospital")
    for key, category in (("doctor_id", "Doctor"), ("nurse_id", "Nurse")):
        if getattr(b, key) != old.get(key) and not one(db, """SELECT 1 x FROM md_employee e
                JOIN md_staff_category c ON c.id=e.staff_category_id
                WHERE e.id=:i AND e.tenant_id=:t AND e.status='Active' AND c.name=:c""", i=getattr(b, key), t=t, c=category):
            raise HTTPException(400, f"Select an active {category.lower()} of this hospital")
    open_ = one(db, "SELECT ip_number FROM td_admission WHERE tenant_id=:t AND patient_id=:p AND status='Admitted' AND id<>:i",
                t=t, p=b.patient_id, i=old.get("id", 0))
    if open_:
        raise HTTPException(409, f"This patient already has an open admission (IP {open_['ip_number']})")

    d = b.model_dump(exclude={"change_reason", "bed_id"})
    d["package_amount"] = None
    if b.package_id:
        if b.package_id == old.get("package_id") and b.payer_type == old.get("payer_type"):
            # the package was fixed when chosen; later changes to the master do not touch it
            d["package_amount"] = old["package_amount"]
            d["approved_limit"] = b.approved_limit or float(old["approved_limit"])
        else:
            k = one(db, """SELECT amount, upper_limit FROM md_package WHERE id=:i AND tenant_id=:t AND is_active
                AND payer_type=:payer AND effective_from<=:on AND COALESCE(effective_to,'infinity')>=:on""",
                    i=b.package_id, t=t, payer=b.payer_type, on=b.admitted_at.date())
            if not k:
                raise HTTPException(400, "This package is not in force for the payer type on the admission date")
            d["package_amount"] = k["amount"]
            d["approved_limit"] = b.approved_limit or float(k["upper_limit"])

    d["ip_number"] = (b.ip_number or "").upper() or old.get("ip_number")
    if not d["ip_number"]:
        if not one(db, "SELECT issues_ip_number FROM md_tenant WHERE id=:t", t=t)["issues_ip_number"]:
            raise HTTPException(400, "Enter the hospital's IP number")
        d["ip_number"] = next_number(db, t, "IP_ADMISSION", b.admitted_at.date())
    if one(db, """SELECT 1 x FROM td_admission WHERE tenant_id=:t AND upper(ip_number)=:n AND status<>'Cancelled' AND id<>:i
            AND NOT (patient_id=:p AND discharge_type IS NOT DISTINCT FROM 'Transferred to another department')""",
           t=t, n=d["ip_number"], i=old.get("id", 0), p=b.patient_id):
        raise HTTPException(409, "Another admission has this IP number")
    return d


@router.post("", status_code=201)
def admit(b: AdmissionIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    d = _values(db, b, t, None)
    cols = ",".join(d)
    values = ",".join(f":{k}" for k in d)
    new_id = one(db, f"INSERT INTO td_admission(tenant_id,{cols},created_by,updated_by) VALUES (:t,{values},:u,:u) RETURNING id",
                 **d, t=t, u=u.user_id)["id"]
    if b.bed_id:
        _allot(db, t, new_id, b.bed_id, b.admitted_at, u.user_id)
    # items given to a quick registration before this entry belong to this stay
    db.execute(text("UPDATE td_issue SET admission_id=:a, awaiting_admission=FALSE WHERE tenant_id=:t AND patient_id=:p AND awaiting_admission"),
               dict(a=new_id, t=t, p=b.patient_id))
    commit(db)
    return _get(db, new_id, t)


def _open(db, id: int, t: int) -> dict:
    a = one(db, "SELECT * FROM td_admission WHERE id=:i AND tenant_id=:t FOR UPDATE", i=id, t=t) or _nf()
    if a["status"] != "Admitted":
        raise HTTPException(409, f"This admission is {a['status'].lower()} and cannot be changed")
    return a


def set_bed_status(db, bed_id: int, name: str, user: str, since: datetime | None = None, note: str | None = None):
    db.execute(text("""UPDATE md_bed SET bed_status_id=(SELECT id FROM md_bed_status WHERE name=:n LIMIT 1),
        status_since=COALESCE(:s, now()), status_note=:note, updated_by=:u, updated_at=now() WHERE id=:b"""),
               dict(n=name, u=user, b=bed_id, s=since, note=note))


def _bed_free_from(db, bed_id: int, at: datetime, admission_id: int):
    """One patient per bed: refuse if someone else had it at or after this time, and say who."""
    other = one(db, """SELECT a.ip_number, concat_ws(' ', p.first_name, p.last_name) AS name, h.to_at
        FROM td_bed_history h JOIN td_admission a ON a.id=h.admission_id JOIN td_patient p ON p.id=a.patient_id
        WHERE h.bed_id=:b AND h.admission_id<>:a AND (h.to_at IS NULL OR h.to_at>:at)
        ORDER BY h.to_at IS NULL DESC, h.to_at DESC LIMIT 1""", b=bed_id, a=admission_id, at=at)
    if other:
        who = f"{other['name']} (IP {other['ip_number']})"
        if other["to_at"] is None:
            raise HTTPException(409, f"This bed is occupied by {who}. Was a discharge or transfer missed?")
        raise HTTPException(409, f"{who} had this bed until {_minute(other['to_at']):%d-%m-%Y %H:%M}. Choose a later time")


def _allot(db, t: int, admission_id: int, bed_id: int, at: datetime, user: str):
    bed = one(db, """SELECT b.id, s.name AS status FROM md_bed b JOIN md_ward w ON w.id=b.ward_id
        JOIN md_bed_status s ON s.id=b.bed_status_id
        WHERE b.id=:b AND b.tenant_id=:t AND b.is_active AND w.is_active FOR UPDATE OF b""", b=bed_id, t=t)
    if not bed:
        raise HTTPException(400, "Select an active bed of this hospital")
    _bed_free_from(db, bed_id, at, admission_id)
    if bed["status"] == "Cleaning":
        raise HTTPException(409, "This bed is waiting for cleaning. Mark it ready on the Bed board first")
    if bed["status"] != "Vacant":
        raise HTTPException(409, f"This bed is marked {bed['status']}")
    db.execute(text("INSERT INTO td_bed_history(admission_id,bed_id,from_at,created_by) VALUES (:a,:b,:f,:u)"),
               dict(a=admission_id, b=bed_id, f=at, u=user))
    set_bed_status(db, bed_id, "Occupied", user, at)


def _current_bed(db, admission_id: int):
    return one(db, "SELECT id, bed_id, from_at FROM td_bed_history WHERE admission_id=:a AND to_at IS NULL", a=admission_id)


def _release(db, stay: dict, at: datetime, user: str, to: str = "Cleaning"):
    """A bed the patient used goes to cleaning; the ward marks it ready."""
    db.execute(text("UPDATE td_bed_history SET to_at=:at WHERE id=:i"), dict(at=at, i=stay["id"]))
    set_bed_status(db, stay["bed_id"], to, user, at)


def _log(db, id, field, old, new, reason, user):
    db.execute(text("""INSERT INTO td_admission_audit(admission_id,field,old_value,new_value,reason,changed_by)
        VALUES (:i,:f,:o,:n,:r,:u)"""), dict(i=id, f=field, o=None if old is None else str(old), n=None if new is None else str(new),
                                             r=reason, u=user))


def _same(a, b) -> bool:
    if isinstance(b, datetime):
        return a.astimezone().replace(tzinfo=None, second=0, microsecond=0) == b.replace(second=0, microsecond=0)
    if isinstance(b, float) and a is not None:
        return float(a) == b
    return a == b


@router.put("/{id}")
def edit_admission(id: int, b: AdmissionIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                   u: CurrentUser = Depends(current_user)):
    old = _open(db, id, t)
    if b.patient_id != old["patient_id"]:
        raise HTTPException(400, "The patient of an admission cannot be changed. Cancel it and admit again")
    d = _values(db, b, t, old)
    changed = [f for f in LOGGED if not _same(old[f], d[f])]
    if any(f in NEEDS_REASON for f in changed) and not b.change_reason:
        raise HTTPException(400, "Enter the reason for changing the package, limit or charge basis")
    for f in changed:
        _log(db, id, f, old[f], d[f], b.change_reason, u.user_id)
    if "admitted_at" in changed:
        first = one(db, "SELECT id, bed_id, from_at FROM td_bed_history WHERE admission_id=:a ORDER BY from_at, id LIMIT 1", a=id)
        if first and _minute(first["from_at"]) == _minute(old["admitted_at"]):
            _bed_free_from(db, first["bed_id"], d["admitted_at"], id)
            if one(db, "SELECT 1 x FROM td_bed_history WHERE id=:i AND to_at<:at", i=first["id"], at=d["admitted_at"]):
                raise HTTPException(400, "Admission time cannot be after the patient left the first bed")
            db.execute(text("UPDATE td_bed_history SET from_at=:at WHERE id=:i"), dict(at=d["admitted_at"], i=first["id"]))
        elif first and d["admitted_at"] > _minute(first["from_at"]):
            raise HTTPException(400, "Admission time cannot be after the first bed was allotted")
    sets = ",".join(f"{k}=:{k}" for k in d)
    db.execute(text(f"UPDATE td_admission SET {sets}, updated_by=:u, updated_at=now() WHERE id=:id"), dict(d, u=u.user_id, id=id))
    commit(db)
    return get_admission(id, t, db)


@router.post("/{id}/cancel")
def cancel_admission(id: int, b: CancelIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                     u: CurrentUser = Depends(current_user)):
    """An admission entered by mistake is cancelled with a reason, never deleted."""
    _open(db, id, t)
    if one(db, "SELECT 1 x FROM td_issue WHERE admission_id=:a LIMIT 1", a=id):
        raise HTTPException(409, "Items have been issued on this admission, so it cannot be cancelled. Discharge it instead")
    if one(db, "SELECT 1 x FROM td_equipment_use WHERE admission_id=:a LIMIT 1", a=id):
        raise HTTPException(409, "Equipment has been allotted on this admission, so it cannot be cancelled. Discharge it instead")
    stay = _current_bed(db, id)
    if stay:  # the patient never had the bed
        _release(db, stay, stay["from_at"], u.user_id, to="Vacant")
    db.execute(text("""UPDATE td_admission SET status='Cancelled', cancel_reason=:r, cancelled_by=:u, cancelled_at=now(),
        updated_by=:u, updated_at=now() WHERE id=:i"""), dict(i=id, r=b.reason, u=u.user_id))
    _log(db, id, "status", "Admitted", "Cancelled", b.reason, u.user_id)
    commit(db)
    return get_admission(id, t, db)


@router.post("/{id}/bed")
def move_bed(id: int, b: BedMoveIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
             u: CurrentUser = Depends(current_user)):
    """Allot the first bed, or transfer to another. The old bed is freed at the same moment."""
    a = _open(db, id, t)
    try:
        at = _not_future(b.at, "Bed time")
    except ValueError as e:
        raise HTTPException(400, str(e))
    if at < _minute(a["admitted_at"]):
        raise HTTPException(400, "Bed time cannot be before the admission")
    last = one(db, "SELECT max(COALESCE(to_at, from_at)) AS at FROM td_bed_history WHERE admission_id=:a", a=id)["at"]
    if last and at < _minute(last):
        raise HTTPException(400, f"Bed time cannot be before the last bed change ({_minute(last):%d-%m-%Y %H:%M})")
    stay = _current_bed(db, id)
    if stay:
        if stay["bed_id"] == b.bed_id:
            raise HTTPException(400, "The patient is already in this bed")
        _release(db, stay, at, u.user_id)
    _allot(db, t, id, b.bed_id, at, u.user_id)
    commit(db)
    return get_admission(id, t, db)


def _issued(db, admission_id: int) -> list[dict]:
    """What was given on this stay and how much of it is still with the patient or ward."""
    return rows(db, """SELECT i.issue_no, i.issue_date, p.name AS product_name, p.product_type, u.name AS unit_name, b.batch_no,
          x.quantity AS issued, COALESCE(r.returned, 0) AS returned, x.quantity - COALESCE(r.returned, 0) AS outstanding
        FROM td_issue i JOIN td_issue_item x ON x.issue_id=i.id JOIN md_product p ON p.id=x.product_id
        LEFT JOIN md_unit u ON u.id=p.unit_id LEFT JOIN td_batch b ON b.id=x.batch_id
        LEFT JOIN (SELECT issue_item_id, sum(quantity) AS returned FROM td_return_item GROUP BY 1) r ON r.issue_item_id=x.id
        WHERE i.admission_id=:a ORDER BY i.id, x.id""", a=admission_id)


def _equipment_out(db, admission_id: int) -> list[dict]:
    return rows(db, """SELECT e.name, e.serial_no, x.started_at FROM td_equipment_use x JOIN td_equipment e ON e.id=x.equipment_id
        WHERE x.admission_id=:a AND x.stopped_at IS NULL ORDER BY x.started_at""", a=admission_id)


@router.get("/{id}/clearance")
def clearance(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    _get(db, id, t)
    return {"items": _issued(db, id), "equipment": _equipment_out(db, id)}


@router.post("/{id}/discharge")
def discharge(id: int, b: DischargeIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
              u: CurrentUser = Depends(current_user)):
    """Close the stay and free the bed. Nothing more can be issued on it."""
    a = _open(db, id, t)
    try:
        at = _not_future(b.discharged_at, "Discharge time")
    except ValueError as e:
        raise HTTPException(400, str(e))
    if at < _minute(a["admitted_at"]):
        raise HTTPException(400, "Discharge time cannot be before the admission")
    last = one(db, """SELECT max(x) AS at FROM (SELECT max(created_at) AS x FROM td_issue WHERE admission_id=:a
        UNION ALL SELECT max(COALESCE(to_at, from_at)) FROM td_bed_history WHERE admission_id=:a) s""", a=id)["at"]
    if last and at < _minute(last):
        raise HTTPException(400, f"Discharge time cannot be before the last issue or bed change ({_minute(last):%d-%m-%Y %H:%M})")
    # nothing outstanding means there is nothing to return, ticked or not
    checks = dict(items_returned=b.items_returned or not any(x["outstanding"] > 0 for x in _issued(db, id)),
                  issues_closed=b.issues_closed, equipment_released=b.equipment_released and not _equipment_out(db, id))
    missing = [label for key, label in (("items_returned", "unused items returned"), ("issues_closed", "pending issues closed"),
                                        ("equipment_released", "equipment released")) if not checks[key]]
    reason = (b.override_reason or "") if missing else ""
    if missing and len(reason) < 3:
        raise HTTPException(400, f"Clearance is incomplete: {', '.join(missing)}. Complete it, or give a supervisor override reason")
    stay = _current_bed(db, id)
    if stay:
        _release(db, stay, at, u.user_id)
    db.execute(text("""UPDATE td_admission SET status='Discharged', discharged_at=:at, discharge_type=:ty, discharge_note=:n,
        items_returned=:items_returned, issues_closed=:issues_closed, equipment_released=:equipment_released,
        clearance_override_reason=:over, discharged_by=:u, updated_by=:u, updated_at=now() WHERE id=:i"""),
               dict(checks, i=id, at=at, ty=b.discharge_type, n=b.note or None, over=reason or None, u=u.user_id))
    if missing:
        _log(db, id, "clearance", f"Incomplete: {', '.join(missing)}", "Overridden", reason, u.user_id)
    _log(db, id, "status", "Admitted", "Discharged", b.discharge_type, u.user_id)
    commit(db)
    return get_admission(id, t, db)
