extends Panel

func _ready() -> void:
	GameManager.game_paused.connect(_show_pause_menu)

func _show_pause_menu(show: bool) -> void:
	visible = show

func _on_resume_button_pressed() -> void:
	get_tree().paused = false
	visible = false

func _on_exit_button_pressed() -> void:
	get_tree().quit()
