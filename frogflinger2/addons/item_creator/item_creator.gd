@tool
extends EditorPlugin

var dock : VBoxContainer
var name_input : LineEdit
var category_input : OptionButton

var effects_container : VBoxContainer
var add_effect_button : Button

class EffectEditor:
	var container : VBoxContainer
	var target_input : LineEdit
	var operation_input : OptionButton
	var value_input : SpinBox

var effect_editors : Array[EffectEditor] = []

func _enter_tree() -> void:
	dock = VBoxContainer.new()
	dock.name = "Item Creator"
	
	var title = Label.new()
	title.text = "Frog Flinger! - Item Creator"
	dock.add_child(title)
	
	var name_label = Label.new()
	name_label.text = "Item Name"
	dock.add_child(name_label)
	
	name_input = LineEdit.new()
	name_input.placeholder_text = "e.g. Thick Thighs"
	dock.add_child(name_input)
	
	var category_label = Label.new()
	category_label.text = "Item Category"
	dock.add_child(category_label)
	
	category_input = OptionButton.new()
	category_input.add_item("Active")
	category_input.add_item("Passive")
	category_input.add_item("Boon")
	dock.add_child(category_input)
	
	effects_container = VBoxContainer.new()
	dock.add_child(effects_container)
	
	add_effect_button = Button.new()
	add_effect_button.text = "Add Effect"
	dock.add_child(add_effect_button)
	add_effect_button.pressed.connect(_on_add_effect_pressed)
	
	var create_button = Button.new()
	create_button.text = "Create Item"
	dock.add_child(create_button)
	create_button.pressed.connect(_on_create_pressed)
	
	add_control_to_dock(DOCK_SLOT_LEFT_UL, dock)

func _on_create_pressed():
	var item_name = name_input.text.strip_edges()
	
	if item_name.is_empty():
		push_warning("Item name not entered.")
		return
	
	var folder_name = item_name.to_snake_case()
	
	var category = category_input.get_item_text(category_input.selected).to_lower()
	var item_path = "res://items/%s/%s" % [category, folder_name]
	
	if DirAccess.dir_exists_absolute(item_path):
		push_warning("Item name already exists.")
		return
	
	var dir_error = DirAccess.make_dir_recursive_absolute(item_path)
	if dir_error != OK:
		push_error("Failed to create item directory.")
		return
	
	var item_data : ItemData
	
	match category_input.selected:
		0:
			item_data = ActiveItemData.new()
		1: 
			item_data = PassiveItemData.new()
		2: 
			item_data = BoonItemData.new()
	
	item_data.item_name = item_name
	
	for editor in effect_editors:
		var effect := ItemEffect.new()
		effect.target_property = StringName(editor.target_input.text)
		effect.operation = editor.operation_input.get_selected_id()
		effect.value = editor.value_input.value
		
		item_data.effects.append(effect)
	
	var resource_path = item_path + "/" + folder_name + ".tres"
	
	var res_error = ResourceSaver.save(item_data, resource_path)
	
	if res_error != OK:
		push_error("Failed to save item resource.")
		return
	
	
	
	name_input.clear()
	
	for editor in effect_editors:
		editor.container.queue_free()
	
	effect_editors.clear()
	
	get_editor_interface().get_resource_filesystem().scan()
	print("Created item: ", resource_path)

func _on_add_effect_pressed() -> void:
	var editor := EffectEditor.new()
	editor.container = VBoxContainer.new()
	editor.container.add_child(HSeparator.new())

	editor.target_input = LineEdit.new()
	editor.target_input.placeholder_text = "Target property"
	editor.container.add_child(editor.target_input)

	editor.operation_input = OptionButton.new()
	editor.operation_input.add_item("Add", ItemEffect.Operation.ADD)
	editor.operation_input.add_item("Multiply", ItemEffect.Operation.MUL)
	editor.container.add_child(editor.operation_input)

	editor.value_input = SpinBox.new()
	editor.value_input.min_value = -1000
	editor.value_input.max_value = 1000
	editor.value_input.step = 0.1
	editor.container.add_child(editor.value_input)

	var remove_button := Button.new()
	remove_button.text = "Remove Effect"
	remove_button.pressed.connect(_remove_effect_editor.bind(editor))
	editor.container.add_child(remove_button)

	effects_container.add_child(editor.container)
	effect_editors.append(editor)

func _remove_effect_editor(editor : EffectEditor):
	effect_editors.erase(editor)
	editor.container.queue_free()

func _exit_tree() -> void:
	remove_control_from_docks(dock)
	dock.queue_free()
