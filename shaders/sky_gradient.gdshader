// The backdrop: a vertical gradient from the top of the screen to the bottom.
shader_type canvas_item;

uniform vec4 top_color : source_color = vec4(0.769, 0.906, 1.0, 1.0);
uniform vec4 bottom_color : source_color = vec4(0.863, 0.945, 1.0, 1.0);

void fragment() {
	vec3 color = mix(top_color.rgb, bottom_color.rgb, SCREEN_UV.y);
	// A little noise, under one step of an 8-bit colour, hides banding.
	float noise = fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5453);
	COLOR = vec4(color + (noise - 0.5) / 255.0, 1.0);
}
