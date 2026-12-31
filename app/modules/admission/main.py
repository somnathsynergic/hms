"""What the admission module gives to app/main.py."""
from .router import router, statement_router, summary_router


__all__ = ["router", "statement_router", "summary_router"]
