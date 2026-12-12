class_name TianxuWorld
extends RefCounted

const GRID: Array[String] = ["wind", "thunder", "spear", "blade", "wood", "palm", "sword", "fist", "water", "earth", "finger", "fire"]
const BEAST_ART: Array[String] = [
	"galewing_hawk", "stormmane_qilin", "thornback_boar", "gashfang_wolf",
	"thornbloom_stag", "tidescale_serpent", "silverquill_crane", "ironhide_ape",
	"tidescale_serpent", "quarry_tortoise", "needlefang_scorpion", "emberhide_drake",
]
const DEPTH_LORD_ART: Array[String] = [
	"depth_ash_wolf_king", "depth_poison_root_hydra", "depth_crystal_lizard",
	"skarn", "depth_black_water_leviathan", "depth_bone_dragon", "orrun",
	"depth_void_fanged_horror", "depth_armored_beast_guard",
]
const ECHO_ART: Array[String] = [
	"echo_hollow_disciple", "echo_glass_elder", "echo_furnace_warden", "echo_drowned_sage",
	"echo_beast_slayer", "echo_silent_scribe", "echo_empty_sovereign", "echo_of_the_seed",
]
const DOMINION_AREA: int = 100
const BREACH_DAYS: int = 10950
# Retained for existing time and save callers. The visible deadline is the Great Breach.
const HARVEST_DAYS: int = BREACH_DAYS
const WARNING_DAYS: Array[int] = [3650, 1825, 365]
const SECLUSION_DAYS: Array[int] = [30, 90, 180, 365]
const MAW_SIZES: Array[int] = [20, 25, 30, 35, 40, 45, 55, 70, 100]
const MAW_NAMES: Array[String] = [
	"Ashgrass Fringe", "Hollowroot Marsh", "Glasshide Badlands", "Cinder Furnace",
	"Drowned Sky Lake", "Fangspine Ridge", "Whisper Archive", "Voidtooth Rift", "Ravak's Throne Maw",
]
const BEAST_PREFIXES: Array[String] = ["Ashgrass", "Hollowroot", "Glasshide", "Cinder", "Drowned", "Fangspine", "Whisper", "Voidtooth", "Throne"]
const DEPTH_LORD_NAMES: Array[String] = [
	"Ash Wolf King", "Poison Root Hydra", "Crystal Lizard", "Kharuz, the Furnace Colossus",
	"Black Water Leviathan", "Fangspine Trial Guardian", "Vezhar, Keeper of Borrowed Voices",
	"Void-Fanged Horror", "Ravak's Maw Guardian",
]
const DOMINIONS: Dictionary = {
	"blade": ["Crimson Moon Hall", "Redmoon Citadel", "Rustwater", "Ashen Forge", "Bell Hollow", TianxuCast.SCHOOLS["blade"][0], TianxuCast.SCHOOLS["blade"][2], "Gashfang wolf"],
	"spear": ["Azure Dragon Lodge", "Dragonrest", "Thornfield", "Lancewatch", "Mistcross", TianxuCast.SCHOOLS["spear"][0], TianxuCast.SCHOOLS["spear"][2], "Thornback boar"],
	"sword": ["Silent Star Pavilion", "Starcut", "Quietbrook", "Moonglass", "Sheathe", TianxuCast.SCHOOLS["sword"][0], TianxuCast.SCHOOLS["sword"][2], "Razorwing crane"],
	"fist": ["Titan Gate Temple", "Titangate", "Boulder Ford", "Ironrest", "Gravel End", TianxuCast.SCHOOLS["fist"][0], TianxuCast.SCHOOLS["fist"][2], "Stonehide ape"],
	"palm": ["Hollow Lotus Convent", "Lotusrise", "Pale Step", "Soft Rain", "Quiet Ferry", TianxuCast.SCHOOLS["palm"][0], TianxuCast.SCHOOLS["palm"][2], "Lotus serpent"],
	"finger": ["Needle Void Court", "Needlegate", "Sealwick", "Meridian Rest", "Pale Thread", TianxuCast.SCHOOLS["finger"][0], TianxuCast.SCHOOLS["finger"][2], "Needle spider"],
	"fire": ["Ember Throne Sect", "Cinderhold", "Kilnside", "Smokefold", "Embergrass", TianxuCast.SCHOOLS["fire"][0], TianxuCast.SCHOOLS["fire"][2], "Emberhide drake"],
	"water": ["Nine Springs Hall", "Springmere", "Frostpier", "Rippleford", "Deepwell", TianxuCast.SCHOOLS["water"][0], TianxuCast.SCHOOLS["water"][2], "Tidecoil eel"],
	"thunder": ["Heavenly Tribulation Peak", "Stormcrown", "Static Row", "Bolt Rest", "Copperfield", TianxuCast.SCHOOLS["thunder"][0], TianxuCast.SCHOOLS["thunder"][2], "Stormhorn ram"],
	"wind": ["Skyfall Gale Court", "Galehaven", "Driftwood", "Sandwhisper", "Kitefall", TianxuCast.SCHOOLS["wind"][0], TianxuCast.SCHOOLS["wind"][2], "Galetalon hawk"],
	"earth": ["Mountain Bastion Hall", "Stonehearth", "Quarry End", "Deepfurrow", "Cairnwatch", TianxuCast.SCHOOLS["earth"][0], TianxuCast.SCHOOLS["earth"][2], "Quakeback tortoise"],
	"wood": ["Ten Thousand Flowers Garden", "Bloomwell", "Thornhollow", "Sproutmere", "Petalrest", TianxuCast.SCHOOLS["wood"][0], TianxuCast.SCHOOLS["wood"][2], "Briarhorn stag"],
}
const ECHOES: Array[String] = [
	ChapterStory.CHAPTERS[0]["boss_name"],
	ChapterStory.CHAPTERS[1]["boss_name"],
	ChapterStory.CHAPTERS[2]["boss_name"],
	ChapterStory.CHAPTERS[3]["boss_name"],
	ChapterStory.CHAPTERS[4]["boss_name"],
	ChapterStory.CHAPTERS[5]["boss_name"],
	ChapterStory.CHAPTERS[6]["boss_name"],
	ChapterStory.CHAPTERS[7]["boss_name"],
]

const ALTARS: Array[String] = [
	"Foundation Terrace", "Crystal Pool", "Core Furnace", "Soul Lake",
	"Severing Peak", "Dao Library", "Void Rift", "Judgment Terrace",
]
const GATE_QUESTS: Array[String] = [
	"A Steady Base|The Pill Seller|Choose Your Path|Still Water",
	"Gather Four Treasures|Brew the Elixir|School Affinity|Crystal Pool",
	"Forge the Core|Relief Council|Core Furnace",
	"Gather an Aura|Choose the Soul|Council Audience|Soul Lake",
	"First Spirit Trial|Second Spirit Trial|Third Spirit Trial|Choose a Passive|Severing Peak",
	"Whisper Archive|Unaltered Records|Dao Library",
	"Relief Council Void Anchor|Void Refinement|Void Rift",
	"The Last Tribulation|Judgment Terrace",
]


static func settlements() -> Dictionary:
	var result: Dictionary = {}
	for school: String in GRID:
		var dominion: Array = DOMINIONS[school]
		for index: int in range(4):
			var id: String = school + ("_city" if index == 0 else "_village%d" % index)
			result[id] = {"name": dominion[index + 1], "school": school, "city": index == 0, "index": index}
	return result


static func trip_cost(from: Dictionary, destination: Dictionary, network: bool) -> int:
	if network and bool(from["city"]) and bool(destination["city"]):
		return 1
	var first: int = GRID.find(from["school"])
	var second: int = GRID.find(destination["school"])
	return maxi(1, absi(first % 4 - second % 4) + absi(floori(first / 4.0) - floori(second / 4.0)))


static func hardliners(mentor_school: String) -> Array[String]:
	if mentor_school == "thunder":
		return [TianxuCast.mentor_name("blade"), TianxuCast.mentor_name("finger")]
	if mentor_school == "finger":
		return [TianxuCast.mentor_name("thunder"), TianxuCast.mentor_name("fire")]
	return [TianxuCast.mentor_name("thunder"), TianxuCast.mentor_name("finger")]


# Compatibility readers use the same authored content as playable scenes.
static func prologue(profile: PlayerProfile) -> Array[String]:
	var paragraphs: Array[String] = _scene_text("prologue", profile)
	paragraphs.append_array(_scene_text("prologue_aftermath", profile))
	return paragraphs


static func prologue_conversation(profile: PlayerProfile) -> Array[String]:
	return prologue(profile)


static func realm_story(realm: int, _profile: PlayerProfile) -> String:
	var chapter: Dictionary = ChapterStory.chapter(clampi(realm, 0, 8))
	return str(chapter["title"]) + "\n" + str(chapter["summary"])


static func second_truth(profile: PlayerProfile) -> String:
	# Old callers must never replay the retired origin revelation.
	return realm_story(7, profile)


static func _scene_text(id: String, profile: PlayerProfile) -> Array[String]:
	var paragraphs: Array[String] = []
	var tokens: Dictionary = {
		"{player}": profile.given_name, "{mentor}": TianxuCast.mentor_name(profile.main_school),
		"{instructor}": TianxuCast.instructor_name(profile.main_school),
		"{sect}": DOMINIONS[profile.main_school][0], "{school}": profile.main_school.capitalize(),
	}
	var matcher: RegEx = RegEx.new()
	matcher.compile("\\{(?:player|mentor|instructor|sect|school)\\}")
	for line: Dictionary in ChapterStory.scene(id):
		var value: String = str(line["text"])
		var matches: Array[RegExMatch] = matcher.search_all(value)
		for index: int in range(matches.size() - 1, -1, -1):
			var found: RegExMatch = matches[index]
			value = value.substr(0, found.get_start()) + str(tokens[found.get_string()]) + value.substr(found.get_end())
		paragraphs.append(value)
	return paragraphs


static func _armored(zone: int, school: String, lord := false) -> bool:
	return zone == 7 and (lord or school in ["earth", "fist"])


static func beast_name(zone: int, clan: int) -> String:
	var prefix := "Armored " if _armored(zone, GRID[clan]) else ""
	return "%s%s %s" % [prefix, BEAST_PREFIXES[zone], DOMINIONS[GRID[clan]][7]]


static func hunt_enemy(zone: int, depth: int, roll: int, roaming: bool = false) -> EnemyGenome:
	var enemy: EnemyGenome = EnemyGenome.new()
	var clan := (zone * 3 + depth + roll) % GRID.size()
	var school: String = GRID[clan]
	enemy.main_school = school
	enemy.schools = [school]
	enemy.realm = zone
	enemy.stage = 0 if depth <= 3 else (1 if depth <= 7 else 2)
	enemy.deck = RealmPreview.make_deck(school, zone)
	enemy.display_name = beast_name(zone, clan)
	enemy.id = "maw_%d_%d_%s" % [zone + 1, depth, school]
	enemy.evolved = true
	enemy.is_boss = depth == 10 and not roaming
	enemy.armored = _armored(zone, school, enemy.is_boss)
	enemy.asset_id = BEAST_ART[clan]
	if enemy.is_boss:
		enemy.asset_id = DEPTH_LORD_ART[zone]
		enemy.display_name = DEPTH_LORD_NAMES[zone]
	return enemy


static func ascension_map(index: int) -> MapDef:
	var result: MapDef = MapDef.new()
	result.id = "ascension_%d" % (index + 2)
	result.display_name = ALTARS[index]
	var size: Vector2i = Vector2i(15, 7)
	var grid: Array[PackedStringArray] = MapBuilder.blank(size, ".")
	MapBuilder.outline_rect(grid, Rect2i(Vector2i.ZERO, size), "#")
	for x: int in range(2 + index % 3, 13, 3):
		MapBuilder.set_tile(grid, Vector2i(x, 1), "~")
		MapBuilder.set_tile(grid, Vector2i(14 - x, 5), "~")
	MapBuilder.set_tile(grid, Vector2i(7 + index % 2, 2 + floori(index / 2.0) % 2), "B")
	result.rows = MapBuilder.to_rows(grid)
	result.spawns = {"entry": Vector2i(7, 5)}
	return result


static func echo(profile: PlayerProfile) -> EnemyGenome:
	var target: int = profile.realm + 1
	var enemy: EnemyGenome = RealmPreview.guardian(target)
	enemy.display_name = ECHOES[profile.realm]
	enemy.asset_id = ECHO_ART[profile.realm]
	if target == 8:
		enemy.main_school = profile.main_school
		enemy.schools = [profile.main_school]
		enemy.deck = RealmPreview.make_deck(profile.main_school, target)
	return enemy


static func final_enemy(path: String, phase: int = 1) -> EnemyGenome:
	var ending: String = path.to_lower()
	if ending not in ["defy", "bind", "obey"]:
		ending = "defy"
	var enemy: EnemyGenome = hunt_enemy(8, 10, 2 if phase == 2 else 0)
	enemy.id = "final_ravak_" + ending + ("_phase_2" if phase == 2 else "")
	enemy.display_name = ChapterStory.boss_name(8)
	enemy.asset_id = "ravak"
	if phase == 2:
		enemy.starting_hp_fraction = 0.60
	return enemy
