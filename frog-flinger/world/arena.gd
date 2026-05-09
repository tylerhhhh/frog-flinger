extends Node2D

func _ready() -> void:
	print("Arena Ready")
	GameManager.on_arena_ready()
