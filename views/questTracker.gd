class_name QuestTracker
extends PanelContainer

var _main: Label
var _side: Label
var _waypoint: Label


func _ready() -> void:
	hide()
	StoryUi.bounds(self, Vector4(0.77, 0.025, 0.985, 0.025))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = StoryUi.menu_theme()
	add_theme_stylebox_override("panel", StoryUi.box(Color("#142220f2"), StoryUi.BRASS, 16))
	var content: VBoxContainer = VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 10)
	add_child(content)
	_main = _section(content, "Main Quest", StoryUi.GOLD)
	_waypoint = StoryUi.caption(content, "")
	_waypoint.add_theme_color_override("font_color", StoryUi.GOLD)
	_waypoint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_waypoint.hide()
	content.add_child(HSeparator.new())
	_side = _section(content, "Side Quests", StoryUi.JADE)


func _section(parent: VBoxContainer, title: String, tint: Color) -> Label:
	var heading := StoryUi.heading(parent, title, 24)
	heading.add_theme_color_override("font_color", tint)
	var text: Label = Label.new()
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_font_size_override("font_size", 22)
	parent.add_child(text)
	return text


func present(main: String, side: Array[String]) -> void:
	_main.text = main
	var preview: Array[String] = side.slice(0, 2)
	if side.size() > preview.size():
		preview.append("+%d more · Q opens the quest log" % (side.size() - preview.size()))
	_side.text = "No active side quests." if preview.is_empty() else "\n\n".join(preview)


func set_waypoint(label_text: String) -> void:
	_waypoint.text = "◆  " + label_text
	_waypoint.visible = not label_text.is_empty()
