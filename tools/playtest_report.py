"""Summarize only observed playtest results. No game process or profile writes."""
from collections import Counter, defaultdict
import json
from pathlib import Path


def table(lines, title, headers, rows):
    if not rows:
        return
    lines.extend(["", "## " + title, "", "| " + " | ".join(headers) + " |",
                  "|" + "---|" * len(headers)])
    for row in rows:
        lines.append("| " + " | ".join(str(x).replace("|", "/").replace("\n", " ") for x in row) + " |")


def rate(wins, total):
    return round(100 * wins / total, 2) if total else None


def balance_summary(series):
    standings = defaultdict(Counter)
    totals = defaultdict(Counter)
    cards = defaultdict(Counter)
    mirrors, matchups = [], []
    for s in series:
        realm, left, right, games = s["realm"], s["left"], s["right"], s["games"]
        if left == right:
            pct = rate(s["first"], games)
            mirrors.append([realm, left, games, pct, "inside" if 47 * games <= 100 * s["first"] <= 53 * games else "outside"])
        else:
            wins = s["left_wins"]
            for side, won in [(left, wins), (right, games - wins)]:
                standings[realm, side].update(games=games, wins=won)
                totals[side].update(games=games, wins=won)
            matchups.append([realm, left, right, games, rate(wins, games), round(s["rounds"] / games, 2)])
        for card, (uses, wins) in s["cards"].items():
            cards[card].update(uses=uses, wins=wins)
    schools = [[r, s, v["games"], rate(v["wins"], v["games"])] for (r, s), v in standings.items()]
    overall = [[s, v["games"], v["wins"], rate(v["wins"], v["games"])] for s, v in totals.items()]
    signals = [[card, v["uses"], rate(v["wins"], v["uses"])] for card, v in cards.items() if v["uses"]]
    return {"games": sum(s["games"] for s in series), "mirrors": sorted(mirrors),
            "overall": sorted(overall, key=lambda x: (-x[3], x[0])),
            "schools": sorted(schools, key=lambda x: (x[0], -x[3])),
            "cards": sorted(signals, key=lambda x: -abs(x[2] - 50)),
            "matchups": sorted(matchups, key=lambda x: -abs(x[4] - 50))}


def report(root: Path, manifest, strict=False):
    counts = Counter()
    series, campaigns, failures, requests, ga, journeys, samples = [], [], [], [], [], [], []
    encounters = defaultdict(Counter)
    final_tests = []
    targeted, verified = set(), set()
    full = 0
    coverage = []
    contracts = 0
    for name, job in manifest["jobs"].items():
        result = root / name / "result.json"
        item = (json.loads(result.read_text(encoding="utf-8")) if result.exists()
                else {"status": "pending", "reason": "no result", "rows": []})
        status = item["status"]
        counts[status] += 1
        rows = item["rows"]
        if status != "passed":
            failures.append([name, status, item["reason"]])
        if job["kind"] in ["campaign", "quests"]:
            fights = [r for r in rows if r["type"] == "battle"]
            chapters = [r for r in rows if r["type"] == "chapter"]
            end = rows[-1] if rows else {}
            campaigns.append([name, status, f"{len(chapters)}/{job['chapters']}", end.get("day", "-"),
                              len(fights), sum(not r["won"] for r in fights), end.get("ending", "")])
            if job["kind"] == "campaign" and job["chapters"] == 9 and status == "passed":
                full += 1
            previous = [1, 0, 0]
            for r in chapters:
                now = [r["day"], r["battles"], r["defeats"]]
                journeys.append([name, r["chapter"], *[a - b for a, b in zip(now, previous)], r["stones"]])
                previous = now
            for f in fights:
                encounters[f["chapter"], f["kind"], f["opponent"]].update(games=1, losses=int(not f["won"]))
        if job["kind"] == "quests":
            observed = {r["id"]: r for r in rows if r["type"] == "request"}
            targeted.update(job["targets"])
            local = 0
            for q in job["targets"]:
                r = observed.get(q, {})
                reason = r.get("status", "no saved evidence")
                if reason == "claimed" and status in ("passed", "incomplete"):
                    verified.add(q)
                    local += 1
                elif reason == "claimed":
                    reason = "run failed validation"
                requests.append([name, q, r.get("progress", "-"), manifest["catalog"]["requests"][q][1], reason])
            coverage.append([name, local, len(job["targets"]), local == 96 and status == "passed"])
        if status != "passed":
            continue
        for row in rows:
            if row["type"] == "contracts":
                contracts = row["checks"]
            if row["type"] == "series":
                series.append(row)
            if row["type"] == "balance":
                samples.append(row)
            if row["type"] == "training":
                t = row["report"]
                best = max(t["elites"], key=lambda r: r["score"])
                ga.append([name, t["options"]["pilot"], len(t["training"]), t["validation_nodes"],
                           round(t["incumbent"]["score"], 2), round(best["score"], 2), t["approved"],
                           ", ".join(best["candidate"]["deck"])])
                # Reports from earlier revisions have no third evaluation.
                if "test" in t:
                    test = t["test"]
                    index = t["selected"]
                    frozen = "Incumbent" if index < 0 else f"Elite {index + 1}"
                    result = test["selected"]
                    previous = test.get("incumbent", result)
                    final_tests.append([name, t["options"]["seed"], test["mode"], frozen,
                                        sum(len(g["seeds"]) for g in t["training"]),
                                        len(t["validation_seeds"]), len(test["seeds"]),
                                        result["games"], result["wins"], rate(result["wins"], result["games"]),
                                        round(result["score"], 2), round(previous["score"], 2)])
    match = balance_summary(series)
    outside = sum(m[-1] == "outside" for m in match["mirrors"])
    hotspots = sorted([[*key, v["games"], v["losses"], rate(v["losses"], v["games"])]
                       for key, v in encounters.items() if v["losses"]], key=lambda r: (-r[4], -r[5]))
    summary = dict(status=dict(counts), full_campaigns=full, contracts=contracts, campaigns=campaigns, failures=failures,
                   progression=journeys, encounters=hotspots, requests=requests, quest_runs=coverage,
                   claimed=sorted(verified), unverified=sorted(targeted - verified),
                   all_in_one=any(r[-1] for r in coverage), training=ga, final_tests=final_tests,
                   balance=match, samples=samples)
    (root / "summary.json").write_text(json.dumps(summary, indent=2, ensure_ascii=False), encoding="utf-8")
    lines = ["# Tianxu automated playtest", "", f"{len(manifest['jobs'])} scheduled jobs. "
             f"{counts['passed']} passed, {counts['incomplete']} incomplete, {counts['failed']} failed, "
             f"{counts['pending']} pending. Verified {full} full campaign combinations.",
             "", "Each job folder contains its result, event history and isolated game log. "
             "A blocked pilot does not establish that a human cannot win."]
    if contracts:
        lines.extend(["", f"{contracts} request contract checks passed using prepared cases. "
                      "Only earned campaign rewards count toward natural completion."])
    if targeted:
        lines.extend(["", f"Saved School Hall claims cover {len(verified)} of {len(targeted)} targeted requests. "
                      + ("One save earned all 96." if summary["all_in_one"] else "No single save demonstrated all 96.")])
    if series:
        lines.extend(["", f"{match['games']} completed Minimax battles. {outside} of {len(match['mirrors'])} "
                      "school and realm mirrors fell outside the 47–53% first-player target.",
                      "", "Treat small samples as screening data. Check a larger paired run before tuning. "
                      "Card rates measure wins by a side that played the card at least once. They include selection "
                      "and survival effects. Matchup and card rows are ordered by distance from 50%."])
    table(lines, "Blocked or unfinished jobs", ["Job", "Status", "Reason"], failures)
    table(lines, "Campaigns", ["Build and oath", "Status", "Chapters", "Day", "Fights", "Losses", "Ending"], campaigns)
    table(lines, "Difficulty by encounter", ["Chapter", "Type", "Opponent", "Fights", "Losses", "Loss %"], hotspots)
    table(lines, "Chapter costs", ["Job", "Chapter", "Days", "Fights", "Losses", "Stones left"], journeys)
    table(lines, "Single-save coverage", ["Route", "Claims", "Targets", "All 96"], coverage)
    table(lines, "School Hall", ["Job", "Request", "Progress", "Target", "Result"], requests)
    table(lines, "Offline GA validation", ["Job", "Pilot", "Generations", "Nodes", "Baseline", "Highest score", "Approved", "Highest scoring deck"], ga)
    if final_tests:
        lines.extend(["", "Validation locks the profile before testing. The highest score alone cannot pass the safety checks. "
                      "Pilots use rehearsal deals. Each deal has two opening orders. Counts exclude repeated use by other candidates. "
                      "See each result.json for the seeds, opponent order and per-pair wins."])
        table(lines, "Frozen profile tests", ["Job", "Root", "Mode", "Profile", "Train deals", "Validation deals",
              "Test deals", "Test games", "Wins", "Win %", "Test score", "Incumbent test score"], final_tests)
    table(lines, "Seat balance", ["Realm", "School", "Fights", "First win %", "Band"], match["mirrors"])
    table(lines, "Cross-school totals", ["School", "Fights", "Wins", "Win %"], match["overall"])
    table(lines, "Cross-school standings", ["Realm", "School", "Fights", "Win %"], match["schools"])
    table(lines, "Card observations", ["Card", "Side appearances", "Win %"], match["cards"])
    table(lines, "Matchups", ["Realm", "Left", "Right", "Fights", "Left win %", "Mean rounds"], match["matchups"])
    (root / "REPORT.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(lines[2], root / "REPORT.md")
    return int(bool(failures or (strict and outside)))
