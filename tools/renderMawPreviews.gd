extends Node

const OUTPUT: String = "res://assets/ui/maw_previews"
const PREVIEW_SIZE := Vector2i(480, 270)


func _ready() -> void:
	_render.call_deferred()


func _render() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	var viewport := SubViewport.new()
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(viewport)
	var world := Node2D.new()
	viewport.add_child(world)
	var view := MapView.new()
	world.add_child(view)
	var geography := TianxuMaps.new(0, TianxuWorld.settlements())
	var profile := PlayerProfile.new()
	TianxuCampaign.begin_profile(profile, "sword", "balanced", "", 0)
	for zone: int in TianxuWorld.MAW_NAMES.size():
		var map: MapDef = geography.depth_map(zone, 1) if zone < 8 else StoryFinalMaps.build(StoryFinalMaps.THRONE, profile, "")
		var width: int = mini(map.get_width(), 41)
		var height: int = roundi(width * float(PREVIEW_SIZE.y) / PREVIEW_SIZE.x)
		var center := Vector2i(map.get_width() / 2.0, map.get_height() * 0.53)
		var crop := Rect2i((center - Vector2i(width, height) / 2) * Config.TILE_SIZE,
			Vector2i(width, height) * Config.TILE_SIZE)
		viewport.size = Vector2i(map.get_width(), map.get_height()) * Config.TILE_SIZE
		view.render_map(map)
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image: Image = viewport.get_texture().get_image().get_region(crop)
		image.resize(PREVIEW_SIZE.x, PREVIEW_SIZE.y, Image.INTERPOLATE_NEAREST)
		if image.save_png("%s/zone-%d.png" % [OUTPUT, zone + 1]) != OK:
			push_error("Could not save Maw preview %d" % [zone + 1])
			get_tree().quit(1)
			return
	print("Rendered %d Rift Gate previews" % TianxuWorld.MAW_NAMES.size())
	get_tree().quit()
