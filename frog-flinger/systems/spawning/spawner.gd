extends Node2D

@export var spawn_pool: Array[EnemySpawnData]
var valid_enemies: Array[EnemySpawnData]

@export var spawn_margin: float = 16
@export var arena_size: Vector2 = Vector2(256,256)
@export var enemy_container: Node2D
@export var min_spawn_distance: float = 64
@export var max_spawn_attempts: int = 10

@onready var spawn_timer: Timer = $Timer

func _ready() -> void:
	#print("Spawner ready: ", self.get_instance_id())
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	WaveManager.wave_started.connect(_on_wave_started)
	WaveManager.wave_cleared.connect(_on_wave_cleared)
	#print("Spawner connected to WaveManger")

func _on_wave_started(wave: int) -> void:
	#print("Spawner ", self.get_instance_id(), " received wave started, wave: ", wave)
	_get_valid_enemies(wave)
	spawn_timer.start()

func _on_wave_cleared(_wave: int) -> void:
	spawn_timer.stop()

func _on_spawn_timer_timeout() -> void:
	#print("Timer: spawning=", WaveManager.spawning, " to_spawn=", WaveManager.enemies_to_spawn)
	if not WaveManager.spawning:
		return
	
	_spawn_enemy()
	WaveManager.report_spawned()
	
	var time_left_ratio := 1 - float(WaveManager.enemies_to_spawn) / float(WaveManager.enemies_alive + WaveManager.enemies_to_spawn)
	spawn_timer.wait_time = lerp(0.5, 2.0, time_left_ratio)

func _get_valid_enemies(wave: int) -> Array[EnemySpawnData]:
	valid_enemies.clear()
	#print("Getting Valid Enemies")
	for enemy in spawn_pool:
		if enemy.min_wave <= wave and (enemy.max_wave >= wave or enemy.max_wave == 0):
			valid_enemies.append(enemy)
	#print(valid_enemies.size(), " valid enemies")
	return valid_enemies

func _pick_enemy() -> EnemySpawnData:
	var total_weight := 0.0
	for enemy in valid_enemies:
		total_weight += enemy.weight
	var roll := randf() * total_weight
	var cumulative := 0.0
	for enemy in valid_enemies:
		cumulative += enemy.weight
		if roll <= cumulative:
			return enemy
	return null
	

func _spawn_enemy() -> void:
	var scene := _pick_enemy().enemy_scene
	if not scene:
		return
	var enemy := scene.instantiate()
	
	enemy.global_position = _get_random_spawn_pos()
	#enemy.global_position = Vector2(128,128)
	enemy_container.add_child(enemy)

func _get_random_spawn_pos() -> Vector2:
	var frog := get_tree().get_first_node_in_group("player") as Frog
	var pos : Vector2
	for i in max_spawn_attempts:
		pos = _get_raw_random_spawn_pos()
		if pos.distance_to(frog.global_position) >= min_spawn_distance:
			return pos
	# Fall back on last picked pos
	return pos

func _get_raw_random_spawn_pos() -> Vector2:
	var side := randi_range(0,3)
	var pos := Vector2.ZERO
	
	match side:
		0: pos = Vector2(randf_range(0, arena_size.x), -spawn_margin) # Top
		1: pos = Vector2(randf_range(0, arena_size.x), arena_size.y + spawn_margin) # Bottom
		2: pos = Vector2(-spawn_margin, randf_range(0, arena_size.y)) # Left
		3: pos = Vector2(arena_size.x + spawn_margin, randf_range(0, arena_size.y)) # Right
	
	return pos

func _exit_tree() -> void:
	WaveManager.wave_started.disconnect(_on_wave_started)
	WaveManager.wave_cleared.disconnect(_on_wave_cleared)
