from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from .config import settings

hms_engine = create_engine(settings.hms_database_url, pool_pre_ping=True)
auth_engine = create_engine(settings.auth_database_url, pool_pre_ping=True)
# only the copy scripts use this; the app itself works entirely on hms_db
lsm_engine = create_engine(settings.lsm_database_url, pool_pre_ping=True) if settings.lsm_database_url else None
HmsSession = sessionmaker(hms_engine, expire_on_commit=False)
AuthSession = sessionmaker(auth_engine, expire_on_commit=False)


def get_hms():
    with HmsSession() as s:
        yield s


def get_auth_db():
    with AuthSession() as s:
        yield s
