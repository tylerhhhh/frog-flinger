class_name CharacterBase

extends CharacterBody2D

enum Status { ACTIVE, LAUNCHED }

var status : int = Status.ACTIVE

@export var max_health := 30
var health : int

@export var invulnerability_frames := 8
var _iframes_left := 0
var invulnerable : bool:
	get: return _iframes_left > 0

@export var impact_threshold := 150.0 # impact below this speed deals no damage
@export var impact_scale := 100.0 # damage per 100 speed above threshold

@export var launch_decay := 0.99 # speed loss per frame while launched
@export var bounce_damping := 0.8 # speed kept after a bounce
@export var stop_speed := 20.0 # speed at which to end a launch
@export var chain_transfer := 0.8 # speed transferred to hit objects

@onready var state_machine: StateMachine = $StateMachine

func _ready() -> void:
	health = max_health

func _physics_process(delta: float) -> void:
	if _iframes_left > 0:
		_iframes_left -= 1
	
	match status:
		Status.ACTIVE: 
			state_machine.physics_update(delta)
			move_and_slide()
		Status.LAUNCHED:
			_launched_physics(delta)
			pass

func launch(direction:Vector2, force:float) -> void:
	if direction == Vector2.ZERO:
		return
	status = Status.LAUNCHED
	velocity = direction.normalized() * force
	on_launch_started()

func _launched_physics(delta:float) -> void:
	velocity *= launch_decay
	var before := velocity
	
	move_and_slide()
	
	if get_slide_collision_count() > 0: 
		var col := get_slide_collision(0)
		velocity = before.bounce(col.get_normal()) * bounce_damping
		var hit := col.get_collider()
		
		if hit is CharacterBase:
			_resolve_launch_hit(hit, before.length())
	
	if velocity.length() < stop_speed: 
		status = Status.ACTIVE
		velocity = Vector2.ZERO
		on_launch_ended()

func on_launch_started() -> void: 
	state_machine.current_state.exit()

func on_launch_ended() -> void: 
	state_machine.current_state.enter()

func _resolve_launch_hit(hit:CharacterBase, impact_speed:float) -> void:
	if hit.status == Status.LAUNCHED:
		# use elastic collision between 2 launched characters
		var n = (hit.global_position - global_position).normalized()
		var rel = (velocity - hit.velocity).dot(n)
		velocity -= rel * n
		hit.velocity += rel * n
	else: 
		hit.launch(hit.global_position - global_position, velocity.length() * chain_transfer)
	
	# launched impacts hurt both parties
	var dmg = int(maxi(impact_speed - impact_threshold, 0.0) / impact_scale) + 1
	deal_damage(hit, dmg)
	hit.deal_damage(self, dmg)

func start_invulnerability() -> void:
	_iframes_left = invulnerability_frames

func deal_damage(target:CharacterBase, amount:int): 
	if target.invulnerable:
		return
	target.health = maxi(target.health - amount, 0)
	if target.health == 0:
		target.die()
	else:
		target.start_invulnerability()

func die() -> void: pass

func on_impact(other:CharacterBase, impact_speed:float) -> void: pass
