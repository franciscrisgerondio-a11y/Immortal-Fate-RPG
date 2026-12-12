import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import study_handoff as chain


class HandoffTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.p = chain.study.read(chain.protocol.MEDIUM)
        self.base = self.root / "phase3-fixed"
        self.pilot = self.root / chain.PILOT
        self.selection = self.root / chain.SELECTION
        for path, stage, count in [(self.base, "development", 10368), (self.pilot, "rehearsal", 1728),
                                   (self.selection, "selection", 10368)]:
            path.mkdir()
            p = chain.study.read(chain.protocol.STRENGTH) if stage == "development" else self.p
            chain.playtest.save(path / "manifest.json", dict(study=stage, expected=count, protocol=p,
                                pilot=stage == "rehearsal", engine="test"))
        self.events = []

    def finish(self, path, count):
        (path / "REPORT.md").write_text(
            f"{count:,} of {count:,} games verified. Complete. Every CSV row matched its saved history.")

    def launch(self, args):
        self.assertEqual(args[args.index("--workers") + 1], "14")
        stage = args[args.index("--study-stage") + 1]
        if "--plan" not in args:
            self.events.append(stage)
            if stage == "selection":
                self.assertIn("--full-training", args)
                self.assertTrue((self.root / "phase5-plan.json").is_file())
            else:
                self.assertNotIn("--full-training", args)
                self.finish(self.pilot, 1728)
        return 0

    def run_queue(self):
        with patch.object(chain.playtest, "OUTPUT", self.root), patch.object(
                chain.playtest, "main", side_effect=self.launch):
            chain.run(self.root, Path("fake"))

    def test_wait_then_timing_before_selection(self):
        def wait(seconds):
            self.assertEqual(self.events, [])
            self.finish(self.base, 10368)

        def timing(*args):
            self.events.append("timing")
            return 120

        with patch.object(chain.time, "sleep", side_effect=wait), patch.object(
                chain.study, "audit_csv", side_effect=lambda path, plan: self.events.append("audit-" + plan["study"])
                ), patch.object(chain, "pilot_spread", return_value=15), patch.object(chain, "time_cycle", timing):
            self.run_queue()
        self.assertEqual(self.events, ["audit-development", "rehearsal", "audit-rehearsal", "timing", "selection"])
        schedule = chain.study.read(self.root / "phase5-plan.json")
        self.assertEqual(schedule["full_cycles"], 81)
        self.assertEqual(schedule["training_games"], 58320)
        self.assertEqual(schedule["workers"], 14)
        self.assertAlmostEqual(schedule["estimated_training_hours"] * 14, schedule["training_worker_hours"])

    def test_reject_partial_and_failed_audit(self):
        (self.base / "REPORT.md").write_text("10,368 of 10,368 games verified. Partial results. Selection blocked.")
        self.assertFalse(chain.complete(self.base, 10368))
        self.finish(self.base, 10368)
        with patch.object(chain.study, "audit_csv", side_effect=ValueError("mismatch")):
            with self.assertRaisesRegex(ValueError, "mismatch"):
                self.run_queue()
        self.assertEqual(self.events, [])

    def test_failed_pilot_never_starts_timing_or_selection(self):
        self.finish(self.base, 10368)
        with patch.object(chain.study, "audit_csv", side_effect=[None, ValueError("pilot mismatch")]):
            with self.assertRaisesRegex(ValueError, "pilot mismatch"):
                self.run_queue()
        self.assertEqual(self.events, ["rehearsal"])

    def test_timing_uses_one_fresh_rehearsal_cycle(self):
        row = next(chain.protocol.schedule(self.p, "rehearsal"))
        plan = chain.study.read(self.pilot / "manifest.json")
        baseline = chain.study.baselines()[row["subject"], row["realm"]]
        with patch.object(chain.study, "invoke", return_value=[dict(type="training", report=dict(
                initial=baseline, checkpoint=baseline, selected=-1, elites=[]))]) as engine, patch.object(
                chain.study, "check_cycle"):
            chain.study.lineage(self.root, row, dict(plan, pilot=False), "test", 60, baseline, first_cycle_only=True)
        self.assertEqual(engine.call_count, 1)
        self.assertNotIn("--pilot=true", engine.call_args.args[2])
        for setting in ("--generations=10", "--population=6", "--pairs=3"):
            self.assertIn(setting, engine.call_args.args[2])
        self.assertIn("--seed=2020011", engine.call_args.args[2])
        self.assertFalse((self.root / "cycle-2").exists())

    def test_single_instance_releases_lock(self):
        with chain.single_instance(self.root):
            with self.assertRaises(OSError), chain.single_instance(self.root):
                self.fail("Duplicate scheduler")
        with chain.single_instance(self.root):
            self.assertTrue((self.root / "runner.json").exists())
