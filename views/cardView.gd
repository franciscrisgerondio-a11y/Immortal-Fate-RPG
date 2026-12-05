class_name CardView
extends PanelContainer

signal card_clicked(hand_index: int)

var _hand_index: int = -1
var _name_label: Label = null
var _cost_label: Label = null
var _effect_label: Label = null
var _art_slot: TextureRect = null
var _play_button: Button = null


func _ready() -> void:
	custom_minimum_size = Vector2(236, 300)
	add_theme_stylebox_override("panel", StoryUi.box(Color("#202f38"), Color("#778b96"), 12))

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	add_child(vbox)

	_name_label = Label.new()
	_name_label.add_theme_font_size_override("font_size", 25)
	_name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_name_label)

	_cost_label = Label.new()
	_cost_label.add_theme_font_size_override("font_size", 21)
	vbox.add_child(_cost_label)

	_art_slot = TextureRect.new()
	_art_slot.name = "ArtSlot"
	_art_slot.custom_minimum_size = Vector2(0, 60)
	_art_slot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art_slot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vbox.add_child(_art_slot)

	_effect_label = Label.new()
	_effect_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_effect_label.add_theme_font_size_override("font_size", 22)
	_effect_label.max_lines_visible = 5
	_effect_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_effect_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_effect_label)

	_play_button = Button.new()
	_play_button.text = "Play"
	_play_button.pressed.connect(func() -> void: card_clicked.emit(_hand_index))
	vbox.add_child(_play_button)


func set_play_text(text: String) -> void:
	_play_button.text = text


func bind_card(card: CardDef, hand_index: int, cooldown_remaining: int, playable: bool) -> void:
	_hand_index = hand_index
	if card == null:
		return
	_name_label.text = card.display_name
	_cost_label.text = "Qi: %d | CD: %d" % [card.qi_cost, cooldown_remaining]
	_effect_label.text = card.effect_text
	tooltip_text = card.effect_text
	var tex_key: String = card.asset_id if not card.asset_id.is_empty() else "card_" + card.id
	_art_slot.texture = AssetRegistry.get_texture(tex_key)
	_art_slot.visible = _art_slot.texture != null
	var edge: Color = Color("#9dd6cf") if playable else Color("#60717d")
	add_theme_stylebox_override("panel", StoryUi.box(Color("#202f38"), edge, 12))
	_play_button.disabled = not playable
	_play_button.text = "CD(%d)" % cooldown_remaining if cooldown_remaining > 0 else "Play"
