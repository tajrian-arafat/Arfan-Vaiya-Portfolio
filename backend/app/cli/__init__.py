"""CLI utilities for portfolio backend."""

from __future__ import annotations

import sys

from app.core.database import SessionLocal, init_db
from app.cli.seed import clear_demo_content, reseed_demo_content


def main() -> None:
    if len(sys.argv) < 2:
        print("Usage: python -m app.cli [reseed|clear_demo]")
        raise SystemExit(1)

    command = sys.argv[1]
    init_db()
    db = SessionLocal()
    try:
        if command == "reseed":
            reseed_demo_content(db)
            print("Demo content reseeded.")
        elif command == "clear_demo":
            clear_demo_content(db)
            print("Demo content cleared.")
        else:
            print(f"Unknown command: {command}")
            raise SystemExit(1)
    finally:
        db.close()


if __name__ == "__main__":
    main()
