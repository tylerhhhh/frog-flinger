class_name EnemyFly
extends Enemy

func _ready() -> void:
	super._ready()
	sprite.play("moving")
