from datetime import date

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user, opd_right
from . import controller
from .models import ScheduleIn


router = APIRouter(tags=["appointments"])


@router.get("/doctors")
def doctors(t: int = Depends(opd_right("DOCTOR_SCHEDULE", "view")), db: Session = Depends(get_hms)):
    return controller.doctors(t, db)


@router.get("/doctor-schedules")
def schedules(doctor_id: int | None = None, t: int = Depends(opd_right("DOCTOR_SCHEDULE", "view")), db: Session = Depends(get_hms)):
    return controller.schedules(doctor_id, t, db)


@router.post("/doctor-schedules", status_code=201)
def add_schedule(b: ScheduleIn, t: int = Depends(opd_right("DOCTOR_SCHEDULE", "add")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.add_schedule(b, t, db, u)


@router.put("/doctor-schedules/{id}")
def edit_schedule(id: int, b: ScheduleIn, t: int = Depends(opd_right("DOCTOR_SCHEDULE", "edit")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.edit_schedule(id, b, t, db, u)


@router.get("/doctor-slots")
def slots(doctor_id: int, date: date, t: int = Depends(opd_right("APPOINTMENTS_DESK", "view")), db: Session = Depends(get_hms)):
    return controller.slots(doctor_id, date, t, db)
