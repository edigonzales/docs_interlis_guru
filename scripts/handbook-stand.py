"""Print the revision of the handbuch sources in the local checkout."""
import datetime
from pathlib import Path
import subprocess
import sys
from zoneinfo import ZoneInfo

repo = Path(sys.argv[1])


def git(*args):
    return subprocess.check_output(["git", *args], cwd=repo).decode().strip("\n")


sha, timestamp = git("log", "-1", "--format=%h %ct", "--", "docs").split()
status = git("status", "--porcelain=v1", "-z", "--no-renames",
             "--untracked-files=all", "--", "docs")
if status:
    paths = [repo / entry[3:] for entry in status.split("\0") if entry]
    timestamp = max((p.stat().st_mtime for p in paths if p.is_file()),
                    default=datetime.datetime.now().timestamp())
    sha += " · lokale Änderungen"

day = datetime.datetime.fromtimestamp(float(timestamp), ZoneInfo("Europe/Zurich"))
months = "Januar Februar März April Mai Juni Juli August September Oktober November Dezember".split()
print(f"Stand vom {day.day}. {months[day.month - 1]} {day.year} · {sha}")
