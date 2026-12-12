shader_type canvas_item;

uniform float radius = 2.0;
uniform float edge_softness = 0.015;

void fragment() {
	vec2 centered = UV - vec2(.5);
	
	centered.x *= SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	
	float distance_from_center = length(centered);
	
	float alpha = smoothstep(
		radius - edge_softness,
		radius + edge_softness,
		distance_from_center
	);
	
	COLOR = vec4(0,0,0,alpha);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
