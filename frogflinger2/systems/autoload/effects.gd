extends Node

const FLASH_SHADER = preload("res://effects/shaders/sprite_flash.gdshader")

var active_flashes := {}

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

func _process(delta: float) -> void:
	_resolve_screen_shake()

func spawn_effect(effect : PackedScene, world_position : Vector2, parent : Node):
	if effect == null:
		return
	
	var instance = effect.instantiate()
	parent.add_child(instance)
	
	instance.global_position = world_position

func _setup_timer(timer : Timer):
	timer.one_shot = true
	timer.ignore_time_scale = true
	add_child(timer)

func screen_shake(strength : float, duration : float):
	if not is_instance_valid(shake_camera) or shake_timer.is_stopped():
		shake_camera = get_tree().get_first_node_in_group("shake_camera")
		
		if not is_instance_valid(shake_camera):
			return
		
		original_offset = shake_camera.offset
	
	shake_strength = min(shake_strength + strength, max_shake_strength)
	
	shake_timer.start(max(shake_timer.time_left, duration))
	shake_duration = shake_timer.time_left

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

func _on_shake_timer_timeout():
	if is_instance_valid(shake_camera):
		shake_camera.offset = original_offset
	
	shake_strength = 0
	shake_duration = 0

func hit_stop(duration : float):
	hit_stop_timer.start(max(hit_stop_timer.time_left, duration))
	Engine.time_scale = 0

func _on_hit_stop_timer_timeout():
	Engine.time_scale = 1

func flash_canvas_item(target : CanvasItem, duration := .08):
	if not is_instance_valid(target):
		return
	
	var id = target.get_instance_id()
	var flash_material : ShaderMaterial
	var original_material : Material
	
	if active_flashes.has(id):
		var previous = active_flashes[id]
		previous.tween.kill()
		flash_material = previous.material
		original_material = previous.original_material
	else:
		original_material = target.material
		flash_material = ShaderMaterial.new()
		flash_material.shader = FLASH_SHADER
		target.material = flash_material
		
		target.tree_exiting.connect(
			func(): _cancel_flash(id),
			CONNECT_ONE_SHOT
		)
	
	flash_material.set_shader_parameter("flash_amount", 1.0)
	
	var tween = create_tween()
	
	tween.tween_interval(duration)
	tween.tween_callback(func():
		if not is_instance_valid(target):
			return
		flash_material.set_shader_parameter("flash_amount", 0.0)
		)
	
	active_flashes[id] = {
		"material" : flash_material,
		"original_material" : original_material,
		"tween" : tween
	}
	
	var sprite_ref = weakref(target)
	
	tween.finished.connect(func():
		if not active_flashes.has(id):
			return
		
		var sprite = sprite_ref.get_ref()
		
		if is_instance_valid(sprite) and sprite.material == flash_material:
			sprite.material = original_material
		
		active_flashes.erase(id)
	)

func _cancel_flash(id : int):
	if not active_flashes.has(id):
		return
	
	active_flashes[id].tween.kill()
	active_flashes.erase(id)
