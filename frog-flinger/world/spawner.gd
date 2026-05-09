extends Node2D

@export var basic_enemy_scene: PackedScene
@export var tank_scene: PackedScene

@export var spawn_margin: float = 50.0
@export var arena_size: Vector2 = Vector2(720,720)
@export var enemy_container: Node2D


func _get_random_spawn_pos() -> Vector2:
	var side := randi_range(0,3)
	var pos := Vector2.ZERO
	
	match side:
		0: pos = Vector2(randf_range(0, arena_size.x), -spawn_margin) # Top
		1: pos = Vector2(randf_range(0, arena_size.x), arena_size.y + spawn_margin) # Bottom
		2: pos = Vector2(-spawn_margin, randf_range(0, arena_size.y)) # Left
		3: pos = Vector2(arena_size.x + spawn_margin, randf_range(0, arena_size.y)) # Right
	
	return pos

func _on_timer_timeout() -> void:
	var scene := basic_enemy_scene
	if randf() < 0.2:
		scene = tank_scene
	
	var enemy := scene.instantiate()
	enemy.global_position = _get_random_spawn_pos()
	enemy_container.add_child(enemy)
