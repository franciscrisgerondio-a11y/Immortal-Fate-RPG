"""Audit completed repetitions and compare them separately and jointly with Phase 6."""
import argparse
import csv
import hashlib
import io
import json
import time
import zipfile
from collections import Counter, defaultdict
from pathlib import Path

import analyze
import extend

runner = analyze.runner


def extra_pair(folder, seeds, base, times, cycles):
    plan = runner.read(folder / "manifest.json")
    if (plan.get("extension") != seeds or plan["expected"] != 6912 or plan["pilot"]
            or plan["study"] != "selection" or plan["protocol"] != base["protocol"]
            or plan["engine"] != base["engine"] or "finished" not in runner.read(folder / "timing.json")):
        raise ValueError("Incomplete or mismatched pair")
    runner.audit_csv(folder, plan)
    locked = runner.read(folder / "locked-profiles.json")
    original = runner.baselines()
    seen = set()
    for batch in runner.deals(plan):
        row = batch[0]
        name = f"{row['root']}-{row['subject']}-{row['realm']}"
        if name not in seen:
            directory = folder / "lineages" / name
            preset = original[row["subject"], row["realm"]]
            profiles = runner.lineage(directory, row, plan, None, None, preset)
            if profiles != locked[name]:
                raise ValueError(f"Changed profiles in {name}")
            for group, profile in profiles.items():
                analyze.protocol.profile_changes(plan["protocol"], row["role"], group, preset, profile)
            for index, cost in cycles.items():
                cp = runner.read(directory / f"cycle-{index}" / "checkpoint.json")
                report = cp["report"]
                cost.update(seconds=cp["seconds"], retained=int(report["selected"] == -1),
                            evaluations=report["evaluations"], restored=report["restored"])
            seen.add(name)
        deal = folder / "deals" / str(row["seed"])
        if runner.read(deal / "request.json") != dict(assignments=batch, profiles=locked[name]):
            raise ValueError("Unexpected profile assignment")
        for record in runner.read(deal / "result.json")["rows"]:
            a = record["assignment"]
            times[a["group"]].extend(runner.flatten(a, record["history"])[1])
    if seen != set(locked) or len(seen) != 18:
        raise ValueError("Unexpected profile count")
    with (folder / "battles.csv").open(encoding="utf-8", newline="") as src:
        return list(csv.DictReader(src))


def results(out):
    archive = analyze.HERE / "evidence.zip"
    if hashlib.sha256(archive.read_bytes()).hexdigest() != analyze.ARCHIVE_SHA256:
        raise ValueError("Archive digest mismatch")
    decision = runner.read(out / "decision.json")
    elapsed = runner.read(out / "repeats-4-5" / "timing.json")["elapsed"]
    if decision != dict(elapsed_seconds=elapsed, cutoff_seconds=extend.CUTOFF, add_pair=elapsed <= extend.CUTOFF):
        raise ValueError("Invalid extension decision")
    with zipfile.ZipFile(archive) as z:
        p, costs, times = analyze.audit(zipfile.Path(z))
        base = json.loads(z.read("manifest.json"))
        original = list(csv.DictReader(io.StringIO(z.read("battles.csv").decode())))
    rows, seeds = [], []
    added = {i: Counter() for i in costs}
    latency = defaultdict(list)
    for i in range(1 + int(decision["add_pair"])):
        pair = extend.PAIRS[i]
        rows.extend(extra_pair(out / ("repeats-4-5" if not i else "repeats-6-7"), pair, base, latency, added))
        seeds.extend(pair)
    if len({r["seed"] for r in original + rows}) * 16 != len(original) + len(rows):
        raise ValueError("Duplicate deals")
    for ix, job in added.items():
        job["minimum_hours"] = job["seconds"] / 3600
        costs[ix].update(job)
    for group, values in latency.items():
        times[group].extend(values)
    groups = [("replication", rows, seeds, added, latency),
              ("pooled", original + rows, p["study_roots"] + seeds, costs, times)]
    for name, games, roots, jobs, durations in groups:
        summary, panels = analyze.summarize(games, dict(p, study_roots=roots), jobs, durations)
        yield name, dict(summary, roots=roots, panels=panels, games=len(games))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--wait", action="store_true")
    args = parser.parse_args()
    out = extend.OUT
    if args.wait:
        while True:
            if (out / "decision.json").exists():
                if not runner.read(out / "decision.json")["add_pair"]:
                    break
                stamp = out / "repeats-6-7" / "timing.json"
                if stamp.exists() and "finished" in runner.read(stamp):
                    break
            time.sleep(30)
    report = dict(results(out))
    runner.playtest.save(out / "analysis.json", report)
    for name, stats in report.items():
        print(name, stats["games"], "games", stats["overall"], stats["ci95_pp"])


if __name__ == "__main__":
    main()
