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
	var shade := ColorRect.new()
	shade.color = StoryUi.SHADE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center: CenterContainer = CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel: PanelContainer = PanelContainer.new()
	center.add_child(panel)
	panel.custom_minimum_size.x = 620
	StoryUi.framed(panel, 30)
	var contents: VBoxContainer = VBoxContainer.new()
	contents.add_theme_constant_override("separation", 18)
	panel.add_child(contents)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	contents.add_child(header)
	var merchant := StoryUi.artwork(header, AssetRegistry.sprite_preview("general_shop_merchant"))
	merchant.custom_minimum_size = Vector2(112, 112)
	var title := VBoxContainer.new()
	title.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_child(title)
	StoryUi.heading(title, "Market", 46)
	_balance = StoryUi.caption(title, "")
	contents.add_child(HSeparator.new())

	_buy = Button.new()
	_buy.pressed.connect(func() -> void: buy_requested.emit())
	StoryUi.style_gold_button(_buy)
	contents.add_child(_buy)

	var close: Button = Button.new()
	close.text = "Close"
	close.theme_type_variation = &"TianxuQuiet"
	close.pressed.connect(func() -> void: close_requested.emit())
	contents.add_child(close)


func render(profile: PlayerProfile) -> void:
	var price: int = Config.pill_price(profile.get_stage_index())
	_balance.text = "Stones: %d | Stage Pills: %d" % [profile.stones, profile.get_item_count("stage_pill")]
	_buy.text = "Buy Stage Pill (%d Stones)" % price
	_buy.disabled = profile.stones < price
