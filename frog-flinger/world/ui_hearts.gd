extends HBoxContainer

@export var heart_full_texture: Texture2D
@export var heart_empty_texture: Texture2D

func update_hearts(current: int, max: int) -> void:
	for child in get_children():
		child.queue_free()
	
	for i in range(max):
		var heart := TextureRect.new()
		heart.texture = heart_full_texture if i < current else heart_empty_texture
		heart.stretch_mode = TextureRect.STRETCH_SCALE
		heart.expand_mode = TextureRect.EXPAND_FIT_HEIGHT_PROPORTIONAL
		heart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		heart.size_flags_vertical = Control.SIZE_FILL
		add_child(heart)
