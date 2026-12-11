class_name WaveManager

extends Node

signal all_waves_clear

@onready var spawner : EnemySpawner = $EnemySpawner

var total_waves : int = 3
var current_wave : int = 0
var level_row : int = 0

func start_wave_manager(waves : int, row : int):
	spawner.all_enemies_defeated.connect(_on_wave_completed)
	
	total_waves = waves
	level_row = row
	
	start_current_wave()

func start_current_wave():
	spawner.start_spawning(3,3)

func _on_wave_completed():
	print("Wave ", current_wave, " Complete")
	current_wave += 1
	
	if current_wave >= total_waves:
		all_waves_clear.emit()
		return
	
	await get_tree().create_timer(5).timeout
	
	start_current_wave()
