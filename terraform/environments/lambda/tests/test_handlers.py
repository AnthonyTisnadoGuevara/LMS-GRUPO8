import importlib.util
import os
import sys
import unittest
from pathlib import Path
from unittest.mock import Mock, patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src" / "s3_object"))
sys.path.insert(0, str(ROOT / "src" / "sns_notification"))
sys.path.insert(0, str(ROOT / "src" / "scheduled_audit"))
sys.path.insert(0, str(ROOT / "src" / "kinesis_metadata"))


def load(module_name: str, file_path: Path):
    spec = importlib.util.spec_from_file_location(module_name, file_path)
    module = importlib.util.module_from_spec(spec)
    assert spec and spec.loader
    spec.loader.exec_module(module)
    return module


class HandlerTests(unittest.TestCase):
    def test_s3_handler_decodes_keys_and_checks_object_metadata(self):
        module = load("s3_handler", ROOT / "src/s3_object/handler.py")
        client = Mock()
        with patch.object(module.boto3, "client", return_value=client):
            result = module.handler({"Records": [{"eventSource": "aws:s3", "s3": {"bucket": {"name": "bucket"}, "object": {"key": "course+material.pdf"}}}]}, None)
        client.head_object.assert_called_once_with(Bucket="bucket", Key="course material.pdf")
        self.assertEqual(result, {"objects_validated": 1})

    def test_sns_handler_publishes_only_compact_event_fields(self):
        module = load("sns_handler", ROOT / "src/sns_notification/handler.py")
        client = Mock()
        client.publish.return_value = {"MessageId": "local-test"}
        with patch.dict(os.environ, {"SNS_TOPIC_ARN": "arn:aws:sns:region:account:topic"}), patch.object(module.boto3, "client", return_value=client):
            result = module.handler({"id": "event", "source": "test", "detail-type": "scheduled", "secret": "must-not-be-sent"}, None)
        self.assertEqual(result, {"message_id": "local-test"})
        self.assertNotIn("must-not-be-sent", client.publish.call_args.kwargs["Message"])

    def test_scheduled_handler_does_not_call_aws(self):
        module = load("scheduled_handler", ROOT / "src/scheduled_audit/handler.py")
        self.assertEqual(module.handler({"id": "local", "source": "test"}, None), {"status": "processed", "event_id": "local", "source": "test"})

    def test_kinesis_handler_returns_stream_metadata(self):
        module = load("kinesis_handler", ROOT / "src/kinesis_metadata/handler.py")
        client = Mock()
        client.describe_stream.return_value = {"StreamInfo": {"StreamName": "configured", "Status": "ACTIVE", "DataRetentionInHours": 24}}
        with patch.dict(os.environ, {"KINESIS_VIDEO_STREAM_NAME": "configured"}), patch.object(module.boto3, "client", return_value=client):
            result = module.handler({}, None)
        client.describe_stream.assert_called_once_with(StreamName="configured")
        self.assertEqual(result["status"], "ACTIVE")
        self.assertNotIn("video", result)


if __name__ == "__main__":
    unittest.main()
