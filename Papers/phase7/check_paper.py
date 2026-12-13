"""Recompute the CSC 171 tables from the archived experiment and verify the Word file."""
import csv
import io
import json
from pathlib import Path
import sys
import xml.etree.ElementTree as ET
import zipfile

PAPERS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(PAPERS / "phase6"))
import analyze
import hashlib
import replication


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
    return [presets, outcomes, gains, cases, repeats, timing, costs, opening, sensitivity]


def read_tables(document):
    ns = {"w": "http://schemas.openxmlformats.org/wordprocessingml/2006/main"}
    with zipfile.ZipFile(document) as archive:
        body = ET.fromstring(archive.read("word/document.xml"))
    return [[["".join(t.text or "" for t in cell.findall(".//w:t", ns))
              for cell in row.findall("w:tc", ns)]
             for row in table.findall("w:tr", ns)]
            for table in body.findall(".//w:tbl", ns)]


if __name__ == "__main__":
    paper, = (PAPERS / "CSC-171").glob("ERDT*.docx")
    expected = pooled()
    if read_tables(paper) != expected:
        raise SystemExit("The paper tables differ from the archived analysis.")
    print(f"All {len(expected)} tables match the archived settings, training records and game analysis.")
