extends CanvasLayer

@onready var final_score_label: Label = $CenterContainer/VBoxContainer/FinalScoreLabel
@onready var restart_button: Button = $CenterContainer/VBoxContainer/RestartButton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Events.player_died.connect(_on_player_died)
	restart_button.pressed.connect(_on_restart)

func _on_player_died(_pos:Vector2) -> void:
	get_tree().paused = true
	final_score_label.text = "Score: %d" % GameManager.score
	visible = true

func _on_restart() -> void:
	get_tree().paused = false
	print("Requesting Restart")
	GameManager.on_restart_requested()
