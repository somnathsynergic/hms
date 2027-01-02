from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user, opd_right
from . import controller
from .models import TestCancelIn, TestIn, TestOrderIn


router = APIRouter(tags=["opd"])


@router.get("/tests")
def list_tests(t: int = Depends(opd_right("TEST_LIST", "view")), db: Session = Depends(get_hms)):
    return controller.list_tests(t, db)


@router.post("/tests", status_code=201)
def add_test(b: TestIn, t: int = Depends(opd_right("TEST_LIST", "add")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.add_test(b, t, db, u)


@router.put("/tests/{id}")
def edit_test(id: int, b: TestIn, t: int = Depends(opd_right("TEST_LIST", "edit")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.edit_test(id, b, t, db, u)


# the controller also checks that the user is the visit's own doctor
@router.post("/opd/visits/{id}/test-orders", status_code=201)
def order(id: int, b: TestOrderIn, t: int = Depends(opd_right("TEST_ORDERS", "add")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.order(id, b, t, db, u)


@router.post("/test-orders/{id}/cancel")
def cancel(id: int, b: TestCancelIn, t: int = Depends(opd_right("TEST_ORDERS", "edit")), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.cancel(id, b, t, db, u)
