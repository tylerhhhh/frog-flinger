class_name LevelFight

extends LevelBase

@onready var wavemanager : WaveManager = $WaveManager

func _ready() -> void:
	super._ready()
	wavemanager.all_waves_clear.connect(_on_all_waves_clear)
	wavemanager.start_wave_manager(3, level.row)

func _on_all_waves_clear():
	level_complete.emit()
