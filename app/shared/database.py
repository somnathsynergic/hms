from sqlalchemy import URL, create_engine
from sqlalchemy.orm import sessionmaker

from ..config.settings import settings


def _engine(host: str, port: int, name: str, user: str, password: str, **query):
    """The one place a database connection is built. URL.create keeps a password with @ / : # intact."""
    url = URL.create("postgresql+psycopg2", username=user, password=password, host=host, port=port, database=name, query=query)
    return create_engine(url, pool_pre_ping=True)


_main = (settings.db_host, settings.db_port, settings.db_name, settings.db_user, settings.db_password)
hms_engine = _engine(*_main)
auth_engine = _engine(*_main, options="-csearch_path=usr")   # users, roles, sessions
# only the copy scripts use this; the app itself works entirely on hms_db
_lsm = dict(host=settings.lsm_db_host, name=settings.lsm_db_name, user=settings.lsm_db_user, password=settings.lsm_db_password)
lsm_engine = _engine(port=settings.lsm_db_port, **_lsm) if all(_lsm.values()) else None


def require_lsm_engine():
    """For a script that reads the old database: stop with the names of what is missing."""
    if lsm_engine is None:
        missing = ", ".join(f"LSM_DB_{k.upper()}" for k, v in _lsm.items() if not v)
        raise SystemExit(f"This script needs the old lsm_hms database. Add to .env: {missing}")
    return lsm_engine


HmsSession = sessionmaker(hms_engine, expire_on_commit=False)
AuthSession = sessionmaker(auth_engine, expire_on_commit=False)


def get_hms():
    with HmsSession() as s:
        yield s


def get_auth_db():
    with AuthSession() as s:
        yield s
