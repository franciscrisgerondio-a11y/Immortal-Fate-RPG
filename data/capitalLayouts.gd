class_name CapitalLayouts
extends RefCounted

const ROOT: String = "res://data/capital_maps/"
const ART_ROOT: String = "res://assets/capital_maps/"
const MOVEMENT: Dictionary = {
	"M": ":", "D": "D", "B": "#", "F": "#", "~": "~", "O": "O",
}


static func apply(map: MapDef) -> void:
	var record: FixedMapRecord = load(ROOT + map.id + ".tres")
	var plan: Dictionary = JSON.parse_string(record.metadata_json)
	map.world_origin = FixedMapAdapter.point(plan["origin"])
	for name: String in plan["spawns"]:
		map.spawns[name] = FixedMapAdapter.point(plan["spawns"][name])

	var region: Array = plan["art_rect"]
	var bounds := Rect2i(int(region[0]), int(region[1]), int(region[2]), int(region[3]))
	var eaves: Array = plan["gate_roof"]
	var roof := Rect2(float(eaves[0]), float(eaves[1]), float(eaves[2]), float(eaves[3]))
	var art := {"bounds": bounds, "roof": roof}
	if map.id == "wind_city":
		art["layers"] = [
			ART_ROOT + "wind_city_ground.png",
			ART_ROOT + "wind_city_fixtures.png",
			ART_ROOT + "wind_city_overhead.png",
		]
	else:
		art["path"] = ART_ROOT + map.id + ".png"
	map.exterior_art.append(art)
	var terrain: Array[PackedStringArray] = []
	for y: int in record.rows.size():
		var source: String = record.rows[y]
		var row := PackedStringArray()
		for x: int in source.length():
			var code: String = source[x]
			var tile := Vector2i(x, y)
			row.append(MOVEMENT[code])
			if code in ["F", "O", "B"]:
				map.terrain_underlays[tile] = "F" if code == "F" else "town_paving"
			# A thin woodland verge connects the painted city to the regional sprites.
			if code == "F" and not bounds.has_point(tile) and (x + 2 * y) % 4 == 0:
				row[x] = "T"
		terrain.append(row)

	for key: String in plan["warps"]:
		var warp: Dictionary = plan["warps"][key]
		warp["entry_direction"] = FixedMapAdapter.point(warp["entry_direction"])
		warp["road_lane"] = int(warp["road_lane"])
		map.warps[key] = warp

	for building: Dictionary in plan["buildings"]:
		_add_building(map, terrain, building)
	for entry: Dictionary in plan["npcs"]:
		var npc: Dictionary = entry.duplicate()
		npc["pos"] = FixedMapAdapter.point(entry["pos"])
		npc["facing"] = FixedMapAdapter.point(entry["facing"])
		map.npcs.append(npc)
	_add_services(map, terrain, plan["fixtures"])
	map.rows = MapBuilder.to_rows(terrain)


static func _add_building(map: MapDef, terrain: Array[PackedStringArray], building: Dictionary) -> void:
	var source: Array = building["lot"]
	var lot := Rect2i(int(source[0]), int(source[1]), int(source[2]), int(source[3]))
	var door: Vector2i = FixedMapAdapter.point(building["door"])
	var index: int = int(building["index"])
	map.landmarks.append({
		"asset": building["asset"], "tile": door, "lot": lot, "width": lot.size.x,
		"index": index, "threshold": Vector2(0.5, 1.0), "painted": true,
		"source_name": building["name"], "art_role": building["role"],
	})
	if index >= 0:
		var room: String = "%s@%d" % [map.id, index]
		var service: String = TianxuDistricts.CITY_BUILDINGS[index]
		map.locations[room] = {"name": service, "door": door, "outside": FixedMapAdapter.point(building["outside"])}
		TianxuMaps._door(map, terrain, door, room, "arrival")
	else:
		map.interactables[door] = {"name": building["name"], "line": building["name"], "action": "read"}


static func _add_services(map: MapDef, terrain: Array[PackedStringArray], fixtures: Dictionary) -> void:
	var directory: Vector2i = FixedMapAdapter.point(fixtures["Town Directory"])
	var network: Vector2i = FixedMapAdapter.point(fixtures["Lantern Network"])
	var notice: Vector2i = FixedMapAdapter.point(fixtures["Notice Board"])
	var rift: Vector2i = FixedMapAdapter.point(fixtures["Rift Gate"])
	var addresses: Array[String] = []
	for location: Dictionary in map.locations.values():
		if not str(location["name"]).begins_with("House"):
			addresses.append(location["name"])
	TianxuDistricts.fixture(map, terrain, directory, "bamboo_signpost", map.display_name,
		"The paved streets connect the public halls and compounds. %s" % ", ".join(addresses))
	TianxuDistricts.fixture(map, terrain, network, "lantern_tower_lit", "Lantern Network",
		"The Lantern Network connects Tianxu’s settlements.", "network")
	TianxuDistricts.fixture(map, terrain, notice, "notice_board", "Notice Board",
		"The market’s public notices.", "notice")
	MapBuilder.set_tile(terrain, rift, "R")
