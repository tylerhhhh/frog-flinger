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
		state_machine.change_state(frog.aiming_state)

func physics_process(delta: float) -> void:
	var frog := entity as Frog
	frog.velocity = frog.velocity.move_toward(Vector2.ZERO, frog.friction * 100 * delta)

func on_hurtbox_entered(area: Area2D) -> void:
	var frog := entity as Frog
	var enemy := area.get_parent() as Enemy
	frog.hit(1, enemy.velocity, enemy.global_position, enemy.knockback_force, Events.DamageSource.DIRECT)
