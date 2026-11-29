"""Check that email works from this machine (laptop or VM) before relying on it.

Usage:  python -m app.email_test you@example.com
"""
import sys

from .config import settings
from .services import mailer


def main() -> None:
    if len(sys.argv) < 2:
        sys.exit("Usage: python -m app.email_test you@example.com")
    if not settings.email_enabled:
        sys.exit("SMTP_USERNAME / SMTP_PASSWORD are not set in backend/.env.")
    print(f"Sending a test email from {settings.smtp_username} via {settings.smtp_host}:{settings.smtp_port} ...")
    ok = mailer.send(sys.argv[1], "ClaimSense test email", "If you can read this, ClaimSense can send email.",
                     mailer.wrap_html("Email works", "<p>If you can read this, ClaimSense can send email.</p>"),
                     kind="TEST")
    print("Sent. Check the inbox (and spam)." if ok else
          "Failed. Common causes: wrong App Password (smtp_auth), or the network blocks port 587.")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
