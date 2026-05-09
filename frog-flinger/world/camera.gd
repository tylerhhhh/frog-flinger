extends Camera2D

@export var shake_decay: float = 10.0
var shake_strength: float = 0.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Events.enemy_smash.connect(_on_enemy_smash)

func _on_enemy_smash(_pos: Vector2, force: float) -> void:
	GameManager.add_points(10)
	shake_strength = minf(force * 0.01, 15.0)
	
	# Hitstop
	Engine.time_scale = 0.0
	await get_tree().create_timer(0.05, false, false, true).timeout
	Engine.time_scale = 1.0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if shake_strength > 0:
		offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake_strength
		offset = Vector2(round(offset.x), round(offset.y))
		shake_strength = move_toward(shake_strength, 0.0, shake_decay * 100 * delta)
	else:
		offset = Vector2.ZERO
