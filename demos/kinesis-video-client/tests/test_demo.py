import argparse
import io
import json
import contextlib
import io
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from producer import parse_args, producer_environment, run_producer, sanitized_output, validate_args
from metrics import METRICS, query_metrics


class ProducerTests(unittest.TestCase):
    def test_config_file_is_read_and_cli_overrides_it(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "video.mp4"
            path.touch()
            config = Path(tmp) / "config.json"
            config.write_text(json.dumps({"stream_name": "demo", "region": "us-east-1", "video_file": "video.mp4"}))
            args = parse_args(["--config", str(config), "--stream", "override"])
            self.assertEqual(args.stream, "override")
            self.assertEqual(args.region, "us-east-1")
            self.assertEqual(args.duration_seconds, 60)
            self.assertEqual(args.file, path)

    def test_duration_bounds_are_validated(self):
        with tempfile.TemporaryDirectory() as tmp:
            media = Path(tmp) / "video.mp4"
            media.touch()
            args = argparse.Namespace(file=media, stream="demo", region="us-east-1", duration_seconds=3601, stop_grace_seconds=15, sample=media)
            with self.assertRaises(ValueError):
                validate_args(args)

    def test_sensitive_fields_are_redacted(self):
        self.assertEqual(sanitized_output("AWS_SECRET_ACCESS_KEY=secret"), "AWS_SECRET_ACCESS_KEY=[REDACTADO]")

    def test_producer_environment_configures_sdk_plugins_without_mutating_base(self):
        base = {"PATH": "base-path", "AWS_SECRET_ACCESS_KEY": "temporary"}
        result = producer_environment(base, Path("sample.exe"), Path("gst-bin"))
        self.assertIn("GST_PLUGIN_PATH", result)
        self.assertNotIn("GST_PLUGIN_PATH", base)
        self.assertIn("temporary", result["AWS_SECRET_ACCESS_KEY"])

    def test_process_times_out_gracefully_and_masks_child_output(self):
        process = Mock()
        process.communicate.side_effect = [
            subprocess.TimeoutExpired(["sample"], 60, output="AWS_SECRET_ACCESS_KEY=secret\n"),
            ("producer closed\n", None),
        ]
        process.returncode = 0
        process.poll.return_value = 0
        output = io.StringIO()
        with contextlib.redirect_stdout(output):
            result = run_producer(["sample"], {}, 60, 10, popen=lambda *_args, **_kwargs: process)
        self.assertEqual(result, 0)
        self.assertTrue(process.send_signal.called)
        self.assertNotIn("secret", output.getvalue())
        self.assertIn("cierre ordenado", output.getvalue())


class MetricTests(unittest.TestCase):
    def test_queries_use_kinesis_video_namespace_and_stream_dimension(self):
        client = Mock()
        client.get_metric_data.return_value = {"MetricDataResults": []}
        from datetime import datetime, timezone
        now = datetime.now(timezone.utc)
        result = query_metrics(client, "configured-stream", now, now)
        request = client.get_metric_data.call_args.kwargs
        self.assertTrue(all(q["MetricStat"]["Metric"]["Namespace"] == "AWS/KinesisVideo" for q in request["MetricDataQueries"]))
        self.assertTrue(all(q["MetricStat"]["Metric"]["Dimensions"] == [{"Name": "StreamName", "Value": "configured-stream"}] for q in request["MetricDataQueries"]))
        self.assertEqual(set(result), {metric for group in METRICS.values() for metric in group})

    def test_empty_metrics_remain_empty(self):
        client = Mock()
        client.get_metric_data.return_value = {"MetricDataResults": []}
        from datetime import datetime, timezone
        now = datetime.now(timezone.utc)
        result = query_metrics(client, "stream", now, now)
        self.assertEqual(result["PutMedia.IncomingBytes"], [])


if __name__ == "__main__":
    unittest.main()
