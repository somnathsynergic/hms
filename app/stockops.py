"""One way in and out of stock: every change of a balance goes through move() and leaves a ledger row."""
from fastapi import HTTPException
from sqlalchemy import text
from sqlalchemy.orm import Session

from .routers.masters import one


def default_store(db: Session, t: int) -> int:
    found = one(db, "SELECT id FROM md_store WHERE tenant_id=:t AND is_default", t=t)
    if found:
        return found["id"]
    return one(db, """INSERT INTO md_store(tenant_id,name,store_type,is_default) VALUES (:t,'Main store','Main store',TRUE)
        RETURNING id""", t=t)["id"]


def use_store(db: Session, t: int, store_id: int | None) -> int:
    """The chosen stock point of this hospital; the main store when none is chosen."""
    if not store_id:
        return default_store(db, t)
    if not one(db, "SELECT 1 x FROM md_store WHERE id=:i AND tenant_id=:t AND is_active", i=store_id, t=t):
        raise HTTPException(400, "Select an active stock point of this hospital")
    return store_id


def move(db: Session, t: int, store_id: int, product_id: int, batch_id: int | None, delta: float, txn_type: str, user: str,
         short: str = "Not enough stock in this batch", **ref):
    """Add to (or take from) a balance. Stock never goes below zero; `ref` names the document."""
    key = dict(t=t, s=store_id, p=product_id, b=batch_id, q=delta)
    if delta < 0:
        # check and deduction in one statement, so two users cannot take the same stock
        if not one(db, """UPDATE td_stock SET quantity=quantity+:q, updated_at=now()
                WHERE store_id=:s AND product_id=:p AND batch_id IS NOT DISTINCT FROM :b AND quantity+:q>=0 RETURNING id""", **key):
            raise HTTPException(400, short)
    else:
        db.execute(text("""INSERT INTO td_stock(tenant_id,store_id,product_id,batch_id,quantity) VALUES (:t,:s,:p,:b,:q)
            ON CONFLICT (store_id,product_id,batch_id) DO UPDATE SET quantity=td_stock.quantity+excluded.quantity, updated_at=now()"""), key)
    cols = "".join(f",{c}" for c in ref)
    db.execute(text(f"""INSERT INTO td_stock_txn(tenant_id,store_id,txn_type,product_id,batch_id,quantity,delta,created_by{cols})
        VALUES (:t,:s,:ty,:p,:b,:qty,:q,:u{"".join(f",:{c}" for c in ref)})"""),
               dict(key, ty=txn_type, qty=abs(delta), u=user, **ref))
