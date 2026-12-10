class_name EnemySpawner
extends Node

signal all_enemies_defeated

@export var spawn_pool : SpawnPool
@export var spawn_points : Array[Marker2D]

@onready var enemy_container := $EnemyContainer

var enemies_to_spawn : int
var timer_cooldown : float

var enemies_alive : int
var timer : float

var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()

func start_spawning(count : int, cooldown : float):
	timer_cooldown = cooldown
	timer = timer_cooldown
	enemies_to_spawn = count

func _process(delta: float) -> void:
	if not enemies_to_spawn > 0:
		return
	
	timer -= delta
	if timer > 0:
		return
	
	timer = timer_cooldown
	spawn_enemy()

func spawn_enemy():
	if not enemies_to_spawn > 0:
		return
	
	var enemy = _get_random_enemy_in_pool().instantiate() as EnemyBase
	
	if enemy:
		enemy.position = _get_random_spawn_pos()
		
		enemy.died.connect(_on_enemy_died)
		enemy_container.add_child(enemy)
		
		enemies_alive += 1
		
		enemies_to_spawn -= 1
	else:
		push_warning("Spawn attempt failed - enemy is invalid")

func _on_enemy_died():
	enemies_alive -= 1
	
	if enemies_alive == 0 and enemies_to_spawn == 0:
		all_enemies_defeated.emit()
		print("All Enemies Defeated")

func _get_random_enemy_in_pool() -> PackedScene:
	var weights : Array[float] = []
	var candidates : Array[SpawnEntry] = []
	
	for entry : SpawnEntry in spawn_pool.entries:
		if entry.weight > 0:
			candidates.append(entry)
			weights.append(entry.weight)
	
	var i = rng.rand_weighted(weights as PackedFloat32Array)
	
	return candidates[i].enemy_scene

func _get_random_spawn_pos() -> Vector2:
	var i = rng.randi_range(0, spawn_points.size() - 1)
	return spawn_points[i].position
