extends Node

signal active_charges_changed(current : int, required : int)

var active_inventory : Array[ItemInstance] = []
var passive_inventory : Array[ItemInstance] = []
var boon_inventory : Array[ItemInstance] = []

var equipped_active : ItemInstance
var equipped_passives : Array[ItemInstance] = []

const MAX_PASSIVES := 3

var player_stats : StatComponent

var current_active_charges : int

func register_stat_component(component : StatComponent):
	player_stats = component
	for item in equipped_passives:
		_apply_item_effects(item)

func _apply_item_effects(item : ItemInstance):
	if not is_instance_valid(player_stats):
		return
	
	for effect in item.data.effects:
		player_stats.add_modifier(effect)

func _remove_item_effects(item : ItemInstance):
	if not is_instance_valid(player_stats):
		return
	
	for effect in item.data.effects:
		player_stats.remove_modifier(effect)

func add_item(data : ItemData):
	var instance := ItemInstance.new(data)
	
	if data is ActiveItemData:
		active_inventory.append(instance)
	elif data is PassiveItemData:
		passive_inventory.append(instance)
	elif data is BoonItemData:
		boon_inventory.append(instance)

func equip_active(item : ItemInstance):
	if not active_inventory.has(item):
		return
	
	if equipped_active:
		active_inventory.append(equipped_active)
	
	active_inventory.erase(item)
	equipped_active = item
	reset_charges()

func unequip_active():
	if equipped_active:
		active_inventory.append(equipped_active)
		equipped_active = null
		reset_charges()

func equip_passive(item : ItemInstance):
	if not passive_inventory.has(item):
		return
	
	if equipped_passives.size() >= MAX_PASSIVES:
		var removed_item = equipped_passives.pop_front()
		passive_inventory.append(removed_item)
		_remove_item_effects(removed_item)
	
	passive_inventory.erase(item)
	equipped_passives.append(item)
	
	_apply_item_effects(item)

func unequip_passive(item : ItemInstance):
	if equipped_passives.has(item):
		equipped_passives.erase(item)
		passive_inventory.append(item)
		_remove_item_effects(item)

func add_charge():
	print("Adding charge...")
	if equipped_active:
		current_active_charges = clampi(current_active_charges + 1, 0, equipped_active.data.charges)
		active_charges_changed.emit(current_active_charges, equipped_active.data.charges)
		print("Charge added!")

func activate_active():
	if equipped_active:
		if current_active_charges < equipped_active.data.charges:
			return
		
		var item_action = equipped_active.data.item_action.instantiate() as ItemAction if equipped_active.data.item_action else null
		
		if item_action:
			item_action.player = LevelManager.player
			LevelManager.current_level.add_child(item_action)
			item_action.activate()
			reset_charges()

func reset_charges():
	current_active_charges = 0
	
	var required := 0
	
	if equipped_active:
		required = equipped_active.data.charges
	
	active_charges_changed.emit(current_active_charges, required)
