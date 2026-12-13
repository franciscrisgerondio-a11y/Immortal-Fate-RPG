"""Run two additional repeats and conditionally one more pair, outside the frozen study."""
import hashlib
import json
import os
import platform
import shutil
import subprocess
import sys
import time
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "tools"))
import playtest
import study_protocol as protocol
import study_runner as runner

OUT = playtest.OUTPUT / "additional-repeats"
PAIRS = ([203009, 203011], [203013, 203017])
CUTOFF = (4 * 60 + 16) * 60


def run_pair(index, base, engine):
    folder = OUT / ("repeats-4-5" if index == 0 else "repeats-6-7")
    folder.mkdir(exist_ok=True)
    plan = dict(base, extension=PAIRS[index], expected=6912)
    batches = list(runner.deals(plan))
    if len(batches) != 432 or any(len(batch) != 16 for batch in batches):
        raise ValueError("Expected 432 matched deals for this pair")
    path = folder / "manifest.json"
    if path.exists():
        if runner.read(path) != plan:
            raise ValueError("Source, engine or plan changed")
    else:
        playtest.save(path, plan)
    stamp = folder / "timing.json"
    if not stamp.exists():
        playtest.save(stamp, {"started": time.time()})
    timing = runner.read(stamp)
    if "finished" not in timing:
        print("Starting or resuming", folder.name, time.ctime(), flush=True)
        if runner.collect(folder, plan, engine, 86400, 14):
            raise RuntimeError("Incomplete comparison")
        timing["finished"] = time.time()
        timing["elapsed"] = timing["finished"] - timing["started"]
        if timing["elapsed"] < 0:
            raise ValueError("Invalid elapsed time")
        playtest.save(stamp, timing)
    else:
        runner.audit_csv(folder, plan)
    return timing["elapsed"]


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    engine = shutil.which(os.getenv("GODOT", "godot"))
    if not engine:
        raise RuntimeError("Set GODOT to the executable")
    version = subprocess.check_output([engine, "--version"], text=True).strip()
    with zipfile.ZipFile(HERE / "evidence.zip") as archive:
        original = json.loads(archive.read("manifest.json"))
    if (original["protocol"] != runner.read(protocol.MEDIUM) or original["engine"] != version
            or original["pilot"] or original["study"] != "selection"):
        raise ValueError("Original protocol or engine mismatch")
    base = dict(original, source=playtest.source_hash(), system=platform.platform(),
                cpu=platform.processor(), driver=hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
                original_revision=original["revision"])
    base.pop("revision")
    elapsed = run_pair(0, base, engine)
    decision = dict(elapsed_seconds=elapsed, cutoff_seconds=CUTOFF, add_pair=elapsed <= CUTOFF)
    playtest.save(OUT / "decision.json", decision)
    print(decision, flush=True)
    if decision["add_pair"]:
        run_pair(1, base, engine)
    print("Audited repeats including original study:", 7 if decision["add_pair"] else 5, flush=True)


if __name__ == "__main__":
    main()
