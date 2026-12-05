class_name BattleScreen
extends Control

signal card_play_requested(hand_index: int)
signal basic_strike_requested()
signal meditate_requested()
signal end_turn_requested()
signal mulligan_requested(indices: Array[int])
signal arena_back_requested()
signal rematch_requested()
signal arena_pause_changed(paused: bool)
signal assist_requested(card_id: String)

var _enemy_name_label: Label = null
var _enemy_hp_bar: ProgressBar = null
var _enemy_hp_label: Label = null
var _enemy_shield_bar: ProgressBar = null
var _enemy_shield_label: Label = null
var _enemy_qi_bar: ProgressBar = null
var _enemy_qi_label: Label = null
var _enemy_status_label: Label = null

var _player_name_label: Label = null
var _player_hp_bar: ProgressBar = null
var _player_hp_label: Label = null
var _player_shield_bar: ProgressBar = null
var _player_shield_label: Label = null
var _player_qi_bar: ProgressBar = null
var _player_qi_label: Label = null
var _player_status_label: Label = null

var _history_dialog: AcceptDialog
var _history_text: TextEdit
var _history_diagnostics: CheckBox
var _history: Array[Dictionary] = []
var _arena_toolbar: HBoxContainer
var _pause_button: Button
var _assist_button: MenuButton
var _assist_cards: Array[String] = []
var _assist_ready_round: int
var _location_label: Label
var _tutorial_label: Label
var _tutorial_card: String
var _tutorial_end_only: bool
var _log_label: Label = null
var _hand_box: HBoxContainer = null
var _strike_btn: Button = null
var _meditate_btn: Button = null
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
	bg.color = Color("#151c22")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margins: MarginContainer = MarginContainer.new()
	for side: String in ["left", "right", "top", "bottom"]:
		margins.add_theme_constant_override("margin_" + side, 28)
	add_child(margins)
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layout: VBoxContainer = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 18)
	margins.add_child(layout)

	var battle_body: ScrollContainer = ScrollContainer.new()
	battle_body.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	battle_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(battle_body)

	var root_vbox: VBoxContainer = VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 16)
	battle_body.add_child(root_vbox)

	var toolbar: HBoxContainer = HBoxContainer.new()
	root_vbox.add_child(toolbar)
	toolbar.add_theme_constant_override("separation", 16)
	_location_label = Label.new()
	_location_label.hide()
	_location_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_location_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_location_label.add_theme_font_size_override("font_size", 30)
	_location_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var history_button: Button = Button.new()
	history_button.text = "Battle History"
	history_button.pressed.connect(_show_history)
	toolbar.add_child(history_button)
	toolbar.add_child(_location_label)
	_arena_toolbar = HBoxContainer.new()
	_arena_toolbar.hide()
	toolbar.add_child(_arena_toolbar)
	var back: Button = Button.new()
	back.text = "Back to Arena"
	back.pressed.connect(func() -> void: arena_back_requested.emit())
	_arena_toolbar.add_child(back)
	var rematch: Button = Button.new()
	rematch.text = "Same-seed Rematch"
	rematch.pressed.connect(func() -> void: rematch_requested.emit())
	_arena_toolbar.add_child(rematch)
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

	var player_panel: VBoxContainer = _make_combatant_panel(top_hbox, Color("#72bfa7"))
	_player_name_label = Label.new()
	_player_name_label.add_theme_font_size_override("font_size", 32)
	player_panel.add_child(_player_name_label)
	var p_hp: Dictionary = _make_bar_row(player_panel)
	_player_hp_bar = p_hp["bar"]
	_player_hp_label = p_hp["label"]
	_player_hp_bar.modulate = Color("#83bc9c")
	var p_sh: Dictionary = _make_bar_row(player_panel)
	_player_shield_bar = p_sh["bar"]
	_player_shield_label = p_sh["label"]
	_player_shield_bar.modulate = Color("#b2c6eb")
	var p_qi: Dictionary = _make_bar_row(player_panel)
	_player_qi_bar = p_qi["bar"]
	_player_qi_label = p_qi["label"]
	_player_qi_bar.modulate = Color("#e5bf79")
	_player_status_label = Label.new()
	_player_status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	player_panel.add_child(_player_status_label)

	var enemy_panel: VBoxContainer = _make_combatant_panel(top_hbox, Color("#d88579"))
	_enemy_name_label = Label.new()
	_enemy_name_label.add_theme_font_size_override("font_size", 32)
	enemy_panel.add_child(_enemy_name_label)
	var e_hp: Dictionary = _make_bar_row(enemy_panel)
	_enemy_hp_bar = e_hp["bar"]
	_enemy_hp_label = e_hp["label"]
	_enemy_hp_bar.modulate = Color("#e09b8e")
	var e_sh: Dictionary = _make_bar_row(enemy_panel)
	_enemy_shield_bar = e_sh["bar"]
	_enemy_shield_label = e_sh["label"]
	_enemy_shield_bar.modulate = Color("#b2c6eb")
	var e_qi: Dictionary = _make_bar_row(enemy_panel)
	_enemy_qi_bar = e_qi["bar"]
	_enemy_qi_label = e_qi["label"]
	_enemy_qi_bar.modulate = Color("#e5bf79")
	_enemy_status_label = Label.new()
	_enemy_status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	enemy_panel.add_child(_enemy_status_label)

	_log_label = Label.new()
	_log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_log_label.custom_minimum_size = Vector2(0, 44)
	_log_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_log_label.add_theme_color_override("font_color", Color("#dfc99e"))
	root_vbox.add_child(_log_label)

	_tutorial_label = Label.new()
	_tutorial_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tutorial_label.hide()
	root_vbox.add_child(_tutorial_label)

	var hand_scroll: ScrollContainer = ScrollContainer.new()
	hand_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hand_scroll.custom_minimum_size.y = 326
	root_vbox.add_child(hand_scroll)
	_hand_box = HBoxContainer.new()
	_hand_box.add_theme_constant_override("separation", 12)
	_hand_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hand_box.size_flags_vertical = Control.SIZE_SHRINK_END
	_hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	hand_scroll.add_child(_hand_box)

	var action_hbox: HBoxContainer = HBoxContainer.new()
	action_hbox.add_theme_constant_override("separation", 10)
	var command_panel: PanelContainer = PanelContainer.new()
	command_panel.add_theme_stylebox_override("panel", StoryUi.box(Color("#20292e"), Color("#586965"), 12))
	layout.add_child(command_panel)
	command_panel.add_child(action_hbox)

	_strike_btn = Button.new()
	_strike_btn.text = "Basic Strike (0 Qi)"
	_strike_btn.pressed.connect(func() -> void: basic_strike_requested.emit())
	action_hbox.add_child(_strike_btn)

	_meditate_btn = Button.new()
	_meditate_btn.text = "Meditate"
	_meditate_btn.tooltip_text = "Gain 2 Qi, draw one card, and end your turn."
	_meditate_btn.pressed.connect(func() -> void: meditate_requested.emit())
	action_hbox.add_child(_meditate_btn)

	_mulligan_btn = Button.new()
	_mulligan_btn.pressed.connect(_toggle_mulligan)
	action_hbox.add_child(_mulligan_btn)
	_assist_button = MenuButton.new()
	_assist_button.text = "Pillar Assist"
	_assist_button.hide()
	_assist_button.get_popup().id_pressed.connect(func(id: int) -> void: assist_requested.emit(_assist_cards[id]))
	action_hbox.add_child(_assist_button)
	var action_space: Control = Control.new()
	action_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_hbox.add_child(action_space)

	_end_turn_btn = Button.new()
	_end_turn_btn.text = "End Turn"
	_end_turn_btn.custom_minimum_size.x = 220
	StoryUi.style_button(_end_turn_btn)
	_end_turn_btn.pressed.connect(func() -> void: end_turn_requested.emit())
	action_hbox.add_child(_end_turn_btn)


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


func configure_arena(spectating: bool) -> void:
	_arena_toolbar.show()
	_pause_button.visible = spectating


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


func _make_combatant_panel(row: HBoxContainer, accent: Color) -> VBoxContainer:
	var field: PanelContainer = PanelContainer.new()
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.add_theme_stylebox_override("panel", StoryUi.box(Color("#202b31"), accent.darkened(0.36), 16))
	row.add_child(field)

	var stack: VBoxContainer = VBoxContainer.new()
	stack.add_theme_constant_override("separation", 4)
	field.add_child(stack)
	var stage: PanelContainer = PanelContainer.new()
	stage.custom_minimum_size.y = 180
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_theme_stylebox_override("panel", StoryUi.box(Color("#151e24"), accent.darkened(0.62), 0))
	stack.add_child(stage)

	var center: CenterContainer = CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(center)
	var marker: Panel = Panel.new()
	marker.custom_minimum_size = Vector2(92, 116)
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marker.add_theme_stylebox_override("panel", StoryUi.box(accent.darkened(0.73), accent.darkened(0.16), 0))
	center.add_child(marker)
	return stack


func _make_bar_row(parent: VBoxContainer) -> Dictionary:
	var hbox: HBoxContainer = HBoxContainer.new()
	parent.add_child(hbox)
	var bar: ProgressBar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(170, 24)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.show_percentage = false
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
	if not _mulligan_mode:
		card_play_requested.emit(index)
		return
	if index in _mulligan_indices:
		_mulligan_indices.erase(index)
	elif _mulligan_indices.size() < 2:
		_mulligan_indices.append(index)
	render_state(_rendered_state, true)


func _format_statuses(fighter: Dictionary) -> String:
	var entries: Array[String] = []
	var stacks_map: Dictionary = fighter["statuses"]
	for key: String in stacks_map:
		entries.append("%s %d" % [key.replace("_", " ").capitalize(), SchoolCombat.stacks(fighter, key)])
	for key: String in ["intent", "bleed"]:
		var count: int = int(fighter[key + "_stacks"])
		if count > 0:
			entries.append("%s %d" % [key.capitalize(), count])
	return " · ".join(entries)


func render_state(state: BattleState, input_enabled: bool) -> void:
	if _rendered_state != state:
		_mulligan_indices.clear()
		_mulligan_mode = false
	_rendered_state = state
	var p: Dictionary = state.combatants[0]
	var e: Dictionary = state.combatants[1]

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
	_player_status_label.text = "Plays %d/%d" % [state.cards_played_this_turn, int(p["play_limit"])]
	var statuses: String = _format_statuses(p)
	if not statuses.is_empty():
		_player_status_label.text += " · " + statuses

	_enemy_name_label.text = str(e["name"])
	_enemy_hp_bar.max_value = int(e["max_hp"])
	_enemy_hp_bar.value = int(e["hp"])
	_enemy_hp_label.text = "HP: %d/%d" % [int(e["hp"]), int(e["max_hp"])]
	_enemy_shield_bar.max_value = maxi(1, int(e["max_hp"]))
	_enemy_shield_bar.value = int(e["shield"])
	_enemy_shield_label.text = "Shield: %d" % int(e["shield"])
	_enemy_qi_bar.max_value = int(e["max_qi"])
	_enemy_qi_bar.value = int(e["qi"])
	_enemy_qi_label.text = "Qi: %d/%d" % [int(e["qi"]), int(e["max_qi"])]
	_enemy_status_label.text = _format_statuses(e)
	_player_status_label.tooltip_text = _player_status_label.text
	_enemy_status_label.tooltip_text = _enemy_status_label.text

	for child: Node in _hand_box.get_children():
		_hand_box.remove_child(child)
		child.queue_free()

	var p_hand: Array = p["hand"]
	var cooldowns: Dictionary = p["cooldowns"]
	var cards: Dictionary = CardDatabase.get_all_cards()
	for i: int in range(p_hand.size()):
		var cid: String = str(p_hand[i])
		var card_def: CardDef = CardDatabase.get_card(cid)
		var card_view: CardView = CardView.new()
		_hand_box.add_child(card_view)
		var cd_rem: int = int(cooldowns.get(cid, 0))
		var playable: bool = input_enabled and BattleEngine.can_play_card(state, 0, i, cards)
		playable = playable and not _tutorial_end_only and (_tutorial_card.is_empty() or _tutorial_card == cid)
		card_view.bind_card(card_def, i, cd_rem, playable or _mulligan_mode)
		if _mulligan_mode:
			card_view.set_play_text("Selected" if i in _mulligan_indices else "Swap")
		card_view.card_clicked.connect(_on_hand_card)

	var guided: bool = not _tutorial_card.is_empty() or _tutorial_end_only
	_mulligan_btn.visible = input_enabled and not guided and BattleEngine.can_mulligan(state, 0)
	_mulligan_btn.text = "Confirm %d" % _mulligan_indices.size() if _mulligan_mode else "Mulligan"
	input_enabled = input_enabled and not _mulligan_mode
	_strike_btn.disabled = not (input_enabled and not guided and BattleEngine.can_basic_strike(state, 0))
	_meditate_btn.disabled = not (input_enabled and not guided and not state.battle_over and state.active_side == 0)
	_assist_button.disabled = not input_enabled or state.round_number < _assist_ready_round or state.battle_over
	_end_turn_btn.disabled = not (input_enabled and _tutorial_card.is_empty() and not state.battle_over and state.active_side == 0)
