from sqlalchemy import create_engine
from sqlalchemy.orm import DeclarativeBase, sessionmaker
from app.config import settings

# pre_ping/recycle: the Supabase pooler drops idle connections, so a request after a lull
# would otherwise hit a dead one.
#
# Ten connections at most, always: the database's pooler accepts 15 in all, for this server and Render together,
# and refuses the 16th with an error. The default (5 + 10 more) reached that with 30 people at once (26 Dec 2026).
# With ten, a busy moment waits a few hundredths of a second for a free one instead of failing.
def pool_options(url: str) -> dict:
    if url.startswith("sqlite"):  # the tests
        return {}
    return {"pool_size": 5, "max_overflow": 5, "pool_timeout": 30}


engine = create_engine(settings.database_url, pool_pre_ping=True, pool_recycle=300, **pool_options(settings.database_url))
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


class Base(DeclarativeBase):
    pass


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
