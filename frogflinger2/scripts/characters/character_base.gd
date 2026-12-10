class_name CharacterBase

extends CharacterBody2D

#enum Status { ACTIVE, LAUNCHED }
#var status : int = Status.ACTIVE

@export var max_health := 30
var health : int

@export var invulnerability_frames := 8
var _iframes_left := 0
var invulnerable : bool:
	get: return _iframes_left > 0

@export var impact_threshold := 150.0 # impact below this speed deals no damage
@export var impact_scale := 100.0 # damage per 100 speed above threshold
@export var smash_through_damping := 0.9

@export var launch_decay := 0.9 # speed loss per frame while launched
@export var bounce_damping := 0.8 # speed kept after a bounce
@export var stop_speed := 20.0 # speed at which to end a launch
@export var chain_transfer := 0.8 # speed transferred to hit objects

@onready var state_machine: StateMachine = $StateMachine
@onready var launched_state : State = $StateMachine/Launched

@export var animated_sprite : AnimatedSprite2D

func _ready() -> void:
	health = max_health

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
	
	#match status:
		#Status.ACTIVE: 
			#state_machine.physics_update(delta)
			#move_and_slide()
		#Status.LAUNCHED:
			#launched_physics(delta)

func launch(direction:Vector2, force:float) -> void:
	if direction == Vector2.ZERO:
		return
	
	velocity = direction.normalized() * force
	state_machine.request_transition(launched_state)

func launched_physics(delta:float) -> void:
	velocity *= launch_decay
	var before := velocity
	
	var col := move_and_collide(velocity*delta)
	
	if col:
		var hit := col.get_collider()
		var smashed_through := false
		
		if hit is CharacterBase:
			smashed_through = _resolve_launch_hit(hit, before.length())
		
		if smashed_through:
			velocity = before * smash_through_damping
			Effects.screen_shake(3,.2)
			Effects.hit_stop(.05)
		else:
			velocity = before.bounce(col.get_normal()) * bounce_damping
			
			if hit is CharacterBase:
				Effects.screen_shake(2,.1)
				Effects.hit_stop(.03)
	
	
	#if velocity.length() < stop_speed: 
		#status = Status.ACTIVE
		#velocity = Vector2.ZERO
		#on_launch_ended()

#func on_launch_started() -> void: 
	#state_machine.current_state.exit()
#
#func on_launch_ended() -> void: 
	#state_machine.current_state.enter()

func is_launched() -> bool:
	return state_machine.current_state == launched_state

func _resolve_launch_hit(hit:CharacterBase, impact_speed:float) -> bool:
	var dmg = int(maxi(impact_speed - impact_threshold, 0.0) / impact_scale) + 1
	var lethal := hit is EnemyBase and not hit.invulnerable and dmg >= hit.health
	
	#if hit.status == Status.LAUNCHED:
	if hit.is_launched():
		# use elastic collision between 2 launched characters
		var n = (hit.global_position - global_position).normalized()
		var rel = (velocity - hit.velocity).dot(n)
		velocity -= rel * n
		hit.velocity += rel * n
	else: 
		hit.launch(hit.global_position - global_position, velocity.length() * chain_transfer)
	
	deal_damage(hit, dmg)
	
	return lethal

func get_launch_return_state() -> State:
	return state_machine.previous_state

func start_invulnerability() -> void:
	_iframes_left = invulnerability_frames

func deal_damage(target:CharacterBase, amount:int): 
	if target.invulnerable:
		return
	
	#print("Took ", amount, " damage!")
	
	target.health = maxi(target.health - amount, 0)
	if target.health == 0:
		target.die()
	else:
		target.start_invulnerability()

func die() -> void: 
	print(name, " died.")

func play_animation(animation_name : StringName):
	if not animated_sprite.sprite_frames.has_animation(animation_name):
		return
	
	animated_sprite.play(animation_name)
