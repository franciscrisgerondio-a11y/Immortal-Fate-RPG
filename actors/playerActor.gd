class_name PlayerActor
extends ActorBase


var _roof_trace: Sprite2D
var _idle_delay := 0.0


func _init() -> void:
	fallback_asset_id = "hero_male"


func _ready() -> void:
	super()
	# A second pass of the same frame blends identically over the exposed
	# player. Only pixels covered by scenery acquire a translucent trace.
	_roof_trace = Sprite2D.new()
	_roof_trace.z_as_relative = false
	_roof_trace.z_index = MapView.OVERHEAD_DEPTH + 1
	_roof_trace.self_modulate.a = 0.53
	_roof_trace.hide()
	sprite.add_child(_roof_trace)
	sprite.frame_changed.connect(_sync_roof_trace)
	sprite.animation_changed.connect(_sync_roof_trace)
	set_process(false)


func set_galehaven_visibility(enabled: bool) -> void:
	_roof_trace.visible = enabled
	_idle_delay = 0.0
	set_process(enabled)
	if enabled:
		_sync_roof_trace()


func _process(delta: float) -> void:
	if _idle_delay > 0.0:
		_idle_delay -= delta
		if _idle_delay <= 0.0 and not is_moving and sprite.is_playing():
			_update_animation(false)
	_roof_trace.flip_h = sprite.flip_h


func _sync_roof_trace() -> void:
	if not _roof_trace.visible:
		return
	if sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation):
		_roof_trace.texture = null
		return
	_roof_trace.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	_roof_trace.flip_h = sprite.flip_h


func _finish_step_animation() -> void:
	if _roof_trace.visible:
		# The controller polls held input on the next physics tick. Allow it
		# to start the next step without restarting the walking cycle.
		_idle_delay = 2.0 / Engine.physics_ticks_per_second
	else:
		super()
