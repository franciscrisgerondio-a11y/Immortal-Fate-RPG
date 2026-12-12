extends "res://tests/storyWorldRunner.gd"

class HeadlessBattle:
	extends BattleController

	# Keep the engine, live opponent, turn loop and result signal. Skip only playback.
	func _play_events(events: Array[BattleEvent]) -> void:
		if not events.is_empty():
			_campaign_events.append_array(events)
			_snapshot_campaign_combat()

# Drive the actual campaign from New Game. Only the player's inputs and
# animation speed are automated. Use an isolated Godot user-data directory.
var hero: PlayerProfile
var campaign: TianxuCampaign
var pilot: MinimaxAgent
var battles := 0
var losses := 0
var moves := 0
var goal := "Defy"
var home: String
var roads := AStarGrid2D.new()
const CHECKPOINT := "user://earned_chapter.json"


func _stop(reason: String) -> bool:
	if not _failed:
		push_error("FAIL: %s at %s, chapter %d, %d quests, %d stones, day %d" % [
			reason, _game._current_map.id, hero.realm + 1, ChapterProgress.completed_quests(hero), hero.stones, hero.total_days])
	_failed = true
	get_tree().quit(1)
	return false


func _press(label: String) -> bool:
	for button: Node in campaign._list.find_children("*", "Button", true, false):
		if button is Button and button.text.begins_with(label) and not button.disabled:
			button.pressed.emit()
			return true
	return _stop("No enabled '%s' in %s. %s" % [label, campaign._section, campaign._message])


func _run() -> void:
	if SaveService.has_save() and "--replace-test-save" not in OS.get_cmdline_user_args():
		push_error("Use a fresh user-data directory for this test.")
		get_tree().quit(1)
		return
	for path: String in ["Defy", "Bind", "Obey"]:
		if "--" + path.to_lower() in OS.get_cmdline_user_args():
			goal = path
	_game = GameController.new()
	add_child(_game)
	var title := _game._title_screen
	var resume := "--resume" in OS.get_cmdline_user_args()
	if resume:
		if not FileAccess.file_exists(CHECKPOINT):
			push_error("No earned chapter checkpoint in this test directory.")
			get_tree().quit(1)
			return
		var checkpoint: Variant = JSON.parse_string(FileAccess.get_file_as_string(CHECKPOINT))
		if not checkpoint is Dictionary or not checkpoint.has_all(["profile", "battles", "losses", "moves"]):
			push_error("Invalid earned chapter checkpoint.")
			get_tree().quit(1)
			return
		var restored := PlayerProfile.new()
		restored.from_dict(checkpoint.profile)
		battles = checkpoint.battles
		losses = checkpoint.losses
		moves = checkpoint.moves
		if not SaveService.save_game(restored):
			get_tree().quit(1)
			return
		title._continue_button.pressed.emit()
	else:
		title._new_story_button.pressed.emit()
		for option: OptionButton in [title._school_choice, title._preset_choice]:
			for i: int in option.item_count:
				if option.get_item_metadata(i) in ["thunder", "Vanguard"]:
					option.select(i)
		title._begin_button.pressed.emit()
		_drain_scene()
	campaign = _game._campaign
	if "--animated" not in OS.get_cmdline_user_args():
		campaign._battle.free()
		campaign._battle = HeadlessBattle.new()
		campaign.add_child(campaign._battle)
		campaign._battle.setup(campaign._screen, campaign.profile, campaign._cultivation, campaign._realms, campaign._rng)
		campaign._battle.campaign_completed.connect(campaign._resolve_battle)
	hero = _game._profile
	home = StoryWorldBindings.home(hero)
	if hero.main_school != "thunder" or hero.stat_preset != "Vanguard" or (not resume and hero.get_stage_index() != 1):
		_stop("Unexpected starting character")
		return
	pilot = MinimaxAgent.new(CardDatabase.get_all_cards(), [4.0, 0.35, 0.05, 0.15, 1.0, 0.3], 0, true)
	pilot.node_limit = 800
	Engine.time_scale = 12.0
	print("Resuming " if resume else "New campaign ", home, " ", hero.stat_preset, " ", goal)
	for realm: int in range(hero.realm, 9):
		if not resume and not await _cultivate():
			return
		resume = false
		var file := FileAccess.open(CHECKPOINT, FileAccess.WRITE)
		if file == null:
			_stop("Cannot write the chapter checkpoint")
			return
		file.store_string(JSON.stringify({"profile": hero.to_dict(), "battles": battles, "losses": losses, "moves": moves}))
		file.close()
		if not await _chapter(realm):
			return
		if not ChapterProgress.chapter_completed(hero, realm):
			_stop("Incomplete chapter")
			return
		print("PASS chapter %d, day %d, %d fights, %d defeats, %d stones" % [
			realm + 1, hero.total_days, battles, losses, hero.stones])
	var saved := PlayerProfile.new()
	if not SaveService.load_game(saved) or saved.ending != goal.to_lower() or not ChapterProgress.identity_revealed(saved):
		_stop("Saved ending mismatch")
		return
	for realm: int in 9:
		if not ChapterProgress.chapter_completed(saved, realm):
			_stop("Missing saved chapter %d" % (realm + 1))
			return
	print("PASS earned ", saved.ending, ", ", moves, " player actions")
	get_tree().quit(1 if _failed else 0)


func _fight() -> bool:
	var battle := campaign._battle
	var board := battle._state
	if not campaign._screen.visible or board == null or not battle._enemy_agent is MinimaxAgent:
		return _stop("No active Minimax match")
	battles += 1
	var kind: String = campaign._encounter["kind"]
	var label := battle._enemy.display_name
	var random := RandomNumberGenerator.new()
	var plan: Array[Dictionary] = []
	var watchdog := 0
	while battle._busy:
		watchdog += 1
		if watchdog > 30000:
			return _stop("Opening turn stalled against " + label)
		await get_tree().process_frame
	if BattleEngine.can_mulligan(board, 0):
		var swap: Array[int] = []
		var hand: Array = board.combatants[0]["hand"]
		for i: int in hand.size():
			if (hand[i] in ["universal_qi_shield", "thunder_s2"] or (hand[i] == "thunder_m" and not battle._enemy.is_boss)) and swap.size() < 2:
				swap.append(i)
		if not swap.is_empty():
			battle._on_mulligan_requested(swap)
	while not board.battle_over:
		watchdog += 1
		if watchdog > 30000:
			return _stop("Battle stalled against " + label)
		if battle._busy or board.active_side != 0:
			await get_tree().process_frame
			continue
		if plan.is_empty():
			var footwork: int = board.combatants[0]["hand"].find("thunder_m")
			if battle._enemy.is_boss and board.cards_played_this_turn == 0 and BattleEngine.can_play_card(board, 0, footwork, battle._battle_cards):
				moves += 1
				await battle._on_card_play_requested(footwork)
				continue
			plan = pilot.chooseTurn(board, random)
		var move: Dictionary = plan.pop_front() if not plan.is_empty() else {"type": "end_turn"}
		moves += 1
		match move["type"]:
			"card":
				var before: int = board.combatants[0]["hand"].size()
				await battle._on_card_play_requested(move["index"])
				if board.combatants[0]["hand"].size() >= before:
					plan.clear()
			"basic_strike": await battle._on_basic_strike_requested()
			_:
				plan.clear()
				await battle._on_end_turn_requested()
	while campaign._screen.visible and battle._state == board and watchdog < 32000:
		await get_tree().process_frame
		watchdog += 1
	if watchdog >= 32000 or (int(board.combatants[1 - board.winner_side]["hp"]) > 0 and board.round_number < Config.WRATH_BACKSTOP_ROUND):
		return _stop("Missing engine knockout")
	if _game._dialogue_box.visible and _game._story_scene_id.is_empty():
		_game._dialogue_box.cancel()
	losses += int(board.winner_side != 0)
	print("MATCH ", battles, " ", kind, " ", label, " rounds ", board.round_number, " winner ", board.winner_side, " stones ", hero.stones,
		" remaining enemy HP ", board.combatants[1]["hp"], "/", board.combatants[1]["max_hp"])
	return board.winner_side == 0


func _exit_to(town: String) -> bool:
	if campaign.visible:
		campaign.walk_requested.emit()
	if _game._current_map.id != town:
		await _interact(_door(town))
	return _game._current_map.id == town or _stop("Cannot exit to " + town)


func _service(room: String) -> bool:
	await _interact(_door(_room(room)))
	if not await _at_contact("service") or not campaign.visible:
		return _stop("Cannot use " + room)
	return true


func _rift(zone: int) -> bool:
	await _interact(_game._current_map.spawns["rift"] + Vector2i.UP)
	if not campaign.visible or not campaign._at_rift_gate:
		return _stop("Rift Gate")
	var region: Button = campaign._list.find_child("MawRegion%d" % zone, true, false)
	if region == null or region.disabled:
		return _stop("Locked region")
	region.pressed.emit()
	return true


func _pick_depth(limit: int) -> bool:
	var picker: OptionButton = campaign._list.find_child("MawDepth", true, false)
	if picker == null or picker.is_item_disabled(0):
		return _stop("Missing or locked depth")
	var index := 0
	while index + 1 < limit and not picker.is_item_disabled(index + 1):
		index += 1
	picker.select(index)
	picker.item_selected.emit(index)
	return true


func _cultivate() -> bool:
	for attempt: int in 24:
		if not await _service("Meditation Hall"):
			return false
		if not hero.bottleneck and not _press("90 days"):
			return false
		if not await _exit_to(home):
			return false
		var price := Config.pill_price(hero.get_stage_index())
		var need := Config.stage_stone_cost(hero.get_stage_index()) + (price if hero.get_item_count("stage_pill") == 0 else 0)
		if hero.stage == 2:
			need = price if hero.realm in [0, 3] else 0
		if hero.stones < need or (hero.realm == 0 and hero.stage == 2 and hero.get_item_count("maw_treasure") < 6):
			if not await _rift(mini(7, hero.realm)):
				return false
			for fight: int in 60:
				if hero.stones >= need and (hero.realm > 0 or hero.stage < 2 or hero.get_item_count("maw_treasure") >= 6):
					break
				if not _pick_depth(4 if hero.realm == 0 and hero.stage == 2 else 1) or not _press("Quick Hunt"):
					return false
				await _fight()
				if _failed:
					return false
			if not await _exit_to(home) or hero.stones < need:
				return _stop("Hunt budget")
		if hero.stage == 2:
			if hero.realm in [0, 3]:
				if not await _service("Alchemist") or not _press("Buy Foundation Pill" if hero.realm == 0 else "Buy Soul Elixir") or not await _exit_to(home):
					return false
			if hero.realm in [2, 3]:
				if not await _service("Pillar Hall") or not _press("Request an Audience") or not await _exit_to(home):
					return false
			return true
		if hero.get_item_count("stage_pill") == 0:
			if not await _service("General Shop") or not _press("Buy Stage Pill") or not await _exit_to(home):
				return false
		if not await _service("Meditation Hall") or not _press("Stage Breakthrough") or not await _exit_to(home):
			return false
	return _stop("Stage attempt limit")


func _contact(id: String) -> bool:
	if not await _at_contact(id):
		return _stop("Cannot reach " + id)
	_drain_scene()
	return true


func _win_at(id: String) -> bool:
	for attempt: int in 25:
		if not await _contact(id):
			return false
		if await _fight():
			return true
		if _failed:
			return false
		if hero.total_days < hero.tribulation_cooldown_until_day:
			var site := StoryWorldBindings.SHELTER if hero.realm == 0 else _game._current_map.id
			var host := StoryWorldBindings.host_site(site, hero)
			if hero.realm == 0 and not await _exit_to(site):
				return false
			var room := str(_game._current_map.warps.values().filter(
				func(link: Dictionary) -> bool: return "@" in link["target_map"])[0]["target_map"])
			if not await _exit_to(room) or not await _exit_to(host["town"]) or not await _service("Meditation Hall"):
				return false
			while hero.total_days < hero.tribulation_cooldown_until_day:
				if not _press("Meditate"):
					return false
			if not await _exit_to(host["town"]):
				return false
			await _enter_from_town(site)
			if hero.realm == 0:
				await _interact(_door(StoryWorldBindings.ROAD))
	return _stop("Retry limit for " + id)


func _chapter(realm: int) -> bool:
	var first := realm == 0
	var site := StoryWorldBindings.SHELTER if first else str(StoryRegionalMaps.SITES[realm]["id"])
	var town: String = StoryWorldBindings.host_site(site, hero)["town"]
	if not await _travel(town):
		return false
	if first:
		await _interact(_door(_room("Pillar Hall")))
		if not await _contact("service") or not await _exit_to(home):
			return false
	var room := await _enter_from_town(site)
	if first:
		await _interact(_door(StoryWorldBindings.ROAD))
	elif not await _contact(site + ":briefing"):
		return false
	if not await _win_at("c01_deng" if first else site + ":expedition"):
		return false
	if first:
		await _interact(_door(site))
		await _interact(_fixture("story_order"))
		_game._dialogue_box.cancel()
	else:
		for index: int in 2:
			await _interact(_fixture("story_evidence", "index", index))
			_game._dialogue_box.cancel()
	if not await _contact("c01_ruan" if first else site + ":testimony"):
		return false
	if realm == 8:
		return await _finish_oath()
	if realm == 6:
		await _interact(_fixture("story_void_anchor"))
		_game._dialogue_box.cancel()
	if not await _exit_to(room) or not await _exit_to(town):
		return false
	if realm == 5:
		if not await _materials():
			return false
		await _enter_from_town(site)
		await _interact(_fixture("story_authenticate"))
		_game._dialogue_box.cancel()
		if not await _exit_to(room) or not await _exit_to(town):
			return false
	if not await _travel(home) or not await _prepare() or not await _travel(town):
		return false
	await _enter_from_town(site)
	if first:
		await _interact(_door(StoryWorldBindings.ROAD))
	if not await _win_at("c01_duan" if first else site + ":challenge"):
		return false
	if first:
		await _interact(_door(site))
	if not await _contact("c01_ruan" if first else site + ":resolution"):
		return false
	return await _exit_to(room) and await _exit_to(town) and await _travel(home)


func _materials() -> bool:
	var item: String = ["", "maw_treasure", "core_orb", "soul_aura", "spirit_trial", "dao_fragment"][hero.realm]
	var target: int = [0, 4, 6, 1, 3, 3][hero.realm]
	var local := hero.realm in [1, 2]
	if local:
		if not await _rift(0 if hero.realm == 1 else 2):
			return false
	else:
		_game._show_campaign_panel("Quests")
	for attempt: int in 40:
		if hero.get_item_count(item) >= target and (hero.realm != 3 or campaign._has_items(campaign._choice_items("Heaven Soul"))):
			campaign.walk_requested.emit()
			return true
		if local and not _pick_depth(4):
			return false
		if not _press("Quick Hunt" if local else "Material expedition"):
			return false
		await _fight()
		if _failed:
			return false
	return _stop("Material expedition limit")


func _prepare() -> bool:
	if hero.realm == 4:
		if not await _service("School Hall"):
			return false
		if not _press("Accept Chain Lightning") or not _press("Accept Quick Crackle") or not await _exit_to(home):
			return false
		if not await _rift(4) or not _pick_depth(1):
			return false
		for i: int in 24:
			if not _press("Quick Hunt"):
				return false
			await _fight()
			if _failed:
				return false
			for id: String in hero.deck:
				hero.upgrade_card(id)
			if hero.stones >= 400 and hero.campaign["quests"]["thunder_s4"] >= 1:
				break
		if not await _exit_to(home) or not await _service("School Hall"):
			return false
		for id: String in ["thunder_s4", "thunder_s3"]:
			if hero.campaign["quests"][id] >= TianxuQuests.OBJECTIVES[id][1]:
				if not _press("Claim " + CardDatabase.get_card(id).display_name):
					return false
		for id: String in ["thunder_s1", "thunder_s4", "thunder_s3", "thunder_s2"]:
			var index := hero.deck.find("universal_qi_shield")
			if index >= 0 and campaign._card_unlocked(id) and hero.deck.count(id) < mini(Config.MAX_COPIES_PER_CARD, hero.collection.get(id, 0)):
				hero.deck[index] = id
		if not await _exit_to(home):
			return false
	for id: String in hero.deck:
		hero.upgrade_card(id)
	if not DeckRules.validate(hero.deck, hero.realm, CardDatabase.get_all_cards())["ok"]:
		return _stop("Invalid loadout")
	print("Training ", hero.deck, " ", hero.upgrades)
	if hero.realm in [1, 2, 3, 4] and not await _materials():
		return false
	if hero.realm == 1:
		if not await _service("Alchemist") or not _press("Brew Condensation") or not await _exit_to(home):
			return false
	for card: String in hero.deck:
		hero.upgrade_card(card)
	print("Preparing ", hero.realm, " equipped upgrades ", hero.upgrades)
	_game._show_campaign_panel("Quests")
	var paths := campaign._path_options()
	if not paths.is_empty() and not _press(paths.back() if hero.realm != 6 else "HP + ATK"):
		return false
	if not _press("Prepare for the realm boss"):
		return false
	campaign.walk_requested.emit()
	return true


func _finish_oath() -> bool:
	for ward: Array in StoryFinalMaps.WARDS:
		await _interact(_fixture("story_ward", "ward", ward[0]))
		_game._dialogue_box.cancel()
	await _interact(_door(StoryFinalMaps.THRONE))
	await _interact(_fixture("story_final"))
	_drain_scene()
	if not _press(goal):
		return false
	for attempt: int in 30:
		var won := await _fight()
		if _failed:
			return false
		await get_tree().process_frame
		if won and ChapterProgress.completed_quests(hero) == 4:
			await _interact(_door(StoryFinalMaps.ENDING))
			await _interact(_fixture("story_ending"))
			_drain_scene()
			return true
		if not campaign._screen.visible and not await _contact("c09_ravak"):
			return false
	return _stop("Final retry limit")


func _travel(destination: String) -> bool:
	if hero.map_id == destination:
		return true
	if hero.realm >= 3 and hero.campaign["visited"].has(destination):
		await _interact(_fixture("network"))
		campaign._select_dominion(destination.get_slice("_", 0))
		if not _press("Travel to " + str(campaign._settlements[destination]["name"])):
			return false
		return await _exit_to(destination)
	if roads.region.size == Vector2i.ZERO:
		_build_roads()
	for retry: int in 300:
		var start := _game._current_map.world_origin + _game._player_actor.tile_pos
		var target := _game._exterior.outside(destination, "south") + Vector2i.UP * 2
		var route := roads.get_id_path(start, target)
		if route.is_empty():
			return _stop("No road from %s to %s" % [start, target])
		for point: Vector2i in route.slice(1):
			var delta := point - _game._current_map.world_origin - _game._player_actor.tile_pos
			_game._player_actor.face_direction(delta, false)
			await _game._handle_move_input(delta)
			while _game._input_locked:
				await get_tree().process_frame
			if is_instance_valid(_game._pending_world_duelist):
				for click: int in 3:
					if is_instance_valid(_game._pending_world_duelist):
						_game._dialogue_box.advance()
				if not await _fight():
					if _failed:
						return false
					break
			if _game._current_map.id == destination:
				return true
			if _game._current_map.world_origin + _game._player_actor.tile_pos != point:
				if retry < 4 or retry % 25 == 0:
					print("Road blocked at ", point, " from ", _game._player_actor.tile_pos, " in ", _game._current_map.id)
				roads.set_point_solid(point)
				break
	return _stop("Travel retry limit")


func _build_roads() -> void:
	# Use the same composed street and pass geometry as the exterior check.
	var exterior := _game._exterior
	roads.region = Rect2i(Vector2i.ZERO, TianxuMaps.WORLD_SIZE)
	roads.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	roads.update()
	roads.fill_solid_region(roads.region)
	for y: int in range(0, TianxuMaps.WORLD_SIZE.y, 64):
		for x: int in range(0, TianxuMaps.WORLD_SIZE.x, 64):
			var block := Rect2i(x, y, 64, 64)
			var map := exterior.window(block.get_center())
			for gy: int in range(y, y + 64):
				for gx: int in range(x, x + 64):
					var point := Vector2i(gx, gy)
					var code := map.get_tile_char(point - map.world_origin)
					if code in [":", "="] or (code in [".", "g", "F", ",", "R"] and exterior.area_at(point) != TianxuMaps.WORLD_ID):
						roads.set_point_solid(point, false)
			for item: Dictionary in map.npcs + map.pickups:
				var pos: Vector2i = item["pos"] + map.world_origin
				if block.has_point(pos):
					roads.set_point_solid(pos)
	for id: String in exterior.areas:
		var rect: Rect2i = exterior.areas[id]
		var part := exterior.area(id)
		for y: int in rect.size.y:
			for x: int in rect.size.x:
				if x != 0 and y != 0 and x != rect.size.x - 1 and y != rect.size.y - 1:
					continue
				var tile := Vector2i(x, y)
				if not part.warps.get(part.pos_key(tile), {}).has("road_lane"):
					roads.set_point_solid(rect.position + tile)
	roads.fill_solid_region(exterior.areas["wind_city"])
