class_name EnemyHurtState
extends State

@export var friction: float = 4

func enter() -> void:
	var enemy := entity as Enemy
	enemy.sprite.modulate = Color(1,1,1,.4)

func physics_process(delta: float) -> void:
	var enemy := entity as Enemy
	enemy.velocity = enemy.velocity.move_toward(Vector2.ZERO, friction * 100 * delta)
	enemy.move_and_slide()
	
	if enemy.velocity.length_squared() < 100:
		state_machine.change_state(state_machine.initial_state)

func exit() -> void:
	var enemy := entity as Enemy
	enemy.sprite.modulate = Color(1,1,1,1)
	enemy.velocity = Vector2.ZERO
