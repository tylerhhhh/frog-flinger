extends Node

signal wave_started(wave: int)
signal wave_cleared(wave: int)

var current_wave: int = 0
var enemies_to_spawn: int = 0
var enemies_alive: int = 0
var spawning: bool = false

func start_next_wave() -> void:
	enemies_alive = 0
	enemies_to_spawn = 0
	spawning = false
	
	current_wave += 1
	UiManager.wave_changed.emit(current_wave)
	enemies_to_spawn = 5 + current_wave * 2 # Add better scaling logic later
	enemies_alive = enemies_to_spawn
	spawning = true
	#print("WaveManager emitting wave started for wave: ", current_wave)
	wave_started.emit(current_wave)

func report_spawned() -> void:
	enemies_to_spawn -= 1
	#print("Spawned: to_spawn=", enemies_to_spawn, " alive=", enemies_alive)
	if enemies_to_spawn <= 0:
		spawning = false

func report_killed() -> void:
	if enemies_alive <= 0:
		return
	
	enemies_alive -= 1
	#print("Killed: to_spawn=", enemies_to_spawn, " alive=", enemies_alive)
	if enemies_alive <= 0 and enemies_to_spawn <= 0 and not spawning:
		#print("Wave Clear Triggered")
		wave_cleared.emit(current_wave)
