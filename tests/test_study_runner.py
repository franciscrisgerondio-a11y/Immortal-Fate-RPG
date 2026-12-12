"""Unit checks plus an optional real two-run replay with --godot PATH."""
import csv
import itertools
import subprocess
import threading
import time
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch
from uuid import uuid4

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import playtest
import study_protocol as protocol
import study_runner as study


def fake_record(row):
    turn = dict(side=row["opener"], round=1, plays=["basic_strike"], times_us=[1234], hp=[10, 0])
    observed = dict(combos=0, overflow=0, spent=0)
    history = dict(turns=[turn], winner=0, rounds=1, observed=observed, missed=0, avoidable=0, wrath=0)
    return dict(assignment=row, type="battle", history=history)


class StudyTests(unittest.TestCase):
    def setUp(self):
        self.plan = dict(study="check", protocol=study.read(protocol.PROTOCOL), expected=32, pilot=True)
        self.batch = next(study.deals(self.plan))
        self.results = list(map(fake_record, self.batch))

    def development(self, count):
        self.plan.update(study="development", subjects=["blade"], realms=[1],
                         source="test", expected=192, pilot=False)
        return list(itertools.islice(study.deals(self.plan), count))

    def test_queue_barrier_checkpoints_and_csv_order(self):
        batches = self.development(12)
        barrier = threading.Barrier(6, timeout=10)
        arena_done = set()
        campaign = []
        workers = set()

        def simulate(exe, folder, args, timeout):
            rows = study.read(Path(args[-1]))["assignments"]
            budget = rows[0]["budget"]
            self.assertTrue(all(r["budget"] == budget for r in rows))
            if budget == "arena":
                workers.add(threading.get_ident())
                barrier.wait()
                arena_done.add(rows[0]["seed"])
            else:
                self.assertEqual(len(arena_done), 12)
                self.assertIs(threading.current_thread(), threading.main_thread())
                campaign.append(rows[0]["seed"])
            return list(map(fake_record, rows))

        with tempfile.TemporaryDirectory() as temp, patch.object(playtest, "source_hash", return_value="test"):
            root = Path(temp)
            with patch.object(study, "invoke", side_effect=simulate):
                self.assertEqual(study.collect(root, self.plan, "godot", 10, 6), 0)
            self.assertEqual(len(workers), 6)
            self.assertEqual(campaign, [b[0]["seed"] for b in batches])
            before = (root / "battles.csv").read_bytes()
            with patch.object(study, "invoke") as call:
                self.assertEqual(study.collect(root, self.plan, "godot", 10, 6), 0)
                call.assert_not_called()
            self.assertEqual(before, (root / "battles.csv").read_bytes())

    def test_resume_between_budgets_and_retry_full_deal_on_failure(self):
        batch = self.development(1)[0]
        arena = [fake_record(r) for r in batch if r["budget"] == "arena"]
        with tempfile.TemporaryDirectory() as temp, patch.object(playtest, "source_hash", return_value="test"):
            folder = Path(temp)
            item = (folder, batch, {})
            with patch.object(study, "invoke", return_value=arena):
                self.assertEqual(study.run_part(item, "arena", None, 1), arena)
            full = list(map(fake_record, batch))
            with patch.object(study, "invoke", side_effect=[ValueError("timeout"), full]) as call:
                self.assertEqual(list(study.play_wave([item], None, 1, 6, self.plan)), [(batch, full)])
            self.assertEqual(call.call_count, 2)
            self.assertEqual(study.read(folder / "failure-1.json")["budget"], "campaign")
            self.assertEqual(study.read(folder / "result.json")["attempt"], 2)

    def test_worker_defaults(self):
        self.assertEqual(playtest.arguments(["study", "--study-stage", "development"]).workers, 6)
        self.assertEqual(playtest.arguments(["study", "--study-stage", "check"]).workers, 1)
        for stage in ("rehearsal", "selection"):
            self.assertEqual(playtest.arguments(["study", "--study-stage", stage]).workers, 14)
        self.assertEqual(playtest.arguments(["balance"]).workers, 1)

    def test_interrupted_trainer_reuses_seed_input_and_separate_logs(self):
        plan = dict(protocol=study.read(protocol.MEDIUM))
        request, args = {"subject": "earth"}, ["--seed=123"]
        success = (0, [dict(type="training", report={"restored": 2})], [])
        for failure in [(-11, [], []), (3221225477, [], ["ERROR: crash"]),
                        ("timeout", [], []), (0, [], []), OSError("launch failed")]:
            with self.subTest(failure=failure), tempfile.TemporaryDirectory() as temp, patch.object(
                    playtest, "execute", side_effect=[failure, success]) as execute:
                cycle = Path(temp)
                data = study.train_cycle(cycle, request, args, plan, "tester", 7)
                self.assertEqual(execute.call_count, 2)
                first, second = (call.args for call in execute.call_args_list)
                self.assertNotEqual(first[1], second[1])
                self.assertEqual(first[2:], second[2:])
                self.assertEqual(study.read(cycle / "input.json"), request)
                self.assertEqual(data["report"]["restored"], 2)
                self.assertEqual(len(data["failures"]), 1)
                failure_data = study.read(cycle / data["failures"][0])
                self.assertEqual(first[1].name, failure_data["logs"])
                self.assertGreaterEqual(data["seconds"], failure_data["seconds"])

    def test_training_retries_stop_on_limit_or_changed_inputs(self):
        plan = dict(protocol=study.read(protocol.MEDIUM))
        with tempfile.TemporaryDirectory() as temp, patch.object(
                playtest, "execute", return_value=("timeout", [], [])) as execute:
            cycle = Path(temp)
            with self.assertRaisesRegex(RuntimeError, "retries exhausted"):
                study.train_cycle(cycle, {}, ["--seed=1"], plan, "tester", 7)
            self.assertEqual(execute.call_count, 2)
            self.assertFalse((cycle / "checkpoint.json").exists())
            with self.assertRaisesRegex(ValueError, "inputs changed"):
                study.train_cycle(cycle, {}, ["--seed=2"], plan, "tester", 7)
            self.assertEqual(execute.call_count, 2)
        with tempfile.TemporaryDirectory() as temp, patch.object(
                playtest, "execute", return_value=(1, [], ["ERROR: invalid checkpoint"])) as execute:
            with self.assertRaisesRegex(ValueError, "invalid checkpoint"):
                study.train_cycle(Path(temp), {}, [], plan, "tester", 7)
            execute.assert_called_once()

    def test_parallel_training_and_deals_share_fourteen_workers(self):
        p = study.read(protocol.STRENGTH)
        plan = dict(study="selection", subjects=p["schools"], realms=[1, 2],
                    protocol=p, source="test", pilot=False)
        # Keep two deals per case. Force 14 simultaneous training jobs and a mixed wave.
        batches = [b for b in itertools.islice(study.deals(plan), 15 * 48) if b[0]["seed"] % 128 < 2
                   and b[0]["opponent"] == "blade"]
        self.assertEqual(len(batches), 30)
        threads = set()
        trained = set()
        barrier = threading.Barrier(14, timeout=15)
        comparing = threading.Event()
        first = batches[0][0]["seed"]

        def train(path, row, *args):
            threads.add(threading.get_ident())
            if row["seed"] != batches[-2][0]["seed"]:
                barrier.wait()
            if row["seed"] == first:
                self.assertTrue(comparing.wait(15))
            trained.add(path.name)
            return {"key": path.name}

        def simulate(exe, folder, args, timeout):
            threads.add(threading.get_ident())
            comparing.set()
            request = study.read(Path(args[-1]))
            row = request["assignments"][0]
            name = f"{row['root']}-{row['subject']}-{row['realm']}"
            self.assertIn(name, trained)
            self.assertEqual(request["profiles"]["key"], name)
            return list(map(fake_record, request["assignments"]))

        with tempfile.TemporaryDirectory() as temp, patch.object(playtest, "source_hash", return_value="test"), \
                patch.object(study, "deals", return_value=batches), patch.object(study, "lineage", side_effect=train) as ga, \
                patch.object(study, "invoke", side_effect=simulate) as matches:
            def run():
                return list(study.completed_deals(Path(temp), plan, "godot", 10, 14, lambda msg: None))
            results = run()
            self.assertEqual([batch for batch, _ in results], batches)
            self.assertEqual(len(threads), 14)
            self.assertEqual(run(), results)
            self.assertEqual(ga.call_count, 15)
            self.assertEqual(matches.call_count, 30)

    def test_fixed_schedule_only_plays_arena(self):
        self.development(1)
        p = study.read(protocol.STRENGTH)
        self.plan.update(protocol=p, expected=96)
        self.assertEqual(protocol.summary(p)["planned_games"]["development"], {"rival": 10368})
        self.assertEqual(protocol.summary(p)["planned_games"]["rehearsal"], {"rival": 1728})
        self.assertEqual(set(p["study_roots"]) & set(study.read(protocol.PROTOCOL)["study_roots"]), set())

        def simulate(exe, folder, args, timeout):
            records = study.read(Path(args[-1]))["assignments"]
            self.assertEqual(len(records), 8)
            self.assertEqual({r["budget"] for r in records}, {"arena"})
            return list(map(fake_record, records))

        with tempfile.TemporaryDirectory() as temp, patch.object(playtest, "source_hash", return_value="test"):
            root = Path(temp)
            with patch.object(study, "invoke", side_effect=simulate) as calls:
                self.assertEqual(study.collect(root, self.plan, "godot", 10, 6), 0)
                self.assertEqual(calls.call_count, 12)
            self.assertIn("vs B (pp)", (root / "REPORT.md").read_text(encoding="utf-8"))
            self.assertEqual(study.rebuild(root, self.plan), 0)
        p["budgets"]["campaign"] = {"target_ms": 150}
        with self.assertRaises(ValueError):
            protocol.validate(p)

    def test_strength_freezes_nonweights(self):
        p = study.read(protocol.STRENGTH)
        base = study.baselines()["sword", 1]
        for role in ("boss", "rival"):
            for name, value in (("deck", []), ("width", 4), ("combo", 2), ("shares", []),
                                ("weights", [1] * 5), ("weights", [3] * 6)):
                with self.assertRaises(ValueError):
                    protocol.profile_changes(p, role, "C", base, dict(base, **{name: value}))
            changes = protocol.profile_changes(p, role, "D", base, dict(base, weights=[1] * 6))
            self.assertEqual(set(changes), {"weights"})

    def test_medium_scope_and_lock_before_evaluation(self):
        p = study.read(protocol.MEDIUM)
        summary = protocol.summary(p)
        self.assertEqual(summary["training_games"], 58320)
        self.assertEqual(summary["planned_games"]["selection"], {"rival": 10368})
        plan = dict(study="selection", subjects=p["pilot_schools"], realms=p["pilot_realms"],
                    protocol=p, source="test", pilot=False)
        all_batches = list(study.deals(plan))
        self.assertEqual(len(all_batches), 648)
        self.assertEqual(len({b[0]["seed"] for b in all_batches}), 648)
        self.assertEqual({b[0]["opponent"] for b in all_batches}, set(p["schools"]))
        batches = all_batches[::24]
        self.assertEqual(len(batches), 27)
        trained = set()

        def train(path, row, plan, exe, timeout, base):
            for i in (1, 2, 3):
                cycle = path / f"cycle-{i}"
                cycle.mkdir(parents=True, exist_ok=True)
                playtest.save(cycle / "checkpoint.json", {"seconds": 1})
            trained.add(path.name)
            return dict.fromkeys("ABCD", base)

        def simulate(exe, folder, args, timeout):
            self.assertEqual(len(trained), 27)
            self.assertEqual(set(study.read(root / "locked-profiles.json")), trained)
            return list(map(fake_record, study.read(Path(args[-1]))["assignments"]))

        with tempfile.TemporaryDirectory() as temp, patch.object(playtest, "source_hash", return_value="test"), \
                patch.object(study, "deals", return_value=batches), patch.object(study, "lineage", side_effect=train), \
                patch.object(study, "invoke", side_effect=simulate) as matches:
            root = Path(temp)
            def run():
                return list(study.completed_deals(root, plan, "godot", 10, 14, lambda msg: None))
            results = run()
            self.assertEqual([b for b, _ in results], batches)
            self.assertEqual(run(), results)
            self.assertEqual(matches.call_count, 27)
            playtest.save(root / "locked-profiles.json", {})
            with self.assertRaisesRegex(ValueError, "Locked profiles"):
                run()
            self.assertEqual(matches.call_count, 27)

    def test_medium_rejects_changed_experiment(self):
        p = study.read(protocol.MEDIUM)
        for wrong in (dict(population=12), dict(opponents=8), dict(generations=30), dict(validation_deals=4)):
            with self.assertRaises(ValueError):
                protocol.validate(dict(p, training=dict(p["training"], **wrong)))
        with self.assertRaises(ValueError):
            protocol.validate(dict(p, boss_cases={"echo_1": 2}))

    def test_limits_and_counts(self):
        p = self.plan["protocol"]
        summary = protocol.summary(p)
        for stage in ("development", "rehearsal", "selection"):
            plan = dict(self.plan, study=stage, subjects=p["schools"] + list(p["boss_cases"]), realms=p["realms"])
            self.assertEqual(sum(map(len, study.deals(plan))), sum(summary["planned_games"][stage].values()))
        with self.assertRaises(ValueError):
            next(study.deals(dict(self.plan, study="final")))

    def test_history_and_assignment_errors(self):
        study.verify(self.batch, self.results)
        for invalid in (self.results[:-1], self.results[:-1] + self.results[:1]):
            with self.assertRaises(ValueError):
                study.verify(self.batch, invalid)
        self.results[0]["history"]["winner"] = 1
        with self.assertRaisesRegex(ValueError, "remaining HP"):
            study.verify(self.batch, self.results)

    def test_retry_replays_every_assignment_and_keeps_failure(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            with patch.object(study, "invoke", side_effect=[self.results[:-1], self.results]) as invoke:
                rows = study.play_deal(folder, self.batch, {}, None, 1, 1)
            self.assertEqual(len(rows), 16)
            self.assertEqual(invoke.call_count, 2)
            self.assertTrue((folder / "failure-1.json").exists())
            self.assertEqual(study.read(folder / "result.json")["attempt"], 2)

    def test_partial_report_and_failed_deal(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            folder = root / "deals" / str(self.batch[0]["seed"])
            with patch.object(study, "invoke", side_effect=ValueError("timeout")):
                with self.assertRaisesRegex(ValueError, "incomplete"):
                    study.play_deal(folder, self.batch, {}, None, 1, 1)
            self.assertFalse((folder / "result.json").exists())
            self.assertEqual(study.rebuild(root, self.plan), 1)
            self.assertIn("Selection blocked", (root / "REPORT.md").read_text(encoding="utf-8"))

    def test_csv_audit_and_tampering(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            for batch in study.deals(self.plan):
                folder = root / "deals" / str(batch[0]["seed"])
                folder.mkdir(parents=True)
                playtest.save(folder / "result.json", {"rows": list(map(fake_record, batch))})
            self.assertEqual(study.rebuild(root, self.plan), 0)
            path = root / "battles.csv"
            path.write_text(path.read_text().replace("fire", "wood", 1))
            with self.assertRaisesRegex(ValueError, "CSV mismatch"):
                study.audit_csv(root, self.plan)

    def test_test_scores_cannot_advance_a_cycle(self):
        base = study.baselines()["fire", 1]
        elite = dict(tactics=base["weights"], combo_priority=1.8, beam_width=6,
                     shares=base["shares"], deck=base["deck"])
        report = dict(initial=base, elites=[dict(candidate=elite)], selected=-1, test={"score": 500})
        self.assertEqual(study.selected_profile(report), base)
        report["selected"] = 0
        c = study.selected_profile(report)
        report["test"]["score"] = -500
        self.assertEqual(c, study.selected_profile(report))
        self.assertNotEqual(base, c)


def evidence(root):
    """Independently reconcile the CSV with every battle before comparing replays."""
    plan = study.read(root / "manifest.json")
    with (root / "battles.csv").open(encoding="utf-8") as file:
        csv_rows = list(csv.DictReader(file))
    assert len(csv_rows) == plan["expected"] == 32
    evidence_rows = []
    retained = changed = False
    for batch in study.deals(plan):
        first = batch[0]
        path = root / "lineages" / f"{first['root']}-fire-1"
        previous = study.baselines()["fire", 1]
        profiles = {"A": previous, "B": previous}
        for cycle in (1, 2, 3):
            data = study.read(path / f"cycle-{cycle}" / "checkpoint.json")
            report = data["report"]
            assert previous == report["initial"]
            assert report["objective"] == "win_rate" and not report["approved"]
            assert set(data["changes"]) <= {"weights"}
            scores = [report["incumbent"], *report["elites"]]
            assert all(abs(r["score"] - 100 * r["wins"] / r["games"]) < 1e-6 for r in scores)
            assert report["selected"] == max(range(3), key=lambda j: scores[j]["wins"]) - 1
            retained |= data["retained"]
            previous = report["checkpoint"]
            if cycle == 1:
                profiles["C"] = previous
        profiles["D"] = previous
        changed |= profiles["C"] != profiles["D"]
        folder = root / "deals" / str(first["seed"])
        assert study.read(folder / "request.json")["profiles"] == profiles
        for row in study.read(folder / "result.json")["rows"]:
            line = csv_rows.pop(0)
            history = row["history"]
            assert line["group"] == row["assignment"]["group"]
            assert int(line["won"]) == int(history["winner"] == int(line["seat"]))
            assert int(line["rounds"]) == history["turns"][-1]["round"]
            for turn in history["turns"]:
                del turn["times_us"]
            evidence_rows.append(row)
        evidence_rows.append(profiles)
    assert retained and changed
    return evidence_rows


def replay(godot):
    runs = []
    for workers in (1, 14):
        name = "study-check-" + uuid4().hex[:10]
        if playtest.main(["study", "--study-stage", "check", "--run", name, "--godot", godot,
                          "--workers", str(workers)]):
            raise RuntimeError("Study check failed")
        runs.append(evidence(playtest.OUTPUT / name))
    assert runs[0] == runs[1]
    print("PASS two independent runs match on all checkpoints, moves and outcomes")


def recovery_check(godot):
    """Interrupt only our disposable Godot child and compare with a clean control."""
    plan = dict(study="check", protocol=study.read(protocol.MEDIUM), pilot=True)
    row = next(study.deals(plan))[0]
    exe = godot.replace("_console.exe", ".exe")
    root = playtest.OUTPUT / ("recovery-check-" + uuid4().hex[:10])
    cycle = root / "interrupted" / "cycle-1"
    original_run = subprocess.run

    def interrupt(command, **kwargs):
        if (cycle / "evaluations" / "002.bin").exists():
            return original_run(command, **kwargs)
        deadline = time.monotonic() + kwargs.pop("timeout")
        with subprocess.Popen(command, **kwargs) as child:
            while child.poll() is None and time.monotonic() < deadline:
                if (cycle / "evaluations" / "002.bin").exists():
                    child.kill()
                    return subprocess.CompletedProcess(command, child.wait())
                time.sleep(0.02)
            if child.poll() is None:
                child.kill()
            raise RuntimeError("Could not inject the isolated training interruption")

    def run(name):
        return study.lineage(root / name, row, plan, exe, 180, study.baselines()["fire", 1],
                             first_cycle_only=True)

    with patch.object(subprocess, "run", side_effect=interrupt):
        resumed = run("interrupted")
    assert resumed == run("control")
    saved = study.read(cycle / "checkpoint.json")
    assert len(saved["failures"]) == 1 and saved["report"]["restored"] >= 2
    control = study.read(root / "control" / "cycle-1" / "checkpoint.json")["report"]
    for report in [saved["report"], control]:
        report["options"].pop("study")
        report.pop("restored")
        results = [g["best"] for g in report["training"]] + report["elites"] + [report["incumbent"]]
        results += [report["test"][k] for k in ("incumbent", "selected") if k in report["test"]]
        for stats in results:
            for key in ("p50_us", "p95_us", "p100_us"):
                stats.pop(key)
    assert saved["report"] == control
    with patch.object(study, "invoke") as invoke:
        assert run("interrupted") == resumed
        invoke.assert_not_called()
    # Alter only a disposable copy. Never touch either verified checkpoint.
    bad = root / "corrupt" / "cycle-1"
    invoke = study.invoke

    def corrupt(*args):
        (bad / "evaluations").mkdir()
        (bad / "evaluations" / "001.bin").write_bytes((cycle / "evaluations" / "001.bin").read_bytes()[:-1])
        return invoke(*args)

    try:
        with patch.object(study, "invoke", side_effect=corrupt):
            run("corrupt")
    except ValueError as error:
        assert "Invalid or unwritable training recovery checkpoint" in str(error)
    else:
        raise AssertionError("Corrupt training evaluation was accepted")
    assert not (bad / "checkpoint.json").exists()
    print("PASS recovered trainer matched control and rejected a corrupt evaluation")


def medium_check(godot):
    # Exercise a complete v3 cycle only at the engineering budget, outside study roots.
    plan = dict(study="check", protocol=study.read(protocol.MEDIUM), pilot=False)
    row = dict(stage="check", role="rival", root=204003, subject="earth", realm=5)
    path = playtest.OUTPUT / ("medium-check-" + uuid4().hex[:10])
    study.lineage(path, row, plan, godot.replace("_console.exe", ".exe"), 1800,
                  study.baselines()["earth", 5], first_cycle_only=True)
    data = study.read(path / "cycle-1" / "checkpoint.json")["report"]
    assert sum(g["best"]["games"] for g in data["training"]) * int(data["options"]["population"]) == 720
    assert data["incumbent"]["games"] == data["test"]["selected"]["games"] == 16
    print("PASS medium cycle with 720 training games and a four-opponent holdout at 80 actions")


if __name__ == "__main__":
    if sys.argv[1:2] == ["--godot"]:
        recovery_check(sys.argv[2])
        replay(sys.argv[2])
        medium_check(sys.argv[2])
    else:
        unittest.main()
