extends Node

var score: int = 0
var combo: int = 0
var combo_timer: float = 0.0

@export var combo_window: float = 2.0

func _process(delta: float) -> void:
	if combo_timer > 0:
		combo_timer -= delta
		if combo_timer <= 0:
			combo = 0
			Events.score_changed.emit(score, combo)

func add_points(base_points: int) -> void:
	combo += 1
	combo_timer = combo_window
	var total := base_points * combo
	score += total
	Events.score_changed.emit(score, combo)
