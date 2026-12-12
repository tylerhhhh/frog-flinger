class_name Player

extends CharacterBase

@export var fling_power := 10.0 # Multiplied by drag length = velocity (px/s)
@export var min_drag := 32.0 #Minimum drag length in pixels
@export var max_drag := 200.0 #Maximum drag length in pixels
@export var min_aim_speed := 100.0 #Minimum speed to start flinging

var drag_start := Vector2.ZERO

@onready var aim_line : Line2D = $AimLine
@onready var idle_state : State = $StateMachine/Idle
@onready var aiming_state : State = $StateMachine/Aiming

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_1:
			if InventoryManager.passive_inventory.is_empty():
				return
			var item = InventoryManager.passive_inventory[0]
			print("Before: ", stats.get_stat("fling_power"))
			InventoryManager.equip_passive(item)
			print("After: ", stats.get_stat("fling_power"))
		KEY_2:
			if InventoryManager.equipped_passives.is_empty():
				return
			var item = InventoryManager.equipped_passives.back()
			InventoryManager.unequip_passive(item)
			print("After unequipping: ", stats.get_stat("fling_power"))
		KEY_3:
			if InventoryManager.active_inventory.is_empty():
				return
			var item = InventoryManager.active_inventory[0]
			InventoryManager.equip_active(item)

func _ready() -> void:
	super._ready()
	add_to_group("player")
	
	# Register modifiable stats owned by player
	stats.register_stat("fling_power", fling_power)
	stats.register_stat("max_drag", max_drag)
	
	InventoryManager.register_stat_component(stats)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_charge"):
		InventoryManager.add_charge()
	if event.is_action_pressed("activate_active"):
		InventoryManager.activate_active()
	
	#Don't accept input if hovering UI, except the SubViewportContainer
	var hovered := get_tree().root.gui_get_hovered_control()
	if hovered != null and not hovered is SubViewportContainer:
		return
	
	if is_launched():
		if event.is_action_pressed("fling") and velocity.length() <= min_aim_speed:
			drag_start = get_global_mouse_position()
			velocity = Vector2.ZERO
			state_machine.request_transition(aiming_state)
		return
	
	state_machine.current_state.handle_input(event)

func _process(delta: float) -> void:
	super._process(delta)
	state_machine.current_state.process_update(delta)

func get_launch_return_state() -> State:
	return idle_state

func _on_stat_changed(stat_name : StringName, value : float):
	super._on_stat_changed(stat_name, value)
