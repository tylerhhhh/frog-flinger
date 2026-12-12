extends State

@export var damage := 5
@export var knockback_force := 500.0
@export var strike_range := 90.0
@export var windup_frames := 15
@export var recover_frames := 30

@export var chase_state : State

var _frames_left := 0
var _winding_up := true

func enter() -> void:
	#print("Attack Entered.")
	_frames_left = windup_frames
	_winding_up = true
	character.velocity = Vector2.ZERO

func physics_update(delta:float) -> void:
	_frames_left -= 1
	if _frames_left > 0:
		return
	if _winding_up:
		_strike()
		_winding_up = false
		_frames_left = recover_frames
	else:
		machine.request_transition(chase_state)

func _strike() -> void:
	#print("Striking!")
	var player := character.get_tree().get_first_node_in_group("player") as CharacterBase
	if player == null:
		return
	
	if player.is_launched():
		return #Player moved mid windup
	
	if character.global_position.distance_to(player.global_position) <= strike_range:
		character.deal_damage(player,damage)
		
		var direction := (player.global_position - character.global_position).normalized()
		player.launch(direction, knockback_force)
