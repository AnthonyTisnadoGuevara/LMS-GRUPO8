"""Reads metadata of a configured Kinesis Video stream; it does not read media."""

from __future__ import annotations

import os
from typing import Any

import boto3


def handler(_event: dict[str, Any], _context: Any) -> dict[str, Any]:
    name = os.environ["KINESIS_VIDEO_STREAM_NAME"]
    response = boto3.client("kinesisvideo").describe_stream(StreamName=name)
    info = response["StreamInfo"]
    return {
        "stream_name": info.get("StreamName"),
        "status": info.get("Status"),
        "retention_hours": info.get("DataRetentionInHours"),
        "creation_time": info.get("CreationTime").isoformat() if info.get("CreationTime") else None,
    }
