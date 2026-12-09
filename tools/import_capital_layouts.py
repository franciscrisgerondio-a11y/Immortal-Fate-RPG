"""Register the reviewed capital artwork and bake its 64 by 64 movement maps."""

import argparse
import heapq
from collections import deque
import json
from pathlib import Path
import shutil

import numpy as np
from PIL import Image

SCHOOLS = (
    "wind", "thunder", "spear", "blade", "wood", "palm",
    "sword", "fist", "water", "earth", "finger", "fire",
)
SIZE = 64
DIRECTIONS = ((1, 0), (-1, 0), (0, 1), (0, -1))
WARD_REGISTRATION = {
    "NW": ((5, 9, 19, 20), (.02, .16, .24, .22)),
    "NE": ((41, 9, 19, 20), (.74, .15, .25, .23)),
    "SW": ((5, 35, 20, 20), (.02, .47, .25, .31)),
    "SE": ((40, 35, 20, 20), (.74, .46, .25, .31)),
}
# Image-specific adjustments for the central temple step and the side street.
# Fractions are measured from the top of the undistorted artwork.
GATE_EAVES = {
    "wind": (.695, .775), "thunder": (.693, .762), "spear": (.684, .765),
    "blade": (.707, .781), "wood": (.692, .773), "palm": (.696, .772),
    "sword": (.690, .762), "fist": (.702, .777), "water": (.654, .751),
    "earth": (.737, .819), "finger": (.677, .752), "fire": (.687, .768),
}
STEPS = {
    "wind": .181, "thunder": .184, "spear": .192, "blade": .180,
    "wood": .177, "palm": .176, "sword": .185, "fist": .196,
    "water": .188, "earth": .187, "finger": .183, "fire": .182,
}
WALKWAY_REGISTRATION = {
    "wind": [
        (12, 17, 1, 11), (8, 18, 5, 1), (8, 17, 1, 2),
        (53, 14, 1, 14), (52, 14, 2, 1), (52, 25, 2, 1),
        (19, 20, 25, 1), (22, 25, 3, 2), (40, 25, 4, 2),
        (8, 40, 1, 10), (8, 42, 3, 1), (11, 33, 1, 9), (9, 34, 3, 1),
        (11, 37, 7, 1), (18, 34, 1, 9), (17, 37, 3, 1),
        (44, 26, 1, 19), (44, 38, 10, 1), (53, 34, 1, 9), (51, 34, 3, 1),
        (53, 35, 4, 1), (49, 42, 5, 1),
        (22, 36, 9, 1), (24, 40, 7, 1), (25, 43, 5, 1),
        (34, 36, 7, 1), (34, 40, 6, 1), (34, 43, 5, 1),
    ],
}
VISIBLE_DOORS = {
    "wind": {
        1: (12, 16), 2: (51, 33), 3: (38, 19), 4: (8, 16), 5: (48, 37),
        6: (51, 37), 7: (52, 13), 8: (25, 19), 9: (56, 34), 10: (9, 33),
        11: (9, 41), 12: (52, 24), 13: (22, 24), 14: (41, 24), 15: (23, 35),
        16: (24, 39), 17: (25, 42), 18: (40, 35), 19: (39, 39),
        20: (38, 42), 21: (49, 41), 22: (14, 36),
    },
}


def adjacent(point):
    x, y = point
    return ((x + dx, y + dy) for dx, dy in DIRECTIONS)


def flood(floor, start):
    seen = {start}
    frontier = deque([start])
    while frontier:
        point = frontier.popleft()
        for near in adjacent(point):
            if near in floor and near not in seen:
                seen.add(near)
                frontier.append(near)
    return seen


def stamp(floor, rect):
    x, y, w, h = rect
    floor.update((cx, cy) for cy in range(y, y + h) for cx in range(x, x + w))
    return {(cx, cy) for cy in range(y, y + h) for cx in range(x, x + w)}


def image_registration(image):
    w = 58
    h = round(w * image.height / image.width)
    h = min(h, 58)
    rect = (3, (SIZE - h) // 2, w, h)
    rgb = np.asarray(image.convert("RGB").resize((w * 16, h * 16), Image.Resampling.NEAREST), dtype=float)
    samples = rgb.reshape(h, 16, w, 16, 3).transpose(0, 2, 1, 3, 4)[:, :, 3:13, 3:13]
    light = samples.mean(axis=-1)
    median = np.median(samples, axis=(2, 3))
    r, g, b = median.transpose(2, 0, 1)
    paving = (
        (r > 88) & (g > 87) & (b > 73) & (r - g < 24) & (g - b < 24) & (b - r < 11)
        & ((light > 92).mean(axis=(2, 3)) > .73)
        & ((light < 78).mean(axis=(2, 3)) < .19) & (light.std(axis=(2, 3)) < 20)
    )
    return rect, paving, median


def trace_streets(plan, rect, paving, median):
    art_x, art_y, art_w, art_h = rect
    art_bottom = art_y + art_h
    middle_step = art_y + round(STEPS[plan["school"]] * art_h)
    floor = {(int(x) + art_x, int(y) + art_y) for y, x in zip(*paving.nonzero())}
    # The ornamental stone, stairs, and covered passage are part of one walking axis.
    stamp(floor, (31, middle_step + 1, 3, SIZE - middle_step - 1))
    # The bridge deck and south opening keep five interior lanes and the original seven boundary lanes.
    stamp(floor, (30, art_bottom - 1, 5, SIZE - art_bottom + 1))
    stamp(floor, (29, 62, 7, 2))
    connector = set()
    for side, outer_x, edge_x in (("west", 1, art_x), ("east", 62, art_x + art_w - 1)):
        native_y = plan["mouths"][side]["center"][1]
        lip = 0 if side == "west" else SIZE - 1
        strip = paving[:, :7] if side == "west" else paving[:, -7:]
        candidates = range(int(art_h * .36), int(art_h * .47) + 1)
        cross_y = art_y + max(candidates, key=lambda y: (strip[y].sum() - .52 * abs(y - art_h * .42), -abs(y - art_h * .42)))
        # Paths continue just beyond the source image, where they join the native gates.
        connector |= stamp(floor, (min(lip, outer_x), native_y - 3, 2, 7))
        connector |= stamp(floor, (outer_x, min(native_y, cross_y) - 1, 1, abs(cross_y - native_y) + 3))
        connector |= stamp(floor, (min(outer_x, edge_x), cross_y - 1, abs(edge_x - outer_x) + 1, 3))
        # The source capitals have a paved public cross street at this band.
        # Span small seams in the artwork where a stone inlay interrupted floor recognition.
        for x in range(min(edge_x, 32), max(edge_x, 32) + 1):
            if any((x, cross_y + shift) in floor for shift in (-1, 0, 1)):
                floor.add((x, cross_y))
        lamp_x = 1 if side == "west" else 62
        if (plan["mouths"]["north"]["center"][0] < 32) == (side == "west"):
            north_x = plan["mouths"]["north"]["center"][0]
            connector |= stamp(floor, (north_x - 3, 0, 7, 2))
            connector |= stamp(floor, (min(lamp_x, north_x), 2, abs(lamp_x - north_x) + 1, 1))
            connector |= stamp(floor, (north_x, 1, 1, 2))
            connector |= stamp(floor, (lamp_x, 2, 1, min(native_y, cross_y) - 1))
    for point in list(floor):
        x, y = point
        if x in (0, 63) or y in (0, 63):
            if f"{x},{y}" not in plan["warps"]:
                floor.discard(point)
    accessible = flood(floor, tuple(plan["mouths"]["south"]["center"]))
    lost = connector - accessible
    if lost:
        # Run the connector to the nearest existing length of the same paved band.
        for side, edge_x in (("west", art_x), ("east", art_x + art_w - 1)):
            edge = [p for p in lost if p[0] == edge_x]
            if not edge:
                continue
            x, y = min(edge, key=lambda p: abs(p[1] - art_y - art_h * .43))
            main = min((p for p in accessible if abs(p[1] - y) < 7), key=lambda p: abs(p[0] - x) + 2 * abs(p[1] - y))
            stamp(floor, (min(x, main[0]), y, abs(x - main[0]) + 1, 1))
            stamp(floor, (main[0], min(y, main[1]), 1, abs(y - main[1]) + 1))
    for path in WALKWAY_REGISTRATION.get(plan["school"], []):
        stamp(floor, path)
    start = tuple(plan["mouths"]["south"]["center"])
    return connect_paved_courts(floor, start, rect, median), middle_step


def connect_paved_courts(floor, start, rect, median):
    """Connect visible paving across narrow steps and covered ward gates."""
    x0, y0, w, h = rect
    reached = flood(floor, start)
    islands = set(floor - reached)
    while islands:
        edge = min(islands)
        island = flood(islands, edge)
        islands -= island
        if len(island) < 4:
            continue
        frontier = [(0.0, 0, p) for p in island]
        heapq.heapify(frontier)
        previous = {p: p for p in island}
        distance = {p: 0.0 for p in island}
        while frontier:
            cost, steps, point = heapq.heappop(frontier)
            if point in reached:
                while previous[point] != point:
                    floor.add(point)
                    point = previous[point]
                reached = flood(floor, start)
                break
            if steps >= 5 or cost > 11.0:
                continue
            for x, y in adjacent(point):
                if not (x0 <= x < x0+w and y0 <= y < y0+h):
                    continue
                r, g, b = median[y-y0, x-x0]
                if (g > r + 18 and b < g + 5) or (b > r + 22 and g > r + 15):
                    continue
                step_cost = .5 if (x, y) in floor else 1.6 + abs(float(r-b)) / 32
                candidate = cost + step_cost
                if candidate >= distance.get((x, y), 100.0):
                    continue
                distance[(x, y)] = candidate
                previous[(x, y)] = point
                heapq.heappush(frontier, (candidate, steps+1, (x, y)))
    return reached


def target(lot, rect):
    ax, ay, aw, ah = rect
    x, y = lot["frontage"]
    if lot["district"] in WARD_REGISTRATION:
        (lx, ly, lw, lh), (px, py, pw, ph) = WARD_REGISTRATION[lot["district"]]
        return ax + (px + (x - lx) * pw / lw) * aw, ay + (py + (y - ly) * ph / lh) * ah
    return x, ay + (y - 3) * ah / 58


def trace_buildings(plan, rect, floor, middle_step, median):
    ax, ay, aw, ah = rect
    candidates = []
    spare = []
    for x, y in sorted(floor, key=lambda p: (p[1], p[0])):
        if not (ax + 1 <= x < ax + aw - 1 and ay + 4 <= y < ay + int(ah * .82)):
            continue
        neighbors = sum(n in floor for n in adjacent((x, y)))
        if not neighbors:
            continue
        for dx, dy in ((0,-1),(-1,0),(1,0)):
            door, body = (x+dx, y+dy), (x+2*dx, y+2*dy)
            if door in floor or body in floor or not (ax <= body[0] < ax + aw):
                continue
            r, g, b = median[body[1]-ay, body[0]-ax]
            if b + 24 < g or b + 28 < r or (r + g + b) / 3 > 119:
                continue
            group = candidates if dy == -1 else spare
            group.append((door, (x, y), body, neighbors))
    used = set()
    buildings = []
    original_to_new = {}
    # Prioritize interior services and allocate the decorative addresses afterward.
    for lot in sorted(plan["lots"], key=lambda lot: (not lot["room_id"], lot["lot_id"])):
        room_id = lot["room_id"]
        index = int(room_id.split("@")[1]) if room_id else -1
        tx, ty = target(lot, rect)
        explicit = VISIBLE_DOORS.get(plan["school"], {}).get(index)
        if index == 0 or explicit:
            x, y = explicit or (32, middle_step)
            door, outside, body = (x, y), (x, y + 1), (x, y - 1)
        else:
            options = [c for c in candidates if not set(c[:3]) & used]
            if not options:
                options = [c for c in spare if not set(c[:3]) & used]
            assert options, (plan["id"], lot["name"])
            door, outside, body, _ = min(options, key=lambda c: (
                (c[0][0] - tx)**2 + (c[0][1] - ty)**2 - c[3] * .15,
                c[0][1], c[0][0],
            ))
        assert not {door, outside, body} & used, (plan["id"], lot["name"], door)
        used.update((door, outside, body))
        floor.discard(door)
        floor.discard(body)
        buildings.append({
            "asset": lot["current_asset_id"], "role": lot["art_role"], "name": lot["name"],
            "lot": [*body, 1, 1], "door": door, "index": index, "outside": outside,
        })
        original_to_new[lot["lot_id"]] = outside
    return buildings, used, original_to_new


def trace_population(plan, floor, buildings, taken, original_to_new, spawns, fixtures):
    reserved = taken | set(spawns.values())
    departure = tuple(spawns["south"])
    required = {tuple(b["outside"]) for b in buildings} | set(spawns.values())
    required |= {(x, y + 1) for x, y in fixtures.values()}
    people = []
    roomier = {
        p for p in floor if sum(neighbor in floor for neighbor in adjacent(p)) >= 2
        and 4 <= p[0] <= 59 and 10 <= p[1] <= 57
    }
    occupied = set()
    for npc in plan["npcs"]:
        x, y = original_to_new[npc["belongs_to"]]
        options = sorted(roomier - reserved - occupied, key=lambda p: ((p[0]-x)**2 + (p[1]-y)**2, p[1], p[0]))
        for point in options:
            free = flood(floor - occupied - {point}, departure)
            if required <= free and all(any(n in free for n in adjacent(p)) for p in occupied | {point}):
                people.append({**npc, "pos": point})
                occupied.add(point)
                break
        else:
            raise ValueError(f"No safe place for {npc['id']}")
    return people, occupied


def fixtures_on_paving(floor, reserved, required, start):
    targets = {"Rift Gate": (35, 48), "Town Directory": (36, 45),
               "Lantern Network": (28, 47), "Notice Board": (12, 36)}
    fixtures = {}
    blocked = set()
    for kind, (x, y) in targets.items():
        options = sorted(
            (p for p in floor - reserved if p[0] in range(6, 59) and p[1] in range(28, 53)
             and (p[0], p[1]+1) in floor - reserved
             and sum(n in floor for n in adjacent(p)) >= 3),
            key=lambda p: ((p[0]-x)**2 + (p[1]-y)**2, p[1], p[0]),
        )
        for tile in options:
            obstacles = blocked if kind == "Rift Gate" else blocked | {tile}
            if required | {(tile[0], tile[1]+1)} <= flood(floor - obstacles, start):
                break
        else:
            raise ValueError(f"No reachable position for {kind}")
        if kind != "Rift Gate":
            blocked.add(tile)
        required.add((tile[0], tile[1] + 1))
        fixtures[kind] = tile
        reserved.update((tile, (tile[0], tile[1]+1)))
    return fixtures


def compact_plan(plan, image):
    rect, paving, median = image_registration(image)
    floor, step = trace_streets(plan, rect, paving, median)
    edges = {key: warp for key, warp in plan["warps"].items() if "road_lane" in warp}
    exits = {tuple(map(int, key.split(","))) for key in edges}
    assert exits <= floor, (plan["id"], exits - floor)
    buildings, taken, mapping = trace_buildings(plan, rect, floor, step, median)
    spawns = {k: tuple(v) for k, v in plan["spawns"].items() if k not in ("rift", "directory")}
    required = exits | set(spawns.values()) | {tuple(b["outside"]) for b in buildings}
    assert required <= flood(floor, spawns["south"]), (plan["id"], required - flood(floor, spawns["south"]))
    fixtures = fixtures_on_paving(floor, taken | required, required, spawns["south"])
    for kind, key in (("Rift Gate", "rift"), ("Town Directory", "directory")):
        x, y = fixtures[kind]
        spawns[key] = x, y + 1
    blocked_fixtures = set(fixtures.values()) - {fixtures["Rift Gate"]}
    floor.difference_update(blocked_fixtures)
    npcs, occupied = trace_population(plan, floor, buildings, taken | set(fixtures.values()), mapping, spawns, fixtures)
    safe = flood(floor - occupied, spawns["south"])
    required = exits | set(spawns.values()) | {tuple(b["outside"]) for b in buildings}
    assert required <= safe, (plan["id"], required - safe)
    # A narrow original pixel-art skyline surrounds the rectangle. Exterior cells
    # outside it remain regular tiles and connect to the original mainland mouths.
    x0, y0, w, h = rect
    rows = [["F"] * SIZE for _ in range(SIZE)]
    for y in range(y0, y0 + h):
        for x in range(x0, x0 + w):
            r, g, b = median[y-y0, x-x0]
            rows[y][x] = "~" if b > r + 19 and g > r + 14 and 35 < r < 108 else "F"
    for x, y in floor:
        rows[y][x] = "M"
    for x, y in occupied:
        rows[y][x] = "M"
    for x, y in blocked_fixtures:
        rows[y][x] = "M"
    for b in buildings:
        x, y = b["lot"][:2]
        rows[y][x] = "B"
        x, y = b["door"]
        rows[y][x] = "D" if b["index"] >= 0 else "O"
    top, bottom = GATE_EAVES[plan["school"]]
    gate_roof = [29, y0 + top*h, 7, (bottom-top)*h]
    return ["".join(r) for r in rows], {
        "origin": plan["origin"], "art_rect": rect, "gate_roof": gate_roof,
        "warps": edges, "spawns": spawns,
        "buildings": buildings, "npcs": npcs, "fixtures": fixtures,
    }


def write_resource(file, rows, metadata):
    header = (
        '[gd_resource type="Resource" script_class="FixedMapRecord" load_steps=2 format=3]\n\n'
        '[ext_resource type="Script" path="res://data/fixedMapRecord.gd" id="1"]\n\n'
        '[resource]\nscript = ExtResource("1")\n'
    )
    encoded_rows = ",\n".join(json.dumps(row) for row in rows)
    encoded_meta = json.dumps(json.dumps(metadata, separators=(",", ":"), ensure_ascii=False), ensure_ascii=False)
    file.write_text(f"{header}rows = PackedStringArray(\n{encoded_rows}\n)\nmetadata_json = {encoded_meta}\n", encoding="utf-8")


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("atlas", type=Path, help="extracted Tianxu_Capital_Redesign directory")
    args = cli.parse_args()
    root = Path(__file__).resolve().parents[1]
    output = root / "data" / "capital_maps"
    art = root / "assets" / "capital_maps"
    output.mkdir(exist_ok=True)
    art.mkdir(exist_ok=True)
    for school in SCHOOLS:
        town = f"{school}_city"
        plan = json.loads((args.atlas / "plans" / f"{town}.json").read_text(encoding="utf-8"))
        assert plan["id"] == town and len(plan["lots"]) == 31 and len(plan["npcs"]) == 18
        image = args.atlas / "concepts" / f"{town}.png"
        with Image.open(image) as texture:
            rows, compact = compact_plan(plan, texture)
        write_resource(output / f"{town}.tres", rows, compact)
        shutil.copyfile(image, art / image.name)
        print(f"{town}: {len(compact['warps'])} transitions, {len(compact['buildings'])} lots, {len(compact['npcs'])} NPCs")


if __name__ == "__main__":
    main()
