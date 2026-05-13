class_name EnemyBullFrog
extends Enemy

@onready var stunned_state: State = $StateMachine/Stunned
@onready var charge_state: State = $StateMachine/Charge

func _ready() -> void:
	super._ready()
	sprite.play("moving")
