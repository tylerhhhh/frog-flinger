extends State

func enter() -> void:
	character.play_animation("idle")

func handle_input(event : InputEvent):
	if event.is_action_pressed("fling"):
		character.drag_start = character.get_global_mouse_position()
		machine.request_transition(character.aiming_state)
