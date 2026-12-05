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
	custom_minimum_size = Vector2(110, 140)
	var t: Theme = AssetRegistry.get_theme()
	if t != null:
		theme = t

	var vbox: VBoxContainer = VBoxContainer.new()
	add_child(vbox)

	_name_label = Label.new()
	_name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_name_label)

	_cost_label = Label.new()
	vbox.add_child(_cost_label)

	_art_slot = TextureRect.new()
	_art_slot.name = "ArtSlot"
	_art_slot.custom_minimum_size = Vector2(96, 32)
	_art_slot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art_slot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vbox.add_child(_art_slot)

	_effect_label = Label.new()
	_effect_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
	var tex_key: String = card.asset_id if not card.asset_id.is_empty() else "card_" + card.id
	_art_slot.texture = AssetRegistry.get_texture(tex_key)
	_play_button.disabled = not playable
	_play_button.text = "CD(%d)" % cooldown_remaining if cooldown_remaining > 0 else "Play"
