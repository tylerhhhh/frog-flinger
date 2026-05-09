class_name EnemyHurtState
extends State

func enter() -> void:
	var enemy := entity as EnemyBase
	enemy.sprite.modulate = Color(1,1,1,.4)

func physics_process(delta: float) -> void:
	var enemy := entity as EnemyBase
	
	enemy.velocity = enemy.velocity.move_toward(Vector2.ZERO, enemy.friction * 100 * delta)
	if enemy.velocity.length_squared() < 100:
		state_machine.change_state(state_machine.initial_state)

func exit() -> void:
	var enemy := entity as EnemyBase
	enemy.sprite.modulate = Color.WHITE
	enemy.velocity = Vector2.ZERO
