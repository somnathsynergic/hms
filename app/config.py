from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")
    hms_database_url: str
    auth_database_url: str      # hms_db with search_path=usr: users, roles, sessions
    lsm_database_url: str | None = None   # lsm_hms: only for the one-off copy scripts, not used by the app
    cookie_secure: bool = False
    idle_minutes: int = 30
    absolute_hours: int = 12
    cors_origins: str = "http://localhost:3000"


settings = Settings()
