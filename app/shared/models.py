"""Pydantic base models used by more than one module."""
from pydantic import BaseModel, ConfigDict


class Trimmed(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)
