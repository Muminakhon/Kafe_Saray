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
    "backend/app/import_menu.py",
]


def ensure_remote_dir(sftp: paramiko.SFTPClient, path: str) -> None:
    current = "/"
    for part in path.strip("/").split("/"):
        current = posixpath.join(current, part)
        try:
            sftp.stat(current)
        except FileNotFoundError:
            sftp.mkdir(current)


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
        for relative in FILES:
            local_path = LOCAL_ROOT / relative
            remote_path = posixpath.join(REMOTE_ROOT, *Path(relative).parts)
            ensure_remote_dir(sftp, posixpath.dirname(remote_path))
            sftp.put(str(local_path), remote_path)
            print(f"uploaded {relative}")

        run(
            ssh,
            """docker exec kafe_saray-db-1 psql -U postgres -d kafe -c "
ALTER TABLE categories ADD COLUMN IF NOT EXISTS display_order integer DEFAULT 0;
UPDATE categories SET display_order = COALESCE(display_order, sort_order, 0);
ALTER TABLE dishes ADD COLUMN IF NOT EXISTS price numeric(10,2);
ALTER TABLE dishes ADD COLUMN IF NOT EXISTS is_available boolean DEFAULT true;
UPDATE dishes d
SET price = dp.price
FROM (
    SELECT DISTINCT ON (dish_id) dish_id, price
    FROM dish_portions
    ORDER BY dish_id, id
) dp
WHERE d.id = dp.dish_id AND (d.price IS NULL OR d.price = 0);
UPDATE dishes SET is_available = COALESCE(is_active, true) WHERE is_available IS DISTINCT FROM COALESCE(is_active, true);
" """
        )
        run(ssh, "docker exec kafe_saray-backend-1 sh -lc 'cd /app && python -m app.import_menu'")
        run(ssh, "cd /opt/Kafe_Saray && docker compose restart backend")
        run(ssh, "curl -s --max-time 20 http://127.0.0.1:8000/api/dishes/?size=3&in_stock=true")
        run(ssh, "curl -I --max-time 20 http://127.0.0.1/menu")
    finally:
        sftp.close()
        transport.close()
        ssh.close()


if __name__ == "__main__":
    main()
