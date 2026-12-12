extends Node

const FRAME_LIMIT: int = 720

var _game: GameController
var _failed: bool = false


func _ready() -> void:
	_run.call_deferred()


func _check(label: String, passed: bool) -> void:
	print(("PASS: " if passed else "FAIL: ") + label)
	_failed = _failed or not passed


func _drain_scene() -> void:
	for line: int in range(60):
		if _game._story_scene_id.is_empty():
			return
		_game._dialogue_box.advance()
	_check("mandatory scene finishes within its declared lines", false)


func _interact(tile: Vector2i) -> void:
	if tile.x < 0:
		return
	# Walk into the local click range before using the same approach action as the player.
	var cursor: Vector2i = _game._player_actor.tile_pos
	var goals: Array[Vector2i] = []
	var directions: Array[Vector2i] = TianxuMaps.CARDINAL
	if not _game._building_at_door(tile).is_empty():
		directions = [Vector2i.DOWN]
	for direction: Vector2i in directions:
		if _game._is_tile_walkable(tile + direction):
			goals.append(tile + direction)
	var previous: Dictionary = {cursor: cursor}
	var frontier: Array[Vector2i] = [cursor]
	var index: int = 0
	while index < frontier.size() and not goals.has(cursor):
		cursor = frontier[index]
		index += 1
		for direction: Vector2i in TianxuMaps.CARDINAL:
			var next: Vector2i = cursor + direction
			if not previous.has(next) and _game._is_tile_walkable(next) and not _game._current_map.warps.has(_game._current_map.pos_key(next)):
				previous[next] = cursor
				frontier.append(next)
	var path: Array[Vector2i] = []
	if goals.has(cursor):
		while cursor != _game._player_actor.tile_pos:
			path.push_front(cursor)
			cursor = previous[cursor]
	for step: Vector2i in path.slice(0, maxi(0, path.size() - 12)):
		await _game._player_actor.step_to_tile(step, Config.RUN_STEP_SEC)
	_game._begin_approach(tile)
	for frame: int in range(FRAME_LIMIT):
		if _game._click_target.x < 0 and not _game._player_actor.is_moving and not _game._input_locked:
			return
		await get_tree().process_frame
	_check("arrival within the walk budget at %s" % tile, false)


func _at_contact(id: String) -> bool:
	for person: NpcActor in _game._npcs:
		if person.npc_id != id:
			continue
		await _interact(person.tile_pos)
		if _game._selected_npc == person:
			_game._talk_to_npc()
			return true
	return false


func _fixture(action: String, field: String = "", value: Variant = null) -> Vector2i:
	for tile: Vector2i in _game._current_map.interactables:
		var fixture: Dictionary = _game._current_map.interactables[tile]
		if fixture["action"] == action and (field.is_empty() or fixture.get(field) == value):
			return tile
	return Vector2i(-1, -1)


func _door(target: String) -> Vector2i:
	for key: String in _game._current_map.warps:
		if _game._current_map.warps[key]["target_map"] == target:
			return Vector2i(key.get_slice(",", 0).to_int(), key.get_slice(",", 1).to_int())
	return Vector2i(-1, -1)


func _room(name_text: String) -> String:
	for id: String in _game._current_map.locations:
		if _game._current_map.locations[id]["name"] == name_text:
			return id
	return ""


func _enter_from_town(site_id: String) -> String:
	var host: Dictionary = StoryWorldBindings.host_site(site_id, _game._profile)
	var room_id: String = _room(host["service"])
	await _interact(_door(room_id))
	await _interact(_door(site_id))
	return room_id


func _turn_result(won: bool) -> void:
	var battle: BattleController = _game._campaign._battle
	if battle._state == null:
		_check("a battle is active before resolving a turn", false)
		return
	battle._state.battle_over = true
	battle._state.winner_side = 0 if won else 1
	battle._finish_battle()
	if _game._dialogue_box.visible and _game._story_scene_id.is_empty():
		_game._dialogue_box.cancel()


func _check_entrances() -> void:
	var world: TianxuMaps = _game._world_generator
	var valid: bool = true
	var instructors: bool = true
	for school: String in TianxuWorld.GRID:
		var start: PlayerProfile = PlayerProfile.new()
		TianxuCampaign.begin_profile(start, school, "Balanced", "Lantern", 0)
		start.campaign["prologue_done"] = true
		world.bind_profile(start)
		var capital: MapDef = world.settlement(StoryWorldBindings.home(start))
		var instructor_count: int = _instructor_count(capital, school)
		for id: String in capital.locations:
			if capital.locations[id]["name"] in ["Inn", "Pillar Hall", "School Hall"]:
				var room: MapDef = world.interior(id, capital)
				instructor_count += _instructor_count(room, school)
				if room.display_name == "Inn":
					var found: bool = false
					for warp: Dictionary in room.warps.values():
						if warp["target_map"] == StoryWorldBindings.SHELTER:
							found = warp.get("label") == "Relief Shelter"
					valid = valid and found and room.spawns.has(StoryWorldBindings.SHELTER + "_return")
		instructors = instructors and instructor_count == 1
		valid = valid and not StoryWorldBindings.can_enter(start, StoryWorldBindings.SHELTER)
	world.bind_profile(_game._profile)
	_check("all twelve schools have a labeled Inn doorway and an early shelter access guard", valid)
	_check("each home capital has one named instructor between the street and the service halls", instructors)


func _instructor_count(map: MapDef, school: String) -> int:
	var count: int = 0
	for npc: Dictionary in map.npcs:
		if npc["name"] == TianxuCast.instructor_name(school):
			count += 1
	return count


func _run() -> void:
	_game = GameController.new()
	add_child(_game)
	_game._title_screen._new_story_button.pressed.emit()
	var school := "fire"
	for candidate: String in TianxuWorld.GRID:
		if "--" + candidate in OS.get_cmdline_user_args():
			school = candidate
			break
	for index: int in _game._title_screen._school_choice.item_count:
		if _game._title_screen._school_choice.get_item_metadata(index) == school:
			_game._title_screen._school_choice.select(index)
	_game._title_screen._appearance_choice.select(1 if school == "fire" else 0)
	_game._title_screen._begin_button.pressed.emit()
	_drain_scene()
	_check_entrances()
	var home: String = StoryWorldBindings.home(_game._profile)
	_check("the tracker identifies the actual home instructor and service",
		TianxuCast.instructor_name(school) in _game._quest_tracker._main.text and "Pillar Hall" in _game._quest_tracker._main.text)
	var pillar: String = _room("Pillar Hall")
	_check("the opening marker and a visible label identify the Pillar Hall entrance",
		_game._wayfinding.target_tile == _door(pillar) and _game._wayfinding.target_text == "Pillar Hall"
		and _game._wayfinding.entries.any(func(entry: Dictionary) -> bool: return entry["tile"] == _door(pillar) and entry["label"] == "Pillar Hall"))
	await _interact(_door(pillar))
	_check("walk through the home Pillar Hall door", _game._current_map.id == pillar)
	_check("the marker switches from the building entrance to the named instructor",
		_game._wayfinding.target_tile == _game._npcs[0].tile_pos and _game._wayfinding.target_text == TianxuCast.instructor_name(school))
	_check("the home instructor starts the Chapter 1 briefing", await _at_contact("service") and _game._story_scene_id == "c01_briefing")
	var briefing_tile: Vector2i = _game._player_actor.tile_pos
	_game._reload_campaign()
	_check("the pending briefing reloads at the same place", _game._current_map.id == pillar and _game._story_scene_id == "c01_briefing"
		and _game._player_actor.tile_pos == briefing_tile)
	_drain_scene()
	_check("the briefing advances once and returns to walking", ChapterProgress.completed_quests(_game._profile) == 1
		and _game._state == GameController.GameState.OVERWORLD)
	await _interact(_door(home))
	_check("the evacuation marker leads to the Inn", _game._wayfinding.target_tile == _door(_room("Inn")))
	var inn: String = await _enter_from_town(StoryWorldBindings.SHELTER)
	_check("walking through the Inn doorway reaches the Relief Shelter", _game._current_map.id == StoryWorldBindings.SHELTER)
	await _interact(_door(inn))
	_check("the shelter exit returns to the same inn doorway", _game._current_map.id == inn
		and _game._player_actor.tile_pos == _door(StoryWorldBindings.SHELTER) + Vector2i.DOWN
		and _game._wayfinding.target_tile == _door(StoryWorldBindings.SHELTER))
	await _interact(_door(StoryWorldBindings.SHELTER))
	await _interact(_door(StoryWorldBindings.ROAD))
	_check("the shelter road reaches Deng and the stranded carts", _game._current_map.id == StoryWorldBindings.ROAD
		and _game._current_map.get_tile_char(Vector2i(14, 10)) == "O")
	_check("the road marker identifies Deng and the captain stands beyond the barricade",
		_game._wayfinding.target_text == "Deng An" and _game._wayfinding.target_tile == Vector2i(12, 9)
		and _game._npcs.any(func(npc: NpcActor) -> bool: return npc.npc_id == "c01_captain"))
	_check("Deng starts the field expedition", await _at_contact("c01_deng") and _game._story_scene_id == "c01_expedition")
	_drain_scene()
	_check("the dedicated evacuation battle starts", _game._campaign._screen.visible
		and _game._campaign._encounter["enemy"].id == "story_mission_c01")
	var stage: BattleStage = _game._campaign._screen.battle_stage
	_check("the first enemy has a visible, grounded combat sprite", stage._fighters[1].sprite_frames != null
		and stage._fighters[1].sprite_frames.has_animation(&"idle") and stage._idle_bounds[1].has_area())
	_game._reload_campaign()
	_check("an interrupted expedition returns to Deng without a reward", _game._current_map.id == StoryWorldBindings.ROAD
		and ChapterProgress.completed_quests(_game._profile) == 1 and ChapterProgress.state(_game._profile)["active_attempt"].is_empty())
	await _at_contact("c01_deng")
	_turn_result(false)
	_check("mission defeat preserves the obstruction and retry", ChapterProgress.completed_quests(_game._profile) == 1
		and _game._current_map.get_tile_char(Vector2i(14, 10)) == "O")
	await _at_contact("c01_deng")
	_turn_result(true)
	_check("mission victory opens the crossing and keeps the hero on the road", ChapterProgress.completed_quests(_game._profile) == 2
		and _game._current_map.id == StoryWorldBindings.ROAD and _game._current_map.get_tile_char(Vector2i(14, 10)) == ":")
	await _interact(_door(StoryWorldBindings.SHELTER))
	_check("the witness quest first marks the evacuation order", _game._wayfinding.target_tile == _fixture("story_order"))
	_check("the tracker names the unread evacuation order", "Evacuation Order" in _game._quest_tracker._main.text)
	await _at_contact("c01_ruan")
	_check("the rescued shelter requires the signed order before testimony", ChapterProgress.completed_quests(_game._profile) == 2
		and _game._story_scene_id.is_empty() and _fixture("story_order").x >= 0)
	_game._dialogue_box.cancel()
	await _interact(_fixture("story_order"))
	_game._dialogue_box.cancel()
	_check("reading the order moves the marker to Ruan", _game._wayfinding.target_text == "Ruan Qinghe")
	_game._reload_campaign()
	_check("the inspected order survives a save reload", _game._current_map.id == StoryWorldBindings.SHELTER
		and _game._profile.campaign["story_flags"].get(StoryWorldBindings.ORDER_FLAG, false))
	_check("the tracker directs the player to Ruan once the order is read",
		"Speak to Ruan Qinghe" in _game._quest_tracker._main.text and "Evacuation Order" not in _game._quest_tracker._main.text)
	await _at_contact("c01_ruan")
	_check("Ruan and the rescued witnesses give testimony", _game._story_scene_id == "c01_testimony")
	_drain_scene()
	await _interact(_door(StoryWorldBindings.ROAD))
	await _at_contact("c01_duan")
	_check("the damaged gate still enforces Foundation preparation", ChapterProgress.completed_quests(_game._profile) == 3
		and _game._story_scene_id.is_empty() and not _game._campaign._screen.visible)
	_check("the tracker gives the current preparation step", "Late-stage XP" in _game._quest_tracker._main.text)
	_game._dialogue_box.cancel()
	# Seed only cultivation resources so this route test does not grind stages.
	_game._profile.stage = 2
	_game._profile.bottleneck = true
	_game._profile.add_item("foundation_pill", 1)
	_game._profile.next_gate_choice = "Mortal"
	_check("the quest instruction names the required seven-day seclusion now that materials are ready",
		"7-day realm preparation seclusion" in _game._campaign.main_objective())
	_game._profile.campaign["quests"]["seclusion_0"] = true
	_check("the quest instruction gives the boss location after seclusion", "damaged gate" in _game._campaign.main_objective())
	await _at_contact("c01_duan")
	_check("Duan starts the existing exact challenge", _game._story_scene_id == "c01_challenge")
	_drain_scene()
	_check("the confrontation starts the existing boss attempt", _game._campaign._screen.visible
		and _game._campaign._encounter["enemy"].id == "tribulation_1")
	_turn_result(true)
	_game._reload_campaign()
	_check("Duan’s victory is saved without granting an early ascent", _game._profile.realm == 0
		and ChapterProgress.completed_quests(_game._profile) == 4 and _game._current_map.id == StoryWorldBindings.ROAD)
	await _interact(_door(StoryWorldBindings.SHELTER))
	_check("the instructor stays at the Pillar Hall during the shelter resolution", _instructor_count(_game._current_map, school) == 0)
	await _at_contact("c01_ruan")
	_check("the chapter resolves through the witnesses at the shelter", _game._story_scene_id == "c01_resolution")
	_drain_scene()
	_game._reload_campaign()
	_check("Foundation and the changed shelter survive loading", _game._profile.realm == 1
		and _game._profile.get_item_count("foundation_pill") == 0 and _game._current_map.id == StoryWorldBindings.SHELTER
		and ChapterProgress.chapter_completed(_game._profile, 0) and _fixture("story_order").x >= 0)
	_check("the shelter steward replaces the travelling witnesses", _game._npcs.any(
		func(actor: NpcActor) -> bool: return actor.npc_id == "c01_steward") and not _game._npcs.any(
		func(actor: NpcActor) -> bool: return actor.npc_id in ["c01_ruan", "c01_ji", "c01_deng", "c01_xu_shelter"]))
	var finale: bool = "--finale" in OS.get_cmdline_user_args()
	if finale or "--regional" in OS.get_cmdline_user_args():
		await _check_regional_campaign(8 if finale else 6)
	if finale:
		await _check_finale()
	get_tree().quit(1 if _failed else 0)


func _check_regional_campaign(last_chapter: int) -> void:
	for realm: int in range(1, last_chapter):
		var plan: Dictionary = StoryRegionalMaps.SITES[realm]
		var id: String = plan["id"]
		var prefix: String = ChapterProgress.chapter_id(realm)
		var town: String = StoryRegionalMaps.town_for(_game._profile, plan)
		_game._enter_mapped_settlement(town)
		var host_room: String = await _enter_from_town(id)
		_check("%s opens from its authored settlement" % id, _game._current_map.id == id)
		if _game._current_map.id != id:
			return
		await _at_contact(id + ":briefing")
		_check("%s local briefing" % prefix, _game._story_scene_id == prefix + "_briefing")
		_drain_scene()
		await _at_contact(id + ":expedition")
		_drain_scene()
		_check("%s dedicated expedition opens at the checkpoint" % prefix, _game._campaign._screen.visible
			and _game._campaign._encounter["enemy"].id == "story_mission_" + prefix)
		_turn_result(true)
		var first_record: String = plan["records"][0][1]
		var second_record: String = plan["records"][1][1]
		_check("%s tracker names both unread records" % prefix,
			first_record in _game._quest_tracker._main.text and second_record in _game._quest_tracker._main.text)
		await _at_contact(id + ":testimony")
		_check("%s testimony requires both physical records" % prefix, _game._story_scene_id.is_empty())
		_game._dialogue_box.cancel()
		for index: int in 2:
			await _interact(_fixture("story_evidence", "index", index))
			_game._dialogue_box.cancel()
			if index == 0:
				_check("%s tracker drops only the inspected record" % prefix,
					first_record not in _game._quest_tracker._main.text and second_record in _game._quest_tracker._main.text)
		_game._reload_campaign()
		_check("%s records survive a save reload" % prefix, StoryRegionalMaps.records_read(_game._profile, realm))
		_check("%s tracker names the available witness after reload" % prefix,
			"Speak to " + str(plan["contacts"][2][0]) in _game._quest_tracker._main.text
			and second_record not in _game._quest_tracker._main.text)
		await _at_contact(id + ":testimony")
		_check("%s local witnesses deliver testimony" % prefix, _game._story_scene_id == prefix + "_testimony")
		_drain_scene()
		_prepare_regional_gate(realm)
		if realm == 5:
			await _interact(_fixture("story_authenticate"))
			_game._dialogue_box.cancel()
		elif realm == 6:
			await _interact(_fixture("story_void_anchor"))
			_game._dialogue_box.cancel()
			_check("the council issues a single saved Void anchor", _game._profile.get_item_count("void_relic") == 1)
		await _at_contact(id + ":challenge")
		_check("%s opens the exact local confrontation" % prefix, _game._story_scene_id == prefix + "_challenge")
		_drain_scene()
		_check("%s starts its own boss encounter" % prefix, _game._campaign._screen.visible
			and _game._campaign._encounter["enemy"].id == "tribulation_%d" % (realm + 1))
		_turn_result(true)
		await _at_contact(id + ":resolution")
		_check("%s requires resolution at the relief contact" % prefix, _game._story_scene_id == prefix + "_resolution")
		_drain_scene()
		_game._reload_campaign()
		_check("%s ascent and local aftermath survive reloading" % prefix, _game._profile.realm == realm + 1
			and _game._current_map.id == id and _game._current_map.interactables.has(StoryRegionalMaps.AFTERMATH)
			and ChapterProgress.chapter_completed(_game._profile, realm))
		if _game._profile.realm != realm + 1:
			return
		_check("%s resolved records are read-only" % prefix, _fixture("story_evidence").x < 0
			and _fixture("story_authenticate").x < 0 and _fixture("story_void_anchor").x < 0)
		if realm == 7:
			_check("the tribunal returned the private letter", _fixture("read", "name", "Letter Receipt").x >= 0)
		await _interact(_door(host_room))
		_check("%s returns to the same service doorway" % prefix, _game._current_map.id == host_room
			and _game._player_actor.tile_pos == _door(id) + Vector2i.DOWN)
		await _interact(_door(town))


func _prepare_regional_gate(realm: int) -> void:
	var profile: PlayerProfile = _game._profile
	profile.stage = 2
	profile.bottleneck = true
	var paths: Array[String] = _game._campaign._path_options()
	profile.next_gate_choice = paths[0] if not paths.is_empty() else ""
	for item: String in _game._campaign._gate_items():
		if item != "void_relic":
			profile.add_item(item, int(_game._campaign._gate_items()[item]))
	profile.campaign["quests"]["audience_%d" % realm] = true
	profile.campaign["quests"]["seclusion_%d" % realm] = true


func _check_finale() -> void:
	var town: String = StoryWorldBindings.home(_game._profile)
	_game._enter_mapped_settlement(town)
	await _enter_from_town(StoryFinalMaps.WARDLINE)
	_check("the outer ward line is reached from the home capital", _game._current_map.id == StoryFinalMaps.WARDLINE)
	if _game._current_map.id != StoryFinalMaps.WARDLINE:
		return
	await _at_contact(StoryFinalMaps.WARDLINE + ":briefing")
	_drain_scene()
	await _at_contact(StoryFinalMaps.WARDLINE + ":expedition")
	_drain_scene()
	_check("the outer ward uses the final dedicated expedition", _game._campaign._screen.visible
		and _game._campaign._encounter["enemy"].id == "story_mission_c09")
	_turn_result(true)
	for index: int in 2:
		await _interact(_fixture("story_evidence", "index", index))
		_game._dialogue_box.cancel()
	await _at_contact(StoryFinalMaps.WARDLINE + ":testimony")
	_drain_scene()
	_check("the alliance testimony preserves the final revelation", ChapterProgress.completed_quests(_game._profile) == 3
		and not ChapterProgress.identity_revealed(_game._profile))
	await _interact(_door(StoryFinalMaps.THRONE))
	_check("the throne rejects an unready approach", _game._current_map.id == StoryFinalMaps.WARDLINE)
	_game._dialogue_box.cancel()
	_check("the final tracker shows zero of four wards confirmed", "0/4 confirmed" in _game._quest_tracker._main.text)
	for ward: Array in StoryFinalMaps.WARDS:
		await _interact(_fixture("story_ward", "ward", ward[0]))
		_game._dialogue_box.cancel()
		_check("%s acknowledges the lit tower immediately" % ward[1], _game._npcs.any(
			func(actor: NpcActor) -> bool:
				return actor.npc_id == StoryFinalMaps.WARDLINE + ":" + str(ward[0]) and actor.dialogue_lines.has(ward[4])))
		if ward[0] == "ruan":
			_check("the final tracker advances after inspecting one ward", "1/4 confirmed" in _game._quest_tracker._main.text)
	_game._reload_campaign()
	_check("all four physical wards remain lit after reloading", StoryFinalMaps.confirmed_wards(_game._profile) == StoryFinalMaps.WARDS.size()
		and not StoryFinalMaps.can_enter(_game._profile, StoryFinalMaps.THRONE))
	_check("the final tracker directs the player to Ascension Late after all four wards",
		"Reach Ascension Late" in _game._quest_tracker._main.text)
	_game._profile.stage = 2
	await _interact(_door(StoryFinalMaps.THRONE))
	_check("Ascension Late and the wards open the Throne threshold", _game._current_map.id == StoryFinalMaps.THRONE
		and _fixture("story_final").x >= 0 and not ChapterProgress.identity_revealed(_game._profile))
	await _interact(_fixture("story_final"))
	_check("the authenticated record starts the final revelation", _game._story_scene_id == "c09_revelation")
	_game._reload_campaign()
	_check("the pending revelation reloads in the Throne chamber", _game._current_map.id == StoryFinalMaps.THRONE
		and _game._story_scene_id == "c09_revelation" and not ChapterProgress.identity_revealed(_game._profile))
	_drain_scene()
	_check("a local choice panel follows the completed revelation and testimony", ChapterProgress.identity_revealed(_game._profile)
		and ChapterProgress.chapter_state(_game._profile).get("choice_scene_done", false))
	var before_choice: Dictionary = _game._profile.to_dict()
	for path: String in ["Defy", "Bind", "Obey"]:
		if path != "Defy":
			_game._profile.from_dict(before_choice.duplicate(true))
			SaveService.save_game(_game._profile)
			_game._reload_campaign()
			await _at_contact("c09_ravak")
		var selected: bool = false
		for child: Node in _game._campaign._list.get_children():
			if child is Button and child.text == path:
				child.pressed.emit()
				selected = true
				break
		_check("choose %s in the Throne chamber" % path, selected and _game._campaign._screen.visible
			and ChapterProgress.final_choice(_game._profile) == path.to_lower())
		_turn_result(true)
		if path == "Defy":
			await get_tree().process_frame
			_check("Defy’s first victory leads to a second phase without an ending", _game._campaign._encounter.get("phase", 0) == 2
				and str(_game._profile.campaign["result"]).is_empty())
			_turn_result(true)
		_check("%s victory opens the ending path without completing it remotely" % path, _game._current_map.id == StoryFinalMaps.THRONE
			and ChapterProgress.completed_quests(_game._profile) == 4 and str(_game._profile.campaign["result"]).is_empty())
		await _interact(_door(StoryFinalMaps.ENDING))
		_check("%s has the authored ending location" % path, _game._current_map.id == StoryFinalMaps.ENDING
			and _game._current_map.display_name == ChapterProgress.ending_title(path.to_lower()))
		_check("%s tracker names the actual ending marker" % path,
			_fixture("story_ending", "name", _game._campaign.navigation_target().get("label", "")).x >= 0)
		await _interact(_fixture("story_ending"))
		_check("%s opens its own ending scene" % path, _game._story_scene_id == ChapterStory.ending(path.to_lower())["scene"])
		_drain_scene()
		_game._reload_campaign()
		_check("%s saves the ending once with the correct free-roam state" % path, _game._profile.campaign["result"] == path.to_lower()
			and bool(_game._profile.campaign.get("sovereign", false)) == (path == "Defy"))
		if path == "Defy":
			_check("Homecoming becomes a permanent notice", _fixture("read", "name", "Homecoming").x >= 0
				and _fixture("story_ending").x < 0)
			var line := StoryRegionalMaps.build(8, _game._profile, "pillar")
			_check("the four wards stay lit after the bearers leave", line.props.filter(
				func(prop: Dictionary) -> bool: return prop["asset"] == "lantern_tower_lit").size() == 4 and line.npcs.is_empty())
