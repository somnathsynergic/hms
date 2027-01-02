from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user, tenant_id
from . import controller, controller_rates
from .models import PackageIn, PaymentCategoryIn, RateIn, SchemeIn


scheme_router = APIRouter(tags=["masters"])
rate_router = APIRouter(tags=["packages and rates"])


@scheme_router.get("/payment-categories")
def payment_categories(active_only: bool = False, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.payment_categories(active_only, db, _)


@scheme_router.get("/payment-categories/{id}")
def get_payment_category(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.get_payment_category(id, db, _)


@scheme_router.post("/payment-categories", status_code=201)
def add_payment_category(b: PaymentCategoryIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.add_payment_category(b, db, u)


@scheme_router.put("/payment-categories/{id}")
def edit_payment_category(id: int, b: PaymentCategoryIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.edit_payment_category(id, b, db, u)


@scheme_router.get("/schemes")
def schemes(payment_category_id: int | None = None, active_only: bool = False, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.schemes(payment_category_id, active_only, db, _)


@scheme_router.get("/schemes/{id}")
def get_scheme(id: int, db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller.get_scheme(id, db, _)


@scheme_router.post("/schemes", status_code=201)
def add_scheme(b: SchemeIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.add_scheme(b, db, u)


@scheme_router.put("/schemes/{id}")
def edit_scheme(id: int, b: SchemeIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller.edit_scheme(id, b, db, u)


@rate_router.get("/packages")
def list_packages(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_rates.list_packages(t, db)


@rate_router.get("/packages/{id}")
def get_package(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_rates.get_package(id, t, db)


@rate_router.post("/packages", status_code=201)
def add_package(b: PackageIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_rates.add_package(b, t, db, u)


@rate_router.put("/packages/{id}")
def edit_package(id: int, b: PackageIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_rates.edit_package(id, b, t, db, u)


@rate_router.get("/rates")
def list_rates(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_rates.list_rates(t, db)


@rate_router.get("/rates/{id}")
def get_rate(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_rates.get_rate(id, t, db)


@rate_router.post("/rates", status_code=201)
def add_rate(b: RateIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_rates.add_rate(b, t, db, u)


@rate_router.put("/rates/{id}")
def edit_rate(id: int, b: RateIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_rates.edit_rate(id, b, t, db, u)
