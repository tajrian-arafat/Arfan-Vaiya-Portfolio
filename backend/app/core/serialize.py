from datetime import datetime
from typing import Any


def row_to_dict(row: Any) -> dict[str, Any]:
    if row is None:
        return {}
    data: dict[str, Any] = {}
    for key, value in row.__dict__.items():
        if key.startswith("_"):
            continue
        if isinstance(value, datetime):
            data[key] = value.isoformat()
        else:
            data[key] = value
    return data
