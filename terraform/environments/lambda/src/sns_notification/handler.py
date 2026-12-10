"""Publishes a compact notification to an existing SNS topic."""

from __future__ import annotations

import json
import os
from typing import Any

import boto3


def handler(event: dict[str, Any], _context: Any) -> dict[str, str]:
    topic_arn = os.environ["SNS_TOPIC_ARN"]
    body = {
        "id": event.get("id"),
        "source": event.get("source"),
        "detail-type": event.get("detail-type"),
        "time": event.get("time"),
    }
    response = boto3.client("sns").publish(TopicArn=topic_arn, Message=json.dumps(body, ensure_ascii=False))
    return {"message_id": response["MessageId"]}
