"""Confirms scheduled invocation without changing AWS resources."""

from __future__ import annotations

from typing import Any


def handler(event: dict[str, Any], _context: Any) -> dict[str, Any]:
    return {"status": "processed", "event_id": event.get("id"), "source": event.get("source")}
