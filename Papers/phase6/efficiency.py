"""Paired follow-up for the five completed repetitions. No simulations."""
import csv
import io
import json
import math
import statistics
import zipfile
from collections import Counter, defaultdict

import analyze

HERE = analyze.HERE


def inputs(summary):
    seeds = summary["roots"]
    times = {seed: [0., 0., 0.] for seed in seeds}
    deals = defaultdict(lambda: defaultdict(lambda: defaultdict(Counter)))
    for filename, prefix in (("evidence.zip", ""), ("repeats-4-5.zip", "repeats-4-5/")):
        with zipfile.ZipFile(HERE / filename) as z:
            restored = {} if prefix else json.loads(z.read("handoff/restored-times.json"))
            for name in json.loads(z.read(prefix + "locked-profiles.json")):
                root = int(name.split("-")[0])
                for i in range(3):
                    checkpoint = json.loads(z.read(f"{prefix}lineages/{name}/cycle-{i+1}/checkpoint.json"))
                    times[root][i] += checkpoint["seconds"] / 60
                if name in restored:
                    r = restored[name]
                    times[root][r["cycle"] - 1] += (r["last_saved_ns"] - r["attempt_start_ns"]) / 60e9
            for r in csv.DictReader(io.StringIO(z.read(prefix + "battles.csv").decode())):
                case = r["subject"], r["realm"], r["opponent"]
                deals[int(r["root"])][case][r["seed"]][r["group"]] += int(r["won"])
    panels = []
    for seed in seeds:
        panel = [[(d["C"] - d["B"], d["D"] - d["C"]) for d in pair.values()]
                 for pair in deals[seed].values()]
        if len(panel) != 108 or any(len(pair) != 2 for pair in panel):
            raise ValueError("Incomplete panel")
        panels.append(panel)
    for i in range(3):
        minutes = sum(x[i] for x in times.values())
        if not math.isclose(minutes / 60, summary["training_by_cycle"][str(i+1)]["minimum_hours"]):
            raise ValueError("Inconsistent elapsed time")
    return panels, [(t[0]/9, (t[1]+t[2])/9) for t in times.values()]


def metrics(times, indices, cb, dc):
    """Pool matched win differences and take mean worker-minutes per run."""
    size = len(indices)
    a, b = (sum(times[i][stage] for i in indices) / size for stage in (0, 1))
    x, y = (100 * wins / (864 * size) for wins in (cb, dc))
    first, later = 60*x/a, 60*y/b
    return dict(first_min=a, later_min=b, first_pp=x, later_pp=y,
                gain_difference=y-x, per_cycle_difference=y/2-x,
                first_rate=first, later_rate=later, rate_difference=later-first)


def report():
    base = json.loads((HERE / "five-repeats.json").read_text())["pooled"]
    roots, times = inputs(base)
    seeds = base["roots"]
    indices = list(range(len(seeds)))
    wins = [[sum(pair[k] for stratum in panel for pair in stratum) for k in range(2)]
            for panel in roots]

    def observed(ids):
        return metrics(times, ids, *(sum(wins[i][k] for i in ids) for k in range(2)))

    estimates = observed(indices)
    draws = defaultdict(list)
    for ids, cb, dc in analyze.paired_draws(roots, base["samples"], base["seed"]):
        for key, value in metrics(times, ids, cb, dc).items():
            draws[key].append(value)
    ci = {}
    for key, values in draws.items():
        values.sort()
        ci[key] = [analyze.quantile(values, q) for q in (.025, .975)]
    for key, pair in (("first_pp", "CB"), ("later_pp", "DC")):
        if ci[key] != base["ci95_pp"][pair] or estimates[key] != base["overall"][pair+"_pp"]:
            raise ValueError("Draws do not match original analysis")
    return dict(seed=base["seed"], samples=base["samples"], estimates=estimates, ci95=ci,
                by_seed={str(seed): observed([i]) for i, seed in enumerate(seeds)},
                omit={str(seed): observed([j for j in indices if i != j]) for i, seed in enumerate(seeds)},
                sd_minutes=[statistics.stdev(t[k] for t in times) for k in (0, 1)],
                nonpositive_draws=[sum(x <= 0 for x in draws[k]) for k in ("first_pp", "later_pp")])


if __name__ == "__main__":
    print(json.dumps(report(), indent=2))
