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
    rates = summary["overall"]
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
    for g in "ABCD":
        n, wins = rates["games_per_group"], rates[g + "_wins"]
        outcomes.append([g, f"{wins:,}", f"{n - wins:,}", f"{rates[g + '_pct']:.2f}"])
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
    return [presets, outcomes, gains, repeats, cases, efficiency]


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
    for expression in ("III. CONCEPTUAL FRAMEWORK", "E = JG / H", "Minutes per point per run = 60H / (JG)"):
        if expression not in body:
            raise ValueError(f"Check the stage comparison in the manuscript: {expression}")
    cited = {int(n) for group in re.findall(r"\[([0-9, ]+)\]", body) for n in group.split(",")}
    numbered = [int(n) for n in re.findall(r"^\[(\d+)\]", refs, re.M)]
    if numbered != list(range(1, 23)) or cited != set(numbered):
        raise ValueError("Missing or unused reference")
    if len(tree.findall(".//w:drawing", ns)) != 4 or len(re.findall(r"^Fig\. \d+\.", body, re.M)) != 4:
        raise ValueError("Expected four illustrations and captions")
    if len(re.findall(r"^Algorithm \d+", body, re.M)) != 1:
        raise ValueError("Expected one numbered algorithm")


if __name__ == "__main__":
    paper = PAPERS / "CSC-171/Short/CSC-171-Gerondio-2-Revised.docx"
    check_manuscript(paper)
    expected = pooled()
    if read_tables(paper) != expected:
        raise SystemExit("The paper tables differ from the archived analysis.")
    print(f"All {len(expected)} tables match the reference layouts and recalculated experimental results.")
