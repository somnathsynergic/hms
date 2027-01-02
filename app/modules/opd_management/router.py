from datetime import date

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user, opd_right
from . import controller
from .models import CheckInIn, VisitCancelIn


router = APIRouter(prefix="/opd", tags=["opd"])

# the live list is read by the desk, the nurse and the doctor
QUEUE_SCREENS = ("APPOINTMENTS_DESK", "VITALS", "CONSULTATION")


@router.get("/queue")
def queue(date: date, doctor_id: int | None = None, t: int = Depends(opd_right(QUEUE_SCREENS, "view")), db: Session = Depends(get_hms)):
    return controller.queue(date, doctor_id, t, db)


# clinical content, so the desk's right is not enough
@router.get("/visits/{id}")
def visit(id: int, t: int = Depends(opd_right(("VITALS", "CONSULTATION"), "view")), db: Session = Depends(get_hms)):
    return controller.visit(id, t, db)


@router.post("/visits", status_code=201)
def check_in(b: CheckInIn, t: int = Depends(opd_right("APPOINTMENTS_DESK", "add")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.check_in(b, t, db, u)


@router.post("/visits/{id}/cancel")
def cancel(id: int, b: VisitCancelIn, t: int = Depends(opd_right("APPOINTMENTS_DESK", "edit")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.cancel(id, b, t, db, u)
