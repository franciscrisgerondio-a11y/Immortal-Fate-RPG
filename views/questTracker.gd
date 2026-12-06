class_name QuestTracker
extends PanelContainer

var _main: Label
var _side: Label


func _ready() -> void:
	hide()
	StoryUi.bounds(self, Vector4(0.77, 0.025, 0.985, 0.025))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = StoryUi.menu_theme()
	add_theme_stylebox_override("panel", StoryUi.box(Color("#14252ce8"), Color("#759385"), 16))
	var content: VBoxContainer = VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 10)
	add_child(content)
	_main = _section(content, "Main Quest", Color("#e6c794"))
	_side = _section(content, "Side Quests", Color("#a6d6bf"))


func _section(parent: VBoxContainer, title: String, tint: Color) -> Label:
	var heading: Label = Label.new()
	heading.text = title
	heading.add_theme_color_override("font_color", tint)
	parent.add_child(heading)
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
