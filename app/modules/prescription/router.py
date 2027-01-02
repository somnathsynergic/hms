from datetime import date

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user, opd_right
from . import controller, controller_pharmacy
from .models import CheckIn, ItemIn, StopIn


router = APIRouter(tags=["opd"])


@router.get("/opd/prescriptions")
def for_pharmacy(date: date, t: int = Depends(opd_right("OPD_ISSUE", "view")), db: Session = Depends(get_hms)):
    return controller_pharmacy.signed_on(date, t, db)


@router.get("/opd/prescriptions/{visit_id}")
def one_for_pharmacy(visit_id: int, t: int = Depends(opd_right("OPD_ISSUE", "view")), db: Session = Depends(get_hms)):
    return controller_pharmacy.one_signed(visit_id, t, db)


# the controller also checks that the user is the visit's own doctor
@router.post("/opd/visits/{id}/prescription-check")
def check(id: int, b: CheckIn, t: int = Depends(opd_right("PRESCRIPTION", "add")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.check(id, b, t, db, u)


@router.post("/opd/visits/{id}/prescription-items", status_code=201)
def add(id: int, b: ItemIn, t: int = Depends(opd_right("PRESCRIPTION", "add")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.add(id, b, t, db, u)


@router.put("/prescription-items/{id}")
def edit(id: int, b: ItemIn, t: int = Depends(opd_right("PRESCRIPTION", "edit")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.edit(id, b, t, db, u)


@router.delete("/prescription-items/{id}")
def remove(id: int, t: int = Depends(opd_right("PRESCRIPTION", "edit")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.remove(id, t, db, u)


@router.post("/prescription-items/{id}/stop")
def stop(id: int, b: StopIn, t: int = Depends(opd_right("PRESCRIPTION", "edit")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.stop(id, b, t, db, u)
