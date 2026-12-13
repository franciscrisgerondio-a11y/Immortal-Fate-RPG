"""Plan the combat study without invoking Godot, training or dealing final matches."""
import hashlib
import itertools
import json
import math
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
PROTOCOL = ROOT / "Papers/phase2/protocol.json"
STRENGTH = ROOT / "Papers/phase2/strength.json"
MEDIUM = ROOT / "Papers/phase2/medium.json"
BASELINE = ROOT / "Papers/phase1/settings.jsonl"
BLOCK = 1 << 40  # ai/tournament.gd owns blocks 1 through 6.


def medium(p):
    return p["version"] == "combat-strength-v3"


def strength(p):
    return p["version"] == "combat-strength-v2" or medium(p)


def cycle_roots(root):
    """Restart from B for each root. Continue the same lineage for cycles 2 and 3."""
    return [10 * root + cycle for cycle in (1, 2, 3)]


def cases(p, stage):
    pilot = stage == "rehearsal" or (medium(p) and stage == "selection")
    schools = p["pilot_schools"] if pilot else p["schools"]
    realms = p["pilot_realms"] if pilot else p["realms"]
    for school, realm in itertools.product(schools, realms):
        yield "rival", school, realm
    if stage in ("selection", "final"):
        for encounter, realm in p["boss_cases"].items():
            yield "boss", encounter, realm


def opponents(p, stage, realm):
    schools = p["schools"]
    yield from schools
    # RealmPreview.make_deck accepts a secondary school starting at realm 4.
    if stage == "final" and realm >= 4:
        for i, school in enumerate(schools):
            yield school + "+" + schools[(i + 1) % len(schools)]


def roots(p, stage):
    return [p["stages"][stage]["root"]] if stage in ("development", "rehearsal") else p["study_roots"]


def validate(p):
    """Check the frozen baseline and address bounds before producing any schedule."""
    if hashlib.sha256(BASELINE.read_bytes()).hexdigest() != p["baseline_sha256"]:
        raise ValueError("Phase 1 settings changed")
    rows = [json.loads(line) for line in BASELINE.read_text(encoding="utf-8").splitlines()]
    presets = [(r["school"], r["realm"]) for r in rows if "deck" in r]
    if presets != list(itertools.product(p["schools"], p["realms"])):
        raise ValueError("Study schools or realms differ from Phase 1")
    if not set(cases(p, "rehearsal")) <= set(cases(p, "development")):
        raise ValueError("Unknown pilot case")
    if any(realm not in p["realms"] for realm in p["boss_cases"].values()):
        raise ValueError("Unknown boss realm")
    stages = ("development", "rehearsal", "selection") if medium(p) else ("development", "rehearsal", "selection", "final")
    if set(p["stages"]) != set(stages):
        raise ValueError("Invalid stage reservations")
    all_roots = roots(p, "development") + roots(p, "rehearsal") + p["study_roots"]
    if (len(p["study_roots"]) < 3 or len(set(all_roots)) != len(all_roots)
            or any(type(r) is not int or not 0 < r < 2**18 for r in all_roots)):
        raise ValueError("Use distinct bounded roots for development, rehearsal and study repeats")
    for block, stage in enumerate(stages, 7):
        spec = p["stages"][stage]
        groups = ["A", "B"] if stage == "development" else ["A", "B", "C", "D"]
        if spec["block"] != block or spec["groups"] != groups:
            raise ValueError(f"Incorrect seed block or comparison groups for {stage}")
        panel = list(cases(p, stage))
        count = spec["deals_per_opponent"]
        if (type(count) is not int or not 1 <= count <= 128 or len(set(panel)) != len(panel)
                or not 1 <= len(panel) <= 1024 or 2 * len(p["schools"]) > 32):
            raise ValueError(f"Invalid or overlapping deal slots for {stage}")
    if strength(p):
        settings = dict(objective="win_rate", actions=900, validation_actions=16000,
                        generations=30, population=12, archived_opponents=0, seed_version="combat-v1")
        if medium(p):
            original = json.loads(STRENGTH.read_text(encoding="utf-8"))
            if (p["boss_cases"] or p["groups"] != original["groups"] or p["pilot_schools"] != ["fire", "earth", "sword"]
                    or p["pilot_realms"] != [1, 5, 9] or p["study_roots"] != [203001, 203003, 203007]
                    or p["stages"]["selection"]["deals_per_opponent"] != 2
                    or any(p["stages"][s] != original["stages"][s] for s in ("development", "rehearsal"))):
                raise ValueError("Unexpected medium study cases or deals")
            settings.update(generations=10, population=6, opponents=3, training_deals=2,
                            validation_schools=["fire", "earth", "sword"], validation_deals=2)
        if (p["budgets"] != {"arena": {"actions": 16000, "max_depth": 4, "samples": 4, "beam_width": 12}}
                or p["allowed_changes"] != {"rival": ["weights"], "boss": ["weights"]}
                or p["training"] != settings):
            raise ValueError("Invalid fixed-budget research settings")
    elif p["version"] != "combat-study-v1":
        raise ValueError("Unknown study version")
    elif (p["minimum_gain_pp"] <= 0 or p["campaign_p95_limit_ms"] < p["budgets"]["campaign"]["target_ms"]
            or p["budgets"]["campaign"]["workers"] != 1):
        raise ValueError("Invalid study thresholds or timing workers")


def profile_changes(p, role, group, baseline, candidate, *, tactics_only=False):
    """Audit normalized profile inputs before deriving stats from the shares."""
    if group not in p["groups"] or role not in p["allowed_changes"]:
        raise ValueError("Unknown group or role")
    if set(candidate) != set(baseline):
        raise ValueError("Profile fields differ")
    allowed = set(p["allowed_changes"]["boss" if tactics_only else role]) if group in ("C", "D") else set()
    changed = {k for k in baseline if candidate[k] != baseline[k]}
    if strength(p) and (len(candidate["weights"]) != 6 or any(
            type(w) not in (int, float) or not 0.1 <= w <= 2.0 for w in candidate["weights"])):
        raise ValueError("Expected six valid Minimax weights")
    if changed - allowed:
        raise ValueError(f"Unexpected change for {group}: {sorted(changed - allowed)}")
    return {k: {"before": baseline[k], "after": candidate[k]} for k in sorted(changed)}


def schedule(p, stage, *, extension=None):
    """Stream matched assignments. Phase 5 must implement the final lock check first."""
    validate(p)
    if stage == "final":
        raise ValueError("Final deals are reserved until Phase 5")
    spec = p["stages"][stage]
    repeat_ids = roots(p, stage)
    if extension is not None:
        if (stage != "selection" or not medium(p)
                or extension not in ([203009, 203011], [203013, 203017])
                or set(extension).intersection(repeat_ids)):
            raise ValueError("Invalid additional repeat pair")
        repeat_ids = extension
    for root in repeat_ids:
        for case, (role, subject, realm) in enumerate(cases(p, stage)):
            seats = (0, 1) if role == "rival" else (1,)
            for index, opponent in enumerate(opponents(p, stage, realm)):
                for repeat in range(spec["deals_per_opponent"]):
                    # Separate bit fields for root, case, opponent, deal. Intentionally
                    # omit group, seat, opening assignment and budget from the seed.
                    offset = (root << 22) | (case << 12) | (index << 7) | repeat
                    seed = spec["block"] * BLOCK + offset
                    for budget, seat, opener, group in itertools.product(p["budgets"], seats, (0, 1), spec["groups"]):
                        yield dict(stage=stage, root=root, role=role, subject=subject, realm=realm,
                                   opponent=opponent, seed=seed, budget=budget, seat=seat,
                                   opener=opener, group=group)


def target_gap(p, role, result):
    """Absolute error from the intended difficulty in percentage points."""
    games, wins = result["games"], result["wins"]
    if (type(games) is not int or type(wins) is not int or games <= 0 or not 0 <= wins <= games
            or result["aborted"] != 0):
        raise ValueError("Invalid or incomplete results")
    return abs(100 * wins - p["targets_pct"][role] * games) / games


def selection_check(p, role, current, candidate, *, stage):
    """Additional study criteria on matched campaign validation results only."""
    if stage != "selection":
        raise ValueError("Only selection deals can inform the release shortlist")
    expected = len(p["schools"]) * p["stages"]["selection"]["deals_per_opponent"] * (4 if role == "rival" else 2)
    if current["games"] != expected or candidate["games"] != expected:
        raise ValueError("Expected one complete subject and repeat per group")
    gain = target_gap(p, role, current) - target_gap(p, role, candidate)
    reasons = []
    if gain + 1e-9 < p["minimum_gain_pp"]:
        reasons.append("insufficient gain")
    for name in p["no_increase"]:
        if any(type(r[name]) is not int or r[name] < 0 for r in (current, candidate)):
            raise ValueError(f"Invalid {name} count")
        if candidate[name] > current[name]:
            reasons.append(name)
    latency = candidate["p95_us"]
    if not math.isfinite(latency) or latency <= 0 or latency > 1000 * p["campaign_p95_limit_ms"]:
        reasons.append("decision time")
    return {"gain_pp": gain, "eligible": not reasons, "reasons": reasons}


def summary(p):
    """Count reservations algebraically. Never materialize the final deals."""
    validate(p)
    counts = {}
    for stage, spec in p["stages"].items():
        totals = {}
        for role, _, realm in cases(p, stage):
            n = len(list(opponents(p, stage, realm))) * spec["deals_per_opponent"]
            games = n * (4 if role == "rival" else 2) * len(spec["groups"]) * len(p["budgets"])
            totals[role] = totals.get(role, 0) + games * len(roots(p, stage))
        counts[stage] = totals
    result = {"version": p["version"], "planned_games": counts,
            "training_roots_by_repeat": {str(r): cycle_roots(r) for r in p["study_roots"]},
            "final_deals_reserved": True}
    if medium(p):
        t = p["training"]
        cycles = len(list(cases(p, "selection"))) * len(p["study_roots"]) * p["groups"]["D"]["cycles"]
        result["training_games"] = (cycles * t["generations"] * t["population"] *
                                    t["opponents"] * t["training_deals"] * 2)
    return result


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--strength", action="store_true", help="Preview the fixed-budget win-rate study")
    parser.add_argument("--preview", choices=("development", "rehearsal", "selection"))
    args = parser.parse_args()
    source = MEDIUM if args.strength else PROTOCOL
    protocol = json.loads(source.read_text(encoding="utf-8"))
    plan = summary(protocol)
    plan["protocol_sha256"] = hashlib.sha256(source.read_bytes()).hexdigest()
    print(json.dumps(plan, indent=2))
    if args.preview:
        output = ROOT / "build/phase2" / (("strength-" if args.strength else "") + args.preview + ".jsonl")
        output.parent.mkdir(parents=True, exist_ok=True)
        with output.open("w", encoding="utf-8", newline="\n") as report:
            for row in schedule(protocol, args.preview):
                report.write(json.dumps(row) + "\n")
        print(f"Assignments only, no games played. Wrote {output}")
