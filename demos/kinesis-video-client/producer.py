"""Transmite un archivo local usando el sample oficial kvssink del SDK C++."""

from __future__ import annotations

import argparse
import json
import os
import re
import signal
import subprocess
import sys
import time
from pathlib import Path
from typing import Callable, Sequence

import boto3
from botocore.exceptions import BotoCoreError, ClientError


DEFAULT_SAMPLE = (
    Path(__file__).resolve().parent
    / "vendor"
    / "amazon-kinesis-video-streams-producer-sdk-cpp"
    / "build"
    / "kvssink_gstreamer_sample.exe"
)
_SENSITIVE_LINE = re.compile(
    r"(?i)(access.?key.?id|secret.?access.?key|session.?token|authorization)\s*[:=]\s*[^\s,;]+"
)


def parse_args(argv: Sequence[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", type=Path, help="JSON de configuración de ejemplo o propio")
    parser.add_argument("--file", type=Path, help="Archivo de video local")
    parser.add_argument("--stream", help="Nombre exacto del stream existente")
    parser.add_argument("--region", help="Región donde reside el stream")
    parser.add_argument("--profile", help="Perfil AWS opcional; por defecto se usa la cadena AWS estándar")
    parser.add_argument("--duration-seconds", type=int)
    parser.add_argument("--sample", type=Path, default=DEFAULT_SAMPLE)
    parser.add_argument("--gstreamer-bin", type=Path, default=Path(r"C:\gstreamer\1.0\msvc_x86_64\bin"))
    parser.add_argument("--stop-grace-seconds", type=int, default=15)
    args = parser.parse_args(argv)
    config: dict[str, object] = {}
    if args.config:
        try:
            config = json.loads(args.config.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as exc:
            parser.error(f"No se pudo leer la configuración JSON: {exc}")
        if not isinstance(config, dict):
            parser.error("La configuración debe ser un objeto JSON")
    config_file = Path(str(config["video_file"])) if config.get("video_file") else None
    if config_file and not config_file.is_absolute() and args.config:
        config_file = args.config.resolve().parent / config_file
    args.file = args.file or config_file
    args.stream = args.stream or config.get("stream_name")
    args.region = args.region or config.get("region")
    args.profile = args.profile or config.get("profile")
    if args.duration_seconds is None:
        args.duration_seconds = config.get("duration_seconds") or 60
    if not args.file or not args.stream or not args.region:
        parser.error("Indique --file, --stream y --region o complételos en --config")
    args.file = Path(args.file)
    args.stream = str(args.stream)
    args.region = str(args.region)
    args.profile = str(args.profile) if args.profile else None
    args.duration_seconds = int(args.duration_seconds)
    return args


def validate_args(args: argparse.Namespace) -> None:
    if not args.file.is_file():
        raise ValueError(f"No existe el archivo de video: {args.file}")
    if not args.stream.strip():
        raise ValueError("El nombre del stream es obligatorio")
    if not args.region.strip():
        raise ValueError("La región es obligatoria")
    if not 1 <= args.duration_seconds <= 3600:
        raise ValueError("La duración debe estar entre 1 y 3600 segundos")
    if args.stop_grace_seconds < 1:
        raise ValueError("stop-grace-seconds debe ser mayor que cero")
    if not args.gstreamer_bin.is_dir():
        raise ValueError(f"No se encontró la carpeta bin de GStreamer: {args.gstreamer_bin}")
    if not args.sample.is_file():
        raise ValueError(
            f"No se encontró el ejecutable oficial {args.sample}; ejecute install-windows.ps1"
        )


def aws_environment(region: str, profile: str | None) -> dict[str, str]:
    """Convierte la identidad del perfil/cadena SDK a credenciales efímeras del proceso hijo."""
    session = boto3.Session(profile_name=profile, region_name=region)
    credentials = session.get_credentials()
    if credentials is None:
        raise RuntimeError("No se encontraron credenciales en el perfil o cadena AWS configurados")
    frozen = credentials.get_frozen_credentials()
    environment = os.environ.copy()
    environment.update(
        {
            "AWS_ACCESS_KEY_ID": frozen.access_key,
            "AWS_SECRET_ACCESS_KEY": frozen.secret_key,
            "AWS_DEFAULT_REGION": region,
            "AWS_REGION": region,
        }
    )
    if frozen.token:
        environment["AWS_SESSION_TOKEN"] = frozen.token
    else:
        environment.pop("AWS_SESSION_TOKEN", None)
    return environment


def preflight_stream(region: str, stream_name: str, profile: str | None) -> None:
    client = boto3.Session(profile_name=profile, region_name=region).client("kinesisvideo")
    response = client.describe_stream(StreamName=stream_name)
    description = response.get("StreamInfo", {})
    if description.get("StreamName") != stream_name:
        raise RuntimeError("La respuesta de AWS no corresponde al stream solicitado")
    if description.get("Status") != "ACTIVE":
        raise RuntimeError(f"El stream existe, pero su estado es {description.get('Status', 'desconocido')}")


def producer_environment(base: dict[str, str], sample: Path, gstreamer_bin: Path) -> dict[str, str]:
    environment = base.copy()
    environment["GST_PLUGIN_PATH"] = str(sample.resolve().parent)
    environment["PATH"] = os.pathsep.join(
        [str(sample.resolve().parent), str(gstreamer_bin.resolve()), environment.get("PATH", "")]
    )
    return environment


def sanitized_output(line: str) -> str:
    return _SENSITIVE_LINE.sub(lambda match: f"{match.group(1)}=[REDACTADO]", line.rstrip())


def run_producer(
    command: Sequence[str],
    environment: dict[str, str],
    duration_seconds: int,
    grace_seconds: int,
    popen: Callable[..., subprocess.Popen[str]] = subprocess.Popen,
) -> int:
    creation_flags = subprocess.CREATE_NEW_PROCESS_GROUP if os.name == "nt" else 0
    print(f"Transmisión iniciada; duración máxima solicitada: {duration_seconds} s")
    deadline = time.monotonic() + duration_seconds
    process = None
    try:
        while time.monotonic() < deadline:
            process = popen(
                list(command),
                env=environment,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                errors="replace",
                creationflags=creation_flags,
            )
            try:
                stdout, _ = process.communicate(timeout=max(0.1, deadline - time.monotonic()))
                timed_out = False
            except subprocess.TimeoutExpired as timeout:
                stdout = timeout.output or ""
                timed_out = True
            if isinstance(stdout, bytes):
                stdout = stdout.decode("utf-8", errors="replace")
            if stdout:
                for line in stdout.splitlines():
                    print(sanitized_output(line))
            if timed_out:
                print("Tiempo máximo alcanzado; solicitando cierre ordenado del productor")
                try:
                    if os.name == "nt":
                        process.send_signal(signal.CTRL_BREAK_EVENT)
                    else:
                        process.send_signal(signal.SIGINT)
                except (OSError, ValueError):
                    process.terminate()
                try:
                    tail, _ = process.communicate(timeout=grace_seconds)
                    if tail:
                        if isinstance(tail, bytes):
                            tail = tail.decode("utf-8", errors="replace")
                        for line in tail.splitlines():
                            print(sanitized_output(line))
                except subprocess.TimeoutExpired:
                    print("El productor no cerró dentro del margen; finalizando el proceso")
                    process.kill()
                    process.wait()
                break
            code = int(process.returncode or 0)
            if code != 0:
                print(f"El productor finalizó con código {code}", file=sys.stderr)
                return code
            if time.monotonic() < deadline:
                print("Archivo transmitido; se repetirá para completar el intervalo solicitado")
        print("Productor finalizado correctamente")
        return int(process.returncode or 0) if process is not None and process.returncode not in (None, 0, -signal.SIGINT) else 0
    finally:
        if process is not None and process.poll() is None:
            process.kill()
            process.wait()
        if process is not None and process.stdout:
            process.stdout.close()


def main(argv: Sequence[str] | None = None) -> int:
    try:
        args = parse_args(argv)
        validate_args(args)
        preflight_stream(args.region, args.stream, args.profile)
        command = [str(args.sample.resolve()), args.stream, str(args.file.resolve())]
        return run_producer(
            command,
            producer_environment(aws_environment(args.region, args.profile), args.sample, args.gstreamer_bin),
            args.duration_seconds,
            args.stop_grace_seconds,
        )
    except (ValueError, RuntimeError, BotoCoreError, ClientError, OSError) as exc:
        print(f"Error de transmisión: {exc}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
