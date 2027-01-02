from typing import Literal

from pydantic import Field

from ...config import constants
from ...shared.models import Trimmed


class TestIn(Trimmed):
    name: str = Field(min_length=2, max_length=200)
    test_type: Literal[constants.TEST_TYPES]
    is_active: bool = True


class TestOrderIn(Trimmed):
    test_id: int


class TestCancelIn(Trimmed):
    reason: str = Field(min_length=2, max_length=300)
