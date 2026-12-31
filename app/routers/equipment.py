"""Equipment register (EQP-1) and allotment to patients (EQP-2)."""
import math
from datetime import date, datetime
from typing import Literal

from fastapi import APIRouter, Depends, HTTPException
from pydantic import Field
from sqlalchemy import text
from sqlalchemy.orm import Session

from ..modules.admission.controller import _open
from ..shared.database import get_hms
from ..shared.dates import _minute, _not_future
from ..shared.db_helpers import _nf, commit, one, rows
from ..shared.models import Trimmed
from ..shared.security import CurrentUser, current_user, tenant_id


router = APIRouter(prefix="/equipment", tags=["equipment"])


class EquipmentIn(Trimmed):
    name: str = Field(min_length=2, max_length=150)
    serial_no: str = Field(min_length=1, max_length=80)
    ward_id: int | None = None
    status: Literal["Available", "In use", "Under repair"] = "Available"   # "In use" is set only by allotment
    notes: str | None = Field(default=None, max_length=1000)
    is_active: bool = True


SQL = """SELECT e.*, w.name AS ward_name, x.id AS use_id, x.started_at, x.admission_id, a.ip_number,
      concat_ws(' ', p.first_name, p.last_name) AS patient_name
    FROM td_equipment e LEFT JOIN md_ward w ON w.id=e.ward_id
    LEFT JOIN td_equipment_use x ON x.equipment_id=e.id AND x.stopped_at IS NULL
    LEFT JOIN td_admission a ON a.id=x.admission_id LEFT JOIN td_patient p ON p.id=a.patient_id WHERE e.tenant_id=:t"""


def _charge(x: dict) -> None:
    """Hours or days used so far, and the charge where a rate was agreed. A started hour or day counts."""
    end = x["stopped_at"] or datetime.now(x["started_at"].tzinfo)
    hours = max((end - x["started_at"]).total_seconds() / 3600, 0)
    x["hours"] = round(hours, 1)
    units = None
    if x["rate_amount"] is not None:
        units = max(math.ceil(hours / (24 if x["rate_unit"] == "Per day" else 1) - 1e-9), 1)
    x["units"] = units
    x["charge"] = None if units is None else round(units * float(x["rate_amount"]), 2)


@router.get("")
def list_equipment(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return rows(db, SQL + " ORDER BY e.name, e.serial_no", t=t)


@router.get("/options")
def options(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return dict(
        admissions=rows(db, """SELECT a.id, a.ip_number, concat_ws(' ', p.first_name, p.last_name) AS patient_name
            FROM td_admission a JOIN td_patient p ON p.id=a.patient_id WHERE a.tenant_id=:t AND a.status='Admitted'
            ORDER BY a.admitted_at DESC""", t=t),
        rates=rows(db, """SELECT id, name, unit, amount FROM md_rate WHERE tenant_id=:t AND is_active AND charge_type='Equipment'
            AND effective_from<=:d AND COALESCE(effective_to,'infinity')>=:d ORDER BY name""", t=t, d=date.today()))


@router.get("/{id}/usage")
def usage(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    one(db, "SELECT 1 x FROM td_equipment WHERE id=:i AND tenant_id=:t", i=id, t=t) or _nf()
    data = rows(db, """SELECT x.*, a.ip_number, concat_ws(' ', p.first_name, p.last_name) AS patient_name FROM td_equipment_use x
        JOIN td_admission a ON a.id=x.admission_id JOIN td_patient p ON p.id=a.patient_id
        WHERE x.equipment_id=:i ORDER BY x.started_at DESC""", i=id)
    for x in data:
        _charge(x)
    return data


def _ward(db, t: int, ward_id: int | None):
    if ward_id and not one(db, "SELECT 1 x FROM md_ward WHERE id=:w AND tenant_id=:t", w=ward_id, t=t):
        raise HTTPException(400, "Ward not found for this hospital")


@router.post("", status_code=201)
def add(b: EquipmentIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    _ward(db, t, b.ward_id)
    if b.status == "In use":
        raise HTTPException(400, "Equipment is in use only when it is allotted to a patient")
    r = one(db, """INSERT INTO td_equipment(tenant_id,name,serial_no,ward_id,status,notes,is_active,created_by,updated_by)
        VALUES (:t,:name,upper(:serial_no),:ward_id,:status,:notes,:is_active,:u,:u) RETURNING *""", t=t, u=u.user_id, **b.model_dump())
    commit(db)
    return r


@router.put("/{id}")
def edit(id: int, b: EquipmentIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
         u: CurrentUser = Depends(current_user)):
    cur = one(db, "SELECT * FROM td_equipment WHERE id=:i AND tenant_id=:t FOR UPDATE", i=id, t=t) or _nf()
    _ward(db, t, b.ward_id)
    in_use = one(db, "SELECT 1 x FROM td_equipment_use WHERE equipment_id=:i AND stopped_at IS NULL", i=id)
    if in_use and (b.status != "In use" or not b.is_active):
        raise HTTPException(409, "This equipment is with a patient. Stop its use first")
    if not in_use and b.status == "In use" and cur["status"] != "In use":
        raise HTTPException(400, "Equipment is in use only when it is allotted to a patient")
    r = one(db, """UPDATE td_equipment SET name=:name,serial_no=upper(:serial_no),ward_id=:ward_id,status=:status,notes=:notes,
        is_active=:is_active,updated_by=:u,updated_at=now() WHERE id=:i RETURNING *""", i=id, u=u.user_id, **b.model_dump())
    commit(db)
    return r


class AllotIn(Trimmed):
    admission_id: int
    started_at: datetime
    rate_id: int | None = None


class StopIn(Trimmed):
    stopped_at: datetime
    needs_repair: bool = False


def _time(value: datetime, what: str) -> datetime:
    try:
        return _not_future(value, what)
    except ValueError as e:
        raise HTTPException(400, str(e))


@router.post("/{id}/allot")
def allot(id: int, b: AllotIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    item = one(db, "SELECT * FROM td_equipment WHERE id=:i AND tenant_id=:t AND is_active FOR UPDATE", i=id, t=t) or _nf()
    if item["status"] != "Available":
        raise HTTPException(409, f"This equipment is {item['status'].lower()}")
    stay = _open(db, b.admission_id, t)
    at = _time(b.started_at, "Start time")
    if at < _minute(stay["admitted_at"]):
        raise HTTPException(400, "Start time cannot be before the admission")
    last = one(db, "SELECT max(stopped_at) AS at FROM td_equipment_use WHERE equipment_id=:i", i=id)["at"]
    if last and at < _minute(last):
        raise HTTPException(400, f"This equipment was in use until {_minute(last):%d-%m-%Y %H:%M}")
    rate = None
    if b.rate_id:  # the rate is fixed now; a later change to the rate card does not alter this use
        rate = one(db, """SELECT amount, unit FROM md_rate WHERE id=:r AND tenant_id=:t AND is_active AND charge_type='Equipment'
            AND effective_from<=:d AND COALESCE(effective_to,'infinity')>=:d""", r=b.rate_id, t=t, d=at.date())
        if not rate:
            raise HTTPException(400, "This rate is not in force on the start date")
    db.execute(text("""INSERT INTO td_equipment_use(equipment_id,admission_id,started_at,rate_amount,rate_unit,created_by)
        VALUES (:e,:a,:s,:r,:n,:u)"""), dict(e=id, a=b.admission_id, s=at, r=rate and rate["amount"], n=rate and rate["unit"], u=u.user_id))
    db.execute(text("UPDATE td_equipment SET status='In use', updated_by=:u, updated_at=now() WHERE id=:i"), dict(i=id, u=u.user_id))
    commit(db)
    return {"ok": True}


@router.post("/{id}/stop")
def stop(id: int, b: StopIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    one(db, "SELECT 1 x FROM td_equipment WHERE id=:i AND tenant_id=:t FOR UPDATE", i=id, t=t) or _nf()
    use = one(db, """SELECT x.id, x.started_at, a.discharged_at FROM td_equipment_use x JOIN td_admission a ON a.id=x.admission_id
        WHERE x.equipment_id=:i AND x.stopped_at IS NULL""", i=id)
    if not use:
        raise HTTPException(409, "This equipment is not with a patient")
    at = _time(b.stopped_at, "Stop time")
    if at < _minute(use["started_at"]):
        raise HTTPException(400, "Stop time cannot be before the start")
    if use["discharged_at"] and at > _minute(use["discharged_at"]):
        raise HTTPException(400, f"The patient was discharged on {_minute(use['discharged_at']):%d-%m-%Y %H:%M}; stop time cannot be later")
    db.execute(text("UPDATE td_equipment_use SET stopped_at=:at, stopped_by=:u WHERE id=:i"), dict(i=use["id"], at=at, u=u.user_id))
    db.execute(text("UPDATE td_equipment SET status=:s, updated_by=:u, updated_at=now() WHERE id=:i"),
               dict(i=id, u=u.user_id, s="Under repair" if b.needs_repair else "Available"))
    commit(db)
    return {"ok": True}
