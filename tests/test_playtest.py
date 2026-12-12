"""Pure reporting and scheduling tests. Run with python tests/test_playtest.py."""
import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from playtest import arguments, jobs, report, save, validate
from playtest_report import balance_summary

SCHOOLS = "blade spear sword fist palm finger fire water thunder wind earth wood".split()
CATALOG = {"schools": SCHOOLS, "presets": ["Balanced", "Guardian", "Mystic", "Vanguard"],
           "realms": 9, "requests": {s + "_" + slot: ["test", 1, "field"] for s in SCHOOLS
                                      for slot in "s1 s2 s3 s4 s5 s6 d1 d2".split()}}


class PlaytestTests(unittest.TestCase):
    def test_default_plan(self):
        plan = jobs(arguments(["all"]), CATALOG)
        runs = [j for j in plan.values() if j["kind"] == "campaign"]
        self.assertEqual(len({(j["school"], j["preset"], j["oath"]) for j in runs}), 144)
        self.assertTrue(all(j["chapters"] == 9 for j in runs))
        routes = [j for j in plan.values() if j["kind"] == "quests"]
        self.assertEqual(len(routes), 13)
        self.assertEqual(sum(len(j["targets"]) == 96 for j in routes), 1)
        self.assertEqual({q for j in routes if len(j["targets"]) == 8 for q in j["targets"]}, set(CATALOG["requests"]))
        self.assertTrue(all(q.split("_")[0] != j["school"] for j in routes if len(j["targets"]) == 8 for q in j["targets"]))
        self.assertEqual(sum(j.get("expected", 0) for j in plan.values()), 2052)
        self.assertEqual(sum(j["kind"] == "training" for j in plan.values()), 108)
        for j in plan.values():
            if j["kind"] != "training":
                self.assertNotIn("res://tools/trainCombat.gd", j["args"])
            else:
                self.assertIn("--isolated=true", j["args"])

    def test_selectors(self):
        with self.assertRaises(ValueError):
            jobs(arguments(["campaigns", "--schools", "sword,sword"]), CATALOG)
        with self.assertRaises(ValueError):
            jobs(arguments(["quests", "--scope", "wood", "--focus", "palm_s5"]), CATALOG)
        plan = jobs(arguments(["campaigns", "--schools", "wind", "--presets", "Mystic", "--oaths", "bind"]), CATALOG)
        self.assertEqual(list(plan), ["campaign-wind-Mystic-bind-9"])

    def test_claim_requires_evidence(self):
        job = dict(kind="quests", school="wind", preset="Mystic", oath="bind", chapters=1, targets=["wind_s1"])
        rows = [dict(type="start", stage=1, battles=0, resumed=False), dict(type="battle", won=True),
                dict(type="chapter", chapter=1), dict(type="requests"),
                dict(type="request", id="wind_s1", status="claimed", progress=1, unlocked=True, owned=1),
                dict(type="campaign", verified=True, resumed=False, battles=1, defeats=0, **job)]
        self.assertIn("unverified claim", validate(job, rows, CATALOG))
        rows.insert(1, dict(type="claim", id="wind_s1"))
        self.assertFalse(validate(job, rows, CATALOG))
        rows[-1]["resumed"] = True
        self.assertTrue(validate(job, rows, CATALOG))
        rows[-1]["resumed"] = False
        rows[-2]["status"] = "unlocked without claim"
        self.assertEqual(validate(job, rows, CATALOG), "incomplete requests")

    def test_pairs_and_boundary(self):
        job = dict(kind="balance", realm=1, mirrors=50, cross=1, expected=100)
        catalog = dict(schools=["blade"])
        series = dict(type="series", realm=1, left="blade", right="blade", games=100, left_wins=50,
                      first=47, paired_first=[1] * 47 + [0] * 3, cards={}, rounds=800)
        rows = [series, dict(type="balance", games=100, reply_searches=2)]
        self.assertFalse(validate(job, rows, catalog))
        self.assertTrue(validate(job, [series, *rows], catalog))
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            (root / "sample").mkdir()
            for wins, expected in [(46, 1), (47, 0), (53, 0), (54, 1)]:
                series.update(first=wins, paired_first=[2] * (wins // 2) + [1] * (wins % 2) + [0] * (50 - (wins + 1) // 2))
                save(root / "sample/result.json", dict(rows=rows, status="passed"))
                self.assertEqual(report(root, {"jobs": {"sample": job}}, strict=True), expected)
            series["paired_first"].pop()
            self.assertTrue(validate(job, rows, catalog))

    def test_cross_school_seats_and_totals(self):
        catalog = dict(CATALOG, schools=["blade", "fist"])
        job = jobs(arguments(["balance", "--cross-pairs", "2", "--mirror-pairs", "1"]), catalog)["balance-1"]
        base = dict(type="series", realm=1, games=2, left_wins=1, first=1, paired_first=[1], cards={}, rounds=12)
        cross = dict(base, left="blade", right="fist", games=4, left_wins=3, first=2,
                     paired_first=[1, 1], deals=[[123, 1], [123, 0]])
        series = [dict(base, left=s, right=s) for s in catalog["schools"]] + [cross]
        rows = series + [dict(type="balance", games=8, reply_searches=10)]
        self.assertFalse(validate(job, rows, catalog))
        self.assertEqual(balance_summary(series)["overall"], [["blade", 4, 3, 75], ["fist", 4, 1, 25]])
        for second in ([123, 1], [124, 0]):
            cross["deals"][1] = second
            self.assertEqual(validate(job, rows, catalog), "deal did not change seats")

    def test_combined_claims_cannot_pass_single_save(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            manifest = {"catalog": CATALOG, "jobs": {}}
            for school in SCHOOLS:
                path = root / school
                path.mkdir()
                ids = [q for q in CATALOG["requests"] if q.startswith(school + "_")]
                manifest["jobs"][school] = {"kind": "quests", "targets": ids, "chapters": 9}
                save(path / "result.json", dict(status="passed", rows=[
                    dict(type="request", id=q, status="claimed", progress=1) for q in ids]))
            self.assertEqual(report(root, manifest), 0)
            summary = json.loads((root / "summary.json").read_text(encoding="utf-8"))
            self.assertEqual(len(summary["claimed"]), 96)
            self.assertFalse(summary["all_in_one"])
            manifest["jobs"]["unfinished"] = {"kind": "balance"}
            self.assertEqual(report(root, manifest), 1)


if __name__ == "__main__":
    unittest.main()
