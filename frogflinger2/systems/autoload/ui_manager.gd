extends Node

var canvas_layer : CanvasLayer

var transition_overlay : ColorRect
var transition_material : ShaderMaterial
var iris_radius := 2.0


func setup(layer : CanvasLayer):
	canvas_layer = layer
	
	transition_overlay = ColorRect.new()
	transition_overlay.name = "IrisTransition"
	transition_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	transition_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	canvas_layer.add_child(transition_overlay)
	
	transition_material = ShaderMaterial.new()
	transition_material.shader = preload("res://effects/shaders/iris_transition_shader.gdshader")
	transition_material.set_shader_parameter("radius", iris_radius)
	transition_overlay.material = transition_material

func _set_iris_radius(value : float):
	iris_radius = value
	transition_material.set_shader_parameter("radius", value)

func animate_iris(target_radius : float, duration : float):
	var tween = create_tween()
	
	tween.tween_method(
		_set_iris_radius,
		iris_radius,
		target_radius,
		duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	
	await tween.finished

func transition_out():
	await animate_iris(0,1)

func transition_in():
	_set_iris_radius(0)
	await animate_iris(2,1)
