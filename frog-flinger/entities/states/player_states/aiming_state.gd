class_name AimingState
extends State

var drag_anchor: Vector2

func enter() -> void:
	var frog := entity as Frog
	frog.velocity = Vector2.ZERO
	frog.aim_line.visible = true
	drag_anchor = frog.global_position
	
	if frog.sprite:
		frog.sprite.play("aiming")

func process(delta: float) -> void:
	var frog := entity as Frog
	var drag_vector := drag_anchor - frog.get_global_mouse_position()
	
	frog.velocity = frog.velocity.move_toward(Vector2.ZERO, frog.friction * 100 * delta)
	
	if drag_vector.length() > frog.max_drag_distance:
		drag_vector = drag_vector.normalized() * frog.max_drag_distance
	
	frog.aim_line.points = PackedVector2Array([
		Vector2.ZERO,
		drag_vector
	])
	
	if drag_vector.x != 0:
		frog.sprite.flip_h = drag_vector.x < 0

func input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	if event.pressed:
		return
	
	var frog := entity as Frog
	var drag_vector := drag_anchor - frog.get_global_mouse_position()
	var drag_length := minf(drag_vector.length(), frog.max_drag_distance)
	var power_ratio := drag_length / frog.max_drag_distance
	
	frog.velocity = drag_vector.normalized() * frog.launch_power * power_ratio
	state_machine.change_state(frog.moving_state)

func on_hurtbox_entered(area: Area2D) -> void:
	var frog := entity as Frog
	var enemy := area.get_parent() as Enemy
	frog.hit(1, enemy.velocity, enemy.global_position, enemy.knockback_force, Events.DamageSource.DIRECT)

func exit() -> void:
	var frog := entity as Frog
	frog.aim_line.visible = false
