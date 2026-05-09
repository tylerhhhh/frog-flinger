extends Node

signal enemy_smash(position: Vector2, force: float)
signal score_changed(new_score: int, combo: int)
signal player_died(position: Vector2)
signal health_changed(health: int)
signal enemy_died(position: Vector2)
signal show_splash(text: String)
