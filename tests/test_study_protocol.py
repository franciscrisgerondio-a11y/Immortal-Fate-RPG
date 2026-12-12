"""Audit Phase 2 without starting any game or generating reserved test deals."""
import hashlib
import itertools
import json
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import study_protocol as study


class StudyProtocolTests(unittest.TestCase):
    def setUp(self):
        self.p = json.loads(study.PROTOCOL.read_text(encoding="utf-8"))

    def test_version_one_commitment(self):
        # A change of protocol needs a new version before collecting results.
        self.assertEqual(hashlib.sha256(study.PROTOCOL.read_bytes()).hexdigest(),
                         "0764ad2721793975cfe934e2ba234ba765bd55ee9287f4c1c7b3f0f694b6e033")
        result = study.summary(self.p)
        self.assertEqual(result["planned_games"]["final"], {"rival": 829440, "boss": 71424})
        seeds = [s for chain in result["training_roots_by_repeat"].values() for s in chain]
        self.assertEqual(len(set(seeds)), 9)
        self.assertEqual(study.cycle_roots(103001), [1030011, 1030012, 1030013])

    def test_previews_have_unique_deals_and_all_matched_assignments(self):
        seen = set()
        for stage in ("development", "rehearsal", "selection"):
            spec = self.p["stages"][stage]
            counts = {}
            assignments = study.schedule(self.p, stage)
            for seed, batch in itertools.groupby(assignments, lambda row: row["seed"]):
                self.assertNotIn(seed, seen)
                seen.add(seed)
                self.assertEqual(seed // study.BLOCK, spec["block"])
                rows = list(batch)
                first = rows[0]
                role = first["role"]
                counts[role] = counts.get(role, 0) + len(rows)
                for name in ("stage", "root", "role", "subject", "realm", "opponent"):
                    self.assertEqual({r[name] for r in rows}, {first[name]})
                expected = list(itertools.product(("arena", "campaign"),
                                (1,) if role == "boss" else (0, 1), (0, 1), spec["groups"]))
                self.assertEqual([(r["budget"], r["seat"], r["opener"], r["group"]) for r in rows], expected)
            self.assertEqual(counts, study.summary(self.p)["planned_games"][stage])

    def test_final_is_closed_and_mixed_decks_are_held_back(self):
        with self.assertRaises(ValueError):
            next(study.schedule(self.p, "final"))
        self.assertEqual(len(list(study.opponents(self.p, "selection", 9))), 12)
        self.assertEqual(len(list(study.opponents(self.p, "final", 3))), 12)
        self.assertEqual(len(set(study.opponents(self.p, "final", 4))), 24)

    def test_invalid_reservations(self):
        for field, bad in (("block", 6), ("deals_per_opponent", 129), ("groups", ["B"])):
            p = json.loads(study.PROTOCOL.read_text())
            p["stages"]["selection"][field] = bad
            with self.assertRaises(ValueError):
                study.validate(p)
        self.p["study_roots"][0] = self.p["stages"]["rehearsal"]["root"]
        with self.assertRaises(ValueError):
            study.validate(self.p)

    def test_profile_controls(self):
        original = {"deck": ["fire_a1"], "shares": [0.25] * 4, "combo": 1.0}
        changed = dict(original, deck=["fire_a2"], combo=1.2)
        for group in ("A", "B"):
            with self.assertRaises(ValueError):
                study.profile_changes(self.p, "rival", group, original, changed)
        for group in ("C", "D"):
            diff = study.profile_changes(self.p, "rival", group, original, changed)
            self.assertEqual(set(diff), {"deck", "combo"})
            self.assertEqual(diff["combo"], {"before": 1.0, "after": 1.2})
            for role, fixed in (("boss", False), ("rival", True)):
                with self.assertRaises(ValueError):
                    study.profile_changes(self.p, role, group, original, changed, tactics_only=fixed)

    def test_target_gap_is_symmetric_and_role_specific(self):
        for role, target in (("boss", 65), ("rival", 50)):
            for wins in (target - 5, target + 5):
                self.assertEqual(study.target_gap(self.p, role, dict(games=100, wins=wins, aborted=0)), 5)

    def test_selection_requires_benefit_safety_and_speed(self):
        base = dict(games=192, wins=110, aborted=0, missed=0, avoidable=0, short=0, wrath=0, p95_us=190000)
        better = dict(base, wins=104, p95_us=200000)

        def check(**changes):
            return study.selection_check(self.p, "rival", base, dict(better, **changes), stage="selection")

        self.assertTrue(check()["eligible"])
        self.assertFalse(check(wins=105)["eligible"])
        self.assertFalse(check(p95_us=200001)["eligible"])
        for metric in self.p["no_increase"]:
            self.assertEqual(check(**{metric: 1})["reasons"], [metric])
        for bad in (dict(aborted=1), dict(games=191), dict(wins=193), dict(missed=-1)):
            with self.assertRaises(ValueError):
                check(**bad)
        for stage in ("development", "rehearsal", "final"):
            with self.assertRaises(ValueError):
                study.selection_check(self.p, "rival", base, better, stage=stage)


if __name__ == "__main__":
    unittest.main()
