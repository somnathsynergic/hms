"""Values from .env that differ between servers."""
from pydantic import ValidationError
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")
    db_host: str
    db_port: int = 5432
    db_name: str
    db_user: str
    db_password: str
    # the old lsm_hms database: only for the one-off copy scripts, so the app starts without these
    lsm_db_host: str | None = None
    lsm_db_port: int = 5432
    lsm_db_name: str | None = None
    lsm_db_user: str | None = None
    lsm_db_password: str | None = None
    cookie_secure: bool = False
    idle_minutes: int = 30
    absolute_hours: int = 12
    cors_origins: str = "http://localhost:3000"


def _load() -> Settings:
    try:
        return Settings()
    except ValidationError as e:
        # name the settings only: pydantic's own message would print the values, passwords included
        names = ", ".join(str(x["loc"][0]).upper() for x in e.errors())
        raise RuntimeError(f"Missing or invalid settings in .env: {names}") from None


settings = _load()
