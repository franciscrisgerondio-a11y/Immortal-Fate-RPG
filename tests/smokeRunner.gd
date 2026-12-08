extends Node

const DeckEditor = preload("res://views/exhibitionDeckEditor.gd")

const MOVE_ACTIONS: Dictionary = {
	Vector2i.UP: &"move_up",
	Vector2i.DOWN: &"move_down",
	Vector2i.LEFT: &"move_left",
	Vector2i.RIGHT: &"move_right",
}
const INVALID_TILE: Vector2i = Vector2i(-1, -1)
const STEP_FRAMES: int = 180
const WARP_FRAMES: int = 180
const ENCOUNTER_STEPS: int = 300
const BATTLE_FRAMES: int = 18000
const DIALOGUE_ADVANCES: int = 64
const BREAKTHROUGH_ATTEMPTS: int = 32
const MEDITATION_LIMIT: int = 1000
const TEST_SEED: int = 42

var _game: GameController


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	_game = GameController.new()
	add_child(_game)
	await get_tree().process_frame
	var visible_area: Rect2 = get_viewport().get_visible_rect()
	if not _report("ui", "1920 × 1080 viewport and a separate New Game setup", (
		visible_area.size == Vector2(Config.VIEWPORT_WIDTH, Config.VIEWPORT_HEIGHT)
		and await _check_title_flow(visible_area)
	)):
		return
	if not _report("card art", "all 144 school cards and Qi Shield load their own illustrations and icons", _check_card_art()):
		return
	if not _report("arena", "tutorial, mixed decks, realm selection, rematches and AI comparison", await _check_arena()):
		return
	_game._rng.seed = TEST_SEED
	_game._title_screen._playtest_button.pressed.emit()
	_game._title_screen._begin_button.pressed.emit()
	if not _report("a", "new game starts in Hamlet", (
		_game._state == GameController.GameState.OVERWORLD
		and _game._current_map != null
		and _game._current_map.id == "hamlet"
	)):
		return
	for child: Node in _game._touch_controls.get_children():
		var button: Button = child as Button
		if not visible_area.encloses(button.get_global_rect()):
			_report("controls", "on-screen controls fit inside the viewport", false)
			return
	if not _report("b", "east warp reaches Route One", await _walk_to_route_one()):
		return
	if not _report("c", "grass starts a wild battle", await _find_encounter()):
		return
	for frame: int in range(STEP_FRAMES):
		if _game._battle_screen.visible:
			break
		await get_tree().process_frame
	var wild_backdrop: Texture2D = _game._battle_screen._backdrop.texture
	if not _report("battle background", "Route One uses the bamboo grove",
		wild_backdrop != null and wild_backdrop.resource_path.contains("BB02-01")):
		return
	if not _report("d", "battle and dialogue return to the overworld", await _finish_battle()):
		return
	if not _report("e", "meditation and breakthrough advance the stage", _advance_stage()):
		return
	if not _report("f", "save and load preserve the profile fields and reject version 1", _check_save()):
		return
	if not _report("g", "the innkeeper heals and uses one time slot", await _check_inn()):
		return
	if not _report("h", "the Market charges the stage pill price", await _check_market()):
		return
	if not _report("i", "Attack starts a trainer battle", await _check_npc_attack()):
		return
	get_tree().quit(0)


func _check_card_art() -> bool:
	var seen: Dictionary = {}
	var illustrations: Dictionary = {}
	for school: String in SchoolCards.NAMES:
		for slot: String in SchoolCards.SLOTS:
			var card: CardDef = CardDatabase.get_card(school + "_" + slot)
			var texture: Texture2D = AssetRegistry.get_card_texture(card)
			if texture == null or seen.has(texture.resource_path):
				return false
			seen[texture.resource_path] = true
			var art: Dictionary = AssetRegistry.get_card_art(card)
			var illustration: Texture2D = AssetRegistry.get_card_illustration(art)
			if illustration == null or illustrations.has(illustration.resource_path):
				return false
			if not illustration.resource_path.ends_with(art["illustrationPath"]):
				return false
			if AssetRegistry.get_texture("card_frame_" + art["realm"]) == null:
				return false
			illustrations[illustration.resource_path] = true
	var shield: CardDef = CardDatabase.get_card("universal_qi_shield")
	var shield_art: Dictionary = AssetRegistry.get_card_art(shield)
	var shield_icon: Texture2D = AssetRegistry.get_card_texture(shield)
	var shield_illustration: Texture2D = AssetRegistry.get_card_illustration(shield_art)
	return (
		shield_icon != null
		and shield_icon.resource_path.ends_with("icons_transparent/00_universal/000_S5_qi_shield.png")
		and shield_illustration != null
		and shield_illustration.resource_path.ends_with("unified_card_art/00_universal/000_S5_qi_shield.png")
		and shield_art.get("realm") == "spirit"
	)


func _check_title_flow(visible_area: Rect2) -> bool:
	var title: TitleScreen = _game._title_screen
	var valid: bool = title._main.is_visible_in_tree() and not title._setup.is_visible_in_tree()
	var left: float = title._continue_button.get_global_rect().position.x
	var last_y: float = -1.0
	for action: Button in title._menu.get_children():
		var bounds: Rect2 = action.get_global_rect()
		valid = valid and visible_area.encloses(bounds) and is_equal_approx(bounds.position.x, left) and bounds.position.y > last_y
		last_y = bounds.position.y
	valid = valid and title._splash._cast.is_visible_in_tree() and not title._story_name.is_visible_in_tree()
	title._new_story_button.pressed.emit()
	await get_tree().process_frame
	valid = valid and title._setup.is_visible_in_tree() and not title._main.is_visible_in_tree() \
		and title._story_name.is_visible_in_tree() and not title._preview_choice.is_visible_in_tree() \
		and visible_area.encloses(title._preset_choice.get_global_rect())
	title._appearance_choice.select(1)
	title._appearance_choice.item_selected.emit(1)
	valid = valid and title._splash._hero.texture == AssetRegistry.sprite_preview(AssetRegistry.hero_sprite(1))
	title._appearance_choice.select(0)
	var original_school: int = title._school_choice.selected
	for index: int in range(title._school_choice.item_count):
		if title._school_choice.get_item_metadata(index) == "water":
			title._school_choice.select(index)
			title._school_choice.item_selected.emit(index)
			break
	valid = valid and title._splash._mentor.texture == AssetRegistry.sprite_preview("shui_lan") \
		and TianxuCast.mentor_name("water") in title._school_caption.text
	title._school_choice.select(original_school)
	var cancel := InputEventAction.new()
	cancel.action = &"ui_cancel"
	cancel.pressed = true
	title._unhandled_input(cancel)
	valid = valid and title._main.is_visible_in_tree() and title._new_story_button.has_focus()
	title._playtest_button.pressed.emit()
	valid = valid and title._preview_choice.is_visible_in_tree() and not title._story_name.is_visible_in_tree()
	title.present_main_menu()
	return valid


func _check_arena() -> bool:
	_game._title_screen.arena_requested.emit()
	var arena: ArenaScreen
	for child: Node in _game._ui_layer.get_children():
		if child is ArenaScreen:
			arena = child
			break
	if arena == null:
		return false
	arena._start_tutorial()
	var battle: BattleController = arena._match_root.get_child(1)
	var screen: BattleScreen = arena._match_root.get_child(0)
	if not await _wait_for_arena_turn(battle) or screen._tutorial_card != "universal_qi_shield":
		return false
	var hand: Array = battle._state.combatants[0]["hand"]
	var initial_shield: float = screen._player_shield_bar.value
	_click_hand_card(screen, hand.find("universal_qi_shield"))
	if not screen._hand_lowered:
		print("FAIL: a played card must lower the hand during its animation")
		return false
	await get_tree().create_timer(0.75).timeout
	var stage: BattleStage = screen.battle_stage
	if stage._phase != BattleStage.SkillPhase.MANIFEST or screen._player_shield_bar.value != initial_shield \
		or not stage._effect.position.is_equal_approx(stage._effect_point(0)) or stage._effect.modulate.a <= 0.0:
		print("FAIL: Qi Shield must form around the caster and resolve after the charge")
		return false
	if not await _wait_for_arena_turn(battle) or screen._tutorial_card != "sword_a3":
		return false
	battle._state.combatants[1]["shield"] = 10
	screen.render_state(battle._state, true)
	if not await _check_skill_sequence(screen, hand.find("sword_a3")):
		print("FAIL: Twin Gleam must reveal HP loss with a number and slash at impact")
		return false
	if not await _wait_for_arena_turn(battle) or not screen._tutorial_end_only:
		return false
	if screen._hand_tween != null and screen._hand_tween.is_running():
		await screen._hand_tween.finished
	var card: CardView = screen._hand_box.get_child(0)
	var viewport_rect: Rect2 = get_viewport().get_visible_rect()
	var next_card: CardView = screen._hand_box.get_child(1)
	if card.scale.x <= 0.0 or card.rotation >= next_card.rotation or next_card.position.x - card.position.x >= card.size.x:
		print("FAIL: battle cards must overlap and fan out")
		return false
	if card.scale.x <= 1.0 or not _hand_meets_bottom(screen._hand_box, viewport_rect):
		print("FAIL: the cards must share one scale and fan along the bottom edge")
		return false
	var hand_rect: Rect2 = screen._hand_box.get_global_rect()
	if screen._strike_btn.get_global_rect().end.x > hand_rect.position.x or screen._end_turn_btn.get_global_rect().position.x < hand_rect.end.x:
		print("FAIL: Basic Strike and End Turn must flank the hand")
		return false
	screen._log_label.custom_minimum_size.y = get_viewport().get_visible_rect().size.y
	await get_tree().process_frame
	await get_tree().process_frame
	var end_turn: Button = screen._end_turn_btn
	if end_turn.disabled or not get_viewport().get_visible_rect().encloses(end_turn.get_global_rect()):
		print("FAIL: End Turn must remain visible when the battle log grows")
		return false
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = end_turn.get_global_rect().get_center()
	click.pressed = true
	get_viewport().push_input(click, true)
	var release: InputEventMouseButton = click.duplicate() as InputEventMouseButton
	release.pressed = false
	get_viewport().push_input(release, true)
	if not await _wait_for_arena_turn(battle) or battle._tutorial_step != 4:
		return false
	screen._refresh_history()
	if not screen._history_text.text.contains("Spent 2 Qi.") or screen._history_text.text.contains("decided in"):
		return false
	screen._history_diagnostics.button_pressed = true
	if not screen._history_text.text.contains("decided in"):
		return false
	screen.arena_back_requested.emit()
	await get_tree().process_frame

	arena._first_agent.select(1)
	arena._second_agent.select(1)
	arena._open_deck_editor(0)
	await get_tree().process_frame
	await get_tree().process_frame
	var editor: DeckEditor = arena._deck_editor
	var dialog: Rect2 = Rect2(Vector2(editor.position), Vector2(editor.size))
	if not get_viewport().get_visible_rect().encloses(dialog) \
		or editor._validation.get_global_rect().end.y > editor.get_ok_button().get_global_rect().position.y:
		print("FAIL: the deck editor and its actions must fit inside the viewport")
		return false
	if not _replace_exhibition_card(arena._deck_editor, "sword_a1", "fire_a1"):
		return false
	arena._start_selected()
	battle = arena._match_root.get_child(1)
	screen = arena._match_root.get_child(0)
	if not await _wait_for_arena_turn(battle) or not battle._state.battle_over:
		return false
	if battle._profile.deck[0] != "fire_a1" or battle._enemy.deck[0] != "sword_a1":
		return false
	screen._history_diagnostics.button_pressed = true
	if not screen._history_text.text.contains("Chosen:") or not screen._history_text.text.contains("Alternative:"):
		return false
	if not screen._history_text.text.contains("Predicted after this turn:"):
		return false
	var first_match: Array[String] = _arena_events(screen)
	screen.rematch_requested.emit()
	battle = arena._match_root.get_child(1)
	screen = arena._match_root.get_child(0)
	if not await _wait_for_arena_turn(battle) or not battle._state.battle_over:
		return false
	if first_match.is_empty() or first_match != _arena_events(screen):
		return false
	screen.arena_back_requested.emit()
	if not await _check_arena_set(arena):
		return false
	if not _check_high_realm_arena(arena):
		return false
	await arena._compare_agents()
	if not arena._feedback.text.contains("/10 completed matches") or not arena._feedback.text.contains("Mean turn decision time"):
		return false
	arena.closed.emit()
	await get_tree().process_frame
	return _game._title_screen.visible


func _replace_exhibition_card(editor: DeckEditor, before: String, after: String) -> bool:
	var equipped: ItemList = editor._equipped
	var library: ItemList = editor._library
	var slot: int = editor._deck.find(before)
	if slot < 0:
		return false
	equipped.select(slot)
	for index: int in range(library.item_count):
		if library.get_item_metadata(index) == after:
			library.select(index)
			library.item_selected.emit(index)
			break
	if editor._replace.disabled:
		return false
	editor._replace.pressed.emit()
	if editor.get_ok_button().disabled or editor._deck[slot] != after:
		return false
	editor.confirmed.emit()
	editor.hide()
	return true


func _check_high_realm_arena(arena: ArenaScreen) -> bool:
	arena._realm.select(7)
	arena._first_agent.select(0)
	arena._open_deck_editor(0)
	if not _replace_exhibition_card(arena._deck_editor, "sword_d2", "fire_d2"):
		return false
	arena._open_deck_editor(1)
	if not _replace_exhibition_card(arena._deck_editor, "sword_d2", "wind_d2"):
		return false
	arena._start_selected()
	var battle: BattleController = arena._match_root.get_child(1)
	var correct_match: bool = battle._profile.realm == 7 and battle._enemy.realm == 7 \
		and battle._profile.hp == battle._profile.get_max_hp() and battle._profile.deck.size() == Config.deck_size(7) \
		and "fire_d2" in battle._profile.deck and "wind_d2" in battle._enemy.deck
	arena._back_to_setup()
	arena._realm.select(0)
	return correct_match and arena._arena_deck(0, "sword", 0)[0] == "fire_a1"


func _hand_meets_bottom(hand_box: Control, viewport: Rect2) -> bool:
	var card_scale: Vector2 = hand_box.get_child(0).scale
	var cropped: bool = false
	for view: CardView in hand_box.get_children():
		var button: Button = view._play_button
		var transform: Transform2D = button.get_global_transform()
		var bottom_center: Vector2 = transform * Vector2(button.size.x * 0.5, button.size.y)
		var left: Vector2 = transform * Vector2(0.0, button.size.y)
		var right: Vector2 = transform * button.size
		if not view.scale.is_equal_approx(card_scale) or bottom_center.y < viewport.end.y - 1.0 \
			or bottom_center.y > viewport.end.y + 20.0 or not viewport.has_point(transform.origin):
			return false
		cropped = cropped or maxf(left.y, right.y) > viewport.end.y + 1.0
	return cropped


func _check_skill_sequence(screen: BattleScreen, hand_index: int) -> bool:
	var stage: BattleStage = screen.battle_stage
	var initial_hp: float = screen._enemy_hp_bar.value
	var initial_shield: float = screen._enemy_shield_bar.value
	_click_hand_card(screen, hand_index)
	await get_tree().create_timer(0.25).timeout
	var charges: bool = stage._phase == BattleStage.SkillPhase.CHARGE
	await get_tree().create_timer(0.55).timeout
	var projectile_x: float = stage._effect.position.x
	var travels: bool = stage._phase == BattleStage.SkillPhase.TRAVEL \
		and projectile_x > stage._foot_positions[0].x and projectile_x < stage._foot_positions[1].x
	var waits_for_impact: bool = screen._enemy_hp_bar.value == initial_hp and screen._enemy_shield_bar.value == initial_shield
	waits_for_impact = waits_for_impact and stage._damage_anchors[1].get_child_count() == 0
	await get_tree().create_timer(0.48).timeout
	var target: Node2D = stage._damage_anchors[1]
	if target.get_child_count() != 1:
		return false
	var feedback: Node2D = target.get_child(0)
	var number: Label = feedback.get_child(1) as Label
	var lost_hp: int = roundi(initial_hp - screen._enemy_hp_bar.value)
	return charges and travels and waits_for_impact and stage._phase == BattleStage.SkillPhase.IMPACT \
		and lost_hp > 0 and number != null and number.text == "-%d" % lost_hp \
		and number.get_theme_color("font_color").is_equal_approx(BattleStage.DAMAGE_RED) \
		and feedback.get_child(0) is Node2D


func _check_arena_set(arena: ArenaScreen) -> bool:
	arena._first_agent.select(2)
	arena._second_agent.select(1)
	arena._paired_match.button_pressed = true
	arena._start_selected()
	var battle: BattleController = arena._match_root.get_child(1)
	var screen: BattleScreen = arena._match_root.get_child(0)
	if battle._state.opening_side != 0 or screen._rematch_button.visible:
		return false
	if not await _wait_for_arena_turn(battle) or screen._rematch_button.text != "Next Game":
		return false
	var first_winner: int = battle._state.winner_side
	if arena._score[first_winner] != 1:
		return false
	screen.rematch_requested.emit()
	battle = arena._match_root.get_child(1)
	screen = arena._match_root.get_child(0)
	if battle._state.opening_side != 1 or battle._state.active_side != 1:
		return false
	if not await _wait_for_arena_turn(battle) or screen._rematch_button.text != "Replay Set":
		return false
	var expected: Array[int] = [0, 0]
	expected[first_winner] += 1
	expected[battle._state.winner_side] += 1
	var valid: bool = arena._score == expected and screen._location_label.text.contains("Game 2 of 2")
	if expected[0] == expected[1]:
		valid = valid and screen._log_label.text.contains("Set drawn")
	screen.arena_back_requested.emit()
	return valid


func _click_hand_card(screen: BattleScreen, index: int) -> void:
	var card: CardView = screen._hand_box.get_child(index)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = card.get_global_transform() * Vector2(24.0, 105.0)
	click.pressed = true
	get_viewport().push_input(click, true)
	click = click.duplicate() as InputEventMouseButton
	click.pressed = false
	get_viewport().push_input(click, true)


func _wait_for_arena_turn(battle: BattleController) -> bool:
	for frame: int in range(BATTLE_FRAMES):
		if not battle._busy:
			return true
		await get_tree().process_frame
	return false


func _arena_events(screen: BattleScreen) -> Array[String]:
	var entries: Array[String] = []
	for entry: Dictionary in screen._history:
		if not bool(entry["diagnostic"]):
			entries.append(entry["message"])
	return entries


func _check_npc_attack() -> bool:
	var route: MapDef = _game._maps["route_one"]
	_game._load_map(route.id, route.spawns["from_hamlet"])
	for npc: NpcActor in _game._npcs:
		if not npc.is_trainer:
			continue
		_right_click_tile(npc.tile_pos)
		await get_tree().process_frame
		if _game._state != GameController.GameState.OVERWORLD:
			return false
		_game._open_npc_interaction(npc)
		if _game._npc_interaction._attack.disabled:
			return false
		_game._npc_interaction._attack.pressed.emit()
		for frame: int in range(WARP_FRAMES):
			if _game._state == GameController.GameState.BATTLE and not _game._input_locked:
				return _game._battle_controller._flag_id == npc.flag_id
			await get_tree().process_frame
		return false
	return false


func _report(check: String, description: String, passed: bool) -> bool:
	print("%s %s: %s" % ["PASS" if passed else "FAIL", check, description])
	if not passed:
		get_tree().quit(1)
	return passed


func _walk_to_route_one() -> bool:
	return await _travel_to("route_one")


func _travel_to(map_id: String) -> bool:
	if _game._current_map.id == map_id:
		return true
	var map: MapDef = _game._current_map
	var east_warp: Vector2i = INVALID_TILE
	for y: int in range(map.get_height()):
		for x: int in range(map.rows[y].length()):
			var tile: Vector2i = Vector2i(x, y)
			var warp: Dictionary = map.warps.get(map.pos_key(tile), {})
			if warp.get("target_map") == map_id and tile.x > east_warp.x:
				east_warp = tile
	if east_warp == INVALID_TILE or not await walk_to(east_warp):
		return false
	for frame: int in range(WARP_FRAMES):
		if _game._current_map.id == map_id and not _game._input_locked:
			return _game._state == GameController.GameState.OVERWORLD
		await get_tree().process_frame
	return false


func walk_to(target: Vector2i) -> bool:
	var map: MapDef = _game._current_map
	var goal: Callable = func(tile: Vector2i) -> bool: return tile == target
	var path: Array[Vector2i] = _find_path(goal)
	if path.is_empty():
		return false
	for index: int in range(1, path.size()):
		if _game._current_map != map or _game._state != GameController.GameState.OVERWORLD:
			return false
		if not await _step_to(path[index]):
			return false
	return true


func _find_path(goal: Callable) -> Array[Vector2i]:
	var map: MapDef = _game._current_map
	var start: Vector2i = _game._player_actor.tile_pos
	var previous: Dictionary = {start: start}
	var queue: Array[Vector2i] = [start]
	var index: int = 0
	while index < queue.size():
		var tile: Vector2i = queue[index]
		index += 1
		if goal.call(tile):
			var path: Array[Vector2i] = [tile]
			while tile != start:
				tile = previous[tile]
				path.append(tile)
			path.reverse()
			return path
		if tile != start and map.warps.has(map.pos_key(tile)):
			continue
		for direction: Vector2i in MOVE_ACTIONS:
			var next: Vector2i = _landing(tile, direction)
			if next == INVALID_TILE or previous.has(next):
				continue
			previous[next] = tile
			queue.append(next)
	return []


func _landing(from: Vector2i, direction: Vector2i) -> Vector2i:
	var map: MapDef = _game._current_map
	var tile: Vector2i = from + direction
	if map.get_tile_char(tile) == "L":
		if direction != Vector2i.DOWN:
			return INVALID_TILE
		tile += direction
	if not _game._is_tile_walkable(tile) or _in_trainer_sight(tile):
		return INVALID_TILE
	return tile


func _in_trainer_sight(tile: Vector2i) -> bool:
	var map: MapDef = _game._current_map
	for npc: NpcActor in _game._npcs:
		if not npc.is_trainer or _game._profile.is_defeated(npc.flag_id):
			continue
		for distance: int in range(1, Config.TRAINER_LOS_TILES + 1):
			var watched: Vector2i = npc.tile_pos + npc.facing_dir * distance
			if map.get_tile_char(watched) in ["#", "T", "~", "B", "I", "M"]:
				break
			if watched == tile:
				return true
	return false


func _step_to(target: Vector2i) -> bool:
	var player: PlayerActor = _game._player_actor
	var direction: Vector2i = (target - player.tile_pos).sign()
	var action: StringName = MOVE_ACTIONS.get(direction, &"")
	if action.is_empty():
		return false
	Input.action_press(action)
	var reached: bool = false
	for frame: int in range(STEP_FRAMES):
		if player.tile_pos == target:
			reached = true
			break
		await get_tree().process_frame
	Input.action_release(action)
	if not reached:
		return false
	# ActorBase assigns tile_pos before its tween ends. Wait for step effects.
	for frame: int in range(STEP_FRAMES):
		if not player.is_moving:
			return true
		await get_tree().process_frame
	return false


func _grass_neighbor(tile: Vector2i) -> Vector2i:
	var map: MapDef = _game._current_map
	if map.get_tile_char(tile) != "g" or map.warps.has(map.pos_key(tile)):
		return INVALID_TILE
	for direction: Vector2i in MOVE_ACTIONS:
		var neighbor: Vector2i = tile + direction
		if map.warps.has(map.pos_key(neighbor)):
			continue
		if _landing(tile, direction) == neighbor and _landing(neighbor, -direction) == tile:
			return neighbor
	return INVALID_TILE


func _find_encounter() -> bool:
	var goal: Callable = func(tile: Vector2i) -> bool: return _grass_neighbor(tile) != INVALID_TILE
	var path: Array[Vector2i] = _find_path(goal)
	if path.is_empty():
		return false
	var grass: Vector2i = path.back()
	var neighbor: Vector2i = _grass_neighbor(grass)
	if not await walk_to(grass):
		return false
	for steps: int in range(ENCOUNTER_STEPS + 1):
		if _game._state == GameController.GameState.BATTLE:
			return true
		if steps == ENCOUNTER_STEPS or _game._state != GameController.GameState.OVERWORLD:
			return false
		var target: Vector2i = neighbor if _game._player_actor.tile_pos == grass else grass
		if not await _step_to(target):
			return false
	return false


func _finish_battle() -> bool:
	var battle: BattleController = _game._battle_controller
	var cards: Dictionary = CardDatabase.get_all_cards()
	for frame: int in range(BATTLE_FRAMES):
		if _game._state != GameController.GameState.BATTLE:
			if battle._state == null or not battle._state.battle_over or not battle._flag_id.is_empty():
				return false
			return _advance_dialogue()
		var state: BattleState = battle._state
		if not _game._input_locked and not battle._busy and state != null and not state.battle_over:
			var hand: Array = state.combatants[0]["hand"]
			var playable: int = -1
			for index: int in range(hand.size()):
				if BattleEngine.can_play_card(state, 0, index, cards):
					playable = index
					break
			if playable >= 0:
				battle._on_card_play_requested(playable)
			else:
				battle._on_end_turn_requested()
		await get_tree().process_frame
	return false


func _advance_dialogue() -> bool:
	for advance: int in range(DIALOGUE_ADVANCES):
		if _game._state != GameController.GameState.DIALOGUE:
			break
		_game._dialogue_box.advance()
	return _game._state == GameController.GameState.OVERWORLD


func _advance_stage() -> bool:
	var cultivation: CultivationController = _game._cultivation
	var profile: PlayerProfile = _game._profile
	var initial_stage: int = profile.stage
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = TEST_SEED
	for attempt: int in range(BREAKTHROUGH_ATTEMPTS):
		for meditation: int in range(MEDITATION_LIMIT):
			if profile.bottleneck:
				break
			cultivation.meditate()
		if not profile.bottleneck:
			return false
		profile.stones = maxi(profile.stones, cultivation.get_stage_breakthrough_stone_cost())
		var pill_shortfall: int = Config.BREAKTHROUGH_PILL_COST - profile.get_item_count("stage_pill")
		if pill_shortfall > 0:
			profile.add_item("stage_pill", pill_shortfall)
		cultivation.attempt_stage_breakthrough(rng)
		if profile.stage > initial_stage:
			return true
	return false


func _interact_with_role(role: String) -> bool:
	var npc_tile: Vector2i = INVALID_TILE
	for npc: NpcActor in _game._npcs:
		if npc.role == role:
			npc_tile = npc.tile_pos
			break
	if npc_tile == INVALID_TILE:
		return false
	var goal: Callable = func(tile: Vector2i) -> bool:
		var delta: Vector2i = (tile - npc_tile).abs()
		return delta.x + delta.y == 1
	var path: Array[Vector2i] = _find_path(goal)
	if path.is_empty() or not await walk_to(path.back()):
		return false

	var player: PlayerActor = _game._player_actor
	var facing: Vector2i = npc_tile - player.tile_pos
	var action: StringName = MOVE_ACTIONS[facing]
	if player.facing_dir != facing:
		Input.action_press(action)
		for frame: int in range(STEP_FRAMES):
			if player.facing_dir == facing:
				break
			await get_tree().process_frame
		Input.action_release(action)
		if player.facing_dir != facing:
			return false
		for frame: int in range(STEP_FRAMES):
			if not player.is_moving:
				break
			await get_tree().process_frame
	if player.is_moving:
		return false
	var interact: InputEventAction = InputEventAction.new()
	interact.action = &"interact"
	interact.pressed = true
	Input.parse_input_event(interact)
	var release: InputEventAction = InputEventAction.new()
	release.action = &"interact"
	release.pressed = false
	Input.parse_input_event(release)
	await get_tree().process_frame
	if _game._state != GameController.GameState.NPC_INTERACTION:
		return false
	if not _game._npc_interaction._attack.disabled:
		return false
	_game._npc_interaction.dismiss_requested.emit()
	if _game._state != GameController.GameState.OVERWORLD:
		return false
	_right_click_tile(npc_tile)
	await get_tree().process_frame
	if _game._state != GameController.GameState.NPC_INTERACTION:
		return false
	_game._npc_interaction.talk_requested.emit()
	return true


func _right_click_tile(tile: Vector2i) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_RIGHT
	var tile_center: Vector2 = (Vector2(tile) + Vector2(0.5, 0.5)) * Config.TILE_SIZE
	event.position = (_game._world_root.get_global_transform_with_canvas() * tile_center) * Config.WORLD_RENDER_SCALE
	event.pressed = true
	get_viewport().push_input(event, true)
	var release: InputEventMouseButton = event.duplicate() as InputEventMouseButton
	release.pressed = false
	get_viewport().push_input(release, true)


func _check_inn() -> bool:
	var profile: PlayerProfile = _game._profile
	if _game._current_map.id != "inn":
		if not await _travel_to("hamlet") or not await _travel_to("inn"):
			return false
	var before: int = profile.total_days * Config.SLOTS_PER_DAY + profile.time_slot
	profile.hp = profile.get_max_hp() - 1
	if not await _interact_with_role("innkeeper") or _game._state != GameController.GameState.DIALOGUE:
		return false
	return (
		_advance_dialogue()
		and profile.hp == profile.get_max_hp()
		and profile.total_days * Config.SLOTS_PER_DAY + profile.time_slot == before + 1
		and profile.respawn_map_id == "inn"
		and profile.respawn_tile_pos == _game._current_map.spawns["door"]
	)


func _check_market() -> bool:
	if not await _travel_to("hamlet") or not await _travel_to("market"):
		return false
	if not await _interact_with_role("merchant") or not _game._shop_screen.visible:
		return false
	var profile: PlayerProfile = _game._profile
	var price: int = Config.pill_price(profile.get_stage_index())
	profile.stones = maxi(profile.stones, price)
	_game._shop_screen.render(profile)
	var stones: int = profile.stones
	var pills: int = profile.get_item_count("stage_pill")
	_game._shop_screen._buy.pressed.emit()
	_game._shop_screen.close_requested.emit()
	return (
		profile.stones == stones - price
		and profile.get_item_count("stage_pill") == pills + 1
		and _game._state == GameController.GameState.OVERWORLD
	)


func _check_save() -> bool:
	var previous_save: bool = FileAccess.file_exists(Config.SAVE_PATH)
	var original_bytes: PackedByteArray = []
	if previous_save:
		var original: FileAccess = FileAccess.open(Config.SAVE_PATH, FileAccess.READ)
		if original == null:
			return false
		var length: int = original.get_length()
		original_bytes = original.get_buffer(length)
		original.close()
		if original_bytes.size() != length:
			return false

	var profile: PlayerProfile = _game._profile
	var loaded: PlayerProfile = PlayerProfile.new()
	var old_save: FileAccess = FileAccess.open(Config.SAVE_PATH, FileAccess.WRITE)
	if old_save == null:
		return false
	old_save.store_string(JSON.stringify({"version": 1}))
	old_save.close()
	_game._title_screen.refresh_save_state()
	var old_save_rejected: bool = (
		not SaveService.has_save()
		and not SaveService.load_game(loaded)
		and _game._title_screen._continue_button.disabled
	)
	var round_trip: bool = SaveService.save_game(profile) and SaveService.load_game(loaded)
	var cleaned_up: bool = _restore_save(previous_save, original_bytes)
	return (
		old_save_rejected and round_trip and cleaned_up
		and loaded.map_id == profile.map_id
		and loaded.tile_pos == profile.tile_pos
		and loaded.realm == profile.realm
		and loaded.stage == profile.stage
		and loaded.defeated_flags == profile.defeated_flags
	)


func _restore_save(previous_save: bool, original_bytes: PackedByteArray) -> bool:
	if not previous_save:
		return not FileAccess.file_exists(Config.SAVE_PATH) or DirAccess.remove_absolute(Config.SAVE_PATH) == OK
	var original: FileAccess = FileAccess.open(Config.SAVE_PATH, FileAccess.WRITE)
	if original == null:
		return false
	original.store_buffer(original_bytes)
	var restored: bool = original.get_error() == OK
	original.close()
	return restored
