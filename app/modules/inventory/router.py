from typing import Literal

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ...shared.database import get_hms
from ...shared.security import CurrentUser, current_user, tenant_id
from . import controller, controller_points, controller_products
from .models import BlockIn, CloseIn, CountIn, ProductIn, ReasonIn, ReceiveIn, ReorderIn, RequisitionIn, SaleRateIn, SendIn, StockIn, StoreIn


product_router = APIRouter(tags=["product masters"])
stock_router = APIRouter(tags=["inventory"])
point_router = APIRouter(tags=["stock points"])


def _simple_routes(path: str, master):
    """Register list / add / edit routes of one name-only master."""
    model = master.model

    def list_(db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
        return master.list_(db, _)

    def add(b: model, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
        return master.add(b, db, u)

    def edit(id: int, b: model, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
        return master.edit(id, b, db, u)

    product_router.add_api_route(path, list_, methods=["GET"], name=f"list {master.table}")
    product_router.add_api_route(path, add, methods=["POST"], status_code=201, name=f"add {master.table}")
    product_router.add_api_route(path + "/{id}", edit, methods=["PUT"], name=f"edit {master.table}")


for path, master in controller_products.SIMPLE.items():
    _simple_routes(path, master)


@product_router.get("/products")
def list_products(db: Session = Depends(get_hms), _: CurrentUser = Depends(current_user)):
    return controller_products.list_products(db, _)


@product_router.post("/products", status_code=201)
def add_product(b: ProductIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_products.add_product(b, db, u)


@product_router.put("/products/{id}")
def edit_product(id: int, b: ProductIn, db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_products.edit_product(id, b, db, u)


@stock_router.get("/stock-in")
def list_stock_in(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.list_stock_in(t, db)


@stock_router.get("/stock-in/{id}")
def get_stock_in(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.get_stock_in(id, t, db)


@stock_router.post("/stock-in", status_code=201)
def add_stock_in(b: StockIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                 u: CurrentUser = Depends(current_user)):
    return controller.add_stock_in(b, t, db, u)


@stock_router.put("/stock-in/{id}")
def edit_stock_in(id: int, b: StockIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                  u: CurrentUser = Depends(current_user)):
    return controller.edit_stock_in(id, b, t, db, u)


@stock_router.delete("/stock-in/{id}")
def delete_stock_in(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.delete_stock_in(id, t, db)


@stock_router.post("/stock-in/{id}/finalize")
def finalize_stock_in(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                      u: CurrentUser = Depends(current_user)):
    """Move the stock: batches, transactions, balances and the status change in one database transaction."""
    return controller.finalize_stock_in(id, t, db, u)


@stock_router.post("/stock-in/{id}/reverse")
def reverse_stock_in(id: int, b: ReasonIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                     u: CurrentUser = Depends(current_user)):
    """Take a finalised entry back out. Possible only while all of its stock is still there."""
    return controller.reverse_stock_in(id, b, t, db, u)


@stock_router.post("/batches/{id}/block")
def block_batch(id: int, b: BlockIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                u: CurrentUser = Depends(current_user)):
    """A blocked batch (recall, quality doubt) cannot be issued anywhere until it is released."""
    return controller.block_batch(id, b, t, db, u)


@stock_router.get("/stock")
def current_stock(store_id: int | None = None, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.current_stock(store_id, t, db)


@stock_router.get("/sale-rates")
def list_sale_rates(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """One row for each batch in stock or already priced, with the rate in force today."""
    return controller.list_sale_rates(t, db)


@stock_router.get("/sale-rates/{product_id}")
def sale_rate_history(product_id: int, batch_id: int | None = None, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller.sale_rate_history(product_id, batch_id, t, db)


@stock_router.post("/sale-rates", status_code=201)
def set_sale_rate(b: SaleRateIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                  u: CurrentUser = Depends(current_user)):
    return controller.set_sale_rate(b, t, db, u)


@point_router.get("/stores")
def list_stores(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_points.list_stores(t, db)


@point_router.post("/stores", status_code=201)
def add_store(b: StoreIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    return controller_points.add_store(b, t, db, u)


@point_router.put("/stores/{id}")
def edit_store(id: int, b: StoreIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
               u: CurrentUser = Depends(current_user)):
    return controller_points.edit_store(id, b, t, db, u)


@point_router.post("/reorder-levels")
def set_reorder(b: ReorderIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_points.set_reorder(b, t, db)


@point_router.get("/stock-alerts")
def alerts(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """Low stock by stock point, and batches expired or expiring within 90 days."""
    return controller_points.alerts(t, db)


@point_router.get("/stock-ledger")
def ledger(product_id: int, store_id: int | None = None, batch_id: int | None = None,
           t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    """Every movement of one product with its document and the balance after it."""
    return controller_points.ledger(product_id, store_id, batch_id, t, db)


@point_router.get("/requisitions")
def list_requisitions(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_points.list_requisitions(t, db)


@point_router.get("/requisitions/{id}")
def get_requisition(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_points.get_requisition(id, t, db)


@point_router.post("/requisitions", status_code=201)
def raise_requisition(b: RequisitionIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                      u: CurrentUser = Depends(current_user)):
    return controller_points.raise_requisition(b, t, db, u)


@point_router.post("/requisitions/{id}/send")
def send(id: int, b: SendIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    """Stock leaves the sender now; it reaches the other side when receipt is confirmed."""
    return controller_points.send(id, b, t, db, u)


@point_router.post("/requisitions/{id}/receive")
def receive(id: int, b: ReceiveIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms),
            u: CurrentUser = Depends(current_user)):
    """The counter confirms what arrived. A shortfall stays on record and does not come into stock."""
    return controller_points.receive(id, b, t, db, u)


@point_router.post("/requisitions/{id}/close")
def close(id: int, b: CloseIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    """Stop waiting: reject or cancel one nothing was sent against, or settle a part-sent one."""
    return controller_points.close(id, b, t, db, u)


@point_router.get("/stock-counts")
def list_counts(t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_points.list_counts(t, db)


@point_router.get("/stock-counts/{id}")
def get_count(id: int, t: int = Depends(tenant_id), db: Session = Depends(get_hms)):
    return controller_points.get_count(id, t, db)


@point_router.post("/stock-counts", status_code=201)
def add_count(b: CountIn, t: int = Depends(tenant_id), db: Session = Depends(get_hms), u: CurrentUser = Depends(current_user)):
    """Save the count sheet. The system quantity is noted now; nothing moves until approval."""
    return controller_points.add_count(b, t, db, u)


@point_router.post("/stock-counts/{id}/{action}")
def decide_count(id: int, action: Literal["approve", "cancel"], t: int = Depends(tenant_id), db: Session = Depends(get_hms),
                 u: CurrentUser = Depends(current_user)):
    """Approval posts the difference found at counting time, so later movements are not undone."""
    return controller_points.decide_count(id, action, t, db, u)
