extends Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var tween := create_tween()
	tween.tween_property($ColorRect.material, "shader_parameter/intensity", 1, .05)
	tween.tween_interval(.1)
	tween.tween_property($ColorRect.material, "shader_parameter/intensity", 0, .1)
	tween.tween_callback(queue_free)
