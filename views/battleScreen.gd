class_name BattleScreen
extends Control

signal card_play_requested(hand_index: int)
signal basic_strike_requested()
signal end_turn_requested()
signal mulligan_requested(indices: Array[int])
signal arena_back_requested()
signal rematch_requested()
signal arena_pause_changed(paused: bool)
signal assist_requested(card_id: String)

const HAND_CARD_SCALE: float = 1.22
const HAND_TOP_CLEARANCE: float = 56.0
const ACTION_TOP_INSET: int = 30
const FIGHTER_STATUS_GAP: float = 14.0
const FIGHTER_BUTTON_GAP: float = 10.0

var _enemy_intent: Label
var _enemy_name_label: Label = null
var _enemy_hp_bar: ProgressBar = null
var _enemy_hp_label: Label = null
var _enemy_shield_bar: ProgressBar = null
var _enemy_shield_label: Label = null
var _enemy_qi_bar: ProgressBar = null
var _enemy_qi_label: Label = null
var _enemy_statuses: HFlowContainer

var _player_name_label: Label = null
var _player_hp_bar: ProgressBar = null
var _player_hp_label: Label = null
var _player_shield_bar: ProgressBar = null
var _player_shield_label: Label = null
var _player_qi_bar: ProgressBar = null
var _player_qi_label: Label = null
var _player_plays_label: Label
var _player_statuses: HFlowContainer
var _turn_markers: Array[TextureRect] = []
var _fighter_portraits: Array[TextureRect] = []

var _history_dialog: AcceptDialog
var _history_text: TextEdit
var _history_diagnostics: CheckBox
var _history: Array[Dictionary] = []
var _arena_toolbar: HBoxContainer
var _arena_back_button: Button
var _rematch_button: Button
var _pause_button: Button
var _assist_button: MenuButton
var _assist_cards: Array[String] = []
var _assist_ready_round: int
var _location_label: Label
var _backdrop_clip: Control
var _backdrop: TextureRect
var _backdrop_id: String = BattleBackdrops.ARENA
var _status_panels: HBoxContainer
var battle_stage: BattleStage
var _tutorial_label: Label
var _tutorial_card: String
var _tutorial_end_only: bool
var _log_label: Label = null
var _hand_box: Control = null
var _hand_pose: float = 0.0
var _hand_tween: Tween
var _hand_lowered: bool = false
var _skill_animating: bool = false
var _enemy_hand: bool = false
var _spectating: bool = false
var _inspected_card: int = -1
var _hand_entries: Array[Array] = []
var _strike_btn: Button = null
var _end_turn_btn: Button = null
var _mulligan_btn: Button
var _mulligan_mode: bool = false
var _mulligan_indices: Array[int] = []
var _rendered_state: BattleState


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	theme = StoryUi.menu_theme()

	var bg: ColorRect = ColorRect.new()
	bg.color = StoryUi.INK
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_backdrop_clip = Control.new()
	_backdrop_clip.clip_contents = true
	_backdrop_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_backdrop_clip)
	_backdrop_clip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop = TextureRect.new()
	_backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_backdrop_clip.add_child(_backdrop)
	var shade := ColorRect.new()
	shade.color = Color("#0d171b55")
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	battle_stage = BattleStage.new()
	add_child(battle_stage)
	battle_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margins: MarginContainer = MarginContainer.new()
	for side: String in ["left", "right", "top"]:
		margins.add_theme_constant_override("margin_" + side, 24)
	add_child(margins)
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layout: VBoxContainer = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	margins.add_child(layout)

	var battle_body: ScrollContainer = ScrollContainer.new()
	battle_body.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	battle_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(battle_body)

	var root_vbox: VBoxContainer = VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 10)
	battle_body.add_child(root_vbox)

	var toolbar: HBoxContainer = HBoxContainer.new()
	root_vbox.add_child(toolbar)
	toolbar.add_theme_constant_override("separation", 16)
	_location_label = Label.new()
	_location_label.theme_type_variation = &"TianxuHeading"
	_location_label.hide()
	_location_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_location_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_location_label.add_theme_font_size_override("font_size", 30)
	_location_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var history_button: Button = Button.new()
	history_button.text = "Battle History"
	history_button.theme_type_variation = &"TianxuQuiet"
	history_button.pressed.connect(_show_history)
	toolbar.add_child(history_button)
	toolbar.add_child(_location_label)
	_arena_toolbar = HBoxContainer.new()
	_arena_toolbar.hide()
	toolbar.add_child(_arena_toolbar)
	_arena_back_button = Button.new()
	_arena_back_button.text = "Back to Arena"
	_arena_back_button.pressed.connect(func() -> void: arena_back_requested.emit())
	_arena_toolbar.add_child(_arena_back_button)
	_rematch_button = Button.new()
	_rematch_button.text = "Same-seed Rematch"
	_rematch_button.pressed.connect(func() -> void: rematch_requested.emit())
	_arena_toolbar.add_child(_rematch_button)
	_pause_button = Button.new()
	_pause_button.text = "Pause"
	_pause_button.toggle_mode = true
	_pause_button.toggled.connect(func(paused: bool) -> void:
		_pause_button.text = "Resume" if paused else "Pause"
		arena_pause_changed.emit(paused)
	)
	_arena_toolbar.add_child(_pause_button)
	_build_history_dialog()

	var top_hbox: HBoxContainer = HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 40)
	root_vbox.add_child(top_hbox)

	_player_statuses = _make_status_row()
	var player_panel: VBoxContainer = _make_combatant_panel(top_hbox, StoryUi.JADE, _player_statuses, false)
	_player_name_label = Label.new()
	_player_name_label.theme_type_variation = &"TianxuHeading"
	_player_name_label.add_theme_font_size_override("font_size", 32)
	_add_title_row(player_panel, _player_name_label, "turn_player")
	var p_hp: Dictionary = _make_bar_row(player_panel, "hp")
	_player_hp_bar = p_hp["bar"]
	_player_hp_label = p_hp["label"]
	var p_sh: Dictionary = _make_bar_row(player_panel, "shield")
	_player_shield_bar = p_sh["bar"]
	_player_shield_label = p_sh["label"]
	var p_qi: Dictionary = _make_bar_row(player_panel, "qi")
	_player_qi_bar = p_qi["bar"]
	_player_qi_label = p_qi["label"]
	_player_plays_label = Label.new()
	player_panel.add_child(_player_plays_label)

	_enemy_statuses = _make_status_row()
	var enemy_panel: VBoxContainer = _make_combatant_panel(top_hbox, Color("#d5907c"), _enemy_statuses, true)
	_enemy_name_label = Label.new()
	_enemy_name_label.theme_type_variation = &"TianxuHeading"
	_enemy_name_label.add_theme_font_size_override("font_size", 32)
	_add_title_row(enemy_panel, _enemy_name_label, "turn_enemy")
	var e_hp: Dictionary = _make_bar_row(enemy_panel, "hp")
	_enemy_hp_bar = e_hp["bar"]
	_enemy_hp_label = e_hp["label"]
	var e_sh: Dictionary = _make_bar_row(enemy_panel, "shield")
	_enemy_shield_bar = e_sh["bar"]
	_enemy_shield_label = e_sh["label"]
	var e_qi: Dictionary = _make_bar_row(enemy_panel, "qi")
	_enemy_qi_bar = e_qi["bar"]
	_enemy_qi_label = e_qi["label"]
	_enemy_intent = Label.new()
	_enemy_intent.add_theme_color_override("font_color", Color("#f3ca87"))
	_enemy_intent.add_theme_font_size_override("font_size", 17)
	_enemy_intent.clip_text = true
	_enemy_intent.mouse_filter = Control.MOUSE_FILTER_PASS
	enemy_panel.add_child(_enemy_intent)

	var stage_space: Control = root_vbox.add_spacer(false)
	stage_space.custom_minimum_size.y = 140.0

	_log_label = Label.new()
	_log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_log_label.custom_minimum_size = Vector2(0, 38)
	_log_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_log_label.add_theme_color_override("font_color", Color("#dfc99e"))
	root_vbox.add_child(_log_label)

	_tutorial_label = Label.new()
	_tutorial_label.theme_type_variation = &"TianxuCaption"
	_tutorial_label.add_theme_stylebox_override("normal", StoryUi.box(Color("#142220e8"), StoryUi.BRASS, 8))
	_tutorial_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tutorial_label.hide()
	root_vbox.add_child(_tutorial_label)

	var hand_row := HBoxContainer.new()
	hand_row.add_theme_constant_override("separation", 10)
	layout.add_child(hand_row)

	var left_slot := MarginContainer.new()
	left_slot.add_theme_constant_override("margin_top", ACTION_TOP_INSET)
	hand_row.add_child(left_slot)
	var left_actions := VBoxContainer.new()
	left_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	left_actions.custom_minimum_size.x = 220
	left_slot.add_child(left_actions)

	_strike_btn = Button.new()
	_strike_btn.text = "Basic Strike (0 Qi)"
	StoryUi.style_gold_button(_strike_btn)
	_strike_btn.pressed.connect(func() -> void: basic_strike_requested.emit())
	left_actions.add_child(_strike_btn)

	_mulligan_btn = Button.new()
	_mulligan_btn.hide()
	_mulligan_btn.pressed.connect(_toggle_mulligan)
	left_actions.add_child(_mulligan_btn)
	_assist_button = MenuButton.new()
	_assist_button.text = "Pillar Assist"
	_assist_button.hide()
	_assist_button.get_popup().id_pressed.connect(func(id: int) -> void: assist_requested.emit(_assist_cards[id]))
	left_actions.add_child(_assist_button)

	_hand_box = Control.new()
	_hand_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hand_box.clip_contents = true
	_hand_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hand_box.resized.connect(_layout_hand)
	hand_row.add_child(_hand_box)

	var right_slot := MarginContainer.new()
	right_slot.add_theme_constant_override("margin_top", ACTION_TOP_INSET)
	hand_row.add_child(right_slot)
	_end_turn_btn = Button.new()
	_end_turn_btn.text = "End Turn"
	_end_turn_btn.tooltip_text = "Gain %d Qi, draw %d card, and end your turn." % [
		Config.END_TURN_QI_GAIN, Config.END_TURN_DRAW_GAIN,
	]
	_end_turn_btn.custom_minimum_size.x = 220
	_end_turn_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	StoryUi.style_gold_button(_end_turn_btn)
	_end_turn_btn.pressed.connect(func() -> void: end_turn_requested.emit())
	right_slot.add_child(_end_turn_btn)
	resized.connect(_layout_hand)
	_status_panels = top_hbox
	for control: Control in [_backdrop_clip, _status_panels, _strike_btn, _end_turn_btn]:
		control.item_rect_changed.connect(_align_fighters)
	_align_fighters.call_deferred()
	_layout_hand.call_deferred()


func _align_fighters() -> void:
	var clip: Rect2 = _backdrop_clip.get_global_rect()
	if not clip.has_area():
		return
	var texture_size: Vector2 = _backdrop.texture.get_size() if _backdrop.texture != null else clip.size
	var cover: float = maxf(clip.size.x / texture_size.x, clip.size.y / texture_size.y)
	var painted_size: Vector2 = texture_size * cover
	var covered_offset: Vector2 = (clip.size - painted_size) * 0.5
	var ground: Vector2 = BattleBackdrops.ground_placement(_backdrop_id)
	var strike: Rect2 = _strike_btn.get_global_rect()
	var end_turn: Rect2 = _end_turn_btn.get_global_rect()
	var control_top: float = minf(strike.position.y, end_turn.position.y) - clip.position.y
	# Shift the crop up when a wide window would otherwise push the floor under the controls.
	var floor_in_texture: float = ground.y * painted_size.y
	covered_offset.y = clampf(minf(covered_offset.y, control_top - FIGHTER_BUTTON_GAP - floor_in_texture),
		clip.size.y - painted_size.y, 0.0)
	_backdrop.position = covered_offset
	_backdrop.size = painted_size

	var painted_origin: Vector2 = clip.position + covered_offset
	var floor_y: float = painted_origin.y + floor_in_texture
	var player_x: float = maxf(strike.get_center().x, painted_origin.x + ground.x * painted_size.x)
	var enemy_x: float = minf(end_turn.get_center().x, painted_origin.x + (1.0 - ground.x) * painted_size.x)
	var stage_origin: Vector2 = battle_stage.global_position
	var height: float = floor_y - _status_panels.get_global_rect().end.y - FIGHTER_STATUS_GAP
	battle_stage.set_standing_area(Vector2(player_x, floor_y) - stage_origin,
		Vector2(enemy_x, floor_y) - stage_origin, height)


func set_background(id: String) -> void:
	_backdrop_id = id
	_backdrop.texture = AssetRegistry.get_battleback(id)
	if _backdrop.texture == null:
		_backdrop_id = BattleBackdrops.ARENA
		_backdrop.texture = AssetRegistry.get_battleback(_backdrop_id)
	_align_fighters()


func set_location(location: String) -> void:
	_location_label.text = location
	_location_label.visible = not location.is_empty()


func configure_assist(cards: Array[String], ready_round: int) -> void:
	_assist_cards = cards.duplicate()
	_assist_ready_round = ready_round
	var popup: PopupMenu = _assist_button.get_popup()
	popup.clear()
	for index: int in range(cards.size()):
		var card: CardDef = CardDatabase.get_card(cards[index])
		popup.add_item(card.display_name, index)
	_assist_button.visible = not cards.is_empty()


func configure_arena(spectating: bool, exit_caption: String = "Back to Arena") -> void:
	_spectating = spectating
	_arena_back_button.text = exit_caption
	_arena_toolbar.show()
	_pause_button.visible = spectating


func set_arena_set_progress(progress: String, next_action: String = "") -> void:
	set_location(progress)
	_rematch_button.text = next_action
	_rematch_button.visible = not next_action.is_empty()


func finish_arena(state: BattleState) -> void:
	_pause_button.hide()
	set_tutorial("")
	render_state(state, false)
	set_log("%s wins. Review Battle History or start a same-seed rematch." %
		str(state.combatants[state.winner_side]["name"]))


func set_tutorial(instruction: String, required_card: String = "", end_only: bool = false) -> void:
	_tutorial_label.text = instruction
	_tutorial_label.visible = not instruction.is_empty()
	_tutorial_card = required_card
	_tutorial_end_only = end_only


func _build_history_dialog() -> void:
	_history_dialog = AcceptDialog.new()
	_history_dialog.title = "Battle History"
	_history_dialog.theme = theme
	_history_dialog.get_ok_button().text = "Close"
	add_child(_history_dialog)
	var layout: VBoxContainer = VBoxContainer.new()
	_history_dialog.add_child(layout)
	_history_diagnostics = CheckBox.new()
	_history_diagnostics.text = "Show AI decisions and search details"
	_history_diagnostics.toggled.connect(func(_enabled: bool) -> void: _refresh_history())
	layout.add_child(_history_diagnostics)
	_history_text = TextEdit.new()
	_history_text.editable = false
	_history_text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_history_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(_history_text)


func _show_history() -> void:
	_refresh_history()
	_history_dialog.popup_centered_ratio(0.7)


func _refresh_history() -> void:
	var entries: PackedStringArray = []
	for entry: Dictionary in _history:
		if not bool(entry["diagnostic"]) or _history_diagnostics.button_pressed:
			entries.append(entry["message"])
	_history_text.text = "\n".join(entries)
	_history_text.set_caret_line(_history_text.get_line_count() - 1)


func reset_history() -> void:
	_history.clear()
	_history_dialog.hide()


func record_event(round_number: int, event: BattleEvent) -> void:
	var message: String = event.message
	if event.type == "card_played":
		message += " Spent %d Qi." % event.amount
	_append_history(round_number, message, false)


func record_ai_decision(
	round_number: int, fighter: String, elapsed_ms: float, plans: int = -1, states: int = 0,
	breakdown: Array[String] = []
) -> void:
	var message: String = "%s decided in %.2f ms." % [fighter, elapsed_ms]
	if plans >= 0:
		message += " Minimax evaluated %d plans and simulated %d states." % [plans, states]
	if not breakdown.is_empty():
		message += "\n" + "\n".join(breakdown)
	_append_history(round_number, message, true)


func _append_history(round_number: int, message: String, diagnostic: bool) -> void:
	_history.append({"diagnostic": diagnostic, "message": "Round %d  %s" % [round_number, message]})
	if _history_dialog.visible and (not diagnostic or _history_diagnostics.button_pressed):
		_history_text.set_caret_line(_history_text.get_line_count() - 1)
		_history_text.set_caret_column(_history_text.get_line(_history_text.get_caret_line()).length())
		_history_text.insert_text_at_caret(("\n" if not _history_text.text.is_empty() else "") + _history.back()["message"])


func _make_combatant_panel(row: HBoxContainer, accent: Color, statuses: HFlowContainer, opponent: bool) -> VBoxContainer:
	var field: PanelContainer = PanelContainer.new()
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var frame := StoryUi.box(Color("#131e1ee0"), accent.darkened(0.34), 14)
	frame.border_width_top = 3
	field.add_theme_stylebox_override("panel", frame)
	row.add_child(field)
	var contents := HBoxContainer.new()
	contents.add_theme_constant_override("separation", 14)
	field.add_child(contents)
	var portrait_frame := PanelContainer.new()
	portrait_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	portrait_frame.add_theme_stylebox_override("panel", StoryUi.box(Color("#192421"), accent.darkened(0.4), 6))
	contents.add_child(portrait_frame)
	var portrait := StoryUi.artwork(portrait_frame, null)
	portrait.custom_minimum_size = Vector2(96, 110)
	_fighter_portraits.append(portrait)
	var stack: VBoxContainer = VBoxContainer.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", 4)
	contents.add_child(stack)
	if opponent:
		contents.move_child(portrait_frame, -1)
	var status_area: MarginContainer = MarginContainer.new()
	status_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(status_area)
	status_area.add_child(statuses)
	return stack


func set_fighter_portraits(player: String, enemy: String) -> void:
	_fighter_portraits[0].texture = AssetRegistry.sprite_preview(player)
	_fighter_portraits[1].texture = AssetRegistry.sprite_preview(enemy)


func _add_title_row(parent: VBoxContainer, label: Label, asset: String) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var icon := TextureRect.new()
	icon.texture = AssetRegistry.get_texture("sprite_" + asset)
	icon.custom_minimum_size = Vector2(30, 30)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	row.add_child(label)
	_turn_markers.append(icon)


func style_enemy_hp(boss: bool) -> void:
	_style_meter(_enemy_hp_bar, "boss_hp" if boss else "hp")


func _style_meter(bar: ProgressBar, asset: String) -> void:
	var frame: StyleBoxTexture = StoryUi.asset_box(asset + "_bar_frame", Vector4(12, 6, 12, 6), 0)
	var fill: StyleBoxTexture = StoryUi.asset_box(asset + "_bar_fill", Vector4(3, 3, 3, 3), 0)
	if frame != null and fill != null:
		fill.set_expand_margin_all(-3.0)
		bar.add_theme_stylebox_override("background", frame)
		bar.add_theme_stylebox_override("fill", fill)


func _make_bar_row(parent: VBoxContainer, asset: String) -> Dictionary:
	var hbox: HBoxContainer = HBoxContainer.new()
	parent.add_child(hbox)
	var bar: ProgressBar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(170, 24)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.show_percentage = false
	_style_meter(bar, asset)
	hbox.add_child(bar)
	var lbl: Label = Label.new()
	lbl.custom_minimum_size.x = 205
	hbox.add_child(lbl)
	return {"bar": bar, "label": lbl}


func set_log(text: String) -> void:
	if _log_label != null:
		_log_label.text = text


func _toggle_mulligan() -> void:
	if _mulligan_mode:
		var selected: Array[int] = _mulligan_indices.duplicate()
		_mulligan_mode = false
		_mulligan_indices.clear()
		if not selected.is_empty():
			mulligan_requested.emit(selected)
			return
	else:
		_mulligan_mode = true
	render_state(_rendered_state, true)


func _on_hand_card(index: int) -> void:
	if _enemy_hand:
		_inspected_card = -1 if _inspected_card == index else index
		_update_hand_pose()
		return
	if _skill_animating:
		return
	if not _mulligan_mode:
		card_play_requested.emit(index)
		return
	if index in _mulligan_indices:
		_mulligan_indices.erase(index)
	elif _mulligan_indices.size() < 2:
		_mulligan_indices.append(index)
	render_state(_rendered_state, true)


func set_skill_animating(active: bool) -> void:
	_skill_animating = active
	_update_hand_pose()


func _update_hand_pose() -> void:
	var lowered: bool = _skill_animating or (_enemy_hand and _inspected_card < 0)
	if lowered == _hand_lowered:
		return
	_hand_lowered = lowered
	if _hand_tween != null:
		_hand_tween.kill()
	_hand_tween = create_tween()
	_hand_tween.tween_method(_apply_hand_pose, _hand_pose, 1.0 if lowered else 0.0, 0.20) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _apply_hand_pose(pose: float) -> void:
	_hand_pose = pose
	_layout_hand()


func _render_hand(state: BattleState, input_enabled: bool) -> void:
	var p: Dictionary = state.combatants[0]
	var hand: Array = p["hand"]
	var cooldowns: Dictionary = p["cooldowns"]
	var cards: Dictionary = CardDatabase.get_all_cards()
	var entries: Array[Array] = []
	for index: int in range(hand.size()):
		var id: String = hand[index]
		var playable: bool = input_enabled and BattleEngine.can_play_card(state, 0, index, cards)
		playable = playable and not _tutorial_end_only and (_tutorial_card.is_empty() or _tutorial_card == id)
		var label: String = ""
		if _mulligan_mode:
			label = "Selected" if index in _mulligan_indices else "Swap"
		entries.append([id, int(cooldowns.get(id, 0)), playable or _mulligan_mode, _enemy_hand, label])
	if entries == _hand_entries:
		return
	_hand_entries = entries
	for child: Node in _hand_box.get_children():
		_hand_box.remove_child(child)
		child.queue_free()
	for index: int in range(entries.size()):
		var entry: Array = entries[index]
		var card_view := CardView.new()
		_hand_box.add_child(card_view)
		card_view.bind_card(CardDatabase.get_card(entry[0]), index, entry[1], entry[2], entry[3])
		if not entry[4].is_empty():
			card_view.set_play_text(entry[4])
		card_view.card_clicked.connect(_on_hand_card)
	_layout_hand()


func _layout_hand() -> void:
	var card_scale: float = _hand_card_scale()
	_hand_box.custom_minimum_size.y = ceilf((CardView.FACE_SIZE.y + HAND_TOP_CLEARANCE) * card_scale)
	var count: int = _hand_box.get_child_count()
	if count == 0:
		return
	var width: float = CardView.FACE_SIZE.x * card_scale
	var steps: int = count - 1
	var spread: float = minf(_hand_box.size.x * 0.9, _hand_box.size.x - 100.0 * card_scale)
	var spacing: float = clampf((spread - width) / maxi(1, steps), 0.0, width * 0.66)
	var first_center: float = (_hand_box.size.x - spacing * steps) * 0.5
	var label_space: float = (CardView.HAND_SIZE.y - CardView.FACE_SIZE.y) * card_scale if _mulligan_mode else 0.0
	var tucked_pivot: float = _hand_box.size.y + CardView.FACE_SIZE.y * card_scale * 0.5
	for index: int in range(count):
		var card: CardView = _hand_box.get_child(index)
		var angle: float = 0.0 if steps == 0 else (2.0 * index / steps - 1.0)
		card.rotation_degrees = angle * minf(9.0, steps * 2.8) * (1.0 - _hand_pose)
		card.set_highlight_enabled(not _hand_lowered and _hand_pose <= 0.0)
		card.scale = Vector2.ONE * card_scale
		var fan_dip: float = 12.0 * angle * angle * card_scale
		if _mulligan_mode:
			fan_dip = -absf(sin(card.rotation)) * width * 0.5
		var raised_pivot: float = _hand_box.size.y + fan_dip - label_space
		card.position = Vector2(first_center + index * spacing, lerpf(raised_pivot, tucked_pivot, _hand_pose)) - card.pivot_offset


func _hand_card_scale() -> float:
	var width_fit: float = _hand_box.size.x / (CardView.FACE_SIZE.x + 80.0)
	var height_fit: float = size.y * 0.46 / (CardView.FACE_SIZE.y + HAND_TOP_CLEARANCE)
	return clampf(minf(width_fit, height_fit), 0.01, HAND_CARD_SCALE)


func _make_status_row() -> HFlowContainer:
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 4)
	row.size_flags_vertical = Control.SIZE_SHRINK_END
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.hide()
	return row


func _render_statuses(row: HFlowContainer, fighter: Dictionary, round_number: int) -> void:
	var wrath_active: bool = Config.WRATH_ENABLED and round_number >= Config.WRATH_START_ROUND
	var status_snapshot: Array = [fighter["statuses"].duplicate(true), fighter["shield"], wrath_active]
	if row.get_meta("status_snapshot", []) == status_snapshot:
		return
	row.set_meta("status_snapshot", status_snapshot)
	for child: Node in row.get_children():
		row.remove_child(child)
		child.queue_free()

	var statuses: Dictionary = fighter["statuses"]
	var keys: Array = statuses.keys()
	keys.sort()
	for key: String in keys:
		var count: int = SchoolCombat.stacks(fighter, key)
		if count <= 0:
			continue
		var turns: int = int(statuses.get(key, {}).get("turns", 0))
		var icon_id: String = {"injury": "internal_injury", "meridian": "open_meridian"}.get(key, key)
		var caption: String = "%s ×%d" % [icon_id.capitalize(), count]
		if turns > 0:
			caption += " · %d turns left" % turns
		_add_status_icon(row, icon_id, caption, count)

	var shield: int = int(fighter["shield"])
	if shield > 0:
		_add_status_icon(row, "shield", "Shield: %d" % shield)
	if wrath_active:
		_add_status_icon(row, "heavens_wrath", "Heaven's Wrath")
	row.visible = row.get_child_count() > 0


func _add_status_icon(row: HFlowContainer, id: String, caption: String, count: int = 0) -> void:
	var description: String = AssetRegistry.get_status_description(id)
	if not description.is_empty():
		caption += "\n" + description
	var texture: Texture2D = AssetRegistry.get_texture("status_" + id)
	if texture == null:
		texture = AssetRegistry.get_texture("sprite_icon_" + id)
	if texture == null:
		var fallback := Label.new()
		fallback.text = id.capitalize() + (" ×%d" % count if count > 0 else "")
		fallback.tooltip_text = caption
		fallback.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(fallback)
		return

	var icon := TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = Vector2(42, 42)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_PASS
	icon.tooltip_text = caption
	icon.accessibility_name = caption
	row.add_child(icon)
	if count > 0:
		var badge := Label.new()
		badge.text = str(count)
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		badge.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		badge.add_theme_font_size_override("font_size", 16)
		badge.add_theme_color_override("font_outline_color", Color.BLACK)
		badge.add_theme_constant_override("outline_size", 6)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.add_child(badge)
		badge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func render_state(state: BattleState, input_enabled: bool) -> void:
	if _rendered_state != state:
		_mulligan_indices.clear()
		_mulligan_mode = false
		_inspected_card = -1
		_enemy_hand = false
	_rendered_state = state
	if state.battle_over or (state.active_side == 0 and (input_enabled or _spectating)):
		_enemy_hand = false
		_inspected_card = -1
	elif state.active_side == 1:
		_enemy_hand = true
	_update_hand_pose()
	var p: Dictionary = state.combatants[0]
	var e: Dictionary = state.combatants[1]
	for side: int in _turn_markers.size():
		_turn_markers[side].modulate.a = 1.0 if not state.battle_over and state.active_side == side else 0.24

	_player_name_label.text = "%s · Round %d" % [str(p["name"]), state.round_number]
	_player_hp_bar.max_value = int(p["max_hp"])
	_player_hp_bar.value = int(p["hp"])
	_player_hp_label.text = "HP: %d/%d" % [int(p["hp"]), int(p["max_hp"])]
	_player_shield_bar.max_value = maxi(1, int(p["max_hp"]))
	_player_shield_bar.value = int(p["shield"])
	_player_shield_label.text = "Shield: %d" % int(p["shield"])
	_player_qi_bar.max_value = int(p["max_qi"])
	_player_qi_bar.value = int(p["qi"])
	_player_qi_label.text = "Qi: %d/%d" % [int(p["qi"]), int(p["max_qi"])]
	_player_plays_label.text = "Plays %d/%d" % [state.cards_played_this_turn, int(p["play_limit"])]
	_render_statuses(_player_statuses, p, state.round_number)

	_enemy_name_label.text = str(e["name"])
	_enemy_intent.visible = not state.battle_over and e.get("show_intent", true)
	_enemy_intent.text = "Intent  " + BattleEngine.Tactics.intent(e)
	_enemy_intent.tooltip_text = _enemy_intent.text + "\nA tactical priority. A winning move or immediate danger can override it."
	_enemy_hp_bar.max_value = int(e["max_hp"])
	_enemy_hp_bar.value = int(e["hp"])
	_enemy_hp_label.text = "HP: %d/%d" % [int(e["hp"]), int(e["max_hp"])]
	_enemy_shield_bar.max_value = maxi(1, int(e["max_hp"]))
	_enemy_shield_bar.value = int(e["shield"])
	_enemy_shield_label.text = "Shield: %d" % int(e["shield"])
	_enemy_qi_bar.max_value = int(e["max_qi"])
	_enemy_qi_bar.value = int(e["qi"])
	_enemy_qi_label.text = "Qi: %d/%d" % [int(e["qi"]), int(e["max_qi"])]
	_render_statuses(_enemy_statuses, e, state.round_number)

	_render_hand(state, input_enabled)

	var guided: bool = not _tutorial_card.is_empty() or _tutorial_end_only
	_mulligan_btn.visible = input_enabled and not guided and BattleEngine.can_mulligan(state, 0)
	_mulligan_btn.text = "Confirm %d" % _mulligan_indices.size() if _mulligan_mode else "Mulligan"
	input_enabled = input_enabled and not _mulligan_mode
	_strike_btn.disabled = not (input_enabled and not guided and BattleEngine.can_basic_strike(state, 0))
	_assist_button.disabled = not input_enabled or state.round_number < _assist_ready_round or state.battle_over
	_end_turn_btn.disabled = not (input_enabled and _tutorial_card.is_empty() and not state.battle_over and state.active_side == 0)
