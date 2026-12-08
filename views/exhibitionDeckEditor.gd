extends ConfirmationDialog

const EDITOR_SIZE := Vector2i(1380, 840)

var _realm: int
var _deck: Array[String] = []
var _default_deck: Array[String] = []
var _pool: Array[CardDef] = []
var _apply: Callable
var _school: OptionButton
var _search: LineEdit
var _library: ItemList
var _equipped: ItemList
var _count: Label
var _detail: Label
var _validation: RichTextLabel
var _add: Button
var _replace: Button
var _remove: Button


func _ready() -> void:
	theme = StoryUi.menu_theme()
	wrap_controls = false
	unresizable = true
	min_size = EDITOR_SIZE
	get_ok_button().text = "Use Deck"
	StoryUi.style_gold_button(get_ok_button())
	confirmed.connect(_apply_deck)
	var body := Control.new()
	add_child(body)
	var column := VBoxContainer.new()
	column.size = Vector2(EDITOR_SIZE) - Vector2(36.0, 110.0)
	column.add_theme_constant_override("separation", 12)
	body.add_child(column)
	var filters := HBoxContainer.new()
	filters.add_theme_constant_override("separation", 12)
	column.add_child(filters)
	_school = OptionButton.new()
	_school.add_item("All Schools")
	_school.set_item_metadata(0, "")
	var schools: Array = SchoolCards.NAMES.keys()
	schools.append("universal")
	schools.sort()
	for id: String in schools:
		_school.add_item(id.capitalize())
		_school.set_item_metadata(_school.item_count - 1, id)
	filters.add_child(_school)
	_school.item_selected.connect(func(_index: int) -> void: _refresh_library())
	_search = LineEdit.new()
	_search.placeholder_text = "Search cards"
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filters.add_child(_search)
	_search.text_changed.connect(func(_query: String) -> void: _refresh_library())

	var lists := HBoxContainer.new()
	lists.add_theme_constant_override("separation", 20)
	lists.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(lists)
	var library_column := VBoxContainer.new()
	library_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lists.add_child(library_column)
	StoryUi.heading(library_column, "Card Library", 30)
	_library = _card_list(library_column)
	_library.item_selected.connect(func(_index: int) -> void: _show_selection(_library))
	_library.item_activated.connect(func(_index: int) -> void: _add_card())
	var deck_column := VBoxContainer.new()
	deck_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lists.add_child(deck_column)
	_count = StoryUi.heading(deck_column, "", 30)
	_equipped = _card_list(deck_column)
	_equipped.item_selected.connect(func(_index: int) -> void: _show_selection(_equipped))
	_equipped.item_activated.connect(func(_index: int) -> void: _remove_card())

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	column.add_child(actions)
	_add = _button(actions, "Add Card", _add_card)
	_replace = _button(actions, "Replace Selected", _replace_card)
	_remove = _button(actions, "Remove Card", _remove_card)
	_button(actions, "Reset to Default", _reset_deck)
	_detail = StoryUi.caption(column, "")
	_detail.custom_minimum_size.y = 70
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_validation = RichTextLabel.new()
	_validation.custom_minimum_size.y = 62
	_validation.add_theme_font_size_override("normal_font_size", 22)
	_validation.add_theme_color_override("default_color", StoryUi.MUTED)
	column.add_child(_validation)


func open_deck(caption: String, realm: int, deck: Array[String], default_deck: Array[String], apply: Callable) -> void:
	title = caption
	_realm = realm
	_deck = deck.duplicate()
	_default_deck = default_deck.duplicate()
	_apply = apply
	_pool = CardDatabase.get_usable_cards_for_realm(realm + 1)
	_pool.sort_custom(func(first: CardDef, second: CardDef) -> bool: return first.display_name < second.display_name)
	_school.select(0)
	_search.text = ""
	_detail.text = "Select a card to view its effect."
	_refresh_library()
	_refresh_deck()
	popup_centered(EDITOR_SIZE)


func _card_list(parent: VBoxContainer) -> ItemList:
	var list := ItemList.new()
	list.custom_minimum_size = Vector2(430, 330)
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.fixed_icon_size = Vector2i(36, 36)
	list.add_theme_color_override("font_color", StoryUi.PAPER)
	list.add_theme_color_override("font_selected_color", StoryUi.PAPER)
	list.add_theme_stylebox_override("selected", StoryUi.box(Color("#294039"), StoryUi.BRASS, 4))
	list.add_theme_stylebox_override("selected_focus", StoryUi.box(Color("#294039"), StoryUi.GOLD, 4))
	parent.add_child(list)
	return list


func _button(parent: HBoxContainer, label_text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = label_text
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func _refresh_library() -> void:
	_library.clear()
	var school: String = _school.get_selected_metadata()
	var term: String = _search.text.strip_edges().to_lower()
	for card: CardDef in _pool:
		if not school.is_empty() and card.school_id != school:
			continue
		if not term.is_empty() and term not in card.display_name.to_lower() and term not in card.school_id:
			continue
		_append_card(_library, card)
	_update_actions()


func _refresh_deck(selection: int = -1) -> void:
	_equipped.clear()
	for id: String in _deck:
		var card: CardDef = CardDatabase.get_card(id)
		if card == null:
			var index: int = _equipped.add_item(id)
			_equipped.set_item_metadata(index, id)
		else:
			_append_card(_equipped, card)
	if selection >= 0 and not _deck.is_empty():
		_equipped.select(mini(selection, _deck.size() - 1))
	_count.text = "Deck · %d/%d" % [_deck.size(), Config.deck_size(_realm)]
	var result: Dictionary = DeckRules.validate(_deck, _realm, CardDatabase.get_all_cards())
	get_ok_button().disabled = not result["ok"]
	var errors: Array[String] = result["errors"]
	_validation.text = "Deck ready" if errors.is_empty() else "\n".join(errors)
	_update_actions()


func _append_card(list: ItemList, card: CardDef) -> void:
	var label_text: String = "%s · %s · %d Qi" % [card.display_name, card.school_id.capitalize(), card.qi_cost]
	var index: int = list.add_item(label_text, AssetRegistry.get_card_texture(card))
	list.set_item_metadata(index, card.id)
	list.set_item_tooltip(index, card.effect_text)


func _selection(list: ItemList) -> int:
	var selected: PackedInt32Array = list.get_selected_items()
	return -1 if selected.is_empty() else selected[0]


func _library_id() -> String:
	var index: int = _selection(_library)
	return "" if index < 0 else str(_library.get_item_metadata(index))


func _show_selection(list: ItemList) -> void:
	var card: CardDef = CardDatabase.get_card(str(list.get_item_metadata(_selection(list))))
	_detail.text = "%s · %s" % [card.display_name, card.effect_text] if card != null else "This card is unavailable."
	_update_actions()


func _update_actions() -> void:
	var id: String = _library_id()
	var index: int = _selection(_equipped)
	var can_equip: bool = not id.is_empty() and _deck.count(id) < Config.MAX_COPIES_PER_CARD
	_add.disabled = not can_equip or _deck.size() >= Config.deck_size(_realm)
	_replace.disabled = not can_equip or index < 0 or _deck[index] == id
	_remove.disabled = index < 0


func _add_card() -> void:
	if not _add.disabled:
		_deck.append(_library_id())
		_refresh_deck(_deck.size() - 1)


func _replace_card() -> void:
	if not _replace.disabled:
		var index: int = _selection(_equipped)
		_deck[index] = _library_id()
		_refresh_deck(index)


func _remove_card() -> void:
	var index: int = _selection(_equipped)
	if index >= 0:
		_deck.remove_at(index)
		_refresh_deck(index)


func _reset_deck() -> void:
	_deck = _default_deck.duplicate()
	_refresh_deck()


func _apply_deck() -> void:
	if DeckRules.validate(_deck, _realm, CardDatabase.get_all_cards())["ok"]:
		_apply.call(_deck.duplicate())
