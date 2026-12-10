"""Consulta métricas Kinesis Video Streams y, opcionalmente, presencia de fragmentos."""

from __future__ import annotations

import argparse
import time
from datetime import datetime, timedelta, timezone
from typing import Any, Sequence

import boto3
from botocore.exceptions import BotoCoreError, ClientError


METRICS = {
    "transmision": {
        "IncomingBytes": ("Sum", "bytes"),
        "IncomingFrames": ("Sum", "frames"),
        "PutMedia.IncomingBytes": ("Sum", "bytes"),
        "PutMedia.IncomingFrames": ("Sum", "frames"),
    },
    "errores": {
        "ConnectionErrors": ("Sum", "errores"),
        "PutMedia.ConnectionErrors": ("Sum", "errores"),
        "PutMedia.ErrorAckCount": ("Sum", "acks"),
    },
    "ingesta": {
        "PutMedia.FragmentIngestionLatency": ("Average", "ms promedio"),
        "PutMedia.Success": ("Average", "promedio de fragmentos exitosos"),
    },
}


def query_metrics(
    cloudwatch: Any,
    stream_name: str,
    start: datetime,
    end: datetime,
    period_seconds: int = 60,
) -> dict[str, list[float]]:
    queries = []
    names = []
    for group in METRICS.values():
        for metric_name, (statistic, _) in group.items():
            query_id = f"m{len(queries)}"
            names.append((query_id, metric_name))
            queries.append(
                {
                    "Id": query_id,
                    "MetricStat": {
                        "Metric": {
                            "Namespace": "AWS/KinesisVideo",
                            "MetricName": metric_name,
                            "Dimensions": [{"Name": "StreamName", "Value": stream_name}],
                        },
                        "Period": period_seconds,
                        "Stat": statistic,
                    },
                    "ReturnData": True,
                }
            )
    response = cloudwatch.get_metric_data(
        MetricDataQueries=queries,
        StartTime=start,
        EndTime=end,
        ScanBy="TimestampAscending",
    )
    values = {metric_name: [] for _, metric_name in names}
    for result in response.get("MetricDataResults", []):
        metric_name = dict(names).get(result.get("Id"))
        if metric_name:
            values[metric_name] = result.get("Values", [])
    return values


def list_fragments(session: Any, stream_name: str, start: datetime, end: datetime) -> int:
    control = session.client("kinesisvideo")
    endpoint = control.get_data_endpoint(StreamName=stream_name, APIName="LIST_FRAGMENTS")["DataEndpoint"]
    archive = session.client("kinesis-video-archived-media", endpoint_url=endpoint)
    response = archive.list_fragments(
        StreamName=stream_name,
        FragmentSelector={
            "FragmentSelectorType": "SERVER_TIMESTAMP",
            "TimestampRange": {"StartTimestamp": start, "EndTimestamp": end},
        },
        MaxResults=1000,
    )
    return len(response.get("Fragments", []))


def parse_args(argv: Sequence[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--stream", required=True)
    parser.add_argument("--region", required=True)
    parser.add_argument("--profile")
    parser.add_argument("--minutes", type=int, default=10)
    parser.add_argument("--wait-seconds", type=int, default=0)
    parser.add_argument("--check-fragments", action="store_true")
    return parser.parse_args(argv)


def main(argv: Sequence[str] | None = None) -> int:
    args = parse_args(argv)
    if args.minutes < 1 or args.minutes > 1440 or args.wait_seconds < 0:
        print("minutes debe estar entre 1 y 1440 y wait-seconds no puede ser negativo")
        return 2
    if args.wait_seconds:
        time.sleep(args.wait_seconds)
    end = datetime.now(timezone.utc)
    start = end - timedelta(minutes=args.minutes)
    try:
        session = boto3.Session(profile_name=args.profile, region_name=args.region)
        metrics = query_metrics(session.client("cloudwatch", region_name=args.region), args.stream, start, end)
        for heading, group in METRICS.items():
            print(f"\n{heading.capitalize()}")
            for metric_name, (_, unit) in group.items():
                points = metrics.get(metric_name, [])
                if points:
                    total = sum(points) if unit in {"bytes", "frames", "errores", "acks"} else points[-1]
                    print(f"  {metric_name}: {total:g} {unit} ({len(points)} períodos)")
                else:
                    print(f"  {metric_name}: sin datos disponibles")
        incoming = metrics.get("PutMedia.IncomingBytes", [])
        if incoming and sum(incoming) > 0:
            print("\nVerificación: CloudWatch registra bytes recibidos por PutMedia.")
        else:
            print("\nVerificación: no se confirmó recepción de bytes en el intervalo consultado.")
        if args.check_fragments:
            count = list_fragments(session, args.stream, start, end)
            print(f"Fragmentos listados en el intervalo: {count}")
            print("La presencia de fragmentos no equivale a validar su reproducción.")
        return 0
    except (BotoCoreError, ClientError, KeyError, ValueError) as exc:
        print(f"Error al consultar métricas: {exc}")
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
