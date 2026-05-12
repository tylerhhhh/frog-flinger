extends Node

@export var particles_gore: PackedScene

func _ready() -> void:
	Events.enemy_died.connect(_on_enemy_died)

func _on_enemy_died(pos: Vector2, _source: Events.DamageSource) -> void:
	var particles := particles_gore.instantiate()
	add_child(particles)
	particles.global_position = pos
	particles.emitting = true
	
	particles.finished.connect(particles.queue_free)
