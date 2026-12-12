@tool
extends Node2D

@export_range(4,64,2) var width := 16:
	set(value):
		width = value
		_update_shadow()

@export_range(2,16,2) var height := 6:
	set(value):
		height = value
		_update_shadow()

@export var shadow_opacity := 0.4:
	set(value):
		shadow_opacity = value
		_update_shadow()

var shadow_sprite := Sprite2D.new()

func _ready() -> void:
	add_child(shadow_sprite)
	_update_shadow()

func _update_shadow():
	if not is_instance_valid(shadow_sprite):
		return
	
	var image := Image.create(width, height, false, Image.FORMAT_RGBA8)
	image.fill(Color(0,0,0,0))
	
	for x in range(width):
		for y in range(height):
			var dx := (x + .5 - width / 2) / (width / 2)
			var dy := (y + .5 - height / 2) / (height / 2)
			
			if dx * dx + dy * dy < 1:
				image.set_pixel(x, y, Color(0,0,0,shadow_opacity))
	
	var texture := ImageTexture.create_from_image(image)
	shadow_sprite.texture = texture
	shadow_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shadow_sprite.centered = true
