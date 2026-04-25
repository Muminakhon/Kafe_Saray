import os
import sys

import paramiko


HOST = "155.212.216.128"
USER = "root"
PASSWORD = os.environ["KAFE_REMOTE_PASSWORD"]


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

    ssh = paramiko.SSHClient()
    ssh.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    ssh.connect(HOST, username=USER, password=PASSWORD)

    try:
        run(
            ssh,
            """docker exec kafe_saray-db-1 psql -U postgres -d kafe -c "
DELETE FROM tables WHERE zone_id = 5 AND number = '50';
UPDATE tables SET number = 'Доп 1' WHERE zone_id = 4 AND number IN ('Р”РѕРї 1', 'Доп 1');
UPDATE tables SET number = 'Доп 2' WHERE zone_id = 4 AND number IN ('Р”РѕРї 2', 'Доп 2');
UPDATE tables SET number = 'Доп 3' WHERE zone_id = 4 AND number IN ('Р”РѕРї 3', 'Доп 3');
UPDATE tables SET number = 'Доп 4' WHERE zone_id = 4 AND number IN ('Р”РѕРї 4', 'Доп 4');
UPDATE tables SET number = 'Доп 5' WHERE zone_id = 4 AND number IN ('Р”РѕРї 5', 'Доп 5');
" """
        )
        run(ssh, "cd /opt/Kafe_Saray && docker compose restart backend")
        run(ssh, """docker exec kafe_saray-db-1 psql -U postgres -d kafe -Atc "select id, number, zone_id from tables where zone_id in (4,5) order by zone_id, id;" """)
        run(ssh, "curl -I --max-time 20 http://127.0.0.1/booking")
    finally:
        ssh.close()


if __name__ == "__main__":
    main()
