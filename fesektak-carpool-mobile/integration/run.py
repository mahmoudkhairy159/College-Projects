"""Exercise the Flutter API callers against a disposable Laravel instance."""
import base64
import os
from pathlib import Path
import secrets
import shutil
import socket
import subprocess
import tempfile
import time

mobile = Path(__file__).resolve().parents[1]
api = mobile.parent / "fesektak-carpool-api"
php = shutil.which("php")
flutter = shutil.which("flutter")


def run():
    if not php or not flutter:
        raise SystemExit("Put PHP 7.4 and Flutter 1.22.6 on PATH first.")
    if (api / "bootstrap/cache/config.php").exists() or os.getenv("APP_CONFIG_CACHE"):
        raise SystemExit("Use an isolated checkout without cached Laravel configuration.")
    with tempfile.TemporaryDirectory() as tmp:
        db = Path(tmp) / "integration.sqlite"
        db.touch()
        with socket.socket() as sock:
            sock.bind(("127.0.0.1", 0))
            port = sock.getsockname()[1]
        host = f"127.0.0.1:{port}"
        env = dict(
            os.environ,
            APP_ENV="testing",
            APP_DEBUG="false",
            APP_KEY="base64:" + base64.b64encode(secrets.token_bytes(32)).decode(),
            APP_URL="http://" + host,
            DB_CONNECTION="sqlite",
            DB_DATABASE=db.as_posix(),
            DATABASE_URL="",
            SESSION_DRIVER="array",
            CACHE_DRIVER="array",
            MAIL_MAILER="array",
            MAIL_FROM_ADDRESS="test@example.test",
            BROADCAST_DRIVER="null",
            QUEUE_CONNECTION="sync",
        )
        subprocess.run([php, "artisan", "migrate", "--no-interaction"],
                       cwd=api, env=env, check=True)
        server = subprocess.Popen([php, "-S", host, "server.php"], cwd=api, env=env)
        try:
            for _ in range(50):
                time.sleep(0.1)
                if server.poll() is not None:
                    raise RuntimeError("Laravel server exited during startup")
                with socket.socket() as probe:
                    if probe.connect_ex(("127.0.0.1", port)) == 0:
                        break
            else:
                raise RuntimeError("Laravel server failed to start")
            subprocess.run(
                [flutter, "--no-version-check", "test", "--no-pub",
                 "integration/carpool_test.dart"],
                cwd=mobile, env=dict(os.environ, FE_SEKTAK_TEST_PORT=str(port)),
                timeout=120, check=True,
            )
        finally:
            server.terminate()
            server.wait()


if __name__ == "__main__":
    run()
