"""What the inventory module gives to app/main.py."""
from .router import point_router, product_router, stock_router


__all__ = ["point_router", "product_router", "stock_router"]
