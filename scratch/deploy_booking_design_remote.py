import os
import posixpath
import sys
from pathlib import Path

import paramiko


HOST = "155.212.216.128"
USER = "root"
PASSWORD = os.environ["KAFE_REMOTE_PASSWORD"]
REMOTE_ROOT = "/opt/Kafe_Saray"
LOCAL_ROOT = Path(__file__).resolve().parents[1]

FILES = [
    "frontend/src/pages/BookingPage.tsx",
    "frontend/src/components/SeatingMap.tsx",
    "frontend/src/index.css",
]


def ensure_remote_dir(sftp: paramiko.SFTPClient, path: str) -> None:
    parts = []
    current = "/"
    for part in path.strip("/").split("/"):
        parts.append(part)
        current = "/" + "/".join(parts)
        try:
            sftp.stat(current)
        except FileNotFoundError:
            sftp.mkdir(current)


def main() -> None:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    if hasattr(sys.stderr, "reconfigure"):
        sys.stderr.reconfigure(encoding="utf-8", errors="replace")

    transport = paramiko.Transport((HOST, 22))
    transport.connect(username=USER, password=PASSWORD)
    sftp = paramiko.SFTPClient.from_transport(transport)
    ssh = paramiko.SSHClient()
    ssh.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    ssh.connect(HOST, username=USER, password=PASSWORD)

    try:
        for relative in FILES:
            local_path = LOCAL_ROOT / relative
            remote_path = posixpath.join(REMOTE_ROOT, *Path(relative).parts)
            ensure_remote_dir(sftp, posixpath.dirname(remote_path))
            sftp.put(str(local_path), remote_path)
            print(f"uploaded {relative}")

        commands = [
            f"cd {REMOTE_ROOT} && docker compose up -d --build frontend",
            "curl -I --max-time 20 http://127.0.0.1/booking",
        ]

        for command in commands:
            print(f"\n$ {command}")
            stdin, stdout, stderr = ssh.exec_command(command)
            exit_code = stdout.channel.recv_exit_status()
            out = stdout.read().decode("utf-8", errors="replace")
            err = stderr.read().decode("utf-8", errors="replace")
            if out.strip():
                print(out.strip())
            if err.strip():
                print(err.strip())
            if exit_code != 0:
                raise SystemExit(exit_code)
    finally:
        sftp.close()
        transport.close()
        ssh.close()


if __name__ == "__main__":
    main()
