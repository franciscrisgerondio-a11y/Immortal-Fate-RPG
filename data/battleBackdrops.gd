class_name BattleBackdrops
extends RefCounted

const ARENA: String = "BB03-10"
const TRIBULATION: String = "BB10-04"
const FINAL_GATE: String = "BB10-08"
const HARVEST_GATE: String = FINAL_GATE # Compatibility key; never a displayed location name.
const SETTLEMENT: String = "BB01-01"
const WILDS: String = "BB02-01"
const TRAINING: String = "BB03-02"
const DOMINION_WILDS: Dictionary = {
	"blade": "BB10-01", "spear": "BB02-01", "sword": "BB02-10",
	"fist": "BB08-08", "palm": "BB02-07", "finger": "BB07-07",
	"fire": "BB06-02", "water": "BB02-04", "thunder": "BB10-04",
	"wind": "BB09-05", "earth": "BB09-03", "wood": "BB08-06",
}
const MAW: Array[String] = [
	"BB06-04", "BB08-07", "BB09-03", "BB06-02", "BB08-02",
	"BB08-08", "BB07-03", "BB10-08", "BB06-10",
]
const ALTARS: Array[String] = [
	"BB04-02", "BB04-06", "BB06-09", "BB04-05",
	"BB10-04", "BB03-03", "BB10-08", "BB04-08",
]

# Campaign fights take place where the witnesses sent the player. Exhibition
# Echo trials retain the realm altar backgrounds.
const EXPEDITIONS: Array[String] = [
	"BB01-03", "BB01-09", "BB06-02", "BB01-08", "BB08-08",
	"BB07-03", "BB02-08", "BB05-07", "BB06-07",
]
const CONFRONTATIONS: Array[String] = [
	"BB05-03", "BB01-09", "BB06-09", "BB04-05", "BB08-08",
	"BB07-07", "BB05-06", "BB07-06",
]

# Normalized source coordinates. The x value leaves room at both sides of
# narrow floors. The y value is a line on the painted near ground.
const DEFAULT_GROUND: Vector2 = Vector2(0.068, 0.74)
const GROUND_OVERRIDES: Dictionary[String, Vector2] = {
	"BB01-04": Vector2(0.09, 0.75),
	"BB01-06": Vector2(0.09, 0.75),
	"BB01-08": Vector2(0.09, 0.75),
	"BB02-04": Vector2(0.09, 0.75),
	"BB02-06": Vector2(0.116, 0.75),
	"BB03-05": Vector2(0.085, 0.75),
	"BB03-08": Vector2(0.10, 0.74),
	"BB03-10": Vector2(0.11, 0.73),
	"BB04-03": Vector2(0.09, 0.73),
	"BB04-04": Vector2(0.12, 0.74),
	"BB04-05": Vector2(0.09, 0.75),
	"BB04-06": Vector2(0.10, 0.74),
	"BB04-08": Vector2(0.095, 0.73),
	"BB04-10": Vector2(0.10, 0.73),
	"BB05-03": Vector2(0.13, 0.75),
	"BB05-05": Vector2(0.09, 0.73),
	"BB05-10": Vector2(0.085, 0.75),
	"BB06-02": Vector2(0.12, 0.73),
	"BB06-03": Vector2(0.11, 0.73),
	"BB06-06": Vector2(0.10, 0.73),
	"BB06-07": Vector2(0.105, 0.74),
	"BB06-10": Vector2(0.09, 0.73),
	"BB07-04": Vector2(0.09, 0.75),
	"BB07-05": Vector2(0.10, 0.74),
	"BB07-10": Vector2(0.105, 0.74),
	"BB08-02": Vector2(0.115, 0.74),
	"BB08-03": Vector2(0.10, 0.73),
	"BB08-09": Vector2(0.10, 0.73),
	"BB08-10": Vector2(0.105, 0.73),
	"BB09-02": Vector2(0.09, 0.745),
	"BB09-06": Vector2(0.11, 0.75),
	"BB09-07": Vector2(0.135, 0.74),
	"BB09-08": Vector2(0.09, 0.75),
	"BB10-04": Vector2(0.10, 0.73),
	"BB10-05": Vector2(0.095, 0.74),
	"BB10-08": Vector2(0.12, 0.74),
	"BB10-09": Vector2(0.14, 0.74),
	"BB10-10": Vector2(0.10, 0.74),
}


static func ground_placement(id: String) -> Vector2:
	return GROUND_OVERRIDES.get(id, DEFAULT_GROUND)


static func for_map(map: MapDef, tile: Vector2i) -> String:
	if map == null:
		return WILDS
	if map.biome == "maw":
		return for_maw(map.id.get_slice("_", 1).to_int())
	match map.id:
		"hamlet", "market": return SETTLEMENT
		"inn": return "BB01-02"
		"sect_hall": return TRAINING
		"tribulation_hall": return TRIBULATION
		TianxuMaps.WORLD_ID:
			var school: String = TianxuMaps.dominion_at(map.world_origin + tile)
			return DOMINION_WILDS.get(school, WILDS)
	if map.id.begins_with("pass_"):
		return "BB02-06"
	if map.id.ends_with("_city") or map.id.contains("_village"):
		return SETTLEMENT
	return DOMINION_WILDS.get(map.biome, WILDS)


static func for_maw(zone: int) -> String:
	return MAW[zone] if zone >= 0 and zone < MAW.size() else WILDS


static func for_boss(enemy: EnemyGenome) -> String:
	if enemy.id.begins_with("final_ravak_"):
		return FINAL_GATE
	if enemy.id.begins_with("tribulation_"):
		var chapter_index: int = enemy.id.get_slice("_", 1).to_int() - 1
		if chapter_index >= 0 and chapter_index < ALTARS.size():
			return ALTARS[chapter_index]
	if enemy.id == "foundation_tribulation_boss":
		return ALTARS[0]
	if enemy.id.begins_with("maw_"):
		return for_maw(enemy.id.get_slice("_", 1).to_int() - 1)
	return TRIBULATION
