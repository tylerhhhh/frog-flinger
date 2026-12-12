class_name ItemEffect
extends Resource

enum Operation {
	ADD,
	MUL
}

@export var target_property : StringName
@export var operation : Operation
@export var value : float
