from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user, opd_right
from . import controller
from .models import VitalsCancelIn, VitalsIn


router = APIRouter(tags=["opd"])


@router.post("/opd/visits/{id}/vitals", status_code=201)
def record(id: int, b: VitalsIn, t: int = Depends(opd_right("VITALS", "add")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.record(id, b, t, db, u)


# cancelling a wrong entry needs "add": the rights table gives no role "edit" on vitals
@router.post("/vitals/{id}/cancel")
def cancel(id: int, b: VitalsCancelIn, t: int = Depends(opd_right("VITALS", "add")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.cancel(id, b, t, db, u)
