class_name CharacterBase

extends CharacterBody2D

@onready var health_component : HealthComponent = $HealthComponent

@export var invulnerability_frames := 8
var _iframes_left := 0
var invulnerable : bool:
	get: return _iframes_left > 0

@export var impact_threshold := 150.0 # impact below this speed deals no damage
@export var impact_scale := 100.0 # +1 damage for (speed - threshold)/scale
@export var smash_through_damping := 0.6

@export var launch_decay := 0.8 # speed loss per frame while launched
@export var bounce_damping := 0.8 # speed kept after a bounce
@export var stop_speed := 20.0 # speed at which to end a launch
@export var chain_transfer := 0.8 # speed transferred to hit objects

@onready var state_machine: StateMachine = $StateMachine
@onready var launched_state : State = $StateMachine/Launched

@onready var stats : StatComponent = $StatComponent

@export var animated_sprite : AnimatedSprite2D

func _ready() -> void:
	health_component.health_zero.connect(die)
	
	stats.stat_changed.connect(_on_stat_changed)
	# Register modifiable stats owned by character base
	stats.register_stat("impact_scale", impact_scale)
	stats.register_stat("smash_through_damping", smash_through_damping)
	stats.register_stat("launch_decay", launch_decay)
	stats.register_stat("bounce_damping", bounce_damping)
	stats.register_stat("chain_transfer", chain_transfer)
	
	stats.register_stat("max_health", health_component.max_health)

func _process(delta: float) -> void:
	if velocity.x != 0:
		animated_sprite.flip_h = velocity.x < 0

func _physics_process(delta: float) -> void:
	#if Engine.get_physics_frames() < 30:
		#print(velocity, " | ", global_position)
	
	if _iframes_left > 0:
		_iframes_left -= 1
	
	state_machine.physics_update(delta)
	
	if state_machine.current_state != launched_state:
		move_and_slide()

func launch(direction:Vector2, force:float) -> void:
	if direction == Vector2.ZERO:
		return
	
	velocity = direction.normalized() * force
	state_machine.request_transition(launched_state)

func launched_physics(delta:float) -> void:
	velocity *= stats.get_stat("launch_decay")
	var before := velocity
	
	var col := move_and_collide(velocity*delta)
	
	if col:
		var hit := col.get_collider()
		var smashed_through := false
		
		# Handle collisions with characters seperately to non-character objects
		if hit is CharacterBase:
			smashed_through = _resolve_launch_hit(hit, before.length())
		else:
			deal_damage(hit, _get_impact_damage(before.length()))
			Effects.screen_shake(1,.1)
			Effects.hit_stop(.02)
		
		if smashed_through:
			velocity = before * stats.get_stat("smash_through_damping")
			Effects.screen_shake(3,.2)
			Effects.hit_stop(.05)
		else:
			velocity = before.bounce(col.get_normal()) * stats.get_stat("bounce_damping")
			
			if hit is CharacterBase:
				Effects.screen_shake(2,.1)
				Effects.hit_stop(.03)

func is_launched() -> bool:
	return state_machine.current_state == launched_state

func _get_impact_damage(impact_speed : float) -> int:
	if impact_speed < impact_threshold:
		return 0
	return int((impact_speed - impact_threshold) / stats.get_stat("impact_scale")) + 1

func _resolve_launch_hit(hit:CharacterBase, impact_speed:float) -> bool:
	var dmg = _get_impact_damage(impact_speed)
	var lethal := hit is EnemyBase and not hit.invulnerable and dmg >= hit.health_component.health
	
	if hit.is_launched():
		# use elastic collision between 2 launched characters
		var n = (hit.global_position - global_position).normalized()
		var rel = (velocity - hit.velocity).dot(n)
		velocity -= rel * n
		hit.velocity += rel * n
	else: 
		hit.launch(hit.global_position - global_position, velocity.length() * stats.get_stat("chain_transfer"))
	
	if hit is EnemyBase:
		deal_damage(hit, dmg)
	
	return lethal

func get_launch_return_state() -> State:
	return state_machine.previous_state

func start_invulnerability() -> void:
	if is_queued_for_deletion():
		return
	
	_iframes_left = invulnerability_frames

func deal_damage(target:Node, amount:int):
	if target.has_method("take_damage"):
		target.take_damage(amount)

func take_damage(amount : int):
	if invulnerable:
		return
	
	health_component.modify_health(-amount)
	
	Effects.flash_canvas_item(animated_sprite)
	
	start_invulnerability()

func die() -> void: 
	# Override per character
	pass

func _on_stat_changed(stat_name : StringName, value : float):
	match stat_name:
		"max_health":
			health_component.set_max_health(roundi(value))

func play_animation(animation_name : StringName):
	if not animated_sprite.sprite_frames.has_animation(animation_name):
		return
	
	animated_sprite.play(animation_name)
