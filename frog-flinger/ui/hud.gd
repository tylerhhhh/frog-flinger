extends Control

# Left Panel
@onready var health_label: Label = $HBoxContainer/LeftPanel/LeftPanelMargins/LeftPanelVBox/StatsVBox/HealthNumber
@onready var wave_label: Label = $HBoxContainer/LeftPanel/LeftPanelMargins/LeftPanelVBox/StatsVBox/WaveNumber
@onready var score_label: Label = $HBoxContainer/LeftPanel/LeftPanelMargins/LeftPanelVBox/StatsVBox/ScoreNumber
@onready var combo_label: Label = $HBoxContainer/LeftPanel/LeftPanelMargins/LeftPanelVBox/StatsVBox/ComboNumber

@onready var hearts: Array[TextureRect] = [
	$HBoxContainer/LeftPanel/LeftPanelMargins/LeftPanelVBox/StatsVBox/HeartsHBox/Heart1,
	$HBoxContainer/LeftPanel/LeftPanelMargins/LeftPanelVBox/StatsVBox/HeartsHBox/Heart2,
	$HBoxContainer/LeftPanel/LeftPanelMargins/LeftPanelVBox/StatsVBox/HeartsHBox/Heart3
	]
@export var empty_heart_icon: Texture2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Events.score_changed.connect(_on_score_changed)
	Events.health_changed.connect(_on_health_changed)
	WaveManager.wave_started.connect(_on_wave_changed)

func _on_wave_changed(wave: int) -> void:
	wave_label.text = "%d" % wave

func _on_score_changed(score: int, combo: int) -> void:
	score_label.text = "%d" % score
	combo_label.text = "x%d" % combo if combo > 1 else "x0"

func _on_health_changed(health: int) -> void:
	health_label.text = "%d" % health
	for heart in hearts:
		if health > 0:
			health -= 1
		else:
			heart.texture = empty_heart_icon
