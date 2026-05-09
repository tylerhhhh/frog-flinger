class_name TankChaseState
extends BasicChaseState

@export var charge_distance: float = 48

func physics_process(delta: float) -> void:
	super.physics_process(delta)
	
	var player := (entity as EnemyBase).get_player()
	if not player:
		return
	
	var tank := entity as Tank
	if tank.global_position.distance_to(player.global_position) < charge_distance:
		state_machine.change_state(tank.CHARGE)
