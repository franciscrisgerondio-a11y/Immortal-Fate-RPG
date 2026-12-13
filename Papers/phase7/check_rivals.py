"""Audit installed rivals against the independent panel and the original GA lock."""
import hashlib
import json
import os
from uuid import uuid4

import balance_rivals as review


def check():
    report = json.loads((review.HERE / "rival_release.json").read_text())
    entries = review.profiles()
    if report["seed"] != review.SEED or set(report["cases"]) != set(entries):
        raise ValueError("Wrong release protocol or incomplete panel")
    expected = {}
    for case, row in report["cases"].items():
        if row["names"] != list(entries[case]) or len(row["validation"]) != len(entries[case]):
            raise ValueError(f"Missing validation profile for {case}")
        selected = row["selected"]
        test_names = list(dict.fromkeys(["standard", selected]))
        if row["test_names"] != test_names or len(row["test"]) != len(test_names):
            raise ValueError(f"Wrong test panel for {case}")
        for item in row["validation"] + row["test"]:
            if item["games"] != 104 or item["aborted"] or not 0 <= item["wins"] <= 104:
                raise ValueError(f"Invalid match totals for {case}")
        if selected == "standard":
            continue
        expected[case] = entries[case][selected]
        filename = case.replace("-", "_") + "_rival.tres"
        path = review.ROOT / "data" / "champions" / filename
        if hashlib.sha256(path.read_bytes()).hexdigest() != row["sha256"]:
            raise ValueError(f"Installed file differs from the approved rival for {case}")

    work = review.OUT / uuid4().hex
    work.mkdir(parents=True)
    for scene, request, payload in [
        (["--script", "res://Papers/phase7/score_rivals.gd"], "scores", report["cases"]),
        (["res://Papers/phase7/check_rivals.tscn"], "live", expected),
    ]:
        path = work / (request + ".json")
        review.playtest.save(path, payload)
        code, rows, errors = review.playtest.execute(os.environ["GODOT"], work / request,
            [*scene, "--", str(path)], 180)
        if code or errors or len(rows) != 1:
            raise RuntimeError((request, code, errors))
        if request == "scores" and rows[0] != payload:
            raise ValueError("Recorded scores or selections differ from the game's promotion rules")
        if request == "live" and rows[0] != {"deployed": len(expected), "rivals": 108}:
            raise ValueError("Incomplete gameplay check")
    print(f"Verified {len(expected)} trained rivals, {108 - len(expected)} preset slots and 108 boss slots.")


if __name__ == "__main__":
    check()
