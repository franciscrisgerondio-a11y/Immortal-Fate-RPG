class_name BattleScreen
extends Control

signal card_play_requested(hand_index: int)
signal basic_strike_requested()
signal meditate_requested()
signal end_turn_requested()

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

var _log_label: Label = null
var _hand_box: HBoxContainer = null
var _strike_btn: Button = null
var _meditate_btn: Button = null
var _end_turn_btn: Button = null


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	var t: Theme = AssetRegistry.get_theme()
	if t != null:
		theme = t

	var bg: ColorRect = ColorRect.new()
	bg.color = Color(0.11, 0.12, 0.16, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var root_vbox: VBoxContainer = VBoxContainer.new()
	root_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_vbox.offset_left = 12
	root_vbox.offset_right = -12
	root_vbox.offset_top = 10
	root_vbox.offset_bottom = -10
	root_vbox.add_theme_constant_override("separation", 8)
	add_child(root_vbox)

	var top_hbox: HBoxContainer = HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 16)
	root_vbox.add_child(top_hbox)

	var player_panel: VBoxContainer = VBoxContainer.new()
	player_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(player_panel)
	_player_name_label = Label.new()
	player_panel.add_child(_player_name_label)
	var p_hp: Dictionary = _make_bar_row(player_panel)
	_player_hp_bar = p_hp["bar"]
	_player_hp_label = p_hp["label"]
	var p_sh: Dictionary = _make_bar_row(player_panel)
	_player_shield_bar = p_sh["bar"]
	_player_shield_label = p_sh["label"]
	var p_qi: Dictionary = _make_bar_row(player_panel)
	_player_qi_bar = p_qi["bar"]
	_player_qi_label = p_qi["label"]
	_player_status_label = Label.new()
	player_panel.add_child(_player_status_label)

	var enemy_panel: VBoxContainer = VBoxContainer.new()
	enemy_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(enemy_panel)
	_enemy_name_label = Label.new()
	enemy_panel.add_child(_enemy_name_label)
	var e_hp: Dictionary = _make_bar_row(enemy_panel)
	_enemy_hp_bar = e_hp["bar"]
	_enemy_hp_label = e_hp["label"]
	var e_sh: Dictionary = _make_bar_row(enemy_panel)
	_enemy_shield_bar = e_sh["bar"]
	_enemy_shield_label = e_sh["label"]
	var e_qi: Dictionary = _make_bar_row(enemy_panel)
	_enemy_qi_bar = e_qi["bar"]
	_enemy_qi_label = e_qi["label"]
	_enemy_status_label = Label.new()
	enemy_panel.add_child(_enemy_status_label)

	_log_label = Label.new()
	_log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_log_label.custom_minimum_size = Vector2(0, 44)
	root_vbox.add_child(_log_label)

	_hand_box = HBoxContainer.new()
	_hand_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hand_box.add_theme_constant_override("separation", 6)
	root_vbox.add_child(_hand_box)

	var action_hbox: HBoxContainer = HBoxContainer.new()
	action_hbox.add_theme_constant_override("separation", 10)
	root_vbox.add_child(action_hbox)

	_strike_btn = Button.new()
	_strike_btn.text = "Basic Strike (0 Qi)"
	_strike_btn.pressed.connect(func() -> void: basic_strike_requested.emit())
	action_hbox.add_child(_strike_btn)

	_meditate_btn = Button.new()
	_meditate_btn.text = "Meditate (+2 Qi, +1 Draw, End)"
	_meditate_btn.pressed.connect(func() -> void: meditate_requested.emit())
	action_hbox.add_child(_meditate_btn)

	_end_turn_btn = Button.new()
	_end_turn_btn.text = "End Turn"
	_end_turn_btn.pressed.connect(func() -> void: end_turn_requested.emit())
	action_hbox.add_child(_end_turn_btn)


func _make_bar_row(parent: VBoxContainer) -> Dictionary:
	var hbox: HBoxContainer = HBoxContainer.new()
	parent.add_child(hbox)
	var bar: ProgressBar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(140, 18)
	bar.show_percentage = false
	hbox.add_child(bar)
	var lbl: Label = Label.new()
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(lbl)
	return {"bar": bar, "label": lbl}


func set_log(text: String) -> void:
	if _log_label != null:
		_log_label.text = text


func render_state(state: BattleState, input_enabled: bool) -> void:
	var p: Dictionary = state.combatants[0]
	var e: Dictionary = state.combatants[1]

	_player_name_label.text = "%s (Turn %d)" % [str(p["name"]), state.turn_number]
	_player_hp_bar.max_value = int(p["max_hp"])
	_player_hp_bar.value = int(p["hp"])
	_player_hp_label.text = "HP: %d/%d" % [int(p["hp"]), int(p["max_hp"])]
	_player_shield_bar.max_value = maxi(1, int(p["max_hp"]))
	_player_shield_bar.value = int(p["shield"])
	_player_shield_label.text = "Shield: %d" % int(p["shield"])
	_player_qi_bar.max_value = int(p["max_qi"])
	_player_qi_bar.value = int(p["qi"])
	_player_qi_label.text = "Qi: %d/%d" % [int(p["qi"]), int(p["max_qi"])]
	_player_status_label.text = "Intent: %d | Bleed: %d | Plays: %d/%d" % [
		int(p["intent_stacks"]),
		int(p["bleed_stacks"]),
		state.cards_played_this_turn,
		Config.MAX_CARDS_PER_TURN,
	]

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
	_enemy_status_label.text = "Intent: %d | Bleed: %d" % [
		int(e["intent_stacks"]),
		int(e["bleed_stacks"]),
	]

	for child: Node in _hand_box.get_children():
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
		card_view.bind_card(card_def, i, cd_rem, playable)
		card_view.card_clicked.connect(func(idx: int) -> void: card_play_requested.emit(idx))

	_strike_btn.disabled = not (input_enabled and BattleEngine.can_basic_strike(state, 0))
	_meditate_btn.disabled = not (input_enabled and not state.battle_over and state.active_side == 0)
	_end_turn_btn.disabled = not (input_enabled and not state.battle_over and state.active_side == 0)
