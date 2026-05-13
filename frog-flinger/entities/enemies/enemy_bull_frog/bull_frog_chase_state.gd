class_name BullFrogChaseState
extends EnemyChaseState

@export var charge_distance: float = 60.0

func physics_process(delta: float) -> void:
	super.physics_process(delta)
	
	var enemy := entity as Enemy
	if not enemy.can_charge():
		return
	
	var player := enemy.get_player()
	if not player:
		return
	
	if enemy.global_position.distance_to(player.global_position) < charge_distance:
		if enemy.get("charge_state") and enemy.charge_state:
			state_machine.change_state(enemy.charge_state)
