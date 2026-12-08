class_name OverworldArt
extends RefCounted

const CELL_CONTACT: Vector2 = Vector2(0.5, 0.9375)

# Crop out sheet bleed, then align the source ground contact to the map cell.
# Each row holds source crop, source contact, nominal world width and contact shadow width.
const PROFILES: Dictionary = {
	"facade_clinic": [Rect2i(14, 4, 68, 67), Vector2i(48, 71), 64, 0],
	"facade_hall": [Rect2i(5, 4, 86, 77), Vector2i(48, 81), 80, 0],
	"facade_house": [Rect2i(9, 4, 81, 64), Vector2i(49, 68), 48, 0],
	"facade_inn": [Rect2i(12, 4, 72, 68), Vector2i(48, 72), 80, 0],
	"building_alchemy_shop": [Rect2i(8, 12, 240, 236), Vector2i(128, 248), 58, 38],
	"building_blade": [Rect2i(8, 122, 240, 126), Vector2i(128, 248), 66, 44],
	"building_clinic": [Rect2i(8, 12, 240, 236), Vector2i(128, 248), 64, 42],
	"building_earth": [Rect2i(8, 128, 240, 120), Vector2i(128, 248), 64, 42],
	"building_finger": [Rect2i(8, 16, 240, 232), Vector2i(128, 248), 47, 34],
	"building_fire": [Rect2i(8, 34, 240, 214), Vector2i(128, 248), 65, 45],
	"building_fist": [Rect2i(8, 132, 240, 116), Vector2i(128, 248), 62, 43],
	"inn": [Rect2i(8, 20, 240, 228), Vector2i(128, 248), 64, 44],
	"building_lantern_shrine": [Rect2i(32, 8, 190, 240), Vector2i(127, 248), 31, 24],
	"building_palm": [Rect2i(8, 34, 240, 214), Vector2i(128, 248), 59, 39],
	"building_spear": [Rect2i(8, 156, 240, 92), Vector2i(128, 248), 63, 44],
	"building_sword": [Rect2i(8, 110, 240, 138), Vector2i(128, 248), 65, 43],
	"building_thunder": [Rect2i(8, 110, 240, 138), Vector2i(128, 248), 65, 44],
	"building_water": [Rect2i(8, 30, 240, 218), Vector2i(128, 248), 63, 42],
	"building_wind": [Rect2i(8, 120, 240, 128), Vector2i(128, 248), 63, 43],
	"building_wood": [Rect2i(8, 120, 240, 128), Vector2i(128, 248), 64, 41],
	"building_academy": [Rect2i(8, 68, 240, 180), Vector2i(128, 248), 58, 38],
	"city_gate": [Rect2i(8, 72, 240, 176), Vector2i(128, 248), 44, 34],
	"paifang_frontal": [Rect2i(9, 4, 78, 65), Vector2i(48, 69), 44, 8],
	"tree_pine": [Rect2i(16, 8, 158, 176), Vector2i(95, 184), 23, 12],
	"tree_blossom": [Rect2i(8, 28, 176, 156), Vector2i(96, 184), 25, 12],
	"bamboo_clump": [Rect2i(20, 8, 150, 176), Vector2i(95, 184), 18, 12],
	"market_stall": [Rect2i(8, 86, 240, 162), Vector2i(128, 248), 26, 20],
	"well_courtyard": [Rect2i(22, 8, 148, 176), Vector2i(96, 184), 24, 17],
	"stone_stele": [Rect2i(26, 8, 76, 112), Vector2i(64, 120), 17, 13],
	"lantern_tower_lit": [Rect2i(16, 8, 62, 112), Vector2i(47, 120), 19, 12],
	"lantern_tower_unlit": [Rect2i(16, 8, 62, 112), Vector2i(47, 120), 19, 12],
	"rift_gate_glowing": [Rect2i(16, 8, 94, 112), Vector2i(63, 120), 31, 24],
	"chest_closed": [Rect2i(8, 21, 48, 39), Vector2i(32, 60), 17, 12],
	"chest_open": [Rect2i(8, 4, 48, 56), Vector2i(32, 60), 17, 12],
	"herbs": [Rect2i(6, 4, 51, 56), Vector2i(31, 60), 12, 7],
	"altar": [Rect2i(4, 14, 88, 78), Vector2i(48, 92), 26, 20],
	"ore_vein": [Rect2i(4, 22, 56, 38), Vector2i(32, 60), 17, 12],
	"notice_board": [Rect2i(4, 10, 88, 82), Vector2i(48, 92), 26, 19],
	"scroll_pedestal": [Rect2i(4, 12, 88, 80), Vector2i(48, 92), 14, 10],
	"healing_spring": [Rect2i(8, 22, 112, 98), Vector2i(64, 120), 30, 23],
	"campfire_lit": [Rect2i(5, 4, 53, 56), Vector2i(31, 60), 16, 11],
	"bamboo_signpost": [Rect2i(4, 21, 56, 71), Vector2i(32, 92), 15, 8],
	"building_smithy": [Rect2i(0, 0, 152, 120), Vector2i(76, 120), 74, 38],
	"crate_intact": [Rect2i(0, 0, 47, 51), Vector2i(23, 51), 15, 9],
	"boulder": [Rect2i(0, 0, 56, 41), Vector2i(28, 41), 22, 13],
	"bush": [Rect2i(0, 0, 56, 36), Vector2i(28, 36), 17, 7],
	"crystal_cluster": [Rect2i(0, 0, 53, 56), Vector2i(26, 56), 19, 9],
	"dead_tree": [Rect2i(0, 0, 55, 52), Vector2i(27, 52), 22, 9],
	"fern": [Rect2i(0, 0, 56, 38), Vector2i(28, 38), 15, 0],
	"flower_bush": [Rect2i(0, 0, 56, 41), Vector2i(28, 41), 17, 6],
	"grass_clump": [Rect2i(0, 0, 55, 50), Vector2i(27, 50), 12, 0],
	"lightning_stone": [Rect2i(0, 0, 56, 54), Vector2i(28, 54), 17, 9],
	"lotus": [Rect2i(0, 0, 56, 39), Vector2i(28, 39), 14, 0],
	"mountain_stone": [Rect2i(0, 0, 56, 45), Vector2i(28, 45), 22, 11],
	"reeds": [Rect2i(0, 0, 55, 56), Vector2i(27, 56), 13, 0],
	"wind_spirit": [Rect2i(0, 0, 35, 54), Vector2i(17, 54), 15, 0],
}


static func facade_footprint(asset: String, door: Vector2i, lot: Rect2i) -> Rect2i:
	var crop: Rect2i = PROFILES[asset][0]
	var width: float = minf(lot.size.x, float(crop.size.x) / Config.TILE_SIZE)
	var height: float = width * crop.size.y / crop.size.x
	var half_width: int = floori(width * 0.42)
	# Roofs can overhang the yard. The lower façade defines the solid body.
	var depth: int = maxi(1, floori(height * 0.5))
	return Rect2i(door - Vector2i(half_width, depth), Vector2i(half_width * 2 + 1, depth)).intersection(lot)


static func room_theme(room: String) -> String:
	if room in ["Alchemist", "Alchemy House"]:
		return "alchemy"
	if room == "Clinic":
		return "clinic"
	if room == "Library":
		return "library"
	if "Hall" in room or room in ["Breakthrough Altar", "Sparring Ring"]:
		return "school"
	if "Shop" in room or "Market" in room or room == "Restaurant":
		return "market"
	return "home"
