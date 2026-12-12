"""Wait for the fixed Phase 3 audit, then run the Phase 4 and 5 jobs locally."""
import argparse
from contextlib import contextmanager
from datetime import datetime
import os
from pathlib import Path
import statistics
import time

import playtest
import study_protocol as protocol
import study_runner as study


PILOT = "phase4-rehearsal"
SELECTION = "phase5-selection"
TIMEOUT = 86400
WORKERS = 14


def log(message):
    print(datetime.now().isoformat(timespec="seconds"), message, flush=True)


@contextmanager
def single_instance(folder):
    # The OS releases the file lock even if Windows restarts.
    with (folder / "runner.lock").open("a+b") as handle:
        handle.seek(0)
        if os.name == "nt":
            import msvcrt
            msvcrt.locking(handle.fileno(), msvcrt.LK_NBLCK, 1)
        else:
            import fcntl
            fcntl.flock(handle.fileno(), fcntl.LOCK_EX | fcntl.LOCK_NB)
        playtest.save(folder / "runner.json", {"pid": os.getpid(), "workers": WORKERS})
        yield


def complete(folder, total):
    report = folder / "REPORT.md"
    marker = f"{total:,} of {total:,} games verified. Complete. Every CSV row matched its saved history."
    return report.is_file() and marker in report.read_text(encoding="utf-8").splitlines()


def audit(folder, stage, p):
    plan = study.read(folder / "manifest.json")
    total = sum(protocol.summary(p)["planned_games"][stage].values())
    if (plan["study"] != stage or plan["protocol"] != p or plan["expected"] != total
            or plan["pilot"] != (stage == "rehearsal") or not complete(folder, total)):
        raise ValueError(f"{stage} incomplete or settings differ")
    study.audit_csv(folder, plan)
    log(f"Audited {total:,} {stage} games.")
    return plan


def run_stage(stage, name, engine, plan_only=False):
    args = ["study", "--study-stage", stage, "--run", name, "--godot", str(engine),
            "--workers", str(WORKERS), "--timeout", str(TIMEOUT)]
    if stage == "selection":
        args.append("--full-training")
    if plan_only:
        args.append("--plan")
    if playtest.main(args):
        raise RuntimeError(f"{stage} did not finish")
    return playtest.OUTPUT / name


def pilot_spread(folder, plan):
    # Compare two independent shuffles for the same opponent, keeping both openers.
    p = plan["protocol"]
    root = p["stages"]["rehearsal"]["root"]
    original = study.baselines()
    gaps = []
    for role, subject, realm in protocol.cases(p, "rehearsal"):
        path = folder / "lineages" / f"{root}-{subject}-{realm}"
        previous = original[subject, realm]
        used = set()
        for i, seed in enumerate(protocol.cycle_roots(root), 1):
            report = study.read(path / f"cycle-{i}" / "checkpoint.json")["report"]
            job = dict(pilot=True, strength=True, seed=seed, school=subject, realm=realm, boss=False)
            study.check_cycle(job, report, previous, used)
            previous = report["checkpoint"]
            protocol.profile_changes(p, role, "C", original[subject, realm], previous)
            wins = report["test"]["selected"]["matchups"]
            if len(wins) != 4:
                raise ValueError("Expected two opponents and two shuffles per opponent")
            gaps.extend(50 * abs(a - b) for a, b in zip(wins[:2], wins[2:]))
    return statistics.mean(gaps)


def time_cycle(folder, plan, engine):
    # A fresh full-size cycle on the rehearsal root. Never seed selection from it.
    row = next(r for r in protocol.schedule(plan["protocol"], "rehearsal")
               if r["subject"] == "earth" and r["realm"] == 5)
    path = folder / "timing-earth-5"
    direct = str(engine).replace("_console.exe", ".exe")
    study.lineage(path, row, dict(plan, pilot=False), direct, TIMEOUT,
                  study.baselines()["earth", 5], first_cycle_only=True)
    checkpoint = study.read(path / "cycle-1" / "checkpoint.json")
    options = checkpoint["report"]["options"]
    if [int(options[k]) for k in ("population", "generations", "pairs")] != [6, 10, 3]:
        raise ValueError("Timing run used unexpected training settings")
    return checkpoint["seconds"]


def record_plan(folder, p, seconds, spread, pilot):
    counts = protocol.summary(p)["planned_games"]
    cycles = len(list(protocol.cases(p, "selection"))) * len(p["study_roots"]) * 3
    # Estimate comparison throughput from the sum of observed decision times.
    work = sum(sum(sum(t["times_us"]) for t in r["history"]["turns"])
               for file in (pilot / "deals").glob("*/result.json") for r in study.read(file)["rows"])
    per_game = work / 1e6 / WORKERS / sum(counts["rehearsal"].values())
    estimate = dict(protocol=p, workers=WORKERS, full_cycles=cycles, earth_5_cycle_seconds=seconds,
                    training_games=protocol.summary(p)["training_games"],
                    pilot_mean_absolute_shuffle_gap_pp=spread, planned_games=counts,
                    training_worker_hours=seconds * cycles / 3600,
                    estimated_training_hours=seconds * cycles / 3600 / WORKERS,
                    estimated_comparison_hours={"selection": per_game * sum(counts["selection"].values()) / 3600})
    playtest.save(folder / "phase5-plan.json", estimate)
    log(f"Ideal training hours across {WORKERS} workers: {estimate['estimated_training_hours']:.1f}. "
        f"Pilot mean absolute shuffle gap: {spread:.1f} pp. Retaining the fixed protocol.")


def run(folder, engine, plan_only=False):
    p = study.read(protocol.MEDIUM)
    base_protocol = study.read(protocol.STRENGTH)
    protocol.validate(p)
    base = playtest.OUTPUT / "phase3-fixed"
    baseline = study.read(base / "manifest.json")
    if baseline["protocol"] != base_protocol or baseline["study"] != "development" or baseline["expected"] != 10368:
        raise ValueError("Unexpected Phase 3 manifest")
    pilot = run_stage("rehearsal", PILOT, engine, True)
    selection = run_stage("selection", SELECTION, engine, True)
    if any(study.read(f / "manifest.json")["engine"] != baseline["engine"] for f in (pilot, selection)):
        raise ValueError("Godot version differs from Phase 3")
    if plan_only:
        return
    log(f"Waiting for Phase 3 completion and CSV audit. Phases 4 and 5 will use up to {WORKERS} workers. "
        f"Phase 5 training battles: {protocol.summary(p)['training_games']:,}. "
        f"Training recovery enabled with {p['retry_limit']} automatic retry per cycle.")
    while not complete(base, 10368):
        time.sleep(30)
    audit(base, "development", base_protocol)
    study.wait_if_paused()
    log("Phase 4: running nine pilot cases.")
    if not complete(pilot, 1728):
        run_stage("rehearsal", PILOT, engine)
    plan = audit(pilot, "rehearsal", p)
    spread = pilot_spread(pilot, plan)
    log("Phase 4: timing one full cycle for Earth, realm 5.")
    seconds = time_cycle(folder, plan, engine)
    record_plan(folder, p, seconds, spread, pilot)
    study.wait_if_paused()
    log("Phase 5: starting medium training, profile lock and held-out comparisons.")
    run_stage("selection", SELECTION, engine)
    log("Phase 5 evaluation audited. No profiles installed.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", type=Path, required=True, help="Godot executable")
    parser.add_argument("--plan", action="store_true", help="Prepare manifests only")
    args = parser.parse_args()
    directory = playtest.OUTPUT / "study-handoff"
    directory.mkdir(parents=True, exist_ok=True)
    os.environ["STUDY_PAUSE_FILE"] = str(directory / "PAUSE")
    with single_instance(directory):
        run(directory, args.godot.resolve(strict=True), args.plan)
