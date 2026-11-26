import os
import signal
import sys
import time
from pathlib import Path

HEARTBEAT_PATH = Path(os.getenv("HEARTBEAT_PATH", "/tmp/worker_heartbeat"))
_running = True


def _handle_shutdown(signum, _frame):
    global _running
    _running = False


def write_heartbeat(path: Path = HEARTBEAT_PATH) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.touch()


def main() -> int:
    signal.signal(signal.SIGTERM, _handle_shutdown)
    signal.signal(signal.SIGINT, _handle_shutdown)

    temporal_host = os.getenv("TEMPORAL_ADDRESS", "")
    if not temporal_host:
        print("TEMPORAL_ADDRESS not configured; running heartbeat standby loop.", file=sys.stderr)

    while _running:
        write_heartbeat()
        time.sleep(15)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
