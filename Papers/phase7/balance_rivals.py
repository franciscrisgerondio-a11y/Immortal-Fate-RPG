"""Evaluate the frozen Phase 5 rivals under the game's independent balance rules."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import hashlib
import math
import json
import os
import sys
import uuid
import zipfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import playtest

SEED = 205001
OUT = ROOT / "build" / "combat_training" / f"rivals-{SEED}"
CASES = [f"{school}-{realm}" for realm in (1, 5, 9) for school in ("sword", "earth", "fire")]


def profiles():
    with zipfile.ZipFile(HERE.parent / "phase6/evidence.zip") as archive:
        lock = json.loads(archive.read("locked-profiles.json"))
    cases = {}
    for case in CASES:
        standard = lock["203001-" + case]["B"]
        entries = {"standard": standard}
        for repeat in ("203001", "203003", "203007"):
            row = lock[repeat + "-" + case]
            candidate = row["D"]
            if row["B"] != standard or dict(candidate, weights=standard["weights"]) != standard:
                raise ValueError(f"Loadout drift in {case}")
            if candidate not in entries.values():
                entries[repeat] = candidate
        cases[case] = entries
    return cases


def fingerprint():
    h = hashlib.sha256()
    for folder in ("ai", "controllers", "data", "definitions", "models", "rules", "services"):
        for path in sorted((ROOT / folder).rglob("*.gd")):
            h.update(path.read_bytes())
    h.update((ROOT / "tools/studyProfiles.gd").read_bytes())
    h.update((HERE / "rival_panel.gd").read_bytes())
    return h.hexdigest()


def play(job):
    case, name, stage, deal, profile, source = job
    folder = OUT / case / stage / name / str(deal)
    folder.mkdir(parents=True, exist_ok=True)
    request = dict(school=profile["school"], realm=profile["realm"], profile=profile,
                   stage=stage, deal=deal, seed=SEED, source=source)
    path = folder / "request.json"
    result = folder / "result.json"
    if result.exists():
        if json.loads(path.read_text()) != request:
            raise ValueError(f"Stale panel in {folder}")
        return
    playtest.save(path, request)
    for attempt in range(2):
        work = folder / uuid.uuid4().hex
        code, rows, errors = playtest.execute(os.environ["GODOT"], work,
            ["--script", "res://Papers/phase7/rival_panel.gd", "--", str(path)], 3600)
        if not code and not errors and len(rows) == 1:
            resource, = work.rglob("*.tres")
            playtest.save(result, dict(rows[0], resource=str(resource.relative_to(folder))))
            print(case, stage, name, deal, rows[0]["result"]["wins"], flush=True)
            return
        print("Failed", folder, code, errors[:2], flush=True)
        if errors:
            break
    raise RuntimeError(f"Incomplete panel at {folder}")


def run(stage, entries):
    source = fingerprint()
    jobs = [(case, name, stage, deal, profile, source)
            for case, candidates in entries.items() for name, profile in candidates.items() for deal in range(4)]
    print(stage, len(jobs), "panels", flush=True)
    with ThreadPoolExecutor(max_workers=14) as pool:
        list(pool.map(play, jobs))


def summarize(case, name, profile, stage, source):
    """Pool raw counts. Distinct opening sequences cannot be added across deals."""
    totals = {}
    openings = set()
    seeds = []
    opponents = list(playtest_catalog())
    opponents.append(profile["school"])
    for deal in range(4):
        folder = OUT / case / stage / name / str(deal)
        req = json.loads((folder / "request.json").read_text())
        data = json.loads((folder / "result.json").read_text())
        expected = dict(school=profile["school"], realm=profile["realm"], profile=profile,
                        stage=stage, deal=deal, seed=SEED, source=source)
        result = data["result"]
        if (req != expected or data["budget"] != 16000 or len(data["seeds"]) != 13
                or [s.split("/")[1] for s in data["opponents"]] != opponents
                or result["aborted"] or result["games"] != 26 or len(result["matchups"]) != 13
                or sum(result["matchups"]) != result["wins"]
                or len(set(data["sequences"])) != result["openings"]
                or len(data["weights"]) != 6 or not all(math.isclose(x, y, abs_tol=1e-12)
                    for x, y in zip(data["weights"], profile["weights"]))):
            raise ValueError(f"Inconsistent deal in {folder}")
        openings.update(data["sequences"])
        seeds.extend(data["seeds"])
        for key in ("games", "wins", "rounds", "short", "wrath", "spent", "overflow", "finishers",
                    "combos", "missed", "avoidable", "aborted"):
            totals[key] = totals.get(key, 0) + result[key]
    split = 2 if stage == "validation" else 3
    key = f'combat-v1/{SEED}/{profile["school"]}/{profile["realm"]}/0/{split}'
    start = int(hashlib.sha256(key.encode()).hexdigest()[:10], 16)
    block = 1 << 40
    if seeds != [split * block + (start + i) % block for i in range(52)]:
        raise ValueError(f"Wrong deals in {case}/{stage}/{name}")
    return dict(totals, openings=len(openings))


def playtest_catalog():
    return "blade spear sword fist palm finger fire water thunder wind earth wood".split()


def score(cases, locked=None):
    source = fingerprint()
    panel = {}
    for case, entries in cases.items():
        row = dict(names=list(entries), validation=[
            summarize(case, name, profile, "validation", source) for name, profile in entries.items()])
        if locked:
            names = list(dict.fromkeys(["standard", locked[case]["selected"]]))
            row.update(test_names=names, test=[
                summarize(case, name, entries[name], "test", source) for name in names])
        panel[case] = row
    path = OUT / "panel.json"
    playtest.save(path, panel)
    code, rows, errors = playtest.execute(os.environ["GODOT"], OUT / uuid.uuid4().hex,
        ["--script", "res://Papers/phase7/score_rivals.gd", "--", str(path)], 90)
    if code or errors or len(rows) != 1 or set(rows[0]) != set(cases):
        raise RuntimeError((code, errors))
    return rows[0]


def review():
    cases = profiles()
    run("validation", cases)
    choices = score(cases)
    path = OUT / "selection.json"
    if path.exists() and choices != json.loads(path.read_text()):
        raise ValueError("Validation changed after selection")
    playtest.save(path, choices)
    print("Locked", {k: v["selected"] for k, v in choices.items()}, flush=True)
    run("test", {k: {n: p for n, p in entries.items() if n in ("standard", choices[k]["selected"])}
                 for k, entries in cases.items()})
    report = score(cases, choices)
    for case, row in report.items():
        if row["selected"] != choices[case]["selected"]:
            raise ValueError("Final test changed selection")
        if row["selected"] == "standard":
            continue
        folder = OUT / case / "validation" / row["selected"] / "0"
        resource = folder / json.loads((folder / "result.json").read_text())["resource"]
        dest = OUT / "proposals" / resource.name
        dest.parent.mkdir(exist_ok=True)
        dest.write_bytes(resource.read_bytes())
        row["sha256"] = hashlib.sha256(dest.read_bytes()).hexdigest()
    playtest.save(OUT / "report.json", dict(seed=SEED, source=fingerprint(), cases=report))


if __name__ == "__main__":
    review()
