class_name BattleBackdrops
extends RefCounted

const ARENA: String = "BB03-10"
const TRIBULATION: String = "BB10-04"
const HARVEST_GATE: String = "BB10-08"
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
	var echo: int = TianxuWorld.ECHOES.find(enemy.display_name)
	if echo >= 0:
		return ALTARS[echo]
	if enemy.id.begins_with("maw_"):
		return for_maw(enemy.id.get_slice("_", 1).to_int() - 1)
	return TRIBULATION
