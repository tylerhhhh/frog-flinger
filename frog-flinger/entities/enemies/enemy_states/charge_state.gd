class_name ChargeState
extends State

var charge_direction: Vector2
var charge_timer: float = 0
@export var charge_duration: float = .8
@export var charge_speed_multiplier: float = 3

func enter() -> void:
	var enemy := entity as EnemyBase
	var player := enemy.get_player()
	if player:
		charge_direction = enemy.direction_to_entity(player)
	else:
		charge_direction = Vector2.RIGHT
	charge_timer = charge_duration

func physics_process(delta: float) -> void:
	var enemy := entity as EnemyBase
	enemy.velocity += charge_direction * enemy.speed * charge_speed_multiplier * delta
	
	charge_timer -= delta
	if charge_timer <= 0:
		var tank := entity as Tank
		state_machine.change_state(tank.CHASE)
