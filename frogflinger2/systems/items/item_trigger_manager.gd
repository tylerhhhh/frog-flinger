extends Node

var active_triggers : Dictionary = {}

func _process(delta: float) -> void:
	if not is_instance_valid(LevelManager.current_level):
		return
	
	for triggers in active_triggers.values():
		for trigger in triggers:
			trigger.update(delta)

func register_item(item : ItemInstance):
	if active_triggers.has(item):
		return
	
	var item_triggers : Array[ItemTrigger] = []
	
	for action_data in item.data.actions:
		
		if action_data.is_manual:
			continue
		
		for trigger_data in action_data.triggers:
			var trigger := trigger_data.create_runtime()
			trigger.setup(trigger_data)
			item_triggers.append(trigger)
			trigger.triggered.connect(_on_triggered.bind(item, action_data))
	
	active_triggers[item] = item_triggers
	print("Registered item: ", item.data.item_name)

func unregister_item(item : ItemInstance):
	active_triggers.erase(item)
	print("Unregistered item: ", item.data.item_name)

func _on_triggered(_item : ItemInstance, action_data : ItemActionData):
	activate_action(action_data)

func activate_action(action_data : ItemActionData) -> bool:
	if not is_instance_valid(LevelManager.current_level):
		return false
	if not is_instance_valid(LevelManager.player):
		return false
	
	var item_action = action_data.action_scene.instantiate() as ItemAction if action_data.action_scene else null
	
	if not item_action:
		return false
	
	item_action.player = LevelManager.player
	LevelManager.current_level.add_child(item_action)
	item_action.activate()
	
	return true
