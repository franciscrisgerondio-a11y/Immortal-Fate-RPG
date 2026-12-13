"""Exercise research profiles only in a disposable copy of the imported Godot project."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import zipfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE.parent / "phase6"))
import analyze


def review(engine):
    output = ROOT / "build/playtests/phase7-review"
    output.mkdir(parents=True, exist_ok=True)
    analyze.analyze()
    with zipfile.ZipFile(HERE.parent / "phase6/evidence.zip") as archive:
        profiles = archive.read("locked-profiles.json")
        reports = [json.loads(archive.read(name))["report"] for name in archive.namelist()
                   if name.endswith("/checkpoint.json")]
        if len(reports) != 81 or any(r["approved"] or r["objective"] != "win_rate" for r in reports):
            raise ValueError("Expected 81 unapproved research checkpoints")
    with tempfile.TemporaryDirectory(dir=output) as directory:
        project = Path(directory)
        for name in ("actors", "ai", "assets", "controllers", "data", "definitions", "models",
                     "rules", "scenes", "services", "tests", "tools", "views", ".godot/imported"):
            shutil.copytree(ROOT / name, project / name, ignore=shutil.ignore_patterns("champions", "__pycache__"))
        for name in ("project.godot", ".godot/global_script_class_cache.cfg", ".godot/uid_cache.bin"):
            shutil.copyfile(ROOT / name, project / name)
        shutil.copyfile(HERE / "review.gd", project / "review.gd")
        (project / "review.tscn").write_text(
            '[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://review.gd" id="1"]\n'
            '[node name="Review" type="Node"]\nscript = ExtResource("1")\n', encoding="utf-8")
        (project / "isolated-review.json").write_bytes(profiles)
        env = os.environ.copy()
        for key in ("APPDATA", "LOCALAPPDATA", "XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME", "HOME"):
            env[key] = str(project)
        log = output / "game.log"
        with (output / "console.txt").open("wb") as stream:
            subprocess.run([engine, "--headless", "--fixed-fps", "60", "--path", str(project),
                            "--log-file", str(log), "res://review.tscn"], cwd=project,
                           timeout=600, env=env, stdout=stream, stderr=subprocess.STDOUT, check=True)
        lines = log.read_text(encoding="utf-8").splitlines()
        for line in lines:
            if line.startswith(("FAIL:", "SCRIPT ERROR:", "ERROR:")) and line != "ERROR: Failed to read the root certificate store.":
                raise ValueError(line)
        records = [json.loads(line[7:]) for line in lines if line.startswith("REVIEW ")]
        if {(r["case"], r["group"]) for r in records} != {(k, g) for k in json.loads(profiles) for g in "BCD"} or len(records) != 81:
            raise ValueError("Incomplete profile review")
        for group in "BCD":
            times = [t for r in records if r["group"] == group for t in r["times_us"]]
            if len(times) != 108:
                raise ValueError("Missing decision samples")
            print(group, "median, p95, max (ms)", [analyze.runner.percentile(times, n) / 1000 for n in (50, 95, 100)])
        (output / "review.json").write_text(json.dumps(records, indent=2) + "\n", encoding="utf-8")
        print("81 profile loads, 324 timed decisions. No release approvals.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.getenv("GODOT", "godot"))
    review(parser.parse_args().godot)
