extends State

var player : Player

func enter() -> void:
	player = character as Player
	player.aim_line.visible = true
	player.play_animation("aiming")

func exit() -> void:
	player.aim_line.visible = false

func process_update(delta:float):
	var drag := (player.drag_start - player.get_global_mouse_position()).limit_length(player.max_drag)
	player.aim_line.points = PackedVector2Array([Vector2.ZERO, drag])
	
	player.animated_sprite.flip_h = player.get_global_mouse_position().x >= player.drag_start.x

func handle_input(event : InputEvent):
	if event.is_action_released("fling"):
		var drag := (player.drag_start - player.get_global_mouse_position()).limit_length(player.max_drag)
		
		if drag.length() >= player.min_drag:
			player.launch(drag, drag.length() * player.stats.get_stat("fling_power"))
		else:
			machine.request_transition(player.idle_state)
