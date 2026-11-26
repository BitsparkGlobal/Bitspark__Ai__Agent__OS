from pathlib import Path
from worker import write_heartbeat


def test_write_heartbeat(tmp_path: Path):
    hb = tmp_path / "heartbeat"
    write_heartbeat(hb)
    assert hb.exists()
