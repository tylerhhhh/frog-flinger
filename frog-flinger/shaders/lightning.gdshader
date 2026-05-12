shader_type canvas_item;

uniform float bolt_width : hint_range(0.0, 0.5) = 0.1;
uniform vec4 core_color : source_color = vec4(1,1,1,1);
uniform vec4 glow_color : source_color = vec4(.3,.6,1,1);
uniform float intensity : hint_range(0.0, 1.0) = 1;

float rand(vec2 co) {
	return fract(sin(dot(co.xy, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	float jitter1 = rand(vec2(floor(UV.y * 20.0), TIME * 10.0)) - 0.5;
	float jitter2 = rand(vec2(floor(UV.y * 20.0) + 1.0, TIME * 15.0)) - 0.5;
	
	float center = 0.5 + jitter1 * 0.3 + jitter2 * 0.1;
	
	float dist = abs(UV.x - center);
	
	float core = step(dist, bolt_width * 0.3);
	float glow = step(dist, bolt_width);
	
	vec4 color = mix(glow_color, core_color, core);
	color.a *= glow * intensity;
	
	COLOR = color;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
