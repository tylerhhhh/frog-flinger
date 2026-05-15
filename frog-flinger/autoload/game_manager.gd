extends Node

#enum GameState { BOOT, PLAYING, GAMEOVER, RESTARTING}
#var current_state: GameState = GameState.BOOT

var score: int = 0
var combo: int = 0
var combo_timer: float = 0.0

@export var combo_window: float = 2.0
@export var wave_delay: float = 3

signal game_paused(paused: bool)

func _ready() -> void:
	WaveManager.wave_cleared.connect(_on_wave_cleared)
	await get_tree().create_timer(wave_delay).timeout

func on_restart_requested() -> void:
	#print("Reloading scene...")
	get_tree().reload_current_scene()

func on_arena_ready() -> void:
	#print("Starting Game")
	start_game()

func start_game() -> void:
	# Reset score & combo
	score = 0
	combo = 0
	
	# Reset WaveManager
	WaveManager.current_wave = 0
	WaveManager.enemies_alive = 0
	WaveManager.enemies_to_spawn = 0
	WaveManager.spawning = false
	
	# Refresh UI
	UiManager.refresh(3, 3, 0, 0, 0, null, 0, 0, [])
	
	# Start wave 1
	#WaveManager.start_next_wave()
	WaveManager.call_deferred("start_next_wave")

func pause_game(pause: bool) -> void:
	get_tree().paused = pause
	game_paused.emit(pause)

func _on_wave_cleared(wave: int) -> void:
	#Events.show_splash.emit("Wave Cleared!", wave_delay * 0.8)
	if wave % 10 == 0:
		_start_boss_fight()
	else:
		await get_tree().create_timer(wave_delay).timeout
		WaveManager.start_next_wave()

func _start_boss_fight() -> void:
	# Placeholder logic for now
	print("BOSS FIGHT")
	await get_tree().create_timer(wave_delay * 2).timeout
	WaveManager.start_next_wave()

func _process(delta: float) -> void:
	if combo_timer > 0:
		combo_timer -= delta
		if combo_timer <= 0:
			combo = 0
			#Events.score_changed.emit(score, combo)
			UiManager.combo_changed.emit(combo)

func add_points(base_points: int) -> void:
	combo += 1
	combo_timer = combo_window
	var total := base_points * combo
	score += total
	#Events.score_changed.emit(score, combo)
	UiManager.score_changed.emit(score)
	UiManager.combo_changed.emit(combo)
