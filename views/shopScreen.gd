class_name ShopScreen
extends Control

signal buy_requested()
signal close_requested()

var _balance: Label
var _buy: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	theme = StoryUi.menu_theme()

	var center: CenterContainer = CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel: PanelContainer = PanelContainer.new()
	center.add_child(panel)
	panel.custom_minimum_size.x = 560
	var margins: MarginContainer = MarginContainer.new()
	for side: String in ["top", "bottom", "left", "right"]:
		margins.add_theme_constant_override("margin_" + side, 28)
	panel.add_child(margins)
	var contents: VBoxContainer = VBoxContainer.new()
	contents.add_theme_constant_override("separation", 14)
	margins.add_child(contents)

	_balance = Label.new()
	contents.add_child(_balance)

	_buy = Button.new()
	_buy.pressed.connect(func() -> void: buy_requested.emit())
	contents.add_child(_buy)

	var close: Button = Button.new()
	close.text = "Close"
	close.pressed.connect(func() -> void: close_requested.emit())
	contents.add_child(close)


func render(profile: PlayerProfile) -> void:
	var price: int = Config.pill_price(profile.get_stage_index())
	_balance.text = "Stones: %d | Stage Pills: %d" % [profile.stones, profile.get_item_count("stage_pill")]
	_buy.text = "Buy Stage Pill (%d Stones)" % price
	_buy.disabled = profile.stones < price
