class_name GameController
extends Node

enum GameState {
	TITLE,
	OVERWORLD,
	DIALOGUE,
	BATTLE,
	MENU,
	BREAKTHROUGH,
	NPC_INTERACTION,
}

var _state: GameState = GameState.TITLE
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _profile: PlayerProfile = PlayerProfile.new()
var _realms: Array[RealmDef] = []
var _items: Dictionary = {}
var _enemies: Dictionary = {}
var _maps: Dictionary = {}
var _current_map: MapDef = null

var _world_root: Node2D = null
var _map_view: MapView = null
var _debug_overlay: DebugGridOverlay = null
var _player_actor: PlayerActor = null
var _camera: Camera2D = null
var _npcs: Array[NpcActor] = []

var _ui_layer: CanvasLayer = null
var _title_screen: TitleScreen = null
var _dialogue_box: DialogueBox = null
var _npc_interaction: NpcInteraction
var _selected_npc: NpcActor
var _battle_screen: BattleScreen = null
var _menu_screen: MenuScreen = null
var _shop_screen: ShopScreen = null
var _touch_controls: TouchControls = null
var _fade_rect: ColorRect = null

var _cultivation: CultivationController = null
var _battle_controller: BattleController = null

var _steps_since_encounter: int = 0
var _debug_user_override: int = -1
var _input_locked: bool = false
var _pending_battle_enemy_id: String = ""
var _pending_battle_flag_id: String = ""
var _pending_battle_tribulation: bool = false
var _dialogue_return_state: GameState = GameState.OVERWORLD


func _ready() -> void:
	_rng.seed = Config.DEFAULT_GAME_SEED + int(Time.get_unix_time_from_system())
	_realms = WorldCatalog.build_realms()
	_items = WorldCatalog.build_items()
	_enemies = WorldCatalog.build_enemies()
	_maps = WorldCatalog.build_maps()

	_cultivation = CultivationController.new()
	add_child(_cultivation)
	_cultivation.bind_profile(_profile)

	_build_world()
	_build_ui()

	_battle_controller = BattleController.new()
	add_child(_battle_controller)
	_battle_controller.setup(_battle_screen, _profile, _cultivation, _realms, _rng)
	_battle_controller.battle_completed.connect(_on_battle_completed)

	_enter_title()


func _build_world() -> void:
	_world_root = Node2D.new()
	_world_root.visible = false
	add_child(_world_root)

	_map_view = MapView.new()
	_world_root.add_child(_map_view)

	_debug_overlay = DebugGridOverlay.new()
	_world_root.add_child(_debug_overlay)

	_player_actor = PlayerActor.new()
	_world_root.add_child(_player_actor)
	_player_actor.step_finished.connect(_on_player_step_finished)

	_camera = Camera2D.new()
	_camera.enabled = true
	_player_actor.add_child(_camera)


func _build_ui() -> void:
	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 20
	add_child(_ui_layer)

	_title_screen = TitleScreen.new()
	_ui_layer.add_child(_title_screen)
	_title_screen.new_game_requested.connect(_on_new_game)
	_title_screen.continue_requested.connect(_on_continue_game)

	_touch_controls = TouchControls.new()
	_touch_controls.visible = false
	_ui_layer.add_child(_touch_controls)

	_battle_screen = BattleScreen.new()
	_ui_layer.add_child(_battle_screen)

	_menu_screen = MenuScreen.new()
	_ui_layer.add_child(_menu_screen)
	_menu_screen.tab_selected.connect(func(_tab: String) -> void: _refresh_menu())
	_menu_screen.meditate_requested.connect(_on_menu_meditate)
	_menu_screen.stage_breakthrough_requested.connect(_on_menu_stage_breakthrough)
	_menu_screen.deck_add_requested.connect(_on_menu_deck_add)
	_menu_screen.deck_remove_requested.connect(_on_menu_deck_remove)
	_menu_screen.card_upgrade_requested.connect(_on_card_upgrade)
	_menu_screen.ending_requested.connect(_on_ending_requested)
	_menu_screen.path_requested.connect(_on_path_requested)
	_menu_screen.school_requested.connect(_on_school_requested)
	_menu_screen.respec_requested.connect(_on_respec_requested)
	_menu_screen.cooldown_requested.connect(_on_cooldown_requested)
	_menu_screen.save_requested.connect(_on_menu_save)
	_menu_screen.close_requested.connect(_close_menu)

	_shop_screen = ShopScreen.new()
	_ui_layer.add_child(_shop_screen)
	_shop_screen.buy_requested.connect(_on_buy_stage_pill)
	_shop_screen.close_requested.connect(_close_menu)

	_dialogue_box = DialogueBox.new()
	_ui_layer.add_child(_dialogue_box)
	_dialogue_box.dialogue_finished.connect(_on_dialogue_finished)
	_npc_interaction = NpcInteraction.new()
	_ui_layer.add_child(_npc_interaction)
	_npc_interaction.talk_requested.connect(_talk_to_npc)
	_npc_interaction.attack_requested.connect(_attack_npc)
	_npc_interaction.dismiss_requested.connect(_dismiss_npc)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui_layer.add_child(_fade_rect)


func _enter_title() -> void:
	_state = GameState.TITLE
	_world_root.visible = false
	_touch_controls.visible = false
	_menu_screen.visible = false
	_battle_screen.visible = false
	_dialogue_box.visible = false
	_title_screen.visible = true
	_title_screen.refresh_save_state()


func _on_new_game() -> void:
	_profile.create_default()
	_profile.main_school = _title_screen.selected_school()
	_profile.schools = [_profile.main_school]
	_profile.stat_preset = _title_screen.selected_preset()
	_profile.initialize_collection()
	_profile.deck = RealmPreview.make_deck(_profile.main_school, 0)
	var preview_realm: int = _title_screen.selected_preview_realm()
	if preview_realm >= 0:
		_profile.realm = preview_realm
		_profile.stage = Config.STAGES_PER_REALM - 1
		_profile.xp = _profile.get_stage_max_xp()
		_profile.bottleneck = true
		RealmPreview.apply_unlocks(_profile)
		if preview_realm < Config.REALM_COUNT - 1:
			_profile.add_item(_realms[preview_realm].gate_item_id, RealmPreview.material_count(preview_realm))
			for element: String in RealmPreview.QI_TYPES:
				_profile.add_item("qi_" + element.to_lower(), 1)
			for treasure: String in RealmPreview.TREASURES:
				_profile.add_item(treasure, 1)
			_profile.add_item("core_orb", 4)
		_profile.stones = Config.stage_stone_cost(_profile.get_stage_index()) * 3
	_profile.hp = _profile.get_max_hp()
	_steps_since_encounter = 0
	_title_screen.visible = false
	_load_map(_profile.map_id, _profile.tile_pos)
	_enter_overworld()


func _on_continue_game() -> void:
	if SaveService.load_game(_profile):
		_steps_since_encounter = 0
		_title_screen.visible = false
		_load_map(_profile.map_id, _profile.tile_pos)
		_enter_overworld()


func _enter_overworld() -> void:
	_state = GameState.OVERWORLD
	_world_root.visible = true
	_touch_controls.visible = true
	_update_debug_overlay()


func _load_map(map_id: String, spawn_tile: Vector2i) -> void:
	_current_map = _maps[map_id]
	_profile.map_id = map_id
	_profile.tile_pos = spawn_tile

	for npc: NpcActor in _npcs:
		npc.queue_free()
	_npcs.clear()

	var has_tileset: bool = _map_view.render_map(_current_map)
	if _debug_user_override == -1:
		_debug_overlay.set_debug_visible(not has_tileset)
	else:
		_debug_overlay.set_debug_visible(_debug_user_override == 1)

	for npc_data: Dictionary in _current_map.npcs:
		var npc: NpcActor = NpcActor.new()
		_world_root.add_child(npc)
		npc.configure(npc_data)
		_npcs.append(npc)

	_player_actor.place_at_tile(spawn_tile)
	_player_actor.refresh_sprite_frames()

	_camera.limit_left = 0
	_camera.limit_top = 0
	_camera.limit_right = _current_map.get_width() * Config.TILE_SIZE
	_camera.limit_bottom = _current_map.get_height() * Config.TILE_SIZE
	_update_debug_overlay()


func _update_debug_overlay() -> void:
	if _debug_overlay == null or _current_map == null:
		return
	var npc_tiles: Array[Vector2i] = []
	for npc: NpcActor in _npcs:
		npc_tiles.append(npc.tile_pos)
	var pickup_tiles: Array[Vector2i] = []
	for p: Dictionary in _current_map.pickups:
		var f_id: String = str(p.get("flag_id", ""))
		if not _profile.is_picked_up(f_id):
			var p_pos: Variant = p.get("pos", Vector2i.ZERO)
			if p_pos is Vector2i:
				pickup_tiles.append(p_pos)
	_debug_overlay.update_state(
		_current_map,
		_player_actor.tile_pos,
		npc_tiles,
		pickup_tiles,
		_steps_since_encounter,
		_profile.defeated_flags
	)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_ev: InputEventKey = event
		if key_ev.pressed and not key_ev.echo and key_ev.keycode == KEY_F3:
			var next_vis: bool = not _debug_overlay.visible
			_debug_user_override = 1 if next_vis else 0
			_debug_overlay.set_debug_visible(next_vis)
			get_viewport().set_input_as_handled()
			return

	if _state == GameState.DIALOGUE:
		if event.is_action_pressed("interact"):
			_dialogue_box.advance()
			get_viewport().set_input_as_handled()
		return

	if _state == GameState.NPC_INTERACTION:
		if event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel"):
			_dismiss_npc()
			get_viewport().set_input_as_handled()
		return

	if _state == GameState.MENU:
		if event.is_action_pressed("menu"):
			_close_menu()
			get_viewport().set_input_as_handled()
		return

	if _state == GameState.OVERWORLD and not _input_locked:
		if event.is_action_pressed("menu"):
			_open_menu()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("interact"):
			_try_interact()
			get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if _state != GameState.OVERWORLD or _input_locked or _player_actor.is_moving:
		return
	_player_actor.is_running = Input.is_action_pressed("run")
	var dir: Vector2i = _read_move_direction()
	if dir != Vector2i.ZERO:
		_handle_move_input(dir)


func _read_move_direction() -> Vector2i:
	if Input.is_action_pressed("move_up"):
		return Vector2i(0, -1)
	if Input.is_action_pressed("move_down"):
		return Vector2i(0, 1)
	if Input.is_action_pressed("move_left"):
		return Vector2i(-1, 0)
	if Input.is_action_pressed("move_right"):
		return Vector2i(1, 0)
	return Vector2i.ZERO


func _handle_move_input(dir: Vector2i) -> void:
	if _player_actor.facing_dir != dir:
		await _player_actor.face_direction(dir, true)
		return

	var target: Vector2i = _player_actor.tile_pos + dir
	if not _current_map.is_in_bounds(target):
		return

	var ch: String = _current_map.get_tile_char(target)
	if ch == "L":
		if dir == Vector2i(0, 1):
			var landing: Vector2i = target + Vector2i(0, 1)
			if _is_tile_walkable(landing):
				await _player_actor.step_to_tile(landing, Config.WALK_STEP_SEC)
		return

	if ch == "B":
		var key: String = _current_map.pos_key(target)
		if _current_map.barriers.has(key):
			var b: Dictionary = _current_map.barriers[key]
			var req_r: int = int(b.get("required_realm", 0))
			var req_s: int = int(b.get("required_stage", 0))
			if _profile.realm < req_r or (_profile.realm == req_r and _profile.stage < req_s):
				_show_dialogue([str(b.get("message", "You cannot pass yet."))])
				return

	if not _is_tile_walkable(target):
		return

	var dur: float = Config.RUN_STEP_SEC if _player_actor.is_running else Config.WALK_STEP_SEC
	await _player_actor.step_to_tile(target, dur)


func _is_tile_walkable(pos: Vector2i) -> bool:
	if _current_map == null or not _current_map.is_in_bounds(pos):
		return false
	var ch: String = _current_map.get_tile_char(pos)
	if ch in ["#", "~", "T", "I", "M", "L"]:
		return false
	if ch == "B":
		var key: String = _current_map.pos_key(pos)
		if _current_map.barriers.has(key):
			var b: Dictionary = _current_map.barriers[key]
			var req_r: int = int(b.get("required_realm", 0))
			var req_s: int = int(b.get("required_stage", 0))
			if _profile.realm < req_r or (_profile.realm == req_r and _profile.stage < req_s):
				return false
	for npc: NpcActor in _npcs:
		if npc.tile_pos == pos:
			return false
	for p: Dictionary in _current_map.pickups:
		if not _profile.is_picked_up(str(p.get("flag_id", ""))) and p["pos"] == pos:
			return false
	return true


func _on_player_step_finished(tile: Vector2i) -> void:
	_profile.tile_pos = tile
	_update_debug_overlay()

	var warp_key: String = _current_map.pos_key(tile)
	if _current_map.warps.has(warp_key):
		var warp: Dictionary = _current_map.warps[warp_key]
		await _perform_warp(str(warp["target_map"]), str(warp["target_spawn"]))
		return

	if await _check_trainer_los():
		return

	if _current_map.get_tile_char(tile) == "g":
		_steps_since_encounter += 1
		_update_debug_overlay()
		if _steps_since_encounter >= Config.GRASS_SAFE_STEPS and _rng.randf() < Config.GRASS_ENCOUNTER_CHANCE:
			_steps_since_encounter = 0
			_update_debug_overlay()
			var enemy_id: String = _pick_weighted_encounter(_current_map.encounter_table)
			if _rng.randf() < 0.25:
				var rival: EnemyGenome = GeneticAlgorithm.new().preview_rival(_profile.realm, _profile.main_school, _rng)
				_enemies[rival.id] = rival
				enemy_id = rival.id
			if not enemy_id.is_empty():
				await _start_battle_with_fade(enemy_id, "", false, true)


func _perform_warp(target_map_id: String, target_spawn_name: String) -> void:
	_input_locked = true
	if _current_map.id in ["hamlet", "route_one", "tribulation_hall"] and target_map_id in ["hamlet", "route_one", "tribulation_hall"]:
		_cultivation.advance_time_slot()
	await _fade(1.0)
	var dest_map: MapDef = _maps[target_map_id]
	var raw_spawn: Variant = dest_map.spawns.get(target_spawn_name, Vector2i(1, 1))
	var spawn_pos: Vector2i = raw_spawn if raw_spawn is Vector2i else Vector2i(1, 1)
	_load_map(target_map_id, spawn_pos)
	await _fade(0.0)
	_input_locked = false


func _check_trainer_los() -> bool:
	for npc: NpcActor in _npcs:
		if not npc.is_trainer:
			continue
		if _profile.is_defeated(npc.flag_id):
			continue
		var spotted: bool = false
		var approach_tiles: Array[Vector2i] = []
		for dist: int in range(1, Config.TRAINER_LOS_TILES + 1):
			var check_pos: Vector2i = npc.tile_pos + npc.facing_dir * dist
			if not _current_map.is_in_bounds(check_pos):
				break
			var ch: String = _current_map.get_tile_char(check_pos)
			if ch in ["#", "T", "~", "B", "I", "M"]:
				break
			if check_pos == _player_actor.tile_pos:
				spotted = true
				break
			approach_tiles.append(check_pos)
		if spotted:
			_input_locked = true
			npc.show_alert(true)
			var timer: SceneTreeTimer = get_tree().create_timer(Config.TRAINER_ALERT_SEC)
			await timer.timeout
			npc.show_alert(false)
			for step_tile: Vector2i in approach_tiles:
				await npc.step_to_tile(step_tile, Config.WALK_STEP_SEC)
			_update_debug_overlay()
			_pending_battle_enemy_id = npc.enemy_id
			_pending_battle_flag_id = npc.flag_id
			_pending_battle_tribulation = false
			_input_locked = false
			_show_dialogue(npc.dialogue_lines, GameState.OVERWORLD, npc.npc_name)
			return true
	return false


func _try_interact() -> void:
	var faced: Vector2i = _player_actor.tile_pos + _player_actor.facing_dir
	if not _current_map.is_in_bounds(faced):
		return

	for p: Dictionary in _current_map.pickups:
		var flag_id: String = str(p.get("flag_id", ""))
		if not _profile.is_picked_up(flag_id) and p["pos"] == faced:
			_profile.set_picked_up(flag_id, true)
			_profile.add_item(str(p["item_id"]), int(p["count"]))
			if p.has("bonus_item_id"):
				_profile.add_item(str(p["bonus_item_id"]), int(p["bonus_count"]))
			_update_debug_overlay()
			_show_dialogue([str(p.get("message", "Picked up an item."))])
			return

	for npc: NpcActor in _npcs:
		if npc.tile_pos == faced:
			_open_npc_interaction(npc)
			return

	var ch: String = _current_map.get_tile_char(faced)
	if ch == "I":
		_profile.hp = _profile.get_max_hp()
		_profile.respawn_map_id = _current_map.id
		_profile.respawn_tile_pos = _player_actor.tile_pos
		_cultivation.advance_time_slot()
		_show_dialogue(["Rested at the Inn. HP restored to full, respawn set, 1 time slot used."])
	elif ch == "M":
		_show_dialogue(["Azure Market [Stub]: Goods arrive in a future expansion."])
	elif ch == "B":
		var key: String = _current_map.pos_key(faced)
		if _current_map.barriers.has(key):
			_show_dialogue([str(_current_map.barriers[key].get("message", "A spiritual barrier."))])


func _open_npc_interaction(npc: NpcActor) -> void:
	_selected_npc = npc
	_state = GameState.NPC_INTERACTION
	_touch_controls.hide()
	_npc_interaction.show_npc(npc.npc_name, _can_attack_npc(npc))


func _can_attack_npc(npc: NpcActor) -> bool:
	return npc.is_tribulation_boss or (
		npc.is_trainer and _enemies.has(npc.enemy_id) and not _profile.is_defeated(npc.flag_id)
	)


func _dismiss_npc() -> void:
	_npc_interaction.hide()
	_selected_npc = null
	_enter_overworld()


func _talk_to_npc() -> void:
	if _selected_npc == null:
		return
	var npc: NpcActor = _selected_npc
	_dismiss_npc()
	npc.face_direction(-_player_actor.facing_dir, false)
	match npc.role:
		"innkeeper":
			_profile.hp = _profile.get_max_hp()
			_profile.respawn_map_id = _current_map.id
			_profile.respawn_tile_pos = _current_map.spawns["door"]
			_cultivation.advance_time_slot()
			_show_dialogue(["You are fully rested. The Inn is now your respawn point."], GameState.OVERWORLD, npc.npc_name)
		"merchant":
			_open_shop()
		_:
			_show_dialogue(npc.dialogue_lines, GameState.OVERWORLD, npc.npc_name)


func _attack_npc() -> void:
	if _selected_npc == null or not _can_attack_npc(_selected_npc):
		return
	var npc: NpcActor = _selected_npc
	_dismiss_npc()
	npc.face_direction(-_player_actor.facing_dir, false)
	if npc.is_tribulation_boss:
		var check: Dictionary = _cultivation.check_tribulation_ready(_realms)
		if not bool(check["ok"]):
			_show_dialogue([str(check["reason"])], GameState.OVERWORLD, npc.npc_name)
			return
		var guardian: EnemyGenome = RealmPreview.guardian(_profile.realm + 1)
		_enemies[guardian.id] = guardian
		await _start_battle_with_fade(guardian.id, guardian.id, true)
	else:
		await _start_battle_with_fade(npc.enemy_id, npc.flag_id, false)


func _show_dialogue(
	lines: Array[String], return_state: GameState = GameState.OVERWORLD, speaker: String = ""
) -> void:
	_dialogue_return_state = return_state
	_state = GameState.DIALOGUE
	_touch_controls.visible = false
	_dialogue_box.start_dialogue(lines, speaker)


func _on_dialogue_finished() -> void:
	if not _pending_battle_enemy_id.is_empty():
		var e_id: String = _pending_battle_enemy_id
		var f_id: String = _pending_battle_flag_id
		var is_trib: bool = _pending_battle_tribulation
		_pending_battle_enemy_id = ""
		_pending_battle_flag_id = ""
		_pending_battle_tribulation = false
		await _start_battle_with_fade(e_id, f_id, is_trib)
		return
	_state = _dialogue_return_state
	_touch_controls.visible = (_state == GameState.OVERWORLD)


func _start_battle_with_fade(
	enemy_id: String, flag_id: String, is_tribulation: bool, scale_wild: bool = false
) -> void:
	_input_locked = true
	_state = GameState.BATTLE
	_touch_controls.visible = false
	await _fade(1.0)
	_world_root.visible = false
	var enemy: EnemyGenome = _enemies[enemy_id]
	if scale_wild:
		enemy = enemy.duplicate() as EnemyGenome
		enemy.realm = _profile.realm
		enemy.stage = _profile.stage
	_battle_controller.start_battle(enemy, flag_id, is_tribulation)
	await _fade(0.0)
	_input_locked = false


func _on_battle_completed(won: bool, summary: String, _is_tribulation: bool, _flag_id: String) -> void:
	_world_root.visible = true
	if not won:
		_load_map(_profile.respawn_map_id, _profile.respawn_tile_pos)
	else:
		_update_debug_overlay()
	_show_dialogue([summary], GameState.OVERWORLD)


func _open_menu() -> void:
	_state = GameState.MENU
	_touch_controls.visible = false
	_menu_screen.set_feedback("")
	_refresh_menu()
	_menu_screen.visible = true


func _open_shop() -> void:
	_state = GameState.MENU
	_touch_controls.visible = false
	_shop_screen.render(_profile)
	_shop_screen.visible = true


func _on_buy_stage_pill() -> void:
	if _state != GameState.MENU or not _shop_screen.visible:
		return
	var price: int = Config.pill_price(_profile.get_stage_index())
	if _profile.stones < price:
		return
	_profile.stones -= price
	_profile.add_item("stage_pill", 1)
	_shop_screen.render(_profile)


func _close_menu() -> void:
	_shop_screen.visible = false
	_menu_screen.visible = false
	_enter_overworld()


func _refresh_menu() -> void:
	_menu_screen.render(_profile, _realms, _items, _cultivation)


func _on_menu_meditate() -> void:
	var msg: String = _cultivation.meditate()
	_menu_screen.set_feedback(msg)
	_refresh_menu()


func _on_menu_stage_breakthrough() -> void:
	_state = GameState.BREAKTHROUGH
	var msg: String = _cultivation.attempt_stage_breakthrough(_rng)
	_state = GameState.MENU
	_menu_screen.set_feedback(msg)
	_refresh_menu()


func _on_menu_deck_add(card_id: String) -> void:
	if not Config.DECK_EDITING_ENABLED:
		return
	var capacity: int = Config.deck_size(_profile.realm)
	if _profile.deck.size() >= capacity:
		_menu_screen.set_feedback("Deck is full (%d cards)." % capacity)
		return
	var card: CardDef = CardDatabase.get_card(card_id)
	if card == null or card.required_realm > _profile.realm + 1 or int(_profile.collection.get(card_id, 0)) == 0:
		return
	if card.school_id != "universal" and card.school_id not in _profile.schools:
		return
	var copies: int = 0
	for cid: String in _profile.deck:
		if cid == card_id:
			copies += 1
	if copies >= mini(Config.MAX_COPIES_PER_CARD, int(_profile.collection.get(card_id, 0))):
		_menu_screen.set_feedback("Max %d copies per card." % Config.MAX_COPIES_PER_CARD)
		return
	var next_deck: Array[String] = _profile.deck.duplicate()
	next_deck.append(card_id)
	_profile.deck = next_deck
	_menu_screen.set_feedback("Added card to deck.")
	_refresh_menu()


func _on_menu_deck_remove(index: int) -> void:
	if not Config.DECK_EDITING_ENABLED:
		return
	if index < 0 or index >= _profile.deck.size():
		return
	if _profile.deck.size() <= 1:
		_menu_screen.set_feedback("Deck must keep at least 1 card.")
		return
	var next_deck: Array[String] = _profile.deck.duplicate()
	next_deck.remove_at(index)
	_profile.deck = next_deck
	_menu_screen.set_feedback("Removed card from deck.")
	_refresh_menu()


func _on_card_upgrade(card_id: String) -> void:
	if _profile.upgrade_card(card_id):
		_menu_screen.set_feedback("Manual upgraded.")
		_refresh_menu()


func _on_school_requested(slot: int, school: String) -> void:
	if slot <= 0 or slot >= _profile.schools.size() or school in _profile.schools or not SchoolCards.NAMES.has(school):
		return
	var previous: String = _profile.schools[slot]
	for id: String in _profile.deck:
		if id.begins_with(previous + "_"):
			_menu_screen.set_feedback("Unequip that school's cards before changing this slot.")
			_refresh_menu()
			return
	_profile.schools[slot] = school
	for card_slot: String in ["a1", "a2", "a3", "m"]:
		var id: String = school + "_" + card_slot
		_profile.collection[id] = maxi(1, int(_profile.collection.get(id, 0)))
	_refresh_menu()


func _on_respec_requested(preset: String) -> void:
	if _profile.realm == 0 or _profile.last_respec_realm == _profile.realm:
		return
	if preset not in ["Balanced", "Vanguard", "Guardian", "Mystic"]:
		return
	var hp_ratio: float = float(_profile.hp) / _profile.get_max_hp()
	_profile.stat_preset = preset
	_profile.hp = maxi(1, roundi(_profile.get_max_hp() * hp_ratio))
	_profile.last_respec_realm = _profile.realm
	_refresh_menu()


func _on_cooldown_requested(card_id: String) -> void:
	if _profile.realm >= 2 and (card_id.is_empty() or card_id in _profile.deck):
		_profile.cooldown_card = card_id


func _on_path_requested(choice: String) -> void:
	if _profile.stage != Config.STAGES_PER_REALM - 1 or not RealmPreview.can_choose(_profile, choice):
		return
	_profile.next_gate_choice = choice
	_menu_screen.set_feedback("Selected " + choice + " for the next Tribulation.")
	_refresh_menu()


func _on_ending_requested(ending: String) -> void:
	if _profile.realm != Config.REALM_COUNT - 1 or not _profile.ending.is_empty():
		return
	_profile.ending = ending
	_refresh_menu()


func _on_menu_save() -> void:
	var ok: bool = SaveService.save_game(_profile)
	_menu_screen.set_feedback("Game saved." if ok else "Failed to save game.")


func _pick_weighted_encounter(table: Array[Dictionary]) -> String:
	var total_weight: int = 0
	for row: Dictionary in table:
		total_weight += int(row.get("weight", 0))
	if total_weight <= 0:
		return ""
	var roll: int = _rng.randi_range(1, total_weight)
	var acc: int = 0
	for row: Dictionary in table:
		acc += int(row.get("weight", 0))
		if roll <= acc:
			return str(row.get("enemy_id", ""))
	return ""


func _fade(target_alpha: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_fade_rect, "color:a", target_alpha, Config.FADE_DURATION_SEC)
	await tween.finished
