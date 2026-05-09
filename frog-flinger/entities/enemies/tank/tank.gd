class_name Tank
extends EnemyBase

@onready var CHASE: State = $StateMachine/Chase
@onready var CHARGE: State = $StateMachine/Charge
