class_name IdleState
extends State

func enter() -> void:
	var frog := entity as Frog
	frog.velocity = Vector2.ZERO
	frog.aim_line.visible = false
	
	if frog.sprite:
		frog.sprite.play("idle")

func input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return
	if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
		return
	
	var frog := entity as Frog
	if frog.can_start_drag():
		state_machine.change_state(frog.AIMING)

func on_hurtbox_entered(area: Area2D) -> void:
	var frog := entity as Frog
	frog.take_damage(area.global_position)
