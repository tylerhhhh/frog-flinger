class_name EnemyChargeState
extends State

var charge_direction: Vector2
var charge_timer: float = 0.0
@export var charge_duration: float = 0.4
@export var charge_speed_multiplier: float = 4
var old_mask: int = 0

func enter() -> void:
	var enemy := entity as Enemy
	old_mask = enemy.collision_mask
	enemy.set_collision_mask_value(3, false)
	
	var player := enemy.get_player()
	if player: 
		charge_direction = enemy.global_position.direction_to(player.global_position)
	else: 
		charge_direction = Vector2.RIGHT
	charge_timer = charge_duration

func physics_process(delta: float) -> void:
	var enemy := entity as Enemy
	
	print("Charge State Collisions: ", enemy.get_slide_collision_count())
	
	if enemy.get_slide_collision_count() > 0:
		print("Transitioning to stunned")
		_end_charge(enemy)
		if enemy.get("stunned_state") and enemy.stunned_state:
			state_machine.change_state(enemy.stunned_state)
		else:
			state_machine.change_state(enemy.chase_state)
		return
	
	enemy.velocity = charge_direction * enemy.speed * charge_speed_multiplier
	charge_timer -= delta
	enemy.move_and_slide()
	if charge_timer <= 0:
		_end_charge(enemy)
		state_machine.change_state(state_machine.initial_state)

func _end_charge(enemy: Enemy) -> void:
	enemy.collision_mask = old_mask
	enemy.start_charge_cooldown()
