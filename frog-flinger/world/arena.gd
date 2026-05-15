extends Node2D

@onready var item_container: Node2D = $ItemContainer

func _ready() -> void:
	#print("Arena Ready")
	GameManager.on_arena_ready()
