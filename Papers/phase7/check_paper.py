"""Recompute the CSC 171 tables from the archived experiment and verify the Word file."""
import csv
import hashlib
import io
import json
import re
from pathlib import Path
import sys
import xml.etree.ElementTree as ET
import zipfile

PAPERS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(PAPERS / "phase6"))
import analyze
import replication
import efficiency as paired_cost


def pooled():
    archive = PAPERS / "phase6/repeats-4-5.zip"
    if hashlib.sha256(archive.read_bytes()).hexdigest() != "522bd832ad66abc86682634f3be540c61c28b2503db2dfa6cc150eda7661ea76":
        raise ValueError("Additional evidence changed")
    with zipfile.ZipFile(archive) as evidence:
        report = dict(replication.results(zipfile.Path(evidence)))
    saved = json.loads((PAPERS / "phase6/five-repeats.json").read_text())
    if json.loads(json.dumps(report)) != saved:
        raise ValueError("Recomputed results disagree with five-repeats.json")
    return tables(saved["pooled"], saved["pooled"]["panels"])


def tables(summary, panels):
    rates, stats = summary["overall"], summary["diagnostics"]
    with zipfile.ZipFile(PAPERS / "phase6/evidence.zip") as archive:
        locked = json.loads(archive.read("locked-profiles.json"))
        outcomes_by_deal = {}
        rows = list(csv.DictReader(io.StringIO(archive.read("battles.csv").decode())))
        with zipfile.ZipFile(PAPERS / "phase6/repeats-4-5.zip") as more:
            rows.extend(csv.DictReader(io.StringIO(more.read("repeats-4-5/battles.csv").decode())))
            locked.update(json.loads(more.read("repeats-4-5/locked-profiles.json")))
        if len(rows) != 17280 or len(locked) != 45:
            raise ValueError("Incomplete five-repetition sample")
        for row in rows:
            key = row["seed"], row["seat"], row["opener"]
            outcomes_by_deal.setdefault(key, {})[row["group"]] = int(row["won"])
    presets = [["Feature", "Fire", "Earth", "Sword"]]
    weights = []
    for school in ("fire", "earth", "sword"):
        vectors = {tuple(v["B"]["weights"]) for v in locked.values() if v["B"]["school"] == school}
        vector, = vectors
        weights.append(vector)
    for i, label in enumerate(("Health", "Shield", "Usable Qi", "Status", "Foe below 25%", "Self below 25%")):
        presets.append([label] + [f"{w[i]:.2f}" for w in weights])
    outcomes = [["Group", "Wins", "Losses", "Win %"]]
    gains = [["Pair", "Gained", "Lost", "Net", "Points", "95% CI"]]
    timing = [["Group", "Flags", "Rounds", "Median", "P95"]]
    for g in "ABCD":
        n, wins = rates["games_per_group"], rates[g + "_wins"]
        outcomes.append([g, f"{wins:,}", f"{n - wins:,}", f"{rates[g + '_pct']:.2f}"])
        timing.append([g, str(stats[g]["avoidable"]), f"{stats[g]['rounds'] / n:.2f}",
                       f"{stats[g]['p50_ms']:,.2f}", f"{stats[g]['p95_ms']:,.2f}"])
    for a, b in analyze.PAIRS:
        low, high = summary["ci95_pp"][a + b]
        gained = sum(r[a] > r[b] for r in outcomes_by_deal.values())
        lost = sum(r[a] < r[b] for r in outcomes_by_deal.values())
        gains.append([f"{a} − {b}", str(gained), str(lost), str(gained - lost),
                      f"{rates[a + b + '_pp']:.2f}", f"{low:.2f}–{high:.2f}"])
    cases = [["Case", "B (%)", "C (%)", "D (%)", "D − C"]]
    repeats = [["Repeat", "C − B", "D − C", "D − B"]]
    for r in panels:
        if r["panel"] == "case":
            cases.append([r["label"].capitalize().replace("-", " ")] +
                         [f"{r[k]:.2f}" for k in ("B_pct", "C_pct", "D_pct")] + [f"{r['DC_pp']:.2f}".replace("-", "−")])
        elif r["panel"] == "repeat":
            repeats.append([str(r["label"])] + [f"{r[p + '_pp']:.2f}" for p in analyze.PAIRS])
    costs = [["Cycle", "Retained", "Replaced", "Hours"]]
    for cycle, job in summary["training_by_cycle"].items():
        costs.append([str(cycle), str(job["retained"]), str(len(locked) - job["retained"]),
                      f"{job['minimum_hours']:.2f}"])
    opening = [["Role", "B wins", "C wins", "D wins", "D − C"]]
    sensitivity = [["Omitted", "C − B", "D − C", "D − B"]]

    def subset(records, n):
        totals = {g: [int(r["won"]) for r in records if r["group"] == g] for g in "BCD"}
        if any(len(v) != n for v in totals.values()):
            raise ValueError("Unbalanced sensitivity panel")
        wins = {g: sum(v) for g, v in totals.items()}
        return wins, [f"{100 * (wins[a] - wins[b]) / n:.2f}" for a, b in analyze.PAIRS]

    for first in (True, False):
        wins, delta = subset([r for r in rows if (r["seat"] == r["opener"]) == first], 2160)
        opening.append(["First" if first else "Second", *map(str, wins.values()), delta[1]])
    for root in sorted({r["root"] for r in rows}):
        _, delta = subset([r for r in rows if r["root"] != root], 3456)
        sensitivity.append([root, *delta])
    prior = [
        ["Study", "Search target", "Distinctive feature"],
        ["Miernik [1]", "Evaluator", "Trees vs. weights"],
        ["García-Sánchez [2]", "Agent settings", "Wins against peers"],
        ["Dash [19]", "Minimax weights", "Temporal differences"],
        ["O’Connor [20]", "Shogi evaluator", "Genetic search"],
        ["Chia [21]", "Strategy", "Genetic programming"],
        ["Sakurai [22]", "Action sequence", "Search during play"],
        ["Lucas [23]", "Agent settings", "N-tuple model"],
        ["Castejón [24]", "Agent training", "Mixed opposition"],
        ["Li [39]", "Hyperparameters", "Resource allocation"],
        ["This study", "Six weights", "Paired gain and cost"],
    ]
    hardware = [
        ["Component", "Configuration"],
        ["Processor", "AMD Ryzen 7 7730U"],
        ["Cores / logical processors", "8 / 16"],
        ["Installed memory", "16 GiB"],
        ["Operating system", "Windows 11, build 26300"],
        ["Godot", "4.7.2 stable, ed1daf0bf"],
        ["Simulation", "Headless, fixed 60 Hz"],
        ["Parallel jobs", "Up to 14 workers"],
    ]
    variables = [
        ["Role", "Measure or condition"],
        ["Treatment", "Standard, one or three cycles"],
        ["Reference", "Random legal play"],
        ["Primary outcome", "Win on a matched assignment"],
        ["Cost", "Worker time by cycle"],
        ["Diagnostics", "Latency and tactical flags"],
        ["Controls", "Deck, stats, rules, test budget"],
        ["Case", "School and realm"],
        ["Replication", "Training seed"],
    ]
    settings = [
        ["Setting", "Value", "Purpose"],
        ["Population", "6", "Bound per-cycle cost"],
        ["Generations", "10", "Fixed search length"],
        ["Elite count", "2", "Retain leading vectors"],
        ["Tournament", "3", "Sample parents"],
        ["Mutation SD", "0.14", "Vary each weight"],
        ["Weights", "0.1–2.0", "Bound coefficients"],
        ["Training cap", "900", "Screen candidates"],
        ["Test cap", "16,000", "Evaluate final play"],
    ]
    samples = [["Stage", "Original", "Added", "Total"]]
    counts = {}
    for file in ("evidence.zip", "repeats-4-5.zip"):
        with zipfile.ZipFile(PAPERS / "phase6" / file) as z:
            reports = [json.loads(z.read(key))["report"] for key in z.namelist()
                       if key.endswith("/checkpoint.json") and "/cycle-" in key]
            counts[file] = [
                720 * len(reports), 48 * len(reports),
                sum(v["games"] for job in reports for v in job["test"].values() if isinstance(v, dict)),
                16 * sum(k.endswith("/result.json") for k in z.namelist()),
            ]
    for name, (original, extra) in zip(("Training", "Validation", "Checkpoint", "Held out", "Total"),
                                       zip(*[v + [sum(v)] for v in counts.values()])):
        samples.append([name, f"{original:,}", f"{extra:,}", f"{original + extra:,}"])
    cost = {int(k): v["minimum_hours"] for k, v in summary["training_by_cycle"].items()}
    efficiency = [["Measure", "Cycle 1", "Cycles 2–3"]]
    first, later = cost[1], cost[2] + cost[3]
    g1, g2 = rates["CB_pp"], rates["DC_pp"]
    runs = len(locked)
    for name, x, y, prefix in [
        ("Gain (points)", g1, g2, ""),
        ("Total hours", first, later, "≥"),
        ("Minutes per run", first * 60 / runs, later * 60 / runs, "≥"),
        ("Minutes per point", first * 60 / (runs * g1), later * 60 / (runs * g2), "≥"),
        ("Points per hour", runs * g1 / first, runs * g2 / later, "≤"),
    ]:
        efficiency.append([name, f"{x:.2f}", prefix + f"{y:.2f}"])
    followup = paired_cost.report()
    def number(x):
        return f"{x:.2f}".replace("-", "−")

    variation = [["Seed", "Min 1", "Min 2–3", "E₁", "E₂₃", "Omit"]]
    for seed, row in followup["by_seed"].items():
        variation.append([seed, *[number(row[k]) for k in
                         ("first_min", "later_min", "first_rate", "later_rate")],
                         number(followup["omit"][seed]["rate_difference"])])
    intervals = [["Measure", "Estimate", "Low", "High"]]
    for label, key in [
        ("Minutes, cycle 1", "first_min"), ("Minutes, cycles 2–3", "later_min"),
        ("E₁", "first_rate"), ("E₂₃", "later_rate"),
        ("Efficiency difference", "rate_difference"),
        ("Gain difference", "gain_difference"), ("Per-cycle difference", "per_cycle_difference"),
    ]:
        intervals.append([label, number(followup["estimates"][key]),
                          *map(number, followup["ci95"][key])])
    return [prior, presets, hardware, variables, settings, samples, outcomes, gains, cases,
            repeats, timing, costs, opening, sensitivity, efficiency, variation, intervals]


def read_tables(document):
    ns = {"w": "http://schemas.openxmlformats.org/wordprocessingml/2006/main"}
    with zipfile.ZipFile(document) as archive:
        body = ET.fromstring(archive.read("word/document.xml"))
    return [[["".join(t.text or "" for t in cell.findall(".//w:t", ns))
              for cell in row.findall("w:tc", ns)]
             for row in table.findall("w:tr", ns)]
            for table in body.findall(".//w:tbl", ns)]


def check_manuscript(paper):
    ns = {"w": "http://schemas.openxmlformats.org/wordprocessingml/2006/main"}
    with zipfile.ZipFile(paper) as archive:
        tree = ET.fromstring(archive.read("word/document.xml"))
    paragraphs = ["".join(t.text or "" for t in p.findall(".//w:t", ns))
                  for p in tree.findall(".//w:p", ns)]
    text = "\n".join(paragraphs)
    if any(marker in text for marker in ("\ufffd", "\u00e2\u02c6", "\u00e2\u20ac", "\u00c3")):
        raise ValueError("Check for damaged Unicode in manuscript")
    body, refs = text.split("\nREFERENCES\n")
    for expression in ("G₁ = Δ(C,B)", "G₂₃ = Δ(D,C)",
                       "G₂₃ − G₁ = 100[p(D) − 2p(C) + p(B)]",
                       "E = JG / H", "E₂₃ − E₁"):
        if expression not in body:
            raise ValueError(f"Check the stage comparison in the manuscript: {expression}")
    cited = {int(n) for group in re.findall(r"\[([0-9, ]+)\]", body) for n in group.split(",")}
    numbered = [int(n) for n in re.findall(r"^\[(\d+)\]", refs, re.M)]
    if numbered != list(range(1, 54)) or cited != set(numbered):
        raise ValueError("Missing or unused reference")
    if len(tree.findall(".//w:drawing", ns)) != 9 or len(re.findall(r"^Fig\. \d+\.", body, re.M)) != 9:
        raise ValueError("Expected nine illustrations and captions")
    if len(re.findall(r"^Algorithm \d+", body, re.M)) != 3:
        raise ValueError("Expected three numbered algorithms")


if __name__ == "__main__":
    paper, = (PAPERS / "CSC-171").glob("ERDT*.docx")
    check_manuscript(paper)
    expected = pooled()
    if read_tables(paper) != expected:
        raise SystemExit("The paper tables differ from the archived analysis.")
    print(f"All {len(expected)} tables match the reference layouts and recalculated experimental results.")
