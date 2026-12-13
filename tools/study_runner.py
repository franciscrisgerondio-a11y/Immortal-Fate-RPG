"""Offline study execution. The comparison unit is a whole matched deal."""
import csv
import hashlib
import itertools
import json
import math
import os
import platform
import subprocess
import time
from collections import Counter, defaultdict, deque
from concurrent.futures import FIRST_COMPLETED, ThreadPoolExecutor, as_completed, wait

import playtest
import study_protocol as protocol


def wait_if_paused():
    marker = os.environ.get("STUDY_PAUSE_FILE")
    if marker and os.path.isfile(marker):
        print("Paused at a checkpoint. Waiting for", marker, "to be removed.", flush=True)
        while os.path.isfile(marker):
            time.sleep(15)


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def inputs(profile):
    return {k: profile[k] for k in ("school", "realm", "stage", "weights", "combo", "width", "shares", "deck")}


def baselines():
    rows = map(json.loads, protocol.BASELINE.read_text(encoding="utf-8").splitlines())
    return {(s["school"], s["realm"]): inputs(s) for s in rows if "deck" in s}


def deals(plan):
    p, stage = plan["protocol"], plan["study"]
    if stage == "check":
        # Two independent engineering repeats, outside all four protocol blocks.
        for root in ((204001, 204002) if protocol.strength(p) else (104001, 104002)):
            yield [dict(stage=stage, root=root, role="rival", subject="fire", realm=1, opponent="earth",
                        seed=11 * protocol.BLOCK + root, budget="check", seat=seat, opener=opener, group=group)
                   for seat, opener, group in itertools.product((0, 1), (0, 1), "ABCD")]
        return
    seen = set()
    assignments = protocol.schedule(p, stage, extension=plan.get("extension"))
    for seed, rows in itertools.groupby(assignments, lambda x: x["seed"]):
        batch = list(rows)
        if seed in seen:
            raise ValueError(f"Repeated deal {seed}")
        seen.add(seed)
        if batch[0]["subject"] in plan["subjects"] and batch[0]["realm"] in plan["realms"]:
            yield batch


class WorkerInterrupted(ValueError):
    """The child process failed to return a complete response."""


def invoke(exe, folder, args, timeout):
    code, records, errors = playtest.execute(exe, folder, args, timeout)
    # Crashes may also leave diagnostics in the log. Keep explicit script
    # failures (normal exit or exit 1) separate from OS signals and timeouts.
    if code and code != 1:
        raise WorkerInterrupted(f"Godot exit {code}")
    if errors:
        raise ValueError(errors[0])
    if code:
        raise WorkerInterrupted(f"Godot exit {code}")
    return records


def selected_profile(report):
    """Only the validation selection can advance the chain."""
    current = report["initial"]
    if report["selected"] == -1:
        return current
    elite = report["elites"][report["selected"]]["candidate"]
    return dict(current, weights=elite["tactics"], combo=elite["combo_priority"],
                width=elite["beam_width"], deck=elite["deck"], shares=elite["shares"])


def check_cycle(job, report, previous, used):
    reason = playtest.validate_training(job, report)
    if reason:
        raise ValueError(reason)
    if report["initial"] != previous or report["checkpoint"] != selected_profile(report):
        raise ValueError("Broken checkpoint lineage")
    for seeds in [*(g["seeds"] for g in report["training"]), report["validation_seeds"], report["test"]["seeds"]]:
        if used.intersection(seeds):
            raise ValueError("Trainer deal reused across cycles")
        used.update(seeds)


def train_cycle(cycle, request, args, plan, exe, timeout):
    """Retry a failed worker in its original slot, with the exact same cycle inputs."""
    cycle.mkdir(exist_ok=True, parents=True)
    job = cycle / "input.json"
    contract = cycle / "recovery.json"
    identity = dict(source=plan.get("source"), engine=plan.get("engine"), args=args,
                    protocol=plan["protocol"], request=request)
    for path, expected in ((job, request), (contract, identity)):
        if not path.exists() and not (cycle / "evaluations").exists():
            playtest.save(path, expected)
    failures = sorted(cycle.glob("failure-*.json"))
    seconds = sum(read(f)["seconds"] for f in failures)
    limit = plan["protocol"]["retry_limit"]
    for attempt in range(limit + 1):
        wait_if_paused()
        if plan.get("source") and playtest.source_hash() != plan["source"]:
            raise ValueError("Source changed before training")
        if read(job) != request or read(contract) != identity:
            raise ValueError(f"Training inputs changed in {cycle}")
        folder = cycle / str(time.time_ns())
        start = time.monotonic()
        try:
            records = invoke(exe, folder, args, timeout)
            if not records:
                raise WorkerInterrupted("Missing trainer output")
        except (WorkerInterrupted, json.JSONDecodeError, OSError, subprocess.TimeoutExpired) as error:
            elapsed = time.monotonic() - start
            seconds += elapsed
            failure = cycle / f"failure-{folder.name}.json"
            playtest.save(failure, dict(reason=str(error), logs=folder.name, seconds=elapsed))
            failures.append(failure)
            print(f"Training interrupted in {cycle}: {error}. See {failure.name}", flush=True)
            if attempt == limit:
                raise RuntimeError(f"Training retries exhausted in {cycle}. Checkpoints preserved.") from error
            print(f"Retrying {cycle.name} ({attempt + 1}/{limit}) with the same seed.", flush=True)
            continue
        seconds += time.monotonic() - start
        if plan.get("source") and playtest.source_hash() != plan["source"]:
            raise ValueError("Source changed during training")
        if read(job) != request or read(contract) != identity:
            raise ValueError(f"Training inputs changed in {cycle}")
        if len(records) != 1 or records[0]["type"] != "training":
            raise ValueError("Invalid isolated trainer output")
        report = records[0]["report"]
        if report.get("restored"):
            print(f"{cycle}: restored {report['restored']} completed evaluations", flush=True)
        return dict(seconds=seconds, report=report, failures=[f.name for f in failures])


def lineage(folder, row, plan, exe, timeout, original, *, first_cycle_only=False):
    """Persist immutable per-cycle inputs, validation reports and selected versions."""
    p = plan["protocol"]
    previous = original
    check = plan["study"] == "check"
    pilot = plan["pilot"]
    medium = p["training"] if protocol.medium(p) and not pilot else None
    boss = row["role"] == "boss"
    used = set()
    profiles = {"A": original, "B": original}
    if row["stage"] == "development":
        return profiles
    for i, seed in enumerate(protocol.cycle_roots(row["root"]), 1):
        if first_cycle_only and i > 1:
            break
        cycle = folder / f"cycle-{i}"
        result = cycle / "checkpoint.json"
        request = dict(subject=row["subject"], previous=previous or {}, check=check)
        if protocol.strength(p):
            request["objective"] = "win_rate"
        if medium:
            request.update(validation_schools=medium["validation_schools"], validation_deals=medium["validation_deals"])
        if result.exists():
            data = read(result)
        else:
            args = ["--script", "res://tools/trainCombat.gd", "--", "--isolated=true",
                    f"--study={cycle / 'input.json'}", f"--school={'sword' if boss else row['subject']}",
                    f"--realm={row['realm']}", f"--seed={seed}", f"--boss={str(boss).lower()}"]
            if pilot:
                args += ["--pilot=true", "--population=3", "--pairs=1", f"--generations={1 if check else 2}"]
            elif medium:
                args += [f"--population={medium['population']}", f"--pairs={medium['opponents']}",
                         f"--generations={medium['generations']}"]
            data = train_cycle(cycle, request, args, plan, exe, timeout)
        report = data["report"]
        if i == 1 and boss:
            previous = report["initial"]
            profiles.update(A=previous, B=previous)
        job = dict(pilot=pilot, seed=seed, school=previous["school"], realm=row["realm"], boss=boss,
                   strength=protocol.strength(p), check=check, medium=medium)
        check_cycle(job, report, previous, used)
        if job["strength"]:
            if data["seconds"] < 0 or not math.isfinite(data["seconds"]):
                raise ValueError("Invalid elapsed training time")
            for idx in range(len(report["elites"])):
                candidate = selected_profile(dict(report, selected=idx))
                protocol.profile_changes(p, row["role"], "C", profiles["B"], candidate)
        previous = report["checkpoint"]
        data["changes"] = protocol.profile_changes(p, row["role"], "C" if i == 1 else "D",
                                                   report["initial"], previous)
        data["retained"] = report["selected"] == -1
        if not result.exists():
            playtest.save(result, data)
            print(f"{folder.name} cycle {i} {'retained' if data['retained'] else 'replaced'}", flush=True)
        if i in (1, 3):
            profiles["C" if i == 1 else "D"] = previous
    return profiles


def verify(batch, rows):
    """Check every assignment against the planner, then check its turn history."""
    if len(rows) != len(batch):
        raise ValueError("Incomplete matched deal")
    for expected, record in zip(batch, rows):
        if record["type"] != "battle" or record["assignment"] != expected:
            raise ValueError("Missing, repeated or mismatched assignment")
        h = record["history"]
        turns = h["turns"]
        winner = h["winner"]
        if not turns or winner not in (0, 1) or h["rounds"] != turns[-1]["round"]:
            raise ValueError("Invalid outcome")
        hp = turns[-1]["hp"]
        if min(hp) > 0:
            # At the Wrath backstop, higher remaining HP fraction wins. Ties go second.
            delta = hp[1] * h["max_hp"][0] - hp[0] * h["max_hp"][1]
            if h["rounds"] != 20 or winner != (int(delta > 0) if delta else 1 - expected["opener"]):
                raise ValueError("Invalid decision at the round limit")
        elif hp[1 - winner] != 0:
            raise ValueError("Winner conflicts with remaining HP")
        for n, turn in enumerate(turns):
            if (turn["side"] != (expected["opener"] + n) % 2 or turn["round"] != n // 2 + 1
                    or (n < len(turns) - 1 and (not turn["plays"] or min(turn["hp"]) <= 0))
                    or bool(turn["times_us"]) != bool(turn["plays"])
                    or any(t < 0 for t in turn["times_us"])):
                raise ValueError("Broken battle history")
        flatten(expected, h)


def audit_csv(root, plan):
    """Read back the export in schedule order before allowing a complete report."""
    with (root / "battles.csv").open(encoding="utf-8", newline="") as src:
        reader = csv.DictReader(src)
        count = 0
        for batch in deals(plan):
            rows = read(root / "deals" / str(batch[0]["seed"]) / "result.json")["rows"]
            verify(batch, rows)
            for assignment, record in zip(batch, rows):
                count += 1
                line, _ = flatten(assignment, record["history"])
                if next(reader, None) != {k: str(v) for k, v in line.items()}:
                    raise ValueError(f"CSV mismatch at battle {count}")
        if count != plan["expected"] or next(reader, None) is not None:
            raise ValueError("Unexpected CSV length")


def request_file(folder, batch, profiles):
    folder.mkdir(exist_ok=True, parents=True)
    job = folder / "request.json"
    request = {"assignments": batch, "profiles": profiles}
    if job.exists() and read(job) != request:
        raise ValueError("Deal inputs changed")
    if not job.exists():
        playtest.save(job, request)
    return job


def play_deal(folder, batch, profiles, exe, timeout, limit):
    job = request_file(folder, batch, profiles)
    for i in range(limit + 1):
        attempt = folder / f"attempt-{i + 1}"
        if attempt.exists():
            failure = folder / f"failure-{i + 1}.json"
            if not failure.exists():
                playtest.save(failure, {"reason": "Interrupted before complete results were saved"})
            continue
        try:
            rows = invoke(exe, attempt, ["--script", "res://tools/studyMatch.gd", "--", str(job)], timeout)
            verify(batch, rows)
        except (KeyError, TypeError, IndexError, ValueError, OSError) as error:
            playtest.save(folder / f"failure-{i + 1}.json", {"reason": str(error)})
            print(f"Rejected {folder.name} attempt {i + 1}: {error}", flush=True)
            continue
        playtest.save(folder / "result.json", {"attempt": i + 1, "rows": rows})
        return rows
    raise ValueError(f"Deal {folder.name} incomplete after {limit + 1} attempts")


def run_part(item, budget, exe, timeout):
    """Keep each half of the first attempt in its own isolated profile."""
    folder, batch, profiles = item
    attempt = folder / "attempt-1"
    failure = folder / "failure-1.json"
    if failure.exists():
        return None
    subset = [r for r in batch if r["budget"] == budget]
    checkpoint = attempt / f"{budget}.json"
    try:
        if checkpoint.exists():
            rows = read(checkpoint)
            verify(subset, rows)
        else:
            part = attempt / budget
            job = request_file(part, subset, profiles)
            rows = invoke(exe, part / "process", ["--script", "res://tools/studyMatch.gd", "--", str(job)], timeout)
            verify(subset, rows)
            playtest.save(checkpoint, rows)
        return rows
    except (KeyError, TypeError, IndexError, ValueError, OSError) as error:
        playtest.save(failure, {"budget": budget, "reason": str(error)})
        print(f"Rejected {folder.name} {budget}: {error}", flush=True)
        return None


def play_wave(items, exe, timeout, workers, plan, progress=print):
    """Finish all fixed-work searches before starting any timed decision."""
    wait_if_paused()
    if protocol.strength(plan["protocol"]):
        # One complete fixed-budget deal per process, with the usual atomic retry.
        with ThreadPoolExecutor(max_workers=workers) as pool:
            futures = [pool.submit(play_deal, *item, exe, timeout, plan["protocol"]["retry_limit"])
                       for item in items]
            for index, future in enumerate(as_completed(futures), 1):
                future.result()
                progress(f"Arena {index}/{len(items)} deals verified with up to {workers} workers")
        if playtest.source_hash() != plan["source"]:
            raise ValueError("Source changed during the run")
        for (_, batch, _), future in zip(items, futures):
            yield batch, future.result()
        return
    arena = {}
    for folder, batch, profiles in items:
        request_file(folder, batch, profiles)
    progress(f"Arena 0/{len(items)} deals processed with up to {workers} workers")
    with ThreadPoolExecutor(max_workers=workers) as pool:
        futures = {pool.submit(run_part, item, "arena", exe, timeout): item[0] for item in items}
        for future in as_completed(futures):
            folder = futures[future]
            arena[folder] = future.result()
            progress(f"Arena {len(arena)}/{len(items)} deals processed, last deal {folder.name}")
    for index, (folder, batch, profiles) in enumerate(items, 1):
        if playtest.source_hash() != plan["source"]:
            raise ValueError("Source changed during the run")
        progress(f"Campaign timing with one worker, deal {index}/{len(items)}")
        fixed = arena[folder]
        timed = run_part((folder, batch, profiles), "campaign", exe, timeout) if fixed is not None else None
        if timed is None:
            # A failure invalidates both halves. The single allowed retry plays
            # the entire matched deal, just as in the original serial runner.
            rows = play_deal(folder, batch, profiles, exe, timeout, plan["protocol"]["retry_limit"])
        else:
            rows = fixed + timed
            verify(batch, rows)
            playtest.save(folder / "result.json", {"attempt": 1, "rows": rows})
        yield batch, rows


def locked_evaluation(root, plan, exe, timeout, workers, progress):
    """Freeze every Phase 5 profile before starting any held-out comparisons."""
    original = baselines()
    lock = root / "locked-profiles.json"
    if not lock.exists() and (root / "deals").exists():
        raise ValueError("Evaluation data without a profile lock")

    def key(row):
        return f"{row['root']}-{row['subject']}-{row['realm']}"

    cases = {key(batch[0]): batch[0] for batch in deals(plan)}
    frozen = {}
    with ThreadPoolExecutor(max_workers=workers) as pool:
        pending = {}
        for name, row in cases.items():
            path = root / "lineages" / name
            if lock.exists() and any(not (path / f"cycle-{i}" / "checkpoint.json").exists() for i in (1, 2, 3)):
                raise ValueError("Missing checkpoint after profile lock")
            base = original[row["subject"], row["realm"]]
            pending[pool.submit(lineage, path, row, plan, exe, timeout, base)] = name
        for job in as_completed(pending):
            frozen[pending[job]] = job.result()
            progress(f"{len(frozen)}/{len(cases)} cases trained and validated with up to {workers} workers")
    if playtest.source_hash() != plan["source"]:
        raise ValueError("Source changed before profile lock")
    if lock.exists():
        if read(lock) != frozen:
            raise ValueError("Locked profiles differ from checkpoints")
    else:
        playtest.save(lock, frozen)
    progress("Profiles locked. Starting held-out evaluation.")
    wave = []
    for batch in deals(plan):
        row = batch[0]
        folder = root / "deals" / str(row["seed"])
        profiles = frozen[key(row)]
        if (folder / "result.json").exists():
            if wave:
                yield from play_wave(wave, exe, timeout, workers, plan, progress)
                wave = []
            if read(folder / "request.json") != dict(assignments=batch, profiles=profiles):
                raise ValueError("Saved evaluation used different inputs")
            yield batch, read(folder / "result.json")["rows"]
        else:
            wave.append((folder, batch, profiles))
            if len(wave) == workers * 4:
                yield from play_wave(wave, exe, timeout, workers, plan, progress)
                wave = []
    if wave:
        yield from play_wave(wave, exe, timeout, workers, plan, progress)


def parallel_study(root, plan, exe, timeout, workers, progress):
    """Train independent cases and compare ready profiles under one process limit."""
    original = baselines()

    def key(batch):
        row = batch[0]
        return f"{row['root']}-{row['subject']}-{row['realm']}"

    def compare(folder, batch, profiles):
        wait_if_paused()
        play_deal(folder, batch, profiles, exe, timeout, plan["protocol"]["retry_limit"])

    cases = itertools.groupby(deals(plan), key)
    ready = deque()
    ordered = deque()
    running = {}
    trained = completed = 0
    with ThreadPoolExecutor(max_workers=workers) as pool:
        while True:
            while len(running) < workers:
                if ready:
                    item, profiles = ready.popleft()
                    running[pool.submit(compare, *item, profiles)] = (item, None)
                    continue
                case = next(cases, None)
                if case is None:
                    break
                name, batches = case
                missing = []
                for batch in batches:
                    folder = root / "deals" / str(batch[0]["seed"])
                    item = (folder, batch)
                    ordered.append(item)
                    if not (folder / "result.json").exists():
                        missing.append(item)
                if missing:
                    row = missing[0][1][0]
                    base = original.get((row["subject"], row["realm"]))
                    job = pool.submit(lineage, root / "lineages" / name, row, plan, exe, timeout, base)
                    running[job] = (name, missing)
            # Only the coordinator writes the CSV. Release out-of-order results to disk.
            while ordered and (ordered[0][0] / "result.json").exists():
                folder, batch = ordered.popleft()
                yield batch, read(folder / "result.json")["rows"]
            if not running:
                if ordered:
                    raise ValueError("Missing comparison checkpoint")
                break
            done, _ = wait(running, return_when=FIRST_COMPLETED)
            for job in done:
                key_or_item, missing = running.pop(job)
                profiles = job.result()
                if missing is None:
                    completed += 1
                else:
                    trained += 1
                    ready.extend((item, profiles) for item in missing)
                    print(f"{key_or_item} ready for comparison", flush=True)
            progress(f"{trained} training cases ready, {completed} deals completed this run "
                     f"with up to {workers} shared workers")
    if playtest.source_hash() != plan["source"]:
        raise ValueError("Source changed during the study")


def completed_deals(root, plan, exe, timeout, workers, progress=print):
    """Stream in protocol order, skipping completed deals on every restart."""
    if exe and protocol.medium(plan["protocol"]) and plan["study"] == "selection":
        yield from locked_evaluation(root, plan, exe, timeout, workers, progress)
        return
    if exe and workers > 1 and protocol.strength(plan["protocol"]) and plan["study"] != "development":
        yield from parallel_study(root, plan, exe, timeout, workers, progress)
        return
    original = baselines()
    previous = None
    pending = []
    for batch in deals(plan):
        row = batch[0]
        folder = root / "deals" / str(row["seed"])
        result = folder / "result.json"
        name = f"{row['root']}-{row['subject']}-{row['realm']}"
        if pending and (result.exists() or (name != previous and plan["study"] != "development")):
            yield from play_wave(pending, exe, timeout, workers, plan, progress)
            pending = []
        if result.exists():
            yield batch, read(result)["rows"]
            continue
        if exe is None:
            continue
        if not pending and playtest.source_hash() != plan["source"]:
            raise ValueError("Source changed during the run")
        if name != previous:
            path = root / "lineages" / name
            profiles = lineage(path, row, plan, exe, timeout, original.get((row["subject"], row["realm"])))
            previous = name
        if plan["study"] == "check":
            yield batch, play_deal(folder, batch, profiles, exe, timeout, plan["protocol"]["retry_limit"])
            continue
        pending.append((folder, batch, profiles))
        # Several deals per worker keep faster processes busy as others finish.
        if len(pending) >= workers * 4:
            yield from play_wave(pending, exe, timeout, workers, plan, progress)
            pending = []
    if pending:
        yield from play_wave(pending, exe, timeout, workers, plan, progress)


def percentile(times, rank):
    return sorted(times)[math.ceil(len(times) * rank / 100) - 1] if times else 0


def flatten(row, h):
    times = [t for turn in h["turns"] if turn["side"] == row["seat"] for t in turn["times_us"]]
    observed = h["observed"]
    return dict(row, winner=h["winner"], won=int(row["seat"] == h["winner"]), rounds=h["rounds"],
                missed=h["missed"], avoidable=h["avoidable"], wrath=h["wrath"], short=int(h["rounds"] <= 1),
                spent=observed["spent"], overflow=observed["overflow"], combos=observed["combos"],
                decisions=len(times), p50_us=percentile(times, 50), p95_us=percentile(times, 95),
                max_us=max(times, default=0), history=f"deals/{row['seed']}/result.json"), times


class Report:
    def __init__(self, root, plan):
        self.root, self.plan = root, plan
        self.count = 0
        self.stats = defaultdict(Counter)
        self.times = defaultdict(list)
        self.panels = defaultdict(Counter)
        self.panel_times = defaultdict(list)
        self.lines = []

    def progress(self, message):
        print(message, flush=True)
        if not self.lines:
            self.write()
        # Keep the last published table without sorting every timing sample again.
        lines = self.lines[:2] + [message, ""] + self.lines[2:]
        (self.root / "REPORT.md").write_text("\n".join(lines), encoding="utf-8")

    def add(self, writer, batch, rows):
        verify(batch, rows)
        for assignment, record in zip(batch, rows):
            line, times = flatten(assignment, record["history"])
            if self.count == 0:
                writer.writerow(line.keys())
            writer.writerow(line.values())
            self.count += 1
            key = (line["role"], line["budget"], line["group"])
            panel = (*key, line["root"], line["subject"], line["realm"])
            values = dict(games=1, wins=line["won"], rounds=line["rounds"], missed=line["missed"],
                          avoidable=line["avoidable"], short=line["short"], wrath=line["wrath"], aborted=0)
            self.stats[key].update(values)
            self.times[key].extend(times)
            self.panels[panel].update(values)
            self.panel_times[panel].extend(times)

    def write(self, audited=False):
        p = self.plan["protocol"]
        strength = protocol.strength(p)
        complete = audited and self.count == self.plan["expected"]
        lines = [f"# {self.plan['study'].capitalize()} comparison", "",
                 f"{self.count:,} of {self.plan['expected']:,} games verified. " +
                 ("Complete. Every CSV row matched its saved history." if complete else "Partial results. Selection blocked."), "",
                 ("Fixed actions, no decision timer. Timing and tactical errors are diagnostics only." if strength
                  else "Each row pools completed games. Target gaps are averaged across subjects and repeats."), "",
                 "| Role | Budget | Group | Games | Wins | Win % | " +
                 ("vs B (pp)" if strength else "Gap (pp)") + " | Rounds/game | Missed | Avoidable | p95 ms |",
                 "|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|"]
        if self.plan["pilot"]:
            lines.insert(2, "**Engineering run. Short training cannot qualify a profile for release.**")
        for key, s in sorted(self.stats.items()):
            if strength:
                base = self.stats[key[0], key[1], "B"]
                difference = 100 * (s["wins"] / s["games"] - base["wins"] / base["games"])
            else:
                gaps = [protocol.target_gap(p, key[0], x) for k, x in self.panels.items() if k[:3] == key]
                difference = sum(gaps) / len(gaps)
            lines.append(f"| {' | '.join(key)} | {s['games']} | {s['wins']} | {100*s['wins']/s['games']:.2f} "
                         f"| {difference:.2f} | {s['rounds']/s['games']:.2f} | {s['missed']} "
                         f"| {s['avoidable']} | {percentile(self.times[key], 95)/1000:.2f} |")
        if complete and strength and self.plan["study"] != "development":
            lines += ["", "### Additional training", "",
                      "| Role | D minus C (pp) | Cycle 1 (s) | Cycles 2 and 3 (s) |",
                      "|---|---:|---:|---:|"]
            for role, budget, group in sorted(self.stats):
                if group != "C":
                    continue
                c, d = self.stats[role, budget, "C"], self.stats[role, budget, "D"]
                gain = 100 * (d["wins"] / d["games"] - c["wins"] / c["games"])
                seconds = [0.0, 0.0]
                for r, b, g, root, subject, realm in self.panels:
                    if (r, b, g) != (role, budget, "C"):
                        continue
                    path = self.root / "lineages" / f"{root}-{subject}-{realm}"
                    for cycle in (1, 2, 3):
                        seconds[int(cycle > 1)] += read(path / f"cycle-{cycle}" / "checkpoint.json")["seconds"]
                lines.append(f"| {role} | {gain:.2f} | {seconds[0]:.2f} | {seconds[1]:.2f} |")
            lines += ["", "Cycle seconds sum individual jobs including startup, validation and checkpoint testing. "
                      "Jobs can overlap in wall-clock time."]
        lines += ["", "[Battle CSV](battles.csv) · [Run settings](manifest.json)", ""]
        self.lines = lines
        (self.root / "REPORT.md").write_text("\n".join(lines), encoding="utf-8")
        if complete and self.plan["study"] == "selection" and not strength:
            checks = []
            for key, b in self.panels.items():
                role, budget, group, root, subject, realm = key
                if budget != "campaign" or group != "B":
                    continue
                scores = {}
                for g in "BCD":
                    k = (role, budget, g, root, subject, realm)
                    scores[g] = dict(self.panels[k], p95_us=percentile(self.panel_times[k], 95))
                comparisons = {pair: protocol.selection_check(p, role, scores[pair[0]], scores[pair[1]],
                               stage="selection") for pair in ("BC", "CD", "BD")}
                c = comparisons["BC"]["eligible"]
                d = comparisons["CD"]["eligible"] and (c or comparisons["BD"]["eligible"])
                checks.append(dict(root=root, role=role, subject=subject, realm=realm, comparisons=comparisons,
                                   shortlist="D" if d else ("C" if c else "B")))
            playtest.save(self.root / "selection.json", checks)
        return complete


def collect(root, plan, exe=None, timeout=None, workers=1):
    report = Report(root, plan)
    with (root / "battles.csv").open("w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file)
        try:
            for batch, rows in completed_deals(root, plan, exe, timeout, workers, report.progress):
                report.add(writer, batch, rows)
                if exe:
                    file.flush()
                    if plan["study"] == "development" or report.count == len(batch) or report.count % 1536 == 0:
                        report.write()
                    print(f"{report.count}/{plan['expected']} games verified", flush=True)
        finally:
            report.write()
    if report.count != plan["expected"]:
        return 1
    audit_csv(root, plan)
    report.write(audited=True)
    return 0


def rebuild(root, plan):
    return collect(root, plan)


def run(root, exe, version, args):
    stage = args.study_stage
    source = protocol.STRENGTH if stage == "development" else protocol.MEDIUM
    p = read(source)
    protocol.validate(p)
    if args.nodes != 260 or args.seed != 42000 or args.boss or args.shared_deal:
        raise ValueError("Study settings come from the protocol. Select a boss by encounter ID with --schools.")
    if stage == "check" and (args.full_training or args.schools or args.realms):
        raise ValueError("Check uses two fixed engineering repeats")
    if stage == "selection" and not args.full_training:
        raise ValueError("Selection requires --full-training")
    if stage == "development" and args.full_training:
        raise ValueError("Development uses only A and B")
    subjects = p["pilot_schools"] if stage in ("rehearsal", "selection") else p["schools"]
    realms = p["pilot_realms"] if stage in ("rehearsal", "selection") else p["realms"]
    plan = dict(study=stage, protocol=p, protocol_sha256=hashlib.sha256(source.read_bytes()).hexdigest(),
                source=playtest.source_hash(), engine=version, system=platform.platform(), cpu=platform.processor(),
                pilot=stage != "development" and not args.full_training,
                subjects=playtest.select(args.schools, subjects),
                realms=list(map(int, playtest.select(args.realms, list(map(str, realms))))))
    plan["expected"] = sum(len(batch) for batch in deals(plan))
    if not plan["expected"]:
        raise ValueError("No subjects match this stage")
    root.mkdir(parents=True, exist_ok=True)
    path = root / "manifest.json"
    if path.exists():
        saved = read(path)
        if {k: saved.get(k) for k in plan} != plan:
            raise ValueError("Study plan or source changed. Choose a new --run name.")
    else:
        revision = subprocess.run(["git", "rev-parse", "HEAD"], cwd=playtest.ROOT, capture_output=True, text=True)
        playtest.save(path, dict(plan, revision=revision.stdout.strip()))
    print(f"{plan['expected']} {stage} games in {root}", flush=True)
    if args.plan:
        return 0
    if stage != "check":
        print(f"Using up to {args.workers} workers shared by training and Arena deals, fixed budgets only", flush=True)
    return collect(root, plan, exe, args.timeout, args.workers)
