from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user, tenant_id
from . import controller
from .models import DesignationIn, EmployeeIn, StaffCategoryIn


staff_category_router = APIRouter(tags=["masters"])
router = APIRouter(tags=["hrms"])


@staff_category_router.get("/staff-categories")
def staff_categories(active_only: bool = False, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.staff_categories(active_only, db, _)


@staff_category_router.get("/staff-categories/{id}")
def get_staff_category(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.get_staff_category(id, db, _)


@staff_category_router.post("/staff-categories", status_code=201)
def add_staff_category(b: StaffCategoryIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.add_staff_category(b, db, u)


@staff_category_router.put("/staff-categories/{id}")
def edit_staff_category(id: int, b: StaffCategoryIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.edit_staff_category(id, b, db, u)


@router.get("/designations")
def designations(staff_category_id: int | None = None, active_only: bool = False, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.designations(staff_category_id, active_only, db, _)


@router.get("/designations/{id}")
def get_designation(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.get_designation(id, db, _)


@router.post("/designations", status_code=201)
def add_designation(b: DesignationIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.add_designation(b, db, u)


@router.put("/designations/{id}")
def edit_designation(id: int, b: DesignationIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.edit_designation(id, b, db, u)


@router.get("/employees")
def employees(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.employees(t, db)


@router.get("/employees/logins")
def logins(db: Session = Depends(get_hms), _: int = Depends(tenant_id)):
    return controller.logins(db)


@router.get("/employees/{id}")
def get_employee(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.get_employee(id, t, db)


@router.post("/employees", status_code=201)
def add_employee(b: EmployeeIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.add_employee(b, t, db, u)


@router.put("/employees/{id}")
def edit_employee(id: int, b: EmployeeIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.edit_employee(id, b, t, db, u)
