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
	"skarn", "depth_black_water_leviathan", "queen_vell", "orrun",
	"depth_void_fanged_horror", "depth_armored_beast_guard",
]
const ECHO_ART: Array[String] = [
	"echo_hollow_disciple", "echo_glass_elder", "echo_furnace_warden", "echo_drowned_sage",
	"echo_beast_slayer", "echo_silent_scribe", "echo_empty_sovereign", "echo_of_the_seed",
]
const DOMINION_AREA: int = 100
const HARVEST_DAYS: int = 10950
const WARNING_DAYS: Array[int] = [3650, 1825, 365]
const SECLUSION_DAYS: Array[int] = [30, 90, 180, 365]
const MAW_SIZES: Array[int] = [20, 25, 30, 35, 40, 45, 55, 70, 100]
const MAW_NAMES: Array[String] = [
	"Ashgrass Fringe", "Hollowroot Marsh", "Glasshide Badlands", "Cinder Furnace",
	"Drowned Sky Lake", "Fangspine Ridge", "Whisper Archive", "Voidtooth Rift", "Ravak's Throne Maw",
]
const DOMINIONS: Dictionary = {
	"blade": ["Crimson Moon Hall", "Redmoon Citadel", "Rustwater", "Ashen Forge", "Bell Hollow", "Gu Han", "Hu Kang", "Gashfang wolf"],
	"spear": ["Azure Dragon Lodge", "Dragonrest", "Thornfield", "Lancewatch", "Mistcross", "Long Wei", "Wen Rui", "Thornback boar"],
	"sword": ["Silent Star Pavilion", "Starcut", "Quietbrook", "Moonglass", "Sheathe", "Lin Yue", "Qiu Lan", "Starfang lynx"],
	"fist": ["Titan Gate Temple", "Titangate", "Boulder Ford", "Ironrest", "Gravel End", "Shi Gang", "Brother Tie", "Stoneknuckle ape"],
	"palm": ["Hollow Lotus Convent", "Lotusrise", "Pale Step", "Soft Rain", "Quiet Ferry", "Yun Shu", "Sister Bai", "Lotusback turtle"],
	"finger": ["Needle Void Court", "Needlegate", "Sealwick", "Meridian Rest", "Pale Thread", "Mo Zhen", "Yin Jie", "Needlewing mantis"],
	"fire": ["Ember Throne Sect", "Cinderhold", "Kilnside", "Smokefold", "Embergrass", "Chi Yan", "Hong Lian", "Emberhide drake"],
	"water": ["Nine Springs Hall", "Springmere", "Frostpier", "Rippleford", "Deepwell", "Shui Lan", "Lan Xi", "Frostscale serpent"],
	"thunder": ["Heavenly Tribulation Peak", "Stormcrown", "Static Row", "Bolt Rest", "Copperfield", "Lei Ao", "Zhao Dian", "Thunderhorn stag"],
	"wind": ["Skyfall Gale Court", "Galehaven", "Driftwood", "Sandwhisper", "Kitefall", "Feng Xiao", "Xiao Yu", "Galecrest hawk"],
	"earth": ["Mountain Bastion Hall", "Stonehearth", "Quarry End", "Deepfurrow", "Cairnwatch", "Tu Hou", "Old Shan", "Cairnback ox"],
	"wood": ["Ten Thousand Flowers Garden", "Bloomwell", "Thornhollow", "Sproutmere", "Petalrest", "Mu Qing", "Gardener Lu", "Thornbloom spider"],
}
const ECHOES: Array[String] = [
	"Echo of the Hollow Disciple", "Echo of the Glass Elder", "Echo of the Furnace Warden",
	"Echo of the Drowned Sage", "Echo of the Beast Slayer", "Echo of the Silent Scribe",
	"Echo of the Empty Sovereign", "Echo of the Seed",
]
const ALTARS: Array[String] = [
	"Foundation Terrace", "Crystal Pool", "Core Furnace", "Soul Lake",
	"Severing Peak", "Dao Library", "Void Rift", "Harvest Terrace",
]
const GATE_QUESTS: Array[String] = [
	"A Steady Base|The Pill Seller|Choose Your Path|Still Water",
	"Gather Four Treasures|Brew the Elixir|School Affinity|Crystal Pool",
	"Forge the Core|Acting Head|Core Furnace",
	"Gather an Aura|Choose the Soul|The Lantern Council|Soul Lake",
	"First Spirit Trial|Second Spirit Trial|Third Spirit Trial|Choose a Passive|Severing Peak",
	"Whisper Archive|Silent Scribe|Dao Library",
	"The Mentor's Relic|Void Refinement|Void Rift",
	"The Last Tribulation|Harvest Terrace",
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
		return ["Gu Han", "Mo Zhen"]
	if mentor_school == "finger":
		return ["Lei Ao", "Chi Yan"]
	return ["Lei Ao", "Mo Zhen"]


static func prologue(profile: PlayerProfile) -> Array[String]:
	var mentor: String = DOMINIONS[profile.main_school][5]
	return [
		"On your eighteenth birthday, %s meets you beside the Rift Gate and places your first card in your hand." % mentor,
		"Ravak made you from his own Mortal Heart. The truth wakes the Harvest Bell. You have thirty years before it rings.",
		"You were made, child. But I raised you, and no one made that part.",
		"A beast tide breaks through the gate. %s holds the line through the night and dies at dawn. Eleven Lanterns remain." % mentor,
	]


static func prologue_conversation(profile: PlayerProfile) -> Array[String]:
	var lines: Array[String] = prologue(profile)
	lines[0] = "Happy eighteenth birthday, %s. Take this card. Before you go, there is something you need to know." % profile.given_name
	return lines


static func realm_story(realm: int, profile: PlayerProfile) -> String:
	match realm:
		1:
			return "Borrowed Years\nThe elders offer you a place as a visiting disciple. %s and %s watch the Seed from a distance." % hardliners(profile.main_school)
		2: return "Borrowed Years\nThe Glass Elder's Echo fades. The other schools are beginning to judge you by your actions."
		3: return "The Acting Head\nYour school votes you acting head. Skarn the Cinder Colossus threatens the eastern villages. Even his beasts hesitate at your Heartmark."
		4: return "The Acting Head\nThe Lantern Council summons you. You must keep growing, they say. The Divine Powers of your school awaken."
		5: return "Void and Voice\nRavak speaks through the Mark. He offers peace if you walk into the Maw. Your Mark answers the beasts at the spirit trials."
		6: return "Void and Voice\nThe Silent Scribe's records reveal Ravak's origin. He was a mortal beast tamer who cut out his own heart."
		7: return second_truth(profile)
		8: return "The Harvest\nThe Echo of the Seed falls. You take your mentor's seat as the twelfth Lantern. Choose Defy, Bind, or Obey before reaching the Half Step."
	return ""


static func second_truth(profile: PlayerProfile) -> String:
	var mentor: String = DOMINIONS[profile.main_school][5]
	return "The Second Truth\n%s spent eighteen years building a second heart around the first. The last of your mentor's strength went into this Lantern Core. If it holds, the heart will choose you.\n“Choose for yourself. That is the one thing he cannot make.”" % mentor


static func hunt_enemy(zone: int, depth: int, roll: int) -> EnemyGenome:
	var enemy: EnemyGenome = EnemyGenome.new()
	var school: String = GRID[(zone * 3 + depth + roll) % GRID.size()]
	enemy.main_school = school
	enemy.schools = [school]
	enemy.realm = zone
	enemy.stage = 0 if depth <= 3 else (1 if depth <= 7 else 2)
	enemy.deck = RealmPreview.make_deck(school, zone)
	enemy.display_name = DOMINIONS[school][7]
	enemy.id = "maw_%d_%d_%s" % [zone + 1, depth, school]
	enemy.evolved = true
	enemy.is_boss = depth == 10
	enemy.asset_id = BEAST_ART[(zone * 3 + depth + roll) % BEAST_ART.size()]
	if depth == 10:
		enemy.asset_id = DEPTH_LORD_ART[zone]
		var generals: Dictionary = {3: "Skarn the Cinder Colossus", 5: "Queen Vell of the Fangspine", 6: "Orrun the Archivist", 8: "Ravak's Maw Guardian"}
		enemy.display_name = str(generals.get(zone, enemy.display_name + " Depth Lord"))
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
		if profile.appearance == 1:
			enemy.asset_id = "echo_of_the_seed_female"
		enemy.main_school = profile.main_school
		enemy.schools = [profile.main_school]
		enemy.deck = RealmPreview.make_deck(profile.main_school, target)
	return enemy
