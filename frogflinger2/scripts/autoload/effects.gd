extends Node

var shake_strength := 0.0
var max_shake_strength := 20.0

var shake_camera : Camera2D
var original_offset := Vector2.ZERO

var shake_timer := Timer.new()
var shake_duration := 0.0

var hit_stop_timer := Timer.new()
var hit_stop_duration := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	_setup_timer(shake_timer)
	shake_timer.timeout.connect(_on_shake_timer_timeout)
	
	_setup_timer(hit_stop_timer)
	hit_stop_timer.timeout.connect(_on_hit_stop_timer_timeout)

func spawn_effect(effect : PackedScene, world_position : Vector2, parent : Node):
	if effect == null:
		return
	
	var instance = effect.instantiate()
	parent.add_child(instance)
	
	instance.global_position = world_position

func screen_shake(strength : float, duration : float):
	if not is_instance_valid(shake_camera) or shake_timer.is_stopped():
		shake_camera = get_tree().get_first_node_in_group("shake_camera")
		
		if not is_instance_valid(shake_camera):
			return
		
		original_offset = shake_camera.offset
	
	shake_strength = min(shake_strength + strength, max_shake_strength)
	
	shake_timer.start(max(shake_timer.time_left, duration))
	shake_duration = shake_timer.time_left

func _process(delta: float) -> void:
	_resolve_screen_shake()

func _resolve_screen_shake():
	if not is_instance_valid(shake_camera):
		return
	
	if shake_timer.is_stopped():
		return
	
	var progress = shake_timer.time_left / shake_duration
	var intensity := shake_strength * pow(progress, 2)
	
	shake_camera.offset = original_offset + Vector2(
		randf_range(-intensity, intensity),
		randf_range(-intensity, intensity)
	)

func _setup_timer(timer : Timer):
	timer.one_shot = true
	timer.ignore_time_scale = true
	add_child(timer)

func hit_stop(duration : float):
	hit_stop_timer.start(max(hit_stop_timer.time_left, duration))
	Engine.time_scale = 0

func _on_hit_stop_timer_timeout():
	Engine.time_scale = 1

func _on_shake_timer_timeout():
	if is_instance_valid(shake_camera):
		shake_camera.offset = original_offset
	
	shake_strength = 0
	shake_duration = 0
