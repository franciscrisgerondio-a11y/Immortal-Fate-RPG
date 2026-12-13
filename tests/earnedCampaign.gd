extends "res://tests/storyWorldRunner.gd"

# The campaign uses screen visibility and input signals even without a display.
# Keep those contracts without constructing cards, sprites or history widgets.
class HeadlessStage:
	extends BattleStage

	func _ready() -> void:
		pass

	func configure(_player: String, _enemy: String) -> void:
		pass


class HeadlessScreen:
	extends BattleScreen

	func _ready() -> void:
		hide()
		battle_stage = HeadlessStage.new()
		add_child(battle_stage)

	func render_state(_state: BattleState, _input_enabled: bool) -> void:
		pass

	func set_location(_location: String) -> void:
		pass

	func configure_assist(_cards: Array[String], _ready_round: int) -> void:
		pass

	func reset_history() -> void:
		pass

	func record_ai_decision(
		_round: int, _fighter: String, _elapsed: float, _plans: int = -1,
		_states: int = 0, _breakdown: Array[String] = []
	) -> void:
		pass

	func set_background(_id: String) -> void:
		pass

	func set_fighter_portraits(_player: String, _enemy: String) -> void:
		pass

	func style_enemy_hp(_boss: bool) -> void:
		pass


class HeadlessBattle:
	extends BattleController

	# Preserve the combat evidence used by quest conditions.
	func _play_events(events: Array[BattleEvent]) -> void:
		if not events.is_empty():
			_campaign_events.append_array(events)
			_snapshot_campaign_combat()

# Drive the actual campaign from New Game in an isolated user-data directory.
var hero: PlayerProfile
var campaign: TianxuCampaign
var pilot: MinimaxAgent
var battles := 0
var losses := 0
var moves := 0
var goal := "Defy"
var school := "thunder"
var preset := "Vanguard"
var chapters := 9
var started := Time.get_ticks_msec()
var resumed := false
var active_request := ""
var home: String
var roads := AStarGrid2D.new()
const CHECKPOINT := "user://earned_chapter.json"


func _record(row: Dictionary) -> void:
	row.merge({"school": school, "preset": preset, "oath": goal.to_lower(), "day": hero.total_days,
		"chapter": mini(9, hero.realm + 1), "battles": battles, "defeats": losses,
		"elapsed_ms": Time.get_ticks_msec() - started, "resumed": resumed})
	print("PLAYTEST ", JSON.stringify(row))


func _option(key: String, fallback: String) -> String:
	var prefix := "--" + key + "="
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(prefix):
			return arg.trim_prefix(prefix)
	return fallback


func _stop(reason: String) -> bool:
	if not _failed:
		_record({"type": "failed", "reason": reason, "map": _game._current_map.id})
		push_error("FAIL: %s at %s, chapter %d, %d quests, %d stones, day %d" % [
			reason, _game._current_map.id, hero.realm + 1, ChapterProgress.completed_quests(hero), hero.stones, hero.total_days])
	_failed = true
	get_tree().quit(1)
	return false


func _try_press(label: String) -> bool:
	for button: Node in campaign._list.find_children("*", "Button", true, false):
		if button is Button and button.text.begins_with(label) and not button.disabled:
			button.pressed.emit()
			return true
	return false


func _press(label: String) -> bool:
	return _try_press(label) or _stop("No enabled '%s' in %s. %s" % [label, campaign._section, campaign._message])


func _run() -> void:
	if "--catalog" in OS.get_cmdline_user_args():
		print("PLAYTEST ", JSON.stringify({"type": "catalog", "schools": SchoolCards.NAMES.keys(),
			"presets": TitleScreen.PRESET_DESCRIPTIONS.keys(), "realms": Config.REALM_COUNT,
			"requests": TianxuQuests.OBJECTIVES, "deadline": TianxuWorld.BREACH_DAYS}))
		get_tree().quit()
		return
	school = _option("school", school)
	preset = _option("preset", preset)
	chapters = int(_option("chapters", "9"))
	if school not in SchoolCards.NAMES or preset not in TitleScreen.PRESET_DESCRIPTIONS or chapters not in range(1, 10):
		push_error("Invalid school, stat preset or chapter limit.")
		get_tree().quit(1)
		return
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
	resumed = resume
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
				if option.get_item_metadata(i) in [school, preset]:
					option.select(i)
		title._begin_button.pressed.emit()
		_drain_scene()
	campaign = _game._campaign
	if "--animated" not in OS.get_cmdline_user_args():
		campaign._battle.free()
		campaign._screen.free()
		campaign._screen = HeadlessScreen.new()
		campaign.add_child(campaign._screen)
		campaign._battle = HeadlessBattle.new()
		campaign.add_child(campaign._battle)
		campaign._battle.setup(campaign._screen, campaign.profile, campaign._cultivation, campaign._realms, campaign._rng)
		campaign._battle.campaign_completed.connect(campaign._resolve_battle)
	hero = _game._profile
	home = StoryWorldBindings.home(hero)
	if hero.main_school != school or hero.stat_preset != preset or (not resume and hero.get_stage_index() != 1) or hero.realm >= chapters:
		_stop("Unexpected starting character")
		return
	pilot = MinimaxAgent.new(CardDatabase.get_all_cards(), [4.0, 0.35, 0.05, 0.15, 1.0, 0.3], 1, true)
	pilot.node_limit = 450
	pilot.beam_width = 6
	Engine.time_scale = 12.0
	print("Resuming " if resume else "New campaign ", home, " ", hero.stat_preset, " ", goal)
	_record({"type": "start", "stage": hero.get_stage_index()})
	for realm: int in range(hero.realm, chapters):
		if not resume:
			if not await _cultivate():
				return
		resume = false
		if hero.realm != realm or hero.stage != 2 or not hero.bottleneck:
			_stop("Missing earned Late-stage bottleneck")
			return
		var file := FileAccess.open(CHECKPOINT, FileAccess.WRITE)
		if file == null:
			_stop("Cannot write the chapter checkpoint")
			return
		file.store_string(JSON.stringify({"profile": hero.to_dict(), "battles": battles, "losses": losses, "moves": moves}))
		file.close()
		if not await _after_training():
			return
		if not await _chapter(realm):
			return
		if not ChapterProgress.chapter_completed(hero, realm):
			_stop("Incomplete chapter")
			return
		print("PASS chapter %d, day %d, %d fights, %d defeats, %d stones" % [
			realm + 1, hero.total_days, battles, losses, hero.stones])
		_record({"type": "chapter", "chapter": realm + 1, "stones": hero.stones})
	var saved := PlayerProfile.new()
	if not SaveService.load_game(saved) or saved.main_school != school or saved.stat_preset != preset:
		_stop("Saved build mismatch")
		return
	if chapters == 9 and (saved.ending != goal.to_lower() or not ChapterProgress.identity_revealed(saved)):
		_stop("Saved ending mismatch")
		return
	for realm: int in chapters:
		var entry := ChapterProgress.chapter_state(saved, realm)
		if not ChapterProgress.chapter_completed(saved, realm) or not entry.get("mission_won", false) or entry.get("legacy_import", false):
			_stop("Missing saved chapter %d" % (realm + 1))
			return
	_record({"type": "campaign", "chapters": chapters, "ending": saved.ending, "moves": moves, "verified": not _failed})
	print("PASS earned ", saved.ending, ", ", moves, " player actions")
	get_tree().quit(1 if _failed else 0)


func _after_training() -> bool:
	return true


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
	# Fast retries can otherwise run hundreds of fights in one engine frame.
	# Yield outside Minimax so deferred calls and queued frees can drain.
	if battle is HeadlessBattle:
		await get_tree().process_frame
	while battle._busy:
		watchdog += 1
		if watchdog > 30000:
			return _stop("Opening turn stalled against " + label)
		await get_tree().process_frame
	if BattleEngine.can_mulligan(board, 0):
		var swap: Array[int] = []
		var hand: Array = board.combatants[0]["hand"]
		for i: int in hand.size():
			if (hand[i] in ["universal_qi_shield", school + "_s2"] or (hand[i] == school + "_m" and not battle._enemy.is_boss)) and swap.size() < 2:
				swap.append(i)
		if not swap.is_empty():
			battle._on_mulligan_requested(swap)
	while not board.battle_over:
		watchdog += 1
		if watchdog > 30000:
			return _stop("Battle stalled against " + label)
		if battle._busy or board.active_side != 0 or (battle is HeadlessBattle and watchdog % 16 == 0):
			await get_tree().process_frame
			continue
		if plan.is_empty():
			var footwork: int = board.combatants[0]["hand"].find(school + "_m")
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
			"basic_strike":
				if active_request in ["spear_s4", "spear_d1", "sword_s4"]:
					plan.clear()
					await battle._on_end_turn_requested()
				else:
					await battle._on_basic_strike_requested()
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
	_record({"type": "battle", "kind": kind, "opponent": label, "won": board.winner_side == 0,
		"rounds": board.round_number, "boss": battle._enemy.is_boss, "enemy_hp": board.combatants[1]["hp"],
		"request": active_request})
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
		for suffix: String in ["_s4", "_s3"]:
			_try_press("Accept " + CardDatabase.get_card(school + suffix).display_name)
		if not await _exit_to(home):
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
			if hero.stones >= 400 and hero.campaign["quests"].get(school + "_s4", 0) >= 1:
				break
		if not await _exit_to(home) or not await _service("School Hall"):
			return false
		for id: String in [school + "_s4", school + "_s3"]:
			if not campaign._card_unlocked(id) and hero.campaign["quests"].get(id, 0) >= TianxuQuests.OBJECTIVES[id][1]:
				if not _claim(id):
					return false
		for id: String in [school + "_s1", school + "_s4", school + "_s3", school + "_s2"]:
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
	if not paths.is_empty() and not _press(_choice(paths)):
		return false
	if not _press("Prepare for the realm boss"):
		return false
	campaign.walk_requested.emit()
	return true


func _choice(paths: Array[String]) -> String:
	return "HP + ATK" if hero.realm == 6 else paths.back()


func _claim(id: String) -> bool:
	if not _press("Claim " + CardDatabase.get_card(id).display_name):
		return false
	if not campaign._card_unlocked(id) or hero.collection.get(id, 0) < 1:
		return _stop("Missing reward " + id)
	_record({"type": "claim", "id": id, "progress": hero.campaign["quests"][id]})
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


func _travel(destination: String, walk_only := false) -> bool:
	if _game._current_map.id == destination:
		return true
	if not walk_only and hero.realm >= 3 and hero.campaign["visited"].has(destination) and destination.ends_with("_city") and _game._current_map.id.ends_with("_city"):
		await _interact(_fixture("network"))
		campaign._select_dominion(destination.get_slice("_", 0))
		if not _press("Travel to " + str(campaign._settlements[destination]["name"])):
			return false
		return await _exit_to(destination)
	if _game._current_map.id == "wind_city":
		if not await _leave_galehaven():
			return false
	if roads.region.size == Vector2i.ZERO:
		_build_roads()
	for retry: int in 300:
		var start := _game._current_map.world_origin + _game._player_actor.tile_pos
		var route: Array[Vector2i] = []
		for side: String in ["east", "south", "west", "north"]:
			var target := _game._exterior.outside(destination, side)
			var outward: Vector2i = TianxuMaps.TOWN_GATES[side]
			if roads.is_point_solid(target):
				continue
			var path := roads.get_id_path(start, target)
			if not path.is_empty():
				path.append(target - outward)
				route = path
				break
		if route.is_empty():
			return _stop("No road from %s to %s" % [start, destination])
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


func _leave_galehaven() -> bool:
	# The capital uses an enlarged local map. Walk to the inside of the
	# eastern lip before resuming pathfinding on the mainland grid.
	var city := _game._current_map
	var gate := Vector2i(-1, -1)
	for key: String in city.warps:
		var warp: Dictionary = city.warps[key]
		if warp.get("entry_direction") == Vector2i.RIGHT and warp.get("road_lane") == 0:
			gate = Vector2i(key.get_slice(",", 0).to_int(), key.get_slice(",", 1).to_int())
			break
	if gate.x < 0:
		return _stop("No eastern gate in Galehaven")
	await _interact(gate)
	for step: int in 4:
		if _game._current_map != city:
			return true
		_game._player_actor.face_direction(Vector2i.RIGHT, false)
		await _game._handle_move_input(Vector2i.RIGHT)
	return _stop("Unable to leave Galehaven")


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
					if code in [":", "=", ".", "g", "F", ",", "R"]:
						roads.set_point_solid(point, false)
						if code not in [":", "="] and exterior.area_at(point) == TianxuMaps.WORLD_ID:
							roads.set_point_weight_scale(point, 8.0)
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
