"""Cross-check Phase 7 battle logs, saves and claims without changing any profile."""
import argparse
import json
from pathlib import Path
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
import playtest


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def require(ok, message):
    if not ok:
        raise ValueError(message)


def check_save(folder, result, job, catalog, local):
    rows = result["rows"]
    reason = playtest.validate(job, rows, catalog)
    require(reason in ("", "incomplete requests"), reason)
    require(result["reason"] == reason and result["status"] == ("incomplete" if reason else "passed"),
            "Job status disagrees with recorded events")
    if job["kind"] == "contracts":
        return rows[0]
    if local:
        directory = (folder / result["log"]).parent
        save_file, = directory.rglob("save.json")
    else:
        save_file = folder / "save.json"
    save = read(save_file)
    story = save["campaign"]["chapter_state"]["chapters"]
    require(save["ending"] == story["c09"]["choice"] == job["oath"], "Ending mismatch")
    for i in range(1, 10):
        chapter = story[f"c{i:02}"]
        require(chapter["complete"] and chapter["mission_won"] and chapter["boss_won"]
                and not chapter["legacy_import"] and len(chapter["quests"]) == 5
                and all(chapter["quests"].values()), f"Missing objective in chapter {i}")
    final, = [r for r in rows if r["type"] == "campaign"]
    output = {k: final[k] for k in ("ending", "day", "battles", "defeats", "moves", "chapters")}
    if job["kind"] == "quests":
        claims = {r["id"] for r in rows if r["type"] == "claim"}
        require(claims == {r["id"] for r in rows if r["type"] == "request" and r["status"] == "claimed"},
                "Claim log disagrees with the quest summary")
        for q in claims:
            require(save["campaign"]["unlock_cards"].get(q) and save["collection"].get(q, 0) >= 1
                    and save["campaign"]["quests"][q] >= catalog["requests"][q][1], f"Lost reward {q}")
        output["claimed"] = sorted(claims)
        output["unclaimed"] = {r["id"]: r["status"] for r in rows
                               if r["type"] == "request" and r["status"] != "claimed"}
        output["attempt_limits"] = {}
        for quest, status in output["unclaimed"].items():
            if status != "attempt budget":
                continue
            fights = [r for r in rows if r["type"] == "battle" and r["request"] == quest]
            output["attempt_limits"][quest] = dict(
                games=len(fights), wins=sum(r["won"] for r in fights),
                max_rounds=max((r["rounds"] for r in fights), default=0))
    return output


def summarize(root, local, prefix="phase7"):
    summary = {}
    for name in (f"{prefix}-endings", f"{prefix}-requests"):
        folder = root / name
        plan = read(folder / "manifest.json")
        if local:
            require(plan["source"] == playtest.source_hash(), "Run and project versions differ")
        for key, job in plan["jobs"].items():
            file = folder / key / "result.json"
            if not file.exists():
                print(f"{key} has no final result yet")
                continue
            summary[key] = check_save(folder if local else folder / key, read(file), job, plan["catalog"], local)
    return summary


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group()
    source.add_argument("--local", action="store_true", help="Read runs in build/playtests instead of the archive")
    source.add_argument("--headless", action="store_true", help="Check the pre-deployment reruns and saved claims")
    parser.add_argument("--prefix", help="Local run name before -endings and -requests (default phase7)")
    args = parser.parse_args()
    if args.prefix is not None and (not args.local or not args.prefix or Path(args.prefix).name != args.prefix):
        parser.error("--prefix requires --local and a single run name")
    if args.local:
        results = summarize(playtest.OUTPUT, True, args.prefix or "phase7")
    else:
        name = "headless.zip" if args.headless else "campaigns.zip"
        with zipfile.ZipFile(Path(__file__).with_name(name)) as archive:
            results = summarize(zipfile.Path(archive), False)
    print(json.dumps(results, indent=2))
    endings = [r["ending"] for key, r in results.items() if key.startswith("campaign-")]
    if sorted(endings) != ["bind", "defy", "obey"]:
        raise SystemExit("Missing an earned ending")
    if results.get("request-contracts", {}).get("requests") != 96:
        raise SystemExit("Missing prepared requests")
    if (args.local or args.headless) and not any("claimed" in r for r in results.values()):
        raise SystemExit("No completed single-save quest run to audit yet")
