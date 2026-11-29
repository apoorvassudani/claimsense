"""Small, idempotent schema updates applied at startup (create_all only creates missing tables).

Keeps an existing database (for example the live one) working after new columns are added, without a reseed.
Alembic would replace this in a larger project.
"""
from sqlalchemy import inspect, text
from sqlalchemy.engine import Engine

from .config import settings
from .observability import log_event

DEMO_ROLES = {"intake01": "intake", "reviewer01": "reviewer", "admin01": "admin"}


def demo_email(username: str) -> str:
    """Demo accounts get plus-addresses of DEMO_EMAIL_BASE so all their mail reaches one inbox."""
    base = settings.demo_email_base.strip().lower()
    tag = DEMO_ROLES.get(username, username)
    if "@" in base:
        local, domain = base.split("@", 1)
        return f"{local}+{tag}@{domain}"
    return f"{tag}@claimsense.local"


def apply(engine: Engine) -> None:
    cols = {c["name"] for c in inspect(engine).get_columns("users")}
    with engine.begin() as conn:
        if "email" not in cols:
            conn.execute(text("ALTER TABLE users ADD COLUMN email VARCHAR(200)"))
            log_event("migration", change="users.email added")
        if "must_change_password" not in cols:
            conn.execute(text("ALTER TABLE users ADD COLUMN must_change_password BOOLEAN DEFAULT FALSE"))
            conn.execute(text("UPDATE users SET must_change_password = FALSE WHERE must_change_password IS NULL"))
            log_event("migration", change="users.must_change_password added")
        # Demo accounts without an email (created before this version) get their plus-address.
        for username in DEMO_ROLES:
            conn.execute(text("UPDATE users SET email = :e WHERE username = :u AND "
                              "(email IS NULL OR email LIKE '%@claimsense.local')"),
                         {"e": demo_email(username), "u": username})
        conn.execute(text("CREATE UNIQUE INDEX IF NOT EXISTS ux_users_email ON users (email)"))
    insp = inspect(engine)
    if "claims" in insp.get_table_names() and \
            "rule_set_version" not in {c["name"] for c in insp.get_columns("claims")}:
        with engine.begin() as conn:
            conn.execute(text("ALTER TABLE claims ADD COLUMN rule_set_version INTEGER"))
        log_event("migration", change="claims.rule_set_version added")
    if "documents" in insp.get_table_names() and \
            "type_source" not in {c["name"] for c in insp.get_columns("documents")}:
        with engine.begin() as conn:
            conn.execute(text("ALTER TABLE documents ADD COLUMN type_source VARCHAR(10)"))
        log_event("migration", change="documents.type_source added")
