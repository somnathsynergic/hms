from datetime import date
from typing import Literal

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_auth_db, get_hms
from ...shared.security import CurrentUser, current_user, tenant_id
from . import controller, controller_registers, controller_returns
from .models import DamageIn, IssueIn, ReturnIn


issue_router = APIRouter(tags=["issue"])
return_router = APIRouter(tags=["damage and returns"])
register_router = APIRouter(tags=["registers"])


@issue_router.get("/issue-products")
def issue_products(include_expired: bool = False, store_id: int | None = None, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """Medicines and instruments together, each with its batches in stock. Expired ones are left out unless asked for (damage)."""
    return controller.issue_products(include_expired, store_id, t, db)


@issue_router.get("/issues")
def list_issues(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.list_issues(t, db)


@issue_router.get("/issues/{id}")
def get_issue(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.get_issue(id, t, db)


@issue_router.post("/issues", status_code=201)
def add_issue(b: IssueIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
              u: CurrentUser = Depends(current_user), auth: Session = Depends(get_auth_db)):
    """Record the issue and reduce stock in one database transaction: all items or none."""
    return controller.add_issue(b, t, db, u, auth)


@return_router.get("/damages")
def list_damages(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_returns.list_damages(t, db)


@return_router.get("/damages/{id}")
def get_damage(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_returns.get_damage(id, t, db)


@return_router.post("/damages", status_code=201)
def add_damage(b: DamageIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
               u: CurrentUser = Depends(current_user)):
    """Record the damage. Stock leaves only when the entry is approved."""
    return controller_returns.add_damage(b, t, db, u)


@return_router.post("/damages/{id}/{action}")
def decide_damage(id: int, action: Literal["approve", "reject"], t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                  u: CurrentUser = Depends(current_user)):
    return controller_returns.decide_damage(id, action, t, db, u)


@return_router.get("/return-bills")
def return_bills(patient_id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """The patient's issues that still have something left to return."""
    return controller_returns.return_bills(patient_id, t, db)


@return_router.get("/return-bills/{issue_id}")
def return_bill(issue_id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_returns.return_bill(issue_id, t, db)


@return_router.get("/returns")
def list_returns(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_returns.list_returns(t, db)


@return_router.get("/returns/{id}")
def get_return(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_returns.get_return(id, t, db)


@return_router.post("/returns", status_code=201)
def add_return(b: ReturnIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
               u: CurrentUser = Depends(current_user)):
    """Resaleable items go back to the stock point they came from; the others are written off."""
    return controller_returns.add_return(b, t, db, u)


@register_router.get("/registers/controlled")
def controlled(schedule: str = "H1", date_from: date | None = None, date_to: date | None = None,
               t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """Every movement of a Schedule H1, X or narcotic medicine: who prescribed, who received, and the balance held."""
    return controller_registers.controlled(schedule, date_from, date_to, t, db)


@register_router.get("/registers/implants")
def implants(q: str = "", t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """Where each implant went, by serial or batch, for a recall."""
    return controller_registers.implants(q, t, db)
