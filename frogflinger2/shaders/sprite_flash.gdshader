shader_type canvas_item;

uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 base_color = texture(TEXTURE, UV) * COLOR;
	
	vec3 flash_color = mix(
		base_color.rgb, 
		vec3(1.0),
		flash_amount
	);
	
	COLOR = vec4(flash_color, base_color.a);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
