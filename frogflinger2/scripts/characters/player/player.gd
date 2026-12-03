class_name Player

extends CharacterBase

@export var fling_power := 8.0
@export var min_drag := 32.0 #Minimum drag length in pixels
@export var max_drag := 256.0 #Maximum drag length in pixels

#Max fling power = max_drag * fling_power

var _drag_start := Vector2.ZERO
var _dragging := false

@onready var aim_line : Line2D = $AimLine

func _ready() -> void:
	add_to_group("player")

func _input(event: InputEvent) -> void:
	#Don't accept input if hovering UI, except the SubViewportContainer
	var hovered := get_tree().root.gui_get_hovered_control()
	if hovered != null and not hovered is SubViewportContainer:
		return
	
	if status != Status.ACTIVE:
		_dragging = false
		aim_line.visible = false
		return
	
	if event.is_action_pressed("fling"):
		_dragging = true
		_drag_start = get_global_mouse_position()
		aim_line.visible = true
	
	elif event.is_action_released("fling") and _dragging:
		_dragging = false
		aim_line.visible = false
		var drag := (_drag_start - get_global_mouse_position()).limit_length(max_drag)
		if drag.length() >= min_drag:
			launch(drag, drag.length() * fling_power)

func _process(delta: float) -> void:
	if _dragging:
		var drag := (_drag_start - get_global_mouse_position()).limit_length(max_drag)
		aim_line.points = PackedVector2Array([Vector2.ZERO, drag])
