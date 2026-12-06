class_name ActorBase
extends Node2D

signal turned(dir: Vector2i)
signal step_started(from_tile: Vector2i, to_tile: Vector2i)
signal step_finished(tile: Vector2i)
signal run_changed(is_running: bool)

@export var asset_id: String = ""

var field_art: Texture2D
var portrait: Texture2D
var fallback_asset_id: String = ""
var tile_pos: Vector2i = Vector2i.ZERO
var facing_dir: Vector2i = Vector2i(0, 1)
var is_moving: bool = false
var is_running: bool = false:
	set(value):
		if is_running != value:
			is_running = value
			run_changed.emit(is_running)
			_update_animation(false)

var sprite: AnimatedSprite2D = null
var _move_tween: Tween = null
var _stride_lift: float = 0.0
var _field_flip: float = 1.0


func _ready() -> void:
	sprite = AnimatedSprite2D.new()
	sprite.centered = true
	sprite.position = Vector2(Config.TILE_SIZE * 0.5, Config.TILE_SIZE * 0.5)
	add_child(sprite)
	refresh_sprite_frames()


func refresh_sprite_frames() -> void:
	if sprite == null:
		return
	var key: String = asset_id if not asset_id.is_empty() else fallback_asset_id
	var frames: SpriteFrames = AssetRegistry.get_sprite_frames(key)
	if frames == null:
		frames = AssetRegistry.prop_frames(key)
	if frames != null:
		var animation: StringName = &"idle_down" if frames.has_animation(&"idle_down") else &"default"
		var extent: Vector2 = frames.get_frame_texture(animation, 0).get_size()
		var render_scale: float = 1.0
		if animation == &"idle_down":
			render_scale = minf(1.0, Config.TILE_SIZE * 2.0 / extent.y)
		sprite.scale = Vector2.ONE * render_scale
		sprite.position.y = Config.TILE_SIZE - extent.y * render_scale * 0.5
		# Landmark art may extend above its interaction tile.
		if animation == &"default":
			sprite.position.y += 2.0
	sprite.sprite_frames = frames
	if frames != null:
		_update_animation(false)
	queue_redraw()


func _draw() -> void:
	if sprite == null or sprite.sprite_frames != null:
		return
	var size: float = float(Config.TILE_SIZE)
	if field_art != null:
		var foot: Vector2 = Vector2(size * 0.5, size * 0.93)
		draw_set_transform(foot, 0.0, Vector2(1.0, 0.36))
		draw_circle(Vector2.ZERO, size * 0.39, Color("#141f216d"), true, -1.0, true)
		var dimensions: Vector2 = field_art.get_size()
		var extent: Vector2 = dimensions * minf(size * 1.6 / dimensions.y, size * 1.65 / dimensions.x)
		draw_set_transform(foot - Vector2(0.0, _stride_lift), 0.0, Vector2(_field_flip, 1.0))
		draw_texture_rect(field_art, Rect2(Vector2(-extent.x * 0.5, -extent.y), extent), false)
		draw_set_transform(Vector2.ZERO)
		return
	var tint: Color = Color("#f4e3bb") if self is PlayerActor else Color("#ce765d")
	draw_rect(Rect2(Vector2.ONE * size * 0.23, Vector2.ONE * size * 0.54), tint)


func place_at_tile(tile: Vector2i) -> void:
	if _move_tween != null and _move_tween.is_running():
		_move_tween.kill()
	is_moving = false
	_stride_lift = 0.0
	tile_pos = tile
	position = Vector2(float(tile.x * Config.TILE_SIZE), float(tile.y * Config.TILE_SIZE))
	_update_animation(false)


func face_direction(dir: Vector2i, animate_turn: bool = true) -> void:
	if dir == Vector2i.ZERO:
		return
	if facing_dir == dir:
		return
	facing_dir = dir
	turned.emit(dir)
	_update_animation(false)
	if animate_turn:
		is_moving = true
		var timer: SceneTreeTimer = get_tree().create_timer(Config.TURN_DURATION_SEC)
		await timer.timeout
		is_moving = false


func step_to_tile(target_tile: Vector2i, duration_sec: float) -> void:
	var from_tile: Vector2i = tile_pos
	is_moving = true
	step_started.emit(from_tile, target_tile)
	_update_animation(true)
	tile_pos = target_tile
	var target_px: Vector2 = Vector2(float(target_tile.x * Config.TILE_SIZE), float(target_tile.y * Config.TILE_SIZE))
	if _move_tween != null and _move_tween.is_running():
		_move_tween.kill()
	_move_tween = create_tween()
	_move_tween.tween_property(self, "position", target_px, duration_sec)
	if field_art != null and sprite != null and sprite.sprite_frames == null:
		_move_tween.parallel().tween_method(_animate_stride, 0.0, 1.0, duration_sec)
	await _move_tween.finished
	is_moving = false
	_update_animation(false)
	step_finished.emit(tile_pos)


func _animate_stride(progress: float) -> void:
	_stride_lift = sin(progress * PI) * 1.7
	queue_redraw()


func _dir_suffix(dir: Vector2i) -> String:
	if dir == Vector2i(0, -1):
		return "up"
	if dir == Vector2i(-1, 0):
		return "left"
	if dir == Vector2i(1, 0):
		return "right"
	return "down"


func _update_animation(moving: bool) -> void:
	if sprite == null or sprite.sprite_frames == null:
		if facing_dir.x != 0:
			_field_flip = float(facing_dir.x)
		queue_redraw()
		return
	var prefix: String = "idle"
	if moving:
		prefix = "run" if is_running else "walk"
	var anim_name: String = "%s_%s" % [prefix, _dir_suffix(facing_dir)]
	if not sprite.sprite_frames.has_animation(anim_name) and moving:
		anim_name = "walk_" + _dir_suffix(facing_dir)
	if sprite.sprite_frames.has_animation(anim_name):
		sprite.play(anim_name, 1.5 if moving and is_running else 1.0)
	elif sprite.sprite_frames.has_animation(&"default"):
		sprite.play(&"default")
