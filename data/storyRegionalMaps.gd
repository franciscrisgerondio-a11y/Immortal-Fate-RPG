class_name StoryRegionalMaps
extends RefCounted

const SITES: Dictionary = {
	1: {
		"id": "story_c02_registry", "town": "finger_city", "service": "Library", "name": "Refugee Registry",
		"mission": "the transfer office", "boss": "the magistrate’s hearing room", "theme": "library",
		"contacts": [["Ruan Qinghe", Vector2i(7, 13)], ["Deng An", Vector2i(12, 9)],
			["Xu Yunniang", Vector2i(21, 12)], ["Xie Canglan", Vector2i(24, 5)], ["Ruan Qinghe", Vector2i(7, 13)]],
		"records": [[Vector2i(20, 7), "Original Register", "The original rolls include Xu Yunniang and Xiaoman among the living."],
			[Vector2i(24, 12), "Copied Register", "The copy replaces living families with debt marks. Duan’s order names the same transfer route."]],
		"aftermath": ["Restored Ration Roll", "Names restored here have legal standing again. The original transfer lists point toward Cinderhold."],
		"resident": ["Relief Registrar", Vector2i(9, 8), "Families can collect rations under their own names again.", "notice_board_clerk"],
	},
	2: {
		"id": "story_c03_furnace", "town": "fire_city", "service": "Clinic", "name": "Furnace Convoy Yard",
		"mission": "the wagon checkpoint", "boss": "the furnace controls", "theme": "",
		"contacts": [["Ji Mengyi", Vector2i(9, 14)], ["Ruan Qinghe", Vector2i(13, 10)],
			["Xu Yunniang", Vector2i(22, 11)], ["Pei Shouyuan", Vector2i(22, 5)], ["Ji Mengyi", Vector2i(9, 14)]],
		"records": [[Vector2i(20, 7), "Lifespan Ledger", "The furnace paid for medicine with years taken from the workers."],
			[Vector2i(24, 12), "Clinic Receipts", "Ji has kept the original dose records and the lists of workers still in recovery."]],
		"aftermath": ["Cold Furnace", "The extraction controls are shut down. The clinic can name the medicine shortage and account for the water shipments."],
		"resident": ["Freed Furnace Worker", Vector2i(8, 7), "The clinic has space for us now. No one is being sent back to the furnace.", "miner"],
	},
	3: {
		"id": "story_c04_floodgate", "town": "water_city", "service": "Inn", "name": "Lakeside Relief Post",
		"mission": "the spillway gatehouse", "boss": "the lake control platform", "theme": "",
		"contacts": [["Ruan Qinghe", Vector2i(6, 13)], ["Deng An", Vector2i(11, 9)],
			["Ji Mengyi", Vector2i(23, 11)], ["Wen Qingshu", Vector2i(25, 6)], ["Ruan Qinghe", Vector2i(6, 13)]],
		"records": [[Vector2i(20, 7), "Evacuation Route", "The marked route keeps the lower homes connected to the relief post."],
			[Vector2i(24, 12), "Reserve Spillway Plan", "Opening the reserve spillway can spare the homes. The supplies stored below the old embankment will be lost."]],
		"aftermath": ["Spillway Log", "The homes were saved and the reserve store flooded. Relief stewards now supervise the gate."],
		"resident": ["Lower Terrace Resident", Vector2i(9, 8), "Deng marked the way out. We can go back to the lower terrace now.", "fisherman"],
	},
	4: {
		"id": "story_c05_fangspine", "town": "fist_city", "service": "Sparring Ring", "name": "Fangspine Refuge",
		"mission": "the white-stone crossing", "boss": "the barred refuge entrance", "theme": "",
		"biome": "maw_fangspine",
		"contacts": [["Ruan Qinghe", Vector2i(6, 14)], ["Ji Mengyi", Vector2i(11, 10)],
			["Nhalira", Vector2i(20, 12)], ["Lu Hongzhao", Vector2i(24, 4)], ["Nhalira", Vector2i(6, 14)]],
		"records": [[Vector2i(20, 7), "White-Stone Track Marks", "The tracks leave space between the watchers. The clan used this trail to move its wounded."],
			[Vector2i(24, 12), "Refuge Supply Record", "The neutral clans need grain and medicine. Trade would keep both sides supplied."]],
		"aftermath": ["Shared Supply Agreement", "Grain and medicines travel under witness now. Nhalira has supplied a copy of the missing casualty rolls."],
		"resident": ["Fangspine Envoy", Vector2i(9, 8), "The crossing is open to witnesses and relief wagons. We keep the same terms on both sides.", "thornbloom_stag"],
	},
	5: {
		"id": "story_c06_archive", "town": "finger_city", "service": "Pillar Hall", "name": "Whisper Archive",
		"mission": "the erasure chamber", "boss": "the witness circle", "theme": "library",
		"contacts": [["Deng An", Vector2i(9, 13)], ["Ruan Qinghe", Vector2i(12, 10)],
			["Ji Mengyi", Vector2i(23, 11)], ["Zhao Mingxu", Vector2i(24, 6)], ["Ruan Qinghe", Vector2i(9, 13)]],
		"records": [[Vector2i(20, 7), "Refused Waivers", "These witnesses refused to sign their names away. The archive removed their statements from the public copy."],
			[Vector2i(24, 12), "Companion Testimony", "The pages identify the relief offices that authorized the removals and the witnesses who can answer for them."]],
		"aftermath": ["Restored Witness Index", "The original names and statements are public. The chain of approval leads to the regent’s relief council."],
		"resident": ["Archive Clerk", Vector2i(9, 8), "The witness rolls and the original waivers now have their own public shelf.", "notice_board_clerk"],
	},
}
const STAGES: Array[String] = ["briefing", "expedition", "testimony", "challenge", "resolution"]
const ENTRY: Vector2i = Vector2i(7, 16)
const BARRIER: Vector2i = Vector2i(15, 9)
const AFTERMATH: Vector2i = Vector2i(10, 12)


static func realm_for(id: String) -> int:
	for realm: int in SITES:
		if SITES[realm]["id"] == id:
			return realm
	return -1


static func objective(profile: PlayerProfile) -> String:
	var plan: Dictionary = SITES[profile.realm]
	var place: String = TianxuWorld.settlements()[plan["town"]]["name"]
	var location: String = "%s near %s in %s" % [plan["name"], plan["service"], place]
	match ChapterProgress.completed_quests(profile):
		0: return "Visit %s." % location
		1: return "At %s, proceed to %s." % [plan["name"], plan["mission"]]
		2: return "Inspect both records at %s, then meet the witness." % plan["name"]
		3: return "Finish realm preparations, then confront %s at %s." % [ChapterStory.boss_name(profile.realm), plan["boss"]]
		4: return "Return to the relief contact at %s to resolve the chapter." % plan["name"]
	return ""


static func evidence_key(realm: int, index: int) -> String:
	return "%s_evidence_%d" % [ChapterProgress.chapter_id(realm), index]


static func records_read(profile: PlayerProfile, realm: int) -> bool:
	for index: int in SITES[realm]["records"].size():
		if not profile.campaign["story_flags"].get(evidence_key(realm, index), false):
			return false
	return true


static func build(realm: int, profile: PlayerProfile) -> MapDef:
	var plan: Dictionary = SITES[realm]
	var map: MapDef = MapDef.new()
	map.id = plan["id"]
	map.display_name = plan["name"]
	map.biome = plan.get("biome", str(plan["town"]).get_slice("_", 0))
	map.interior_theme = plan["theme"]
	map.fixed_geography = true
	var count: int = ChapterProgress.completed_quests(profile, realm)
	var grid: Array[PackedStringArray] = MapBuilder.blank(Vector2i(30, 18), ".")
	MapBuilder.outline_rect(grid, Rect2i(0, 0, 30, 18), "#")
	MapBuilder.fill_rect(grid, Rect2i(6, 8, 3, 9), ":")
	MapBuilder.fill_rect(grid, Rect2i(8, 8, 18, 3), ":")
	_paint_district(realm, map, grid, count >= 5)
	TianxuMaps._door(map, grid, ENTRY + Vector2i.DOWN, plan["town"], map.id + "_return")
	map.spawns["arrival"] = ENTRY
	# The mission actor is reached from the west. The records and boss lie beyond the checkpoint.
	if count < 2:
		TianxuDistricts.fixture(map, grid, BARRIER, "world_vault_fence", "Checkpoint", "The expedition must clear this checkpoint first.")
	if profile.realm == realm and count < STAGES.size():
		var contact: Array = plan["contacts"][count]
		var action: String = STAGES[count]
		var actor: Dictionary = TianxuMaps._npc("%s:%s" % [map.id, action], contact[0], contact[1], "story_contact")
		if action == "challenge":
			actor["asset_id"] = TianxuWorld.ECHO_ART[realm]
		actor["dialogue"] = [objective(profile)]
		map.npcs.append(actor)
	if count >= 2:
		var records: Array = plan["records"]
		for index: int in records.size():
			var record: Array = records[index]
			TianxuDistricts.fixture(map, grid, record[0], "scroll_pedestal", record[1], record[2], "story_evidence")
			map.interactables[record[0]]["realm"] = realm
			map.interactables[record[0]]["index"] = index
	if realm == 2 and count in [2, 3, 4]:
		var worker: Dictionary = TianxuMaps._npc(map.id + ":freed_worker", "Freed Furnace Worker", Vector2i(8, 7), "")
		worker["asset_id"] = "miner"
		worker["dialogue"] = ["The convoy restraints are off. Ji asked us to wait here while the clinic prepares beds."]
		map.npcs.append(worker)
	if realm == 5 and count >= 2:
		TianxuDistricts.fixture(map, grid, Vector2i(22, 14), "stone_stele", "Authentication Desk",
			"Bring three Dao Fragments from the material expedition to authenticate the recovered index.", "story_authenticate")
	if count >= 5:
		var aftermath: Array = plan["aftermath"]
		TianxuDistricts.fixture(map, grid, AFTERMATH, "notice_board", aftermath[0], aftermath[1])
		var resident: Array = plan["resident"]
		var ally: Dictionary = TianxuMaps._npc(map.id + ":resident", resident[0], resident[1], "")
		ally["dialogue"] = [resident[2]]
		ally["asset_id"] = resident[3]
		map.npcs.append(ally)
	map.rows = MapBuilder.to_rows(grid)
	return map


static func _paint_district(realm: int, map: MapDef, grid: Array[PackedStringArray], resolved: bool) -> void:
	# A narrow customs door joins the public side to the restricted side of each site.
	MapBuilder.fill_rect(grid, Rect2i(15, 1, 1, 16), "#")
	MapBuilder.set_tile(grid, BARRIER, ":")
	match realm:
		1:
			MapBuilder.fill_rect(grid, Rect2i(4, 4, 7, 2), ":")
			MapBuilder.fill_rect(grid, Rect2i(18, 3, 9, 4), ":")
			TianxuDistricts.fixture(map, grid, Vector2i(7, 4), "notice_board", "Claims Counter", "Refugee claims and transfer documents are kept here.")
			TianxuDistricts.fixture(map, grid, Vector2i(25, 4), "world_library_table")
		2:
			MapBuilder.fill_rect(grid, Rect2i(17, 2, 5, 3), "l" if not resolved else "g")
			MapBuilder.fill_rect(grid, Rect2i(26, 5, 3, 7), "l" if not resolved else "g")
			TianxuDistricts.fixture(map, grid, Vector2i(11, 6), "ore_vein")
			TianxuDistricts.fixture(map, grid, Vector2i(21, 5), "campfire_lit" if not resolved else "crate_open")
			TianxuDistricts.fixture(map, grid, Vector2i(19, 13), "crate_intact" if not resolved else "herbs")
		3:
			MapBuilder.fill_rect(grid, Rect2i(1, 3, 4, 10), "~" if not resolved else ".")
			MapBuilder.fill_rect(grid, Rect2i(26, 11, 3, 5), "~" if resolved else ":")
			MapBuilder.fill_rect(grid, Rect2i(17, 6, 3, 2), "~")
			MapBuilder.fill_rect(grid, Rect2i(17, 8, 3, 3), "=")
			TianxuDistricts.fixture(map, grid, Vector2i(26, 10), "crate_open" if resolved else "crate_intact")
			TianxuDistricts.fixture(map, grid, Vector2i(9, 5), "well_courtyard")
		4:
			MapBuilder.fill_rect(grid, Rect2i(2, 2, 6, 4), "F")
			MapBuilder.fill_rect(grid, Rect2i(18, 2, 5, 4), "#")
			MapBuilder.fill_rect(grid, Rect2i(22, 13, 6, 3), "F")
			TianxuDistricts.fixture(map, grid, Vector2i(5, 6), "campfire_lit")
			TianxuDistricts.fixture(map, grid, Vector2i(20, 11), "stone_stele", "White Stones", "The trail markers identify neutral refuge ground.")
			TianxuDistricts.fixture(map, grid, Vector2i(26, 13), "crate_open" if resolved else "crate_intact")
		5:
			MapBuilder.fill_rect(grid, Rect2i(3, 3, 9, 2), ":")
			MapBuilder.fill_rect(grid, Rect2i(18, 3, 9, 2), ":")
			MapBuilder.fill_rect(grid, Rect2i(18, 5, 9, 3), "g")
			TianxuDistricts.fixture(map, grid, Vector2i(4, 4), "world_library_table")
			TianxuDistricts.fixture(map, grid, Vector2i(8, 4), "scroll_pedestal")
			TianxuDistricts.fixture(map, grid, Vector2i(23, 7), "lantern_tower_lit" if resolved else "lantern_tower_unlit")
