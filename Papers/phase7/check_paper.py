"""Recompute both CSC 171 tables from archived games and verify the editable paper."""
from pathlib import Path
import sys
import xml.etree.ElementTree as ET
import zipfile

PAPERS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(PAPERS / "phase6"))
import analyze


def tables(summary):
    rates, stats = summary["overall"], summary["diagnostics"]
    outcomes = []
    gains = []
    for g in "ABCD":
        outcomes.append([g, f"{rates[g + '_wins']:,}", f"{rates[g + '_pct']:.2f}",
                         str(stats[g]["avoidable"]), f"{stats[g]['p95_ms'] / 1000:.3f}"])
    for a, b in analyze.PAIRS:
        low, high = summary["ci95_pp"][a + b]
        gains.append([f"{a} − {b}", str(rates[a + "_wins"] - rates[b + "_wins"]),
                      f"{rates[a + b + '_pp']:.2f}", f"{low:.2f}", f"{high:.2f}"])
    return [outcomes, gains]


def read_tables(document):
    ns = {"w": "http://schemas.openxmlformats.org/wordprocessingml/2006/main"}
    with zipfile.ZipFile(document) as archive:
        body = ET.fromstring(archive.read("word/document.xml"))
    return [[["".join(t.text or "" for t in cell.findall(".//w:t", ns))
              for cell in row.findall("w:tc", ns)]
             for row in table.findall("w:tr", ns)[2:]]
            for table in body.findall(".//w:tbl", ns)]


if __name__ == "__main__":
    paper, = (PAPERS / "CSC-171").glob("ERDT*.docx")
    summary, _ = analyze.analyze()
    if read_tables(paper) != tables(summary):
        raise SystemExit("The paper tables differ from the archived analysis.")
    print("Both paper tables match the 10,368 audited games and 10,000 bootstrap samples.")
