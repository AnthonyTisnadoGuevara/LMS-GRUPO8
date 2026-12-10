"""Validates S3 object metadata from a configured S3 notification."""

from __future__ import annotations

import urllib.parse
from typing import Any

import boto3


def handler(event: dict[str, Any], _context: Any) -> dict[str, Any]:
    client = boto3.client("s3")
    records = event.get("Records", [])
    processed = 0
    for record in records:
        if record.get("eventSource") != "aws:s3":
            continue
        bucket = record["s3"]["bucket"]["name"]
        key = urllib.parse.unquote_plus(record["s3"]["object"]["key"])
        client.head_object(Bucket=bucket, Key=key)
        processed += 1
    return {"objects_validated": processed}
