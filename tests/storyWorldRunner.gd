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
	for school: String in TianxuWorld.GRID:
		var start: PlayerProfile = PlayerProfile.new()
		TianxuCampaign.begin_profile(start, school, "Balanced", "Lantern", 0)
		var capital: MapDef = world.settlement(StoryWorldBindings.home(start))
		StoryWorldBindings.add_town_entrances(capital, start)
		var entrance_count: int = 0
		for fixture: Dictionary in capital.interactables.values():
			if fixture.get("destination") == StoryWorldBindings.SHELTER:
				entrance_count += 1
		valid = valid and entrance_count == 1 and capital.spawns.has("story_c01_return")
		valid = valid and not StoryWorldBindings.can_enter(start, StoryWorldBindings.SHELTER)
	_check("all twelve schools have a local shelter entrance and an early access guard", valid)


func _run() -> void:
	_game = GameController.new()
	add_child(_game)
	_game._title_screen._new_story_button.pressed.emit()
	var school: String = "sword" if "--sword" in OS.get_cmdline_user_args() else "fire"
	for index: int in _game._title_screen._school_choice.item_count:
		if _game._title_screen._school_choice.get_item_metadata(index) == school:
			_game._title_screen._school_choice.select(index)
	_game._title_screen._appearance_choice.select(1 if school == "fire" else 0)
	_game._title_screen._begin_button.pressed.emit()
	_drain_scene()
	_check_entrances()
	var home: String = StoryWorldBindings.home(_game._profile)
	var pillar: String = _room("Pillar Hall")
	await _interact(_door(pillar))
	_check("walk through the home Pillar Hall door", _game._current_map.id == pillar)
	_check("the home instructor starts the Chapter 1 briefing", await _at_contact("service") and _game._story_scene_id == "c01_briefing")
	var briefing_tile: Vector2i = _game._player_actor.tile_pos
	_game._reload_campaign()
	_check("the pending briefing reloads at the same place", _game._current_map.id == pillar and _game._story_scene_id == "c01_briefing"
		and _game._player_actor.tile_pos == briefing_tile)
	_drain_scene()
	_check("the briefing advances once and returns to walking", ChapterProgress.completed_quests(_game._profile) == 1
		and _game._state == GameController.GameState.OVERWORLD)
	await _interact(_door(home))
	await _interact(_fixture("story_entry"))
	_check("enter the Relief Shelter from the capital", _game._current_map.id == StoryWorldBindings.SHELTER)
	await _interact(_door(StoryWorldBindings.ROAD))
	_check("the shelter road reaches Deng and the stranded carts", _game._current_map.id == StoryWorldBindings.ROAD
		and _game._current_map.get_tile_char(Vector2i(14, 10)) == "O")
	_check("Deng starts the field expedition", await _at_contact("c01_deng") and _game._story_scene_id == "c01_expedition")
	_drain_scene()
	_check("the dedicated evacuation battle starts", _game._campaign._screen.visible
		and _game._campaign._encounter["enemy"].id == "story_mission_c01")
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
	await _at_contact("c01_ruan")
	_check("the rescued shelter requires the signed order before testimony", ChapterProgress.completed_quests(_game._profile) == 2
		and _game._story_scene_id.is_empty() and _fixture("story_order").x >= 0)
	_game._dialogue_box.cancel()
	await _interact(_fixture("story_order"))
	_game._dialogue_box.cancel()
	_game._reload_campaign()
	_check("the inspected order survives a save reload", _game._current_map.id == StoryWorldBindings.SHELTER
		and _game._profile.campaign["story_flags"].get(StoryWorldBindings.ORDER_FLAG, false))
	await _at_contact("c01_ruan")
	_check("Ruan and the rescued witnesses give testimony", _game._story_scene_id == "c01_testimony")
	_drain_scene()
	await _interact(_door(StoryWorldBindings.ROAD))
	await _at_contact("c01_duan")
	_check("the damaged gate still enforces Foundation preparation", ChapterProgress.completed_quests(_game._profile) == 3
		and _game._story_scene_id.is_empty() and not _game._campaign._screen.visible)
	_game._dialogue_box.cancel()
	# Seed only cultivation resources so this route test does not grind stages.
	_game._profile.stage = 2
	_game._profile.bottleneck = true
	_game._profile.add_item("foundation_pill", 1)
	_game._profile.next_gate_choice = "Mortal"
	_game._profile.campaign["quests"]["seclusion_0"] = true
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
	await _at_contact("c01_ruan")
	_check("the chapter resolves through the witnesses at the shelter", _game._story_scene_id == "c01_resolution")
	_drain_scene()
	_game._reload_campaign()
	_check("Foundation and the changed shelter survive loading", _game._profile.realm == 1
		and _game._profile.get_item_count("foundation_pill") == 0 and _game._current_map.id == StoryWorldBindings.SHELTER
		and ChapterProgress.chapter_completed(_game._profile, 0) and _fixture("story_order").x >= 0)
	if "--regional" in OS.get_cmdline_user_args():
		await _check_regional_campaign()
	get_tree().quit(1 if _failed else 0)


func _check_regional_campaign() -> void:
	for realm: int in range(1, 6):
		var plan: Dictionary = StoryRegionalMaps.SITES[realm]
		var id: String = plan["id"]
		var prefix: String = ChapterProgress.chapter_id(realm)
		var town: String = plan["town"]
		_game._enter_mapped_settlement(town)
		await _interact(_fixture("story_entry", "destination", id))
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
		await _at_contact(id + ":testimony")
		_check("%s testimony requires both physical records" % prefix, _game._story_scene_id.is_empty())
		_game._dialogue_box.cancel()
		for index: int in 2:
			await _interact(_fixture("story_evidence", "index", index))
			_game._dialogue_box.cancel()
		_game._reload_campaign()
		_check("%s records survive a save reload" % prefix, StoryRegionalMaps.records_read(_game._profile, realm))
		await _at_contact(id + ":testimony")
		_check("%s local witnesses deliver testimony" % prefix, _game._story_scene_id == prefix + "_testimony")
		_drain_scene()
		_prepare_regional_gate(realm)
		if realm == 5:
			await _interact(_fixture("story_authenticate"))
			_game._dialogue_box.cancel()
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
		await _interact(_door(town))
		_check("%s returns to its settlement doorway" % prefix, _game._current_map.id == town)


func _prepare_regional_gate(realm: int) -> void:
	var profile: PlayerProfile = _game._profile
	profile.stage = 2
	profile.bottleneck = true
	var paths: Array[String] = _game._campaign._path_options()
	profile.next_gate_choice = paths[0] if not paths.is_empty() else ""
	for item: String in _game._campaign._gate_items():
		profile.add_item(item, int(_game._campaign._gate_items()[item]))
	profile.campaign["quests"]["audience_%d" % realm] = true
	profile.campaign["quests"]["seclusion_%d" % realm] = true
