from datetime import date

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_auth_db, get_hms
from ...shared.security import CurrentUser, current_user, opd_right
from . import controller, controller_consultation
from .models import CheckInIn, ConsultationIn, NoteIn, VisitCancelIn


router = APIRouter(prefix="/opd", tags=["opd"])

# the live list is read by the desk, the nurse and the doctor
QUEUE_SCREENS = ("APPOINTMENTS_DESK", "VITALS", "CONSULTATION")


@router.get("/queue")
def queue(date: date, doctor_id: int | None = None, t: int = Depends(opd_right(QUEUE_SCREENS, "view")), db: Session = Depends(get_hms)):
    return controller.queue(date, doctor_id, t, db)


# clinical content, so the desk's right is not enough
@router.get("/visits/{id}")
def visit(id: int, t: int = Depends(opd_right(("VITALS", "CONSULTATION"), "view")), db: Session = Depends(get_hms),
          auth: Session = Depends(get_auth_db), u: CurrentUser = Depends(current_user)):
    return controller.visit(id, t, db, auth, u)


# the desk's right, because the desk admits; it gets the diagnosis and nothing else of the consultation
@router.get("/visits/{id}/admission")
def for_admission(id: int, t: int = Depends(opd_right("APPOINTMENTS_DESK", "add")), db: Session = Depends(get_hms)):
    return controller.for_admission(id, t, db)


@router.post("/visits", status_code=201)
def check_in(b: CheckInIn, t: int = Depends(opd_right("APPOINTMENTS_DESK", "add")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.check_in(b, t, db, u)


@router.post("/visits/{id}/cancel")
def cancel(id: int, b: VisitCancelIn, t: int = Depends(opd_right("APPOINTMENTS_DESK", "edit")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.cancel(id, b, t, db, u)


# the controller also checks that the user is the visit's own doctor
@router.post("/visits/{id}/start")
def start(id: int, t: int = Depends(opd_right("CONSULTATION", "add")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_consultation.start(id, t, db, u)


@router.post("/visits/{id}/undo-start")
def undo_start(id: int, t: int = Depends(opd_right("CONSULTATION", "edit")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_consultation.undo_start(id, t, db, u)


@router.put("/visits/{id}/consultation")
def save(id: int, b: ConsultationIn, t: int = Depends(opd_right("CONSULTATION", "edit")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_consultation.save(id, b, t, db, u)


@router.post("/visits/{id}/sign")
def sign(id: int, b: ConsultationIn, t: int = Depends(opd_right("CONSULTATION", "add")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_consultation.sign(id, b, t, db, u)


@router.post("/visits/{id}/addenda", status_code=201)
def add_note(id: int, b: NoteIn, t: int = Depends(opd_right("CONSULTATION", "add")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_consultation.add_note(id, b, t, db, u)
