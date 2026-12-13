"""Reproduce the nine-case Phase 6 comparison from the frozen Phase 5 evidence."""
import argparse
import csv
import hashlib
import io
import json
import random
import sys
import zipfile
from collections import Counter, defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "tools"))
import study_protocol as protocol
import study_runner as runner

SEED = 171
PAIRS = ("CB", "DC", "DB")
ARCHIVE_SHA256 = "14ecfb3bca20e0099c8eeaebeebe8453c761e0d9d295cfd911941bdf1b9eeed5"


def audit(root):
    """Validate all inputs before computing any effects. Never start training."""
    plan = runner.read(root / "manifest.json")
    p = plan["protocol"]
    frozen = root / "medium.json"
    if (plan["study"] != "selection" or plan["pilot"] or plan["expected"] != 10368
            or p != runner.read(protocol.MEDIUM) or p != runner.read(frozen)
            or hashlib.sha256(frozen.read_bytes()).hexdigest() != plan["protocol_sha256"]
            or plan["subjects"] != p["pilot_schools"] or plan["realms"] != p["pilot_realms"]):
        raise ValueError("Expected the complete medium selection study")
    runner.audit_csv(root, plan)
    lock = runner.read(root / "locked-profiles.json")
    restored = runner.read(root / "handoff/restored-times.json")
    originals = runner.baselines()
    cycles = {i: Counter() for i in range(1, 4)}
    checked = set()
    times = defaultdict(list)
    for batch in runner.deals(plan):
        row = batch[0]
        name = f"{row['root']}-{row['subject']}-{row['realm']}"
        if name not in checked:
            folder = root / "lineages" / name
            for i, costs in cycles.items():
                data = runner.read(folder / f"cycle-{i}" / "checkpoint.json")
                report = data["report"]
                costs.update(seconds=data["seconds"], retained=int(report["selected"] == -1),
                             evaluations=report["evaluations"])
                # A host interruption left no worker failure record. Include only
                # the first attempt through its last confirmed save, excluding downtime.
                if report["restored"]:
                    t = restored.pop(name)
                    if (t["cycle"] != i or t["completed_evaluations"] != report["restored"]
                            or not t["attempt_start_ns"] < t["last_saved_ns"] < t["resume_ns"]
                            or data["failures"]):
                        raise ValueError(f"Inconsistent recovery times for {name}")
                    costs["prior_seconds"] += (t["last_saved_ns"] - t["attempt_start_ns"]) / 1e9
            original = originals[row["subject"], row["realm"]]
            profiles = runner.lineage(folder, row, plan, None, None, original)
            if profiles != lock[name]:
                raise ValueError(f"Checkpoint mismatch for {name}")
            for group, profile in profiles.items():
                protocol.profile_changes(p, "rival", group, original, profile)
            checked.add(name)
        deal = root / "deals" / str(row["seed"])
        if runner.read(deal / "request.json") != dict(assignments=batch, profiles=lock[name]):
            raise ValueError(f"Profile lock mismatch for deal {row['seed']}")
        for record in runner.read(deal / "result.json")["rows"]:
            a = record["assignment"]
            times[a["group"]].extend(runner.flatten(a, record["history"])[1])
    if checked != set(lock) or len(checked) != 27 or restored:
        raise ValueError("Unexpected training panel")
    for costs in cycles.values():
        costs["minimum_hours"] = (costs["seconds"] + costs["prior_seconds"]) / 3600
    return p, cycles, times


def quantile(ordered, q):
    index = (len(ordered) - 1) * q
    lo = int(index)
    return ordered[lo] + (ordered[min(lo + 1, len(ordered) - 1)] - ordered[lo]) * (index - lo)


def paired_draws(roots, samples, seed):
    """Keep the sampled root indices so timing can follow the same draw."""
    rng = random.Random(seed)
    for _ in range(samples):
        cb = dc = 0
        indices = rng.choices(range(len(roots)), k=len(roots))
        for index in indices:
            for deals in roots[index]:
                for _ in range(2):
                    # One common draw for every group, seat and opener.
                    x, y = deals[rng.getrandbits(1)]
                    cb += x
                    dc += y
        yield indices, cb, dc


def bootstrap(roots, samples, seed):
    """Each repeat holds 108 strata, each with two deals of four games per group."""
    draws = {pair: [] for pair in PAIRS}
    games = len(roots) * len(roots[0]) * 2 * 4
    for _, cb, dc in paired_draws(roots, samples, seed):
        for pair, value in zip(PAIRS, (cb, dc, cb + dc)):
            draws[pair].append(100 * value / games)
    intervals = {}
    for pair, values in draws.items():
        values.sort()
        intervals[pair] = [quantile(values, q) for q in (0.025, 0.975)]
    return intervals


def summarize(rows, p, cycles, times):
    panels = defaultdict(Counter)
    stats = defaultdict(Counter)
    deals = defaultdict(lambda: defaultdict(lambda: defaultdict(Counter)))
    for r in rows:
        group, school, realm = r["group"], r["subject"], r["realm"]
        case = f"{school}-{realm}"
        opponent, repeat = r["opponent"], int(r["root"])
        won = int(r["won"])
        deals[repeat][case, opponent][r["seed"]][group] += won
        for key in (("all", "all"), ("repeat", repeat), ("school", school), ("realm", realm),
                    ("case", case), ("opponent", opponent), ("matchup", f"{case}-vs-{opponent}")):
            panels[key][group] += won
            panels[key]["games"] += 1
        for field in ("rounds", "spent", "overflow", "combos", "missed", "avoidable", "short", "wrath", "decisions"):
            stats[group][field] += int(r[field])

    roots = []
    for repeat in p["study_roots"]:
        panel = []
        for pair in deals[repeat].values():
            if len(pair) != 2:
                raise ValueError("Expected two shuffles per matchup")
            panel.append([(v["C"] - v["B"], v["D"] - v["C"]) for v in pair.values()])
        if len(panel) != 108:
            raise ValueError("Missing matchup")
        roots.append(panel)

    table = []
    for (kind, label), counts in panels.items():
        n = counts["games"] // 4
        row = dict(panel=kind, label=label, games_per_group=n)
        for group in "ABCD":
            row[group + "_wins"] = counts[group]
            row[group + "_pct"] = 100 * counts[group] / n
        for a, b in PAIRS:
            row[a + b + "_pp"] = 100 * (counts[a] - counts[b]) / n
        table.append(row)
    for group, totals in stats.items():
        if len(times[group]) != totals["decisions"]:
            raise ValueError("Decision count mismatch")
        for rank in (50, 95, 100):
            totals[f"p{rank}_ms"] = runner.percentile(times[group], rank) / 1000
    summary = dict(seed=SEED, samples=p["bootstrap_repeats"], overall=table[0],
                   ci95_pp=bootstrap(roots, p["bootstrap_repeats"], SEED),
                   diagnostics=stats, training_by_cycle=cycles)
    return summary, table


def analyze():
    archive = HERE / "evidence.zip"
    if hashlib.sha256(archive.read_bytes()).hexdigest() != ARCHIVE_SHA256:
        raise ValueError("Archived evidence changed")
    with zipfile.ZipFile(archive) as z:
        root = zipfile.Path(z)
        p, cycles, times = audit(root)
        with (root / "battles.csv").open(encoding="utf-8", newline="") as src:
            return summarize(csv.DictReader(src), p, cycles, times)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Compare with saved outputs without writing")
    args = parser.parse_args()
    summary, table = analyze()
    stream = io.StringIO()
    writer = csv.DictWriter(stream, fieldnames=table[0], lineterminator="\n")
    writer.writeheader()
    writer.writerows(table)
    for name, result in [("statistics.json", json.dumps(summary, indent=2) + "\n"),
                         ("results.csv", stream.getvalue())]:
        path = HERE / name
        if args.check:
            if path.read_text(encoding="utf-8") != result:
                raise SystemExit(f"Results differ in {name}")
        else:
            path.write_bytes(result.encode())
    print("Verified 81 cycles, 27 profile sets and 10,368 matched games.")
    print("Paired 95% intervals (percentage points)", summary["ci95_pp"])
