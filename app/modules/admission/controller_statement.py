"""Patient consumption statement (PHA-7)."""
from sqlalchemy.orm import Session

from ...shared.db_helpers import one, rows
from .controller import _get


def consumption(db, admission_id: int) -> list[dict]:
    """Issues less returns at sale price. An opened item that came back is still charged."""
    return rows(db, """SELECT i.issue_no, i.issue_date, p.name AS product_name, p.product_type, u.name AS unit_name, b.batch_no,
          x.quantity AS issued, COALESCE(r.returned,0) AS returned, x.quantity - COALESCE(r.credited,0) AS charged,
          x.sale_rate, x.discount_percent, x.gst_rate,
          round(x.net_amount * (x.quantity - COALESCE(r.credited,0)) / x.quantity, 2) AS amount
        FROM td_issue i JOIN td_issue_item x ON x.issue_id=i.id JOIN md_product p ON p.id=x.product_id
        LEFT JOIN md_unit u ON u.id=p.unit_id LEFT JOIN td_batch b ON b.id=x.batch_id
        LEFT JOIN (SELECT issue_item_id, sum(quantity) AS returned,
              sum(quantity) FILTER (WHERE condition<>'Opened or unsealed') AS credited
            FROM td_return_item GROUP BY 1) r ON r.issue_item_id=x.id
        WHERE i.admission_id=:a ORDER BY i.id, x.id""", a=admission_id)


def statement(id: int, t: int, db: Session):
    a = _get(db, id, t)
    items = consumption(db, id)
    return dict(admission=a, items=items,
                hospital=one(db, "SELECT name, address, phone, email FROM md_tenant WHERE id=:t", t=t),
                total=round(sum(float(x["amount"] or 0) for x in items), 2),
                unpriced=sum(1 for x in items if x["amount"] is None and float(x["charged"]) > 0))
