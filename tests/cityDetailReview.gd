extends Node

# In-game viewpoints distributed across the full width and height of Galehaven.
const DISTRICTS := {
	"north_estate": Vector2(724, 195), "west_caves": Vector2(185, 351),
	"jade_plaza": Vector2(724, 550), "east_gardens": Vector2(1204, 384),
	"market_house": Vector2(626, 789), "waterfront": Vector2(1238, 782),
	"south_gate": Vector2(724, 977)
}

func _ready() -> void:
	var game := GameController.new()
	add_child(game)
	game._title_screen._new_story_button.pressed.emit()
	game._title_screen._begin_button.pressed.emit()
	while not game._story_scene_id.is_empty():
		game._dialogue_box.advance()
	await get_tree().process_frame
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		DirAccess.make_dir_recursive_absolute(args[0])
	for district in DISTRICTS:
		var city := game._campaign_map("wind_city")
		var tile := FixedMapAdapter.nearest(city.rows, GalehavenLayout.foot_tile(DISTRICTS[district]), {}, ":")
		game._load_campaign_map(city.id, tile)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		if city.get_width() != 256 or city.get_height() != 256 or not game._is_tile_walkable(tile):
			push_error("Invalid gameplay scale or landing in " + district)
			get_tree().quit(1)
			return
		if not args.is_empty():
			var err := get_viewport().get_texture().get_image().save_png(args[0].path_join(district + ".png"))
			if err != OK:
				get_tree().quit(1)
				return
		print("PASS: gameplay view ", district, " at ", tile)
	get_tree().quit()
