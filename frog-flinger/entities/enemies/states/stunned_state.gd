class_name EnemyStunnedState
extends State

@export var stun_duration: float = .8

func enter() -> void:
	var enemy := entity as Enemy
	enemy.velocity = Vector2.ZERO
	enemy.sprite.modulate = Color(1,1,1,.5)
	
	var timer := enemy.get_tree().create_timer(stun_duration)
	timer.timeout.connect(_on_stun_end)

func physics_process(delta: float) -> void:
	var enemy := entity as Enemy
	enemy.velocity = Vector2.ZERO

func _on_stun_end() -> void: 
	state_machine.change_state(state_machine.initial_state)

func exit() -> void:
	var enemy := entity as Enemy
	enemy.sprite.modulate = Color(1,1,1,1)
