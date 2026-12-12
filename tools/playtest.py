"""Run the Godot playtest matrix with isolated saves. Requires Python 3.10+."""
import argparse
import concurrent.futures
import hashlib
import itertools
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import time
from uuid import uuid4

from playtest_report import report

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "build" / "playtests"
OATHS = ["defy", "bind", "obey"]


def arguments(argv=None):
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("suite", choices=["all", "campaigns", "quests", "balance", "training", "smoke", "report", "study"])
    p.add_argument("--study-stage", choices=["check", "development", "rehearsal", "selection"])
    p.add_argument("--godot", default=os.getenv("GODOT", "godot"))
    p.add_argument("--run", default=None, help="Name below build/playtests. Existing matching jobs resume.")
    p.add_argument("--plan", action="store_true", help="Write the job list without starting the matrix.")
    p.add_argument("--schools", help="Comma-separated starting schools or GA schools")
    p.add_argument("--presets", help="Comma-separated build names")
    p.add_argument("--oaths", help="Comma-separated oath names")
    p.add_argument("--realms", help="One-based balance and training realms, comma-separated")
    p.add_argument("--chapters", type=int, default=9, choices=range(1, 10))
    p.add_argument("--scope", help="Quest route: home, all (single save), or a school to visit")
    p.add_argument("--focus", help="One request ID for a selected quest route")
    p.add_argument("--attempts", type=int, default=140, help="Attempts per quest or reputation challenge")
    p.add_argument("--mirror-pairs", type=int, default=4)
    p.add_argument("--cross-pairs", type=int, default=1)
    p.add_argument("--shared-deal", action="store_true", help="Replay the original fixed-seat, shared-seed screen")
    p.add_argument("--nodes", type=int, default=260)
    p.add_argument("--seed", type=int, default=42000, help="Root for balance deals and separate offline GA seed groups")
    p.add_argument("--full-training", action="store_true", help="Use the full offline GA and held-out panel")
    p.add_argument("--boss", action="store_true", help="Train boss tactics instead of regular builds")
    p.add_argument("--workers", type=int, help="Concurrent jobs (14 rehearsal/selection, 6 development, otherwise 1)")
    p.add_argument("--timeout", type=int, default=7200, help="Seconds per child process")
    p.add_argument("--retry", action="store_true", help="Retry previously failed or incomplete jobs")
    p.add_argument("--strict", action="store_true", help="Also fail on a mirror outside the target band")
    a = p.parse_args(argv)
    if (a.suite == "study") != bool(a.study_stage):
        p.error("Choose both study and --study-stage")
    if a.workers is None:
        a.workers = {"development": 6, "rehearsal": 14, "selection": 14}.get(a.study_stage, 1)
    if min(a.attempts, a.mirror_pairs, a.cross_pairs, a.nodes, a.workers, a.timeout) <= 0:
        p.error("Budgets must be positive")
    if not -(1 << 63) <= a.seed < (1 << 63):
        p.error("Use a signed 64-bit experiment seed")
    if a.suite == "report" and not a.run:
        p.error("report requires --run")
    if a.run and not all(c.isascii() and (c.isalnum() or c in '-_') for c in a.run):
        p.error("Use letters, digits, hyphens and underscores in run names")
    if a.focus and not a.scope:
        p.error("--focus requires --scope")
    return a


def select(raw, choices):
    if raw is None:
        return choices
    items = raw.split(",")
    if not set(items).issubset(choices) or len(set(items)) != len(items):
        raise ValueError(f"Choose distinct values from {choices}")
    return items


def jobs(a, catalog):
    schools = select(a.schools, catalog["schools"])
    builds = select(a.presets, catalog["presets"])
    oaths = select(a.oaths, OATHS)
    realms = select(a.realms, [str(i + 1) for i in range(catalog["realms"])])
    smoke = a.suite == "smoke"
    if smoke:
        schools = schools[:1] if a.schools else ["thunder"]
        builds = builds[:1] if a.presets else ["Vanguard"]
        oaths, realms = oaths[:1], realms[:1]
    plan = {}

    def add(name, kind, args, **info):
        plan[name] = dict(kind=kind, args=args, **info)

    def story(school, preset, oath, chapters, scope=None):
        flags = [f"--school={school}", f"--preset={preset}", f"--{oath}", f"--chapters={chapters}"]
        task = "quests" if scope else "campaign"
        name = f"{task}-{school}-{preset}-{oath}-{chapters}"
        targets = []
        if scope:
            clan = school if scope == "home" else scope
            targets = [q for q in catalog["requests"] if (clan == "all" or q.startswith(clan + "_"))
                       and (not a.focus or q == a.focus)]
            if not targets:
                raise ValueError(f"No matching requests for {scope} / {a.focus}")
            flags += [f"--scope={scope}", f"--attempts={a.attempts}"]
            if a.focus:
                flags.append(f"--focus={a.focus}")
            name += "-" + scope
        scene = "questCampaign" if scope else "earnedCampaign"
        add(name, task, [f"res://tests/{scene}.tscn", "--", *flags], school=school,
            preset=preset, oath=oath, chapters=chapters, targets=targets)

    if a.suite in ("all", "quests", "smoke"):
        add("request-contracts", "contracts", ["res://tests/testSchoolRequests.tscn"])
    if a.suite in ("all", "campaigns", "smoke"):
        for school, preset, oath in itertools.product(schools, builds, oaths):
            story(school, preset, oath, 1 if smoke else a.chapters)
    if a.suite in ("all", "quests"):
        # Visitors can request S1/S2 even if home reserve cards would be automatic.
        all_schools = catalog["schools"]
        if a.scope and a.scope not in ["all", "home", *all_schools]:
            raise ValueError("Unknown school or scope")
        for school in schools:
            target = a.scope or all_schools[(all_schools.index(school) + 1) % len(all_schools)]
            story(school, builds[0] if a.presets else "Vanguard", oaths[0], a.chapters, target)
        if not a.scope:
            story(schools[0], builds[0] if a.presets else "Vanguard", oaths[0], a.chapters, "all")
    if a.suite in ("all", "balance", "smoke"):
        for realm in realms:
            mirrors, cross = (1, 1) if smoke else (a.mirror_pairs, a.cross_pairs)
            n = len(catalog["schools"])
            add("balance-" + realm, "balance", ["--script", "res://tests/playtestBalance.gd", "--",
                realm, str(mirrors), str(cross), str(a.seed), str(a.nodes), str(int(a.shared_deal))], realm=int(realm),
                mirrors=mirrors, cross=cross, shared_deal=a.shared_deal, expected=n * (2 * mirrors + (n - 1) * cross))
    if a.suite in ("all", "training", "smoke"):
        for school, realm in itertools.product(schools, realms):
            role = "boss" if a.boss else "regular"
            flags = [f"--school={school}", f"--realm={realm}", f"--boss={str(a.boss).lower()}",
                     f"--seed={a.seed}", "--isolated=true"]
            if not a.full_training:
                flags += ["--pilot=true", "--generations=2", "--population=3", "--pairs=1"]
            add(f"training-{school}-{realm}-{role}", "training",
                ["--script", "res://tools/trainCombat.gd", "--", *flags],
                seed=a.seed, school=school, realm=int(realm), boss=a.boss, pilot=not a.full_training)
    return plan


def save(path, value):
    tmp = path.with_suffix(".tmp")
    tmp.write_text(json.dumps(value, indent=2, ensure_ascii=False), encoding="utf-8")
    tmp.replace(path)


def source_hash():
    h = hashlib.sha256()
    for folder in ("actors", "ai", "controllers", "data", "definitions", "models", "rules", "services", "views", "tests", "tools"):
        for path in sorted((ROOT / folder).rglob("*")):
            if path.suffix in (".gd", ".tscn", ".tres", ".py", ".json"):
                h.update(path.relative_to(ROOT).as_posix().encode())
                h.update(path.read_bytes())
    h.update((ROOT / "project.godot").read_bytes())
    return h.hexdigest()


def execute(exe, directory, args, timeout):
    directory.mkdir(parents=True, exist_ok=False)
    env = os.environ.copy()
    for key in ("APPDATA", "LOCALAPPDATA", "XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME", "HOME"):
        env[key] = str(directory)
    log = directory / "game.log"
    command = [exe, "--headless", "--fixed-fps", "60", "--path", str(ROOT), "--log-file", str(log), *args]
    with (directory / "console.txt").open("wb") as console:
        try:
            proc = subprocess.run(command, cwd=ROOT, env=env, timeout=timeout, stdout=console,
                                  stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL)
            code = proc.returncode
        except subprocess.TimeoutExpired:
            code = "timeout"
    lines = log.read_text(encoding="utf-8", errors="replace").splitlines() if log.exists() else []
    records = [json.loads(line[9:]) for line in lines if line.startswith("PLAYTEST ")]
    errors = [line for line in lines if line.startswith(("SCRIPT ERROR:", "ERROR:", "FAIL:"))
              and line != "ERROR: Failed to read the root certificate store."]
    return code, records, errors


def validate_training(job, ga):
    """Audit the actual deals and completed pairs independently of the trainer."""
    pilot = job["pilot"]
    strength = job.get("strength", False)
    if strength != (ga.get("objective") == "win_rate"):
        return "wrong fitness objective"
    if strength:
        check = job.get("check", False)
        if (ga["training_nodes"], ga["validation_nodes"]) != ((80, 80) if check else (900, 16000)):
            return "wrong research search budget"
    options = ga["options"]
    medium = job.get("medium")
    if medium:
        if (pilot or any(int(options[k]) != medium[v] for k, v in
                         (("population", "population"), ("generations", "generations"), ("pairs", "opponents")))
                or len(ga["opponents"]) != len(medium["validation_schools"]) + 1
                or [o.split("/")[1] for o in ga["opponents"]] != medium["validation_schools"] + [job["school"]]
                or any(len(g["opponents"]) != medium["opponents"] for g in ga["training"])):
            return "wrong medium training configuration"
    if (ga.get("seed_version") != "combat-v1" or options["seed"] != str(job["seed"])
            or options["school"] != job["school"] or int(options["realm"]) != job["realm"]
            or options["boss"] != str(job["boss"]).lower() or options["pilot"] != str(pilot).lower()):
        return "wrong experiment configuration"
    seen = set()

    def check_group(stage, seeds, opponents, results):
        repeats = 2 if pilot or stage == 1 else 4
        if medium:
            repeats = medium["training_deals" if stage == 1 else "validation_deals"]
        count = len(opponents) * repeats
        block = stage + (3 if pilot else 0)
        if not count or len(seeds) != count:
            return False
        for seed in seeds:
            if type(seed) is not int or seed >> 40 != block or seed in seen:
                return False
            seen.add(seed)
        return all(not r.get("aborted", True) and r.get("games") == 2 * count
                   and len(r.get("matchups", [])) == count and sum(r["matchups"]) == r.get("wins")
                   and (not strength or abs(r["score"] - 100 * r["wins"] / r["games"]) < 1e-6)
                   and all(w in (0, 1, 2) for w in r["matchups"]) for r in results)

    if not ga["training"] or len(ga["training"]) != int(options["generations"]):
        return "incomplete training history"
    for i, generation in enumerate(ga["training"], 1):
        if generation["generation"] != i or not check_group(
                1, generation.get("seeds", []), generation["opponents"], [generation["best"]]):
            return "invalid training seeds or games"
    if len(ga["elites"]) != 2 or not check_group(
            2, ga["validation_seeds"], ga["opponents"], [ga["incumbent"], *ga["elites"]]):
        return "invalid validation seeds or games"
    selected = ga.get("selected")
    if strength:
        # The incumbent is first so a validation tie cannot displace it.
        wins = [g["wins"] for g in [ga["incumbent"], *ga["elites"]]]
        if selected != wins.index(max(wins)) - 1:
            return "wrong win-rate selection"
    if selected not in (-1, 0, 1) or ga["approved"] != (not strength and not pilot and selected >= 0):
        return "invalid validation selection or approval"
    test = ga.get("test", {})
    if (test.get("mode") != ("rehearsal" if pilot else "final") or test.get("nodes") != ga["validation_nodes"]
            or ("incumbent" in test) != (selected >= 0)):
        return "missing or inconsistent test group"
    results = [test.get("selected", {})] + ([test["incumbent"]] if selected >= 0 else [])
    if not check_group(3, test.get("seeds", []), ga["opponents"], results):
        return "invalid test seeds or games"
    return ""


def validate(job, rows, catalog):
    def by(kind):
        return [r for r in rows if r["type"] == kind]
    kind = job["kind"]
    if kind == "contracts":
        checks = by("contracts")
        if (len(checks) != 1 or checks[0]["failures"] or checks[0]["checks"] < len(catalog["requests"])
                or checks[0]["requests"] != len(catalog["requests"])):
            return "incomplete request contracts"
    elif kind == "balance":
        series = by("series")
        expected = set(itertools.combinations_with_replacement(catalog["schools"], 2))
        if len(series) != len(expected) or {(r["left"], r["right"]) for r in series} != expected:
            return "missing or duplicate matchups"
        seen_deals = set()
        for r in series:
            pairs = job["mirrors" if r["left"] == r["right"] else "cross"]
            if (r["realm"] != job["realm"] or r["games"] != pairs * 2 or len(r["paired_first"]) != pairs
                    or sum(r["paired_first"]) != r["first"] or not 0 <= r["left_wins"] <= r["games"]):
                return "incomplete paired series"
            if r["left"] != r["right"] and not job["shared_deal"]:
                deals = r.get("deals", [])
                if len(deals) != pairs:
                    return "missing cross-school deals"
                for i, (seed, seat) in enumerate(deals):
                    if seat not in (0, 1):
                        return "invalid seat"
                    if i % 2:
                        if deals[i - 1] != [seed, 1 - seat]:
                            return "deal did not change seats"
                    elif seed in seen_deals:
                        return "repeated cross-school deal"
                    else:
                        seen_deals.add(seed)
        totals = by("balance")
        if len(totals) != 1 or totals[0]["games"] != job["expected"] or not totals[0]["reply_searches"]:
            return "incomplete balance job"
    elif kind == "training":
        runs = by("training")
        if len(runs) != 1:
            return "missing GA report"
        return validate_training(job, runs[0]["report"])
    else:
        finals = by("campaign")
        if len(finals) != 1 or not finals[0]["verified"]:
            return "missing verified campaign"
        result = finals[0]
        if any(job[k] != result[k] for k in ("school", "preset", "oath", "chapters")):
            return "wrong campaign build"
        if job["chapters"] == 9 and result["ending"] != job["oath"]:
            return "wrong ending"
        fights = by("battle")
        starts = by("start")
        if (len(starts) != 1 or starts[0]["resumed"] or starts[0]["stage"] != 1 or starts[0]["battles"] != 0
                or result["resumed"] or not fights or len(fights) != result["battles"]
                or sum(not f["won"] for f in fights) != result["defeats"]
                or [r["chapter"] for r in by("chapter")] != list(range(1, job["chapters"] + 1))):
            return "incomplete New Story trace"
        if kind == "quests":
            requests = by("request")
            if len(by("requests")) != 1 or sorted(r["id"] for r in requests) != sorted(job["targets"]):
                return "missing or duplicate request evidence"
            claims = [r["id"] for r in by("claim")]
            if len(set(claims)) != len(claims):
                return "duplicate reward claim"
            for r in requests:
                if r["status"] == "claimed" and (r["id"] not in claims or not r["unlocked"]
                        or r["owned"] < 1 or r["progress"] < catalog["requests"][r["id"]][1]):
                    return "unverified claim " + r["id"]
            if any(r["status"] != "claimed" for r in requests):
                return "incomplete requests"
    return ""


def run_job(root, name, job, catalog, exe, a):
    folder = root / name
    result = folder / "result.json"
    if result.exists():
        old = json.loads(result.read_text(encoding="utf-8"))
        if old["status"] == "passed" or not a.retry:
            return old
    attempt = folder / uuid4().hex
    print("Starting", name, flush=True)
    code, rows, errors = execute(exe, attempt, job["args"], a.timeout)
    reason = next((r["reason"] for r in rows if r["type"] == "failed"), "")
    if code or errors:
        reason = reason or (errors[0] if errors else f"exit {code}")
    else:
        reason = validate(job, rows, catalog)
    status = "incomplete" if reason == "incomplete requests" else ("failed" if reason else "passed")
    value = dict(status=status, reason=reason, log=str((attempt / "game.log").relative_to(root)), rows=rows)
    save(result, value)
    print(status, name, reason, flush=True)
    return value


def main(argv=None):
    a = arguments(argv)
    root = OUTPUT / (a.run or f"{a.suite}-{time.strftime('%Y%m%d-%H%M%S')}-{uuid4().hex[:6]}")
    manifest = root / "manifest.json"
    if a.suite == "report":
        saved = json.loads(manifest.read_text(encoding="utf-8"))
        if "study" in saved:
            from study_runner import rebuild
            return rebuild(root, saved)
        return report(root, saved, a.strict)
    exe = shutil.which(a.godot)
    if not exe:
        raise ValueError("Supply --godot with the path to your Godot 4 executable")
    # Launch the engine directly on Windows so a timeout also terminates Godot.
    direct = Path(exe.replace("_console.exe", ".exe"))
    if direct.is_file():
        exe = str(direct)
    version = subprocess.check_output([shutil.which(a.godot), "--version"], timeout=30, text=True).strip()
    if a.suite == "study":
        from study_runner import run
        return run(root, exe, version, a)
    code, rows, errors = execute(exe, root / ("catalog-" + uuid4().hex),
                                 ["res://tests/earnedCampaign.tscn", "--", "--catalog"], 90)
    if code or errors or len(rows) != 1 or rows[0]["type"] != "catalog":
        raise ValueError(f"Cannot read game catalog. Import the Godot project first. {errors}")
    catalog = rows[0]
    plan = jobs(a, catalog)
    run = dict(source=source_hash(), engine=version, catalog=catalog, jobs=plan)
    if manifest.exists() and json.loads(manifest.read_text(encoding="utf-8")) != run:
        raise ValueError("Plan, engine or source changed. Choose another --run name.")
    save(manifest, run)
    print(f"{len(plan)} jobs in {root}", flush=True)
    if a.plan:
        return 0
    with concurrent.futures.ThreadPoolExecutor(max_workers=a.workers) as pool:
        futures = [pool.submit(run_job, root, key, spec, catalog, exe, a) for key, spec in plan.items()]
        for future in concurrent.futures.as_completed(futures):
            future.result()
    return report(root, run, a.strict)


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (ValueError, OSError, subprocess.SubprocessError) as exc:
        sys.exit(str(exc))
