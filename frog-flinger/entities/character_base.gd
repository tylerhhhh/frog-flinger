class_name Character
extends CharacterBody2D

@export var state_machine : StateMachine
@export var knockback_state : State
@export var hurt_state : State
@export var sprite : AnimatedSprite2D

@export var max_health : int
@export var friction: float = 4
@export var knockback_force: float = 300
@export var invincibility_time: float = .3
@export var invincibility_timer: Timer

var health : int
var pending_knockback : Vector2

func _ready() -> void:
	health = max_health
	invincibility_timer.wait_time = invincibility_time
	state_machine.start()

func _physics_process(delta: float) -> void:
	apply_movement(delta)

func apply_movement(_delta) -> void:
	move_and_slide()
	if velocity.x != 0:
		sprite.flip_h = velocity.x < 0

func hit(damage: int, hit_velocity: Vector2, hit_position: Vector2, force: float, source: Events.DamageSource, is_perp: bool = true) -> void:
	if not invincibility_timer.is_stopped(): 
		damage = 0
	
	health -= damage
	if health <= 0:
		die(source)
		return
	pending_knockback = calculate_knockback(hit_velocity, hit_position, force, is_perp)
	
	invincibility_timer.start()
	state_machine.change_state(knockback_state)

func die(source: Events.DamageSource):
	pass

func calculate_knockback(hit_velocity: Vector2, hit_position: Vector2, force: float, is_perp: bool) -> Vector2:
	var hit_dir := hit_velocity.normalized()
	if is_perp:
		var to_self := global_position - hit_position
		var perp := Vector2(-hit_dir.y, hit_dir.x)
		if perp.dot(to_self) < 0:
			perp = -perp
		# Knockback with forward and perpendicular direction
		var knockback_dir := (perp * randf_range(.3,.8) + hit_dir).normalized()
		return knockback_dir * force
	else:
		return hit_dir * force
