import os
import posixpath
import sys
from pathlib import Path

import paramiko


HOST = "155.212.216.128"
USER = "root"
PASSWORD = os.environ["KAFE_REMOTE_PASSWORD"]
REMOTE_ROOT = "/opt/Kafe_Saray"
LOCAL_SQL = Path(__file__).resolve().parent / "kafe_saray_clean.sql"
REMOTE_SQL = f"{REMOTE_ROOT}/kafe_saray_clean.sql"


def run(ssh: paramiko.SSHClient, command: str) -> None:
    print(f"$ {command}")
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
        sftp.put(str(LOCAL_SQL), REMOTE_SQL)
        print(f"uploaded {LOCAL_SQL.name}")

        run(ssh, f"cd {REMOTE_ROOT} && docker compose stop frontend backend")
        run(ssh, f"docker exec kafe_saray-db-1 psql -U postgres -tc \"SELECT 1 FROM pg_database WHERE datname='kafe';\" | grep -q 1 || docker exec kafe_saray-db-1 psql -U postgres -c \"CREATE DATABASE kafe;\"")
        run(ssh, f"docker exec -i kafe_saray-db-1 psql -U postgres -d kafe < {REMOTE_SQL}")
        run(ssh, f"cd {REMOTE_ROOT} && docker compose up -d")
        run(ssh, "curl -I --max-time 20 http://127.0.0.1:8000/docs")
        run(ssh, "curl -I --max-time 20 http://127.0.0.1/booking")
    finally:
        sftp.close()
        transport.close()
        ssh.close()


if __name__ == "__main__":
    main()
