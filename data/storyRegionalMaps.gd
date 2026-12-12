class_name StoryRegionalMaps
extends RefCounted

const SITES: Dictionary = {
	1: {
		"id": "story_c02_registry", "town": "finger_city", "service": "Library", "name": "Refugee Registry",
		"mission": "the transfer office", "boss": "the magistrate’s hearing room", "theme": "library",
		"contacts": [["Ruan Qinghe", Vector2i(7, 13)], ["Deng An", Vector2i(12, 9)],
			["Xu Yunniang", Vector2i(21, 12)], ["Xie Canglan", Vector2i(24, 5)], ["Ruan Qinghe", Vector2i(7, 13)]],
		"records": [[Vector2i(20, 7), "Original Register", "The east ward was safe when the mentor checked it at noon. Xu Yunniang and Xiaoman are on the cart list. Neither owes a debt."],
			[Vector2i(24, 12), "Copied Register", "Someone changed the report after the mentor’s funeral. One page lists Xu’s husband as dead. A later page says he was sent to Cinderhold."]],
		"aftermath": ["Restored Ration Roll", "Names can be restored to the food list for free at the first bell. The corrected roll records the transfer of Xu’s husband to the Cinderhold convoy yard."],
		"resident": ["Relief Registrar", Vector2i(9, 8), "If they turned you away, come to my window. Use your own name.", "notice_board_clerk"],
	},
	2: {
		"id": "story_c03_furnace", "town": "fire_city", "service": "Clinic", "name": "Furnace Convoy Yard",
		"mission": "the wagon checkpoint", "boss": "the furnace controls", "theme": "",
		"contacts": [["Ji Mengyi", Vector2i(9, 14)], ["Ruan Qinghe", Vector2i(13, 10)],
			["Xu Yunniang", Vector2i(22, 11)], ["Pei Shouyuan", Vector2i(22, 5)], ["Ji Mengyi", Vector2i(9, 14)]],
		"records": [[Vector2i(20, 7), "Lifespan Ledger", "One column lists the years taken from each worker. The next shows how many doses those years made. When a worker ran out, the clerk sent for another."],
			[Vector2i(24, 12), "Clinic Receipts", "Ji Mengyi signed for the medicine. The wagon receipt says the water that cooled the furnace came from the gates below Springmere."]],
		"aftermath": ["Cold Furnace", "The extraction wards are closed. Remaining doses are at the clinic, with the lot number and patient recorded for each one."],
		"resident": ["Freed Furnace Worker", Vector2i(8, 7), "The clinic sent me back for my coat. I stood outside a while before I believed I could go in and leave again.", "miner"],
	},
	3: {
		"id": "story_c04_floodgate", "town": "water_city", "service": "Inn", "name": "Lakeside Relief Post",
		"mission": "the spillway gatehouse", "boss": "the lake control platform", "theme": "",
		"contacts": [["Ruan Qinghe", Vector2i(6, 13)], ["Deng An", Vector2i(11, 9)],
			["Ji Mengyi", Vector2i(23, 11)], ["Wen Qingshu", Vector2i(25, 6)], ["Ruan Qinghe", Vector2i(6, 13)]],
		"records": [[Vector2i(20, 7), "Evacuation Route", "From the lower bells, follow the towpath to the relief boats. The fortress map leaves this road blank."],
			[Vector2i(24, 12), "Reserve Spillway Plan", "The old channel leads water out of the streets and into a low basin. A note in red shows that the regent’s grain stores sit in that very basin."]],
		"aftermath": ["Spillway Log", "The homes were saved and the reserve store flooded. Relief stewards now supervise the gate."],
		"resident": ["Lower Terrace Resident", Vector2i(9, 8), "Deng marked the way out. We can go back to the lower terrace now.", "fisherman"],
	},
	4: {
		"id": "story_c05_fangspine", "town": "fist_city", "service": "Sparring Ring", "name": "Fangspine Refuge",
		"mission": "the white-stone crossing", "boss": "the barred refuge entrance", "theme": "",
		"biome": "maw_fangspine",
		"contacts": [["Ruan Qinghe", Vector2i(6, 14)], ["Ji Mengyi", Vector2i(11, 10)],
			["Nhalira", Vector2i(20, 12)], ["Lu Hongzhao", Vector2i(24, 4)], ["Nhalira", Vector2i(6, 14)]],
		"records": [[Vector2i(20, 7), "White-Stone Track Marks", "Hoofprints lead from the burned shelters toward the human gates. Drag marks cut across them and end at the refuge."],
			[Vector2i(24, 12), "Refuge Supply Record", "Two carts of grain set aside for Springmere. Clean cloth, fever bark, and lamp oil requested in return."]],
		"aftermath": ["Shared Supply Agreement", "Grain and medicines travel under witness now. Nhalira has supplied a copy of the missing casualty rolls."],
		"resident": ["Fangspine Envoy", Vector2i(9, 8), "The crossing is open to witnesses and relief wagons. We keep the same terms on both sides.", "thornbloom_stag"],
	},
	5: {
		"id": "story_c06_archive", "town": "finger_city", "service": "Pillar Hall", "name": "Whisper Archive",
		"mission": "the erasure chamber", "boss": "the witness circle", "theme": "library",
		"contacts": [["Deng An", Vector2i(9, 13)], ["Ruan Qinghe", Vector2i(12, 10)],
			["Ji Mengyi", Vector2i(23, 11)], ["Zhao Mingxu", Vector2i(24, 6)], ["Ruan Qinghe", Vector2i(9, 13)]],
		"records": [[Vector2i(20, 7), "Refused Waivers", "The original forms have thumbprints beside “I do not agree.” In the public book, those same people are listed as having dropped their complaints."],
			[Vector2i(24, 12), "Companion Testimony", "The file holds the furnace receipts and the names from Fangspine. A note in the margin says to send any complaints to Yan Shouque’s office."]],
		"aftermath": ["Restored Witness Index", "The original names and statements are public. The chain of approval leads to the regent’s relief council."],
		"resident": ["Archive Clerk", Vector2i(9, 8), "The witness rolls and the original waivers now have their own public shelf.", "notice_board_clerk"],
	},
	6: {
		"id": "story_c07_council", "town": "", "service": "General Shop", "name": "Relief Council",
		"mission": "the supply road checkpoint", "boss": "the public hearing pavilion", "theme": "",
		"contacts": [["Ruan Qinghe", Vector2i(8, 14)], ["Deng An", Vector2i(12, 10)],
			["Ruan Qinghe", Vector2i(23, 11)], ["Yan Shouque", Vector2i(23, 5)], ["Deng An", Vector2i(8, 14)]],
		"records": [[Vector2i(20, 7), "Diverted Relief Ledger", "Ruan’s inn was promised three wagons of grain marked for Springmere. The town’s roll lists them as delivered. The same wagon numbers appear in the regent’s private storehouse book."],
			[Vector2i(24, 12), "Emergency Orders", "Yan Shouque signed these orders. When people asked why their food was taken, their complaints went back to the same office that took it."]],
		"aftermath": ["Public Stores Charter", "The emergency authority has ended. Witnesses count supplies from both sides, and the tribunal has called for the original orders."],
		"resident": ["Joint Relief Steward", Vector2i(9, 8), "We count the stores in public now. The records are open to anyone bringing a claim.", "notice_board_clerk"],
	},
	7: {
		"id": "story_c08_tribunal", "town": "finger_city", "service": "School Hall", "name": "Unwritten Tribunal",
		"mission": "the impounded record vault", "boss": "the judgment dais", "theme": "school",
		"contacts": [["Deng An", Vector2i(6, 13)], ["Ruan Qinghe", Vector2i(11, 9)],
			["Ji Mengyi", Vector2i(22, 11)], ["Gu Wuxiang", Vector2i(24, 5)], ["Ruan Qinghe", Vector2i(6, 13)]],
		"records": [[Vector2i(20, 7), "Public Technique Register", "The list shows where Gu learned each move. One entry matches a number on the plate he used to read people’s wrists in the food line."],
			[Vector2i(24, 12), "Personal Letter", "Your name is on the fold. A dried tea leaf is caught in the crease. The clerk’s inventory does not record any of the contents."]],
		"aftermath": ["Tribunal Release", "The records are public. Ruan signed for the witness wards and the tribunal’s orders for the outer seal line."],
		"resident": ["Public Record Keeper", Vector2i(9, 8), "The register can be consulted here. Private letters have been returned to their recipients.", "notice_board_clerk"],
	},
	8: {
		"id": "story_c09_wardline", "town": "", "service": "Pillar Hall", "name": "Outer Witness Line",
		"mission": "the outer anchor", "boss": "the Throne threshold", "theme": "", "biome": "maw_throne",
		"contacts": [["Ruan Qinghe", Vector2i(7, 13)], ["Deng An", Vector2i(12, 9)],
			["Ji Mengyi", Vector2i(22, 11)], ["", Vector2i.ZERO], ["", Vector2i.ZERO]],
		"records": [[Vector2i(20, 7), "Anchor Roster", "Eleven Pillars hold the Seal from their schools. The repaired twelfth ward is set here. Check all four Witness Ward towers before crossing."],
			[Vector2i(24, 12), "Retreat Route", "Follow Xu’s rope to the covered way. Leave the wards fixed in their sockets. The last bearer calls back from the far bank."]],
		"aftermath": ["Witness Line Log", "The outer anchor still carries the names and accounts of those who kept watch."],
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


static func town_for(profile: PlayerProfile, plan: Dictionary) -> String:
	return profile.main_school + "_city" if str(plan["town"]).is_empty() else str(plan["town"])


static func objective(profile: PlayerProfile) -> String:
	var plan: Dictionary = SITES[profile.realm]
	var place: String = TianxuWorld.settlements()[town_for(profile, plan)]["name"]
	var count: int = ChapterProgress.completed_quests(profile)
	if profile.realm == 8 and count >= 3:
		return StoryFinalMaps.objective(profile, count)
	if count >= STAGES.size():
		return ""
	var contact: String = plan["contacts"][count][0]
	match count:
		0: return "Enter %s through the %s in %s. Speak to %s inside." % [plan["name"], plan["service"], place, contact]
		1: return "Speak to %s at %s in %s, then win the fight." % [contact, plan["mission"], plan["name"]]
		2:
			var unread: PackedStringArray = unread_records(profile, profile.realm)
			if unread.is_empty():
				return "Speak to %s at %s about what you found." % [contact, plan["name"]]
			return "Read %s beyond the checkpoint, then speak to %s." % [" and ".join(unread), contact]
		3: return "Challenge %s at %s in %s." % [contact, plan["boss"], plan["name"]]
		4: return "Speak to %s at %s to settle the chapter’s outcome." % [contact, plan["name"]]
	return ""


static func evidence_key(realm: int, index: int) -> String:
	return "%s_evidence_%d" % [ChapterProgress.chapter_id(realm), index]


static func unread_records(profile: PlayerProfile, realm: int) -> PackedStringArray:
	var records: Array = SITES[realm]["records"]
	var unread: PackedStringArray = []
	for index: int in records.size():
		if not profile.campaign["story_flags"].get(evidence_key(realm, index), false):
			unread.append(records[index][1])
	return unread


static func records_read(profile: PlayerProfile, realm: int) -> bool:
	return unread_records(profile, realm).is_empty()


static func build(realm: int, profile: PlayerProfile, host_room: String) -> MapDef:
	var plan: Dictionary = SITES[realm]
	var map: MapDef = MapDef.new()
	map.id = plan["id"]
	map.display_name = plan["name"]
	var town: String = town_for(profile, plan)
	map.biome = plan.get("biome", town.get_slice("_", 0))
	map.interior_theme = plan["theme"]
	map.fixed_geography = true
	var count: int = ChapterProgress.completed_quests(profile, realm)
	var grid: Array[PackedStringArray] = MapBuilder.blank(Vector2i(30, 18), ".")
	MapBuilder.outline_rect(grid, Rect2i(0, 0, 30, 18), "#")
	MapBuilder.fill_rect(grid, Rect2i(6, 8, 3, 9), ":")
	MapBuilder.fill_rect(grid, Rect2i(8, 8, 18, 3), ":")
	_paint_district(realm, map, grid, count >= 5)
	TianxuMaps._door(map, grid, ENTRY + Vector2i.DOWN, host_room, map.id + "_return", "Back to " + str(plan["service"]))
	map.spawns["arrival"] = ENTRY
	# The mission actor is reached from the west. The records and boss lie beyond the checkpoint.
	if count < 2:
		TianxuDistricts.fixture(map, grid, BARRIER, "world_vault_fence", "Checkpoint", "The expedition must clear this checkpoint first.")
	if profile.realm == realm and count < STAGES.size() and (realm != 8 or count < 3):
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
			if realm == 7 and count >= 5 and index == 1:
				TianxuDistricts.fixture(map, grid, record[0], "scroll_pedestal", "Letter Receipt",
					"Personal letter returned to its owner. No copy was made.")
				continue
			if count > 2:
				TianxuDistricts.fixture(map, grid, record[0], "scroll_pedestal", record[1], record[2])
				continue
			TianxuDistricts.fixture(map, grid, record[0], "scroll_pedestal", record[1], record[2], "story_evidence")
			map.interactables[record[0]]["realm"] = realm
			map.interactables[record[0]]["index"] = index
	if realm == 2 and count in [2, 3, 4]:
		var worker: Dictionary = TianxuMaps._npc(map.id + ":freed_worker", "Freed Furnace Worker", Vector2i(8, 7), "")
		worker["asset_id"] = "miner"
		worker["dialogue"] = ["The convoy restraints are off. Ji asked us to wait here while the clinic prepares beds."]
		map.npcs.append(worker)
	if realm == 5 and count >= 2:
		if count >= 5:
			TianxuDistricts.fixture(map, grid, Vector2i(22, 14), "stone_stele", "Authentication Desk",
				"The authenticated index is open for inspection. Each refusal appears in the witness’s own words.")
		else:
			TianxuDistricts.fixture(map, grid, Vector2i(22, 14), "stone_stele", "Authentication Desk",
				"Bring three Dao Fragments from the material expedition to authenticate the recovered index.", "story_authenticate")
	if realm == 6 and count >= 2:
		if count >= 5:
			TianxuDistricts.fixture(map, grid, Vector2i(22, 14), "altar", "Void Anchor Station",
				"The issued anchor is recorded here with both stewards’ signatures.")
		else:
			TianxuDistricts.fixture(map, grid, Vector2i(22, 14), "altar", "Void Anchor Station",
				"The relief stewards prepare a warded anchor from the recovered supply accounts.", "story_void_anchor")
	if realm == 8 and count >= 3:
		map.interactables[StoryFinalMaps.OUTER_SEAL]["line"] = "The four towers stand beyond the checkpoint. Each bears its keeper’s mark." if count == 3 else "The last bearer has reached the far bank. The wards remain in place."
		StoryFinalMaps.add_wardline(map, grid, profile)
	if count >= 5:
		var aftermath: Array = plan["aftermath"]
		TianxuDistricts.fixture(map, grid, AFTERMATH, "notice_board", aftermath[0], aftermath[1])
		if plan.has("resident"):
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
		6:
			MapBuilder.fill_rect(grid, Rect2i(3, 3, 9, 4), "=")
			MapBuilder.fill_rect(grid, Rect2i(18, 3, 9, 4), ":")
			MapBuilder.set_tile(grid, Vector2i(7, 7), ":")
			TianxuDistricts.fixture(map, grid, Vector2i(7, 7), "notice_board", "Dispatch Table", "Incoming relief orders are checked here before the carriers leave.")
			TianxuDistricts.fixture(map, grid, Vector2i(23, 4), "crate_open" if resolved else "crate_intact")
		7:
			MapBuilder.fill_rect(grid, Rect2i(4, 3, 7, 3), ":")
			MapBuilder.fill_rect(grid, Rect2i(18, 3, 9, 4), "g")
			TianxuDistricts.fixture(map, grid, Vector2i(7, 4), "stone_stele", "Tribunal Docket", "Technique provenance is a matter of public record. The tribunal returns personal correspondence to its owner.")
			TianxuDistricts.fixture(map, grid, Vector2i(24, 4), "lantern_tower_lit" if resolved else "lantern_tower_unlit")
		8:
			MapBuilder.fill_rect(grid, Rect2i(3, 2, 8, 4), "#")
			MapBuilder.fill_rect(grid, Rect2i(18, 2, 9, 3), "W")
			MapBuilder.fill_rect(grid, Rect2i(16, 8, 13, 3), ":")
			TianxuDistricts.fixture(map, grid, StoryFinalMaps.OUTER_SEAL, "stone_stele", "Outer Seal", "The ward bearers await the alliance’s witness statement.")
