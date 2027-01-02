from datetime import date

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user, opd_right
from . import controller, controller_appointments
from .models import BookIn, CancelIn, ScheduleIn, SlotIn


router = APIRouter(tags=["appointments"])


@router.get("/doctors")
def doctors(t: int = Depends(opd_right(("DOCTOR_SCHEDULE", "APPOINTMENTS_DESK"), "view")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.doctors(t, db, u)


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


@router.get("/appointments")
def appointments(date: date, doctor_id: int | None = None, status: str | None = None, t: int = Depends(opd_right("APPOINTMENTS_DESK", "view")), db: Session = Depends(get_hms)):
    return controller_appointments.appointments(date, doctor_id, status, t, db)


@router.get("/appointments/{id}/history")
def history(id: int, t: int = Depends(opd_right("APPOINTMENTS_DESK", "view")), db: Session = Depends(get_hms)):
    return controller_appointments.history(id, t, db)


@router.post("/appointments", status_code=201)
def book(b: BookIn, t: int = Depends(opd_right("APPOINTMENTS_DESK", "add")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_appointments.book(b, t, db, u)


@router.post("/appointments/{id}/reschedule")
def reschedule(id: int, b: SlotIn, t: int = Depends(opd_right("APPOINTMENTS_DESK", "edit")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_appointments.reschedule(id, b, t, db, u)


@router.post("/appointments/{id}/cancel")
def cancel(id: int, b: CancelIn, t: int = Depends(opd_right("APPOINTMENTS_DESK", "edit")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_appointments.cancel(id, b, t, db, u)


@router.post("/appointments/{id}/no-show")
def no_show(id: int, t: int = Depends(opd_right("APPOINTMENTS_DESK", "edit")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_appointments.no_show(id, t, db, u)
