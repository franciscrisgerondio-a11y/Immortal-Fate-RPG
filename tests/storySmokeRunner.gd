extends Node

const FRAME_LIMIT: int = 720

var _failed: bool = false


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var game: GameController = GameController.new()
	add_child(game)
	game._title_screen.boss_duels_requested.emit()
	var duels: BossDuelsScreen = game._ui_layer.get_child(game._ui_layer.get_child_count() - 1)
	duels._show_roster(true)
	var boss_count: int = duels._list.get_child_count() - 1
	var all_available: bool = true
	for child: Node in duels._list.get_children():
		if child is Button and child.disabled:
			all_available = false
	var first_boss: Button = duels._list.get_child(1)
	first_boss.pressed.emit()
	_check("boss trial opens every boss and starts a fixed duel", boss_count == 19 and all_available
		and duels._battle._state.combatants[1]["name"] == TianxuWorld.ECHOES[0])
	var altar_backdrop: Texture2D = duels._battle._screen._backdrop.texture
	_check("the Echo trial uses its altar backdrop",
		altar_backdrop != null and altar_backdrop.resource_path.contains("BB04-02"))
	var stage: BattleStage = duels._battle._screen.battle_stage
	_check("the boss trial binds both combatants to the new sprite sheets",
		stage._fighters[0].sprite_frames.has_animation(&"attack")
		and stage._fighters[1].sprite_frames.has_animation(&"cast"))
	await get_tree().process_frame
	var battle_body: ScrollContainer = stage.get_parent().get_parent() as ScrollContainer
	_check("the whole fighter stage fits above the hand",
		battle_body.get_global_rect().encloses(stage.get_global_rect()))
	var all_art_effects: bool = true
	for card: CardDef in CardDatabase.get_all_cards().values():
		if SchoolCards.NAMES.has(card.school_id):
			all_art_effects = all_art_effects and AssetRegistry.has_asset("sprite_art_" + card.id)
	_check("every school card resolves to an effect and sheets slice into eight frames",
		all_art_effects and AssetRegistry.get_sheet_frames("sprite_art_sword_a3").size() == 8)
	_check("all 28 status medallions render with live stacks", _check_status_icons(duels._battle._screen))
	_check("enemy-turn hand can be inspected and tucked without playing a card",
		await _check_enemy_hand(duels._battle._state.clone()))
	duels._leave_duel()
	duels.closed.emit()
	game._title_screen._story_name.text = "Aster"
	game._title_screen._world_seed.text = "740234"
	game._title_screen._appearance_choice.select(1)
	game._title_screen.story_requested.emit()
	var campaign: TianxuCampaign = game._ui_layer.get_child(game._ui_layer.get_child_count() - 1)
	var profile: PlayerProfile = campaign.profile
	for advance: int in range(12):
		if game._state != GameController.GameState.DIALOGUE:
			break
		game._dialogue_box.advance()
	_check("new story and clock", profile.is_campaign() and profile.given_name == "Aster"
		and profile.map_id == "sword_city" and campaign._days_left() == TianxuWorld.HARVEST_DAYS
		and profile.get_stage_max_xp() == 1200 and profile.get_max_hp() == 824)
	_check("world and card quest data", campaign._settlements.size() == 48 and TianxuWorld.MAW_NAMES.size() == 9
		and TianxuQuests.OBJECTIVES.size() == 96 and TianxuWorld.ascension_map(7).npcs.is_empty()
		and TianxuWorld.trip_cost(campaign._settlements["wind_city"], campaign._settlements["fire_city"], false) == 5)
	_check("campaign starts in a 64 × 64 walkable city", game._state == GameController.GameState.OVERWORLD
		and game._current_map.id == "sword_city" and game._current_map.get_width() == 64 and game._current_map.get_height() == 64)
	var ground: TileMapLayer = game._map_view.ground_layer
	var cell_size: Vector2 = Vector2(ground.tile_set.tile_size) * ground.scale
	var player_sprite: AnimatedSprite2D = game._player_actor.sprite
	var player_frame: Texture2D = player_sprite.sprite_frames.get_frame_texture(&"idle_down", 0)
	_check("high-resolution terrain and characters fit the movement grid",
		cell_size.is_equal_approx(Vector2.ONE * Config.TILE_SIZE)
		and game._map_view._miasma_layer.scale == ground.scale
		and is_equal_approx(player_frame.get_height() * player_sprite.scale.y, Config.TILE_SIZE * 2.0))
	var new_character_art: bool = AssetRegistry.sprite_preview("su_lanqing") != null
	for id: String in AssetRegistry.TOWN_RESIDENTS:
		new_character_art = new_character_art and AssetRegistry.sprite_preview(id) != null
	_check("townsfolk and Su Lanqing have loaded portraits", new_character_art)
	_check("the selected hero supplies the portrait and directional walk frames",
		profile.appearance == 1 and game._player_actor.asset_id == "hero_female"
		and game._player_actor.portrait == AssetRegistry.sprite_preview("hero_female")
		and player_sprite.sprite_frames.get_frame_count(&"walk_side") == 4)
	_check("overworld shows a separate Main Quest and Side Quests tracker", game._quest_tracker.visible
		and "Foundation" in game._quest_tracker._main.text and game._quest_tracker._side.text == "No active side quests.")
	_check_world_area(game._world_generator)
	await get_tree().process_frame
	var gate: Vector2i = (game._current_map.spawns["rift"] as Vector2i) + Vector2i.UP
	_click_world_tile(game, gate, MOUSE_BUTTON_LEFT)
	for frame: int in range(FRAME_LIMIT):
		if game._state == GameController.GameState.CAMPAIGN_PANEL:
			break
		await get_tree().process_frame
	_check("left click walks to the Rift Gate before opening its panel", game._state == GameController.GameState.CAMPAIGN_PANEL
		and campaign._at_rift_gate and game._player_actor.tile_pos.distance_squared_to(gate) == 1)
	_click_world_tile(game, gate, MOUSE_BUTTON_RIGHT)
	_check("right click closes the panel", game._state == GameController.GameState.OVERWORLD)
	var city_door: Vector2i = Vector2i(32, 63)
	game._load_campaign_map("sword_city", city_door + Vector2i.UP)
	await _walk_one(game, Vector2i.DOWN, &"move_down", TianxuMaps.WORLD_ID)
	_check("leaving a city on foot is free", game._current_map.id == TianxuMaps.WORLD_ID and profile.time_slot == 0)
	var pass_id: String = "pass_sword_fist"
	var border: Dictionary = game._world_generator.passes[pass_id]
	game._load_world_at(border["a"] - Vector2i.RIGHT)
	await _walk_one(game, Vector2i.RIGHT, &"move_right", pass_id)
	_check("entering a Border Pass spends one slot", game._current_map.id == pass_id and profile.time_slot == 1)
	game._load_campaign_map(pass_id, Vector2i(10, 1))
	await _walk_one(game, Vector2i.UP, &"move_up", TianxuMaps.WORLD_ID)
	_check("the far pass exit is free and reaches the neighboring dominion", profile.time_slot == 1
		and TianxuMaps.dominion_at(game._saved_world_tile()) == "fist")
	var village_tile: Vector2i = game._world_generator.anchors["fist_village1"]
	game._load_world_at(village_tile - Vector2i.RIGHT)
	await _walk_one(game, Vector2i.RIGHT, &"move_right", "fist_village1")
	_check("the new village charges a second slot", game._current_map.id == "fist_village1"
		and profile.map_id == "fist_village1" and profile.time_slot == 2)
	game._walk_into_maw(1, 1)
	game._walk_into_maw(0, 2)
	_check("higher Maw zones and uncleared depths stay locked", game._current_map.id == "fist_village1")
	var village_gate: Vector2i = game._current_map.spawns["rift"]
	game._load_campaign_map("fist_village1", village_gate)
	game._player_actor.face_direction(Vector2i.UP, false)
	game._try_interact()
	var enter_depth: Button = campaign._list.get_child(0) as Button
	if enter_depth != null and not enter_depth.disabled:
		enter_depth.pressed.emit()
	_check("Rift Gates open separate 45 × 45 depths for free", game._current_map.id == "maw_0_1"
		and game._current_map.get_width() == 45 and game._current_map.get_height() == 45 and profile.time_slot == 2)
	game._visit_campaign_settlement("fist_village1")

	var reward_before: int = profile.stones
	campaign.offer_village_dispatch()
	game._enter_overworld()
	_check("village dispatch appears in the tracker", "Dispatch from" in game._quest_tracker._side.text)
	var origin: String = profile.map_id
	profile.map_id = "fist_city"
	var delivered: int = campaign.deliver_village_dispatches()
	_check("capital turn-in pays once", delivered == 1 and campaign.deliver_village_dispatches() == 0
		and profile.stones == reward_before + Config.VILLAGE_DISPATCH_REWARD)
	profile.map_id = origin

	var enemy: EnemyGenome = TianxuWorld.hunt_enemy(0, 1, 0)
	enemy.starting_hp_fraction = 0.01
	campaign._encounter = {"kind": "hunt", "enemy": enemy, "zone": 0, "depth": 1}
	campaign._begin_battle()
	for frame: int in range(FRAME_LIMIT):
		if not campaign._battle._busy:
			break
		await get_tree().process_frame
	_check("Rift Gate starts a card battle", campaign._screen.visible and campaign._battle._state != null)
	var maw_backdrop: Texture2D = campaign._screen._backdrop.texture
	_check("the Hollow Maw hunt uses its zone backdrop",
		maw_backdrop != null and maw_backdrop.resource_path.contains(
			BattleBackdrops.for_maw(int(campaign._encounter["zone"]))
		))
	campaign._screen.basic_strike_requested.emit()
	for frame: int in range(FRAME_LIMIT):
		if not campaign._screen.visible:
			break
		await get_tree().process_frame
	_check("hunt rewards and time", int(profile.campaign["clears"].get("0:1", 0)) == 1 and profile.time_slot == 0 and profile.total_days == 2 and profile.xp == 21)

	var before: int = campaign._days_left()
	campaign._seclude(30)
	_check("seclusion uses days and earns XP", campaign._days_left() == before - 30 and profile.xp == 525)
	profile.stage = 2
	profile.bottleneck = true
	profile.next_gate_choice = "Mortal"
	profile.add_item("foundation_pill", 1)
	_check("realm altar requires final seclusion", not campaign._gate_blocker(true).is_empty())
	profile.campaign["quests"]["seclusion_0"] = true
	_check("completed chain enables Echo", campaign._gate_blocker(true).is_empty() and TianxuWorld.echo(profile).display_name == "Echo of the Hollow Disciple")
	campaign._win_echo()
	_check("Echo victory consumes gate items", profile.realm == 1 and profile.stage == 0
		and profile.get_item_count("foundation_pill") == 0 and profile.campaign["story_flags"].has("echo_1"))

	var restored: PlayerProfile = PlayerProfile.new()
	restored.from_dict(JSON.parse_string(JSON.stringify(profile.to_dict())))
	_check("campaign save round trip", restored.is_campaign() and restored.given_name == "Aster"
		and restored.map_id == profile.map_id and restored.campaign["world_seed"] == "740234"
		and restored.campaign["clears"]["0:1"] == 1)
	profile.stones += 100
	profile.add_item("stage_pill", 1)
	profile.bottleneck = true
	profile.breakthrough_fail_count = 3
	var start_day: int = profile.total_days
	campaign._stage_breakthrough()
	_check("three-day stage breakthrough and pity", profile.total_days == start_day + 3 and profile.stage == 1)
	profile.total_days += TianxuWorld.HARVEST_DAYS
	campaign._after_action(1)
	_check("Harvested ending", profile.ending == "Harvested" and campaign._save_button.disabled)
	TianxuCampaign.begin_profile(profile, "sword", "Balanced", "Aster", 0)
	profile.realm = 8
	profile.stage = 2
	profile.campaign["harvest_start"] = 1
	profile.total_days = TianxuWorld.HARVEST_DAYS + 1
	campaign.hide()
	campaign._after_action(1)
	_check("Harvest Day opens the required path choice", campaign.visible and campaign._section == "Quests")
	profile.total_days -= 1
	profile.time_slot = 2
	profile.campaign["path"] = "Bind"
	campaign._encounter = {"kind": "final", "enemy": TianxuWorld.hunt_enemy(8, 10, 0)}
	campaign._resolve_battle(false, BattleState.new(), [])
	_check("final defeat on the deadline ends the story", profile.ending == "Harvested" and campaign._encounter.is_empty())
	for path: String in ["Bind", "Obey", "Defy"]:
		TianxuCampaign.begin_profile(profile, "sword", "Balanced", "Aster", 0)
		profile.realm = 8
		profile.stage = 2
		profile.campaign["path"] = path
		campaign._win_final()
		var expected: Dictionary = {"Bind": "The Last Lantern", "Obey": "The Beast Throne", "Defy": "The Sovereign"}
		_check(path + " ending", profile.ending == expected[path])
	_check("Sovereign is stage index 28", profile.get_stage_index() == 28)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 42
	var cards: Dictionary = CardDatabase.get_all_cards()
	var board: BattleState = BattleEngine.create_initial_state(profile, TianxuWorld.hunt_enemy(8, 10, 0), cards, rng)
	var hand: Array = board.combatants[0]["hand"]
	hand.append("blade_s3")
	var applied: Array[BattleEvent] = BattleEngine.play_card(board, 0, 0, cards, rng, true)
	_check("Pillar Assist uses no Qi or deck slot", not applied.is_empty()
		and board.combatants[0]["qi"] == 0 and board.cards_played_this_turn == 0
		and not (board.combatants[0]["discard_pile"] as Array).has("blade_s3"))
	get_tree().quit(1 if _failed else 0)


func _click_world_tile(game: GameController, tile: Vector2i, button: MouseButton) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = button
	event.position = (game._world_root.get_global_transform_with_canvas() * ((Vector2(tile) + Vector2(0.5, 0.5)) * Config.TILE_SIZE)) * Config.WORLD_RENDER_SCALE
	event.pressed = true
	get_viewport().push_input(event, true)
	var release: InputEventMouseButton = event.duplicate()
	release.pressed = false
	get_viewport().push_input(release, true)


func _walk_one(game: GameController, direction: Vector2i, action: StringName, expected_map: String) -> void:
	game._player_actor.face_direction(direction, false)
	Input.action_press(action)
	for frame: int in range(FRAME_LIMIT):
		if game._current_map.id == expected_map:
			break
		await get_tree().process_frame
	Input.action_release(action)


func _check_world_area(generator: TianxuMaps) -> void:
	var valid: bool = TianxuMaps.WORLD_SIZE == Vector2i(1280, 960)
	valid = valid and generator.anchors.size() == 48 and generator.passes.size() == 17
	for zone: int in range(TianxuMaps.DEPTH_SIDES.size()):
		var map: MapDef = generator.depth_map(zone, 1)
		valid = valid and map.get_width() == TianxuMaps.DEPTH_SIDES[zone] and map.get_height() == map.get_width()
	for id: String in generator.anchors:
		var town: MapDef = generator.settlement(id)
		var expected_size: int = 64 if id.ends_with("_city") else 32
		valid = valid and town.get_width() == expected_size and town.get_height() == expected_size and not town.locations.is_empty()
	var city: Vector2i = generator.anchors["sword_city"]
	var window: MapDef = generator.walk_window(city)
	var regenerated: TianxuMaps = TianxuMaps.new(generator.seed_value, generator.places)
	var replay: MapDef = regenerated.walk_window(city)
	valid = valid and window.get_width() == 96 and window.get_height() == 96 and window.rows == replay.rows
	_check("seeded mainland has 48 settlements, 17 passes and separate Maw depth sizes", valid)


func _check(label: String, passed: bool) -> void:
	print("%s: %s" % ["PASS" if passed else "FAIL", label])
	_failed = _failed or not passed

func _check_enemy_hand(state: BattleState) -> bool:
	var screen := BattleScreen.new()
	add_child(screen)
	screen.show()
	var played: Array[int] = []
	screen.card_play_requested.connect(func(index: int) -> void: played.append(index))
	state.active_side = 1
	screen.render_state(state, false)
	await screen._hand_tween.finished
	var card: CardView = screen._hand_box.get_child(0)
	var tucked: bool = is_zero_approx(card.rotation) and is_equal_approx(screen._hand_pose, 1.0)
	card._play_button.pressed.emit()
	await screen._hand_tween.finished
	var inspected: bool = is_zero_approx(screen._hand_pose) and not is_zero_approx(card.rotation)
	screen.render_state(state, false)
	card._play_button.pressed.emit()
	await screen._hand_tween.finished
	var retucked: bool = is_equal_approx(screen._hand_pose, 1.0)
	state.active_side = 0
	screen.render_state(state, true)
	await screen._hand_tween.finished
	var restored: bool = is_zero_approx(screen._hand_pose)
	screen.queue_free()
	return tucked and inspected and retucked and restored and played.is_empty()


func _check_status_icons(screen: BattleScreen) -> bool:
	var fighter: Dictionary = {"statuses": {}, "shield": 50, "bleed_stacks": 2}
	for school: String in SchoolCombat.RULES:
		SchoolCombat.add(fighter, SchoolCombat.enemy_status(school), 1, 8)
		SchoolCombat.add(fighter, SchoolCombat.self_status(school), 1, 8)
	for key: String in ["evade", "freeze", "freeze_immunity"]:
		SchoolCombat.add(fighter, key, 1, 1)
	screen._render_statuses(screen._player_statuses, fighter, Config.WRATH_START_ROUND)
	var paths: Dictionary = {}
	var bleed_count: String = ""
	for child: Node in screen._player_statuses.get_children():
		var icon: TextureRect = child as TextureRect
		if icon == null or icon.texture == null:
			return false
		paths[icon.texture.resource_path] = true
		if not icon.tooltip_text.contains("\n"):
			return false
		if icon.texture.resource_path.ends_with("/bleed.png"):
			bleed_count = (icon.get_child(0) as Label).text
	screen._render_statuses(screen._enemy_statuses, {"statuses": {}, "shield": 0}, 1)
	return paths.size() == 28 and bleed_count == "3" and not screen._enemy_statuses.visible
