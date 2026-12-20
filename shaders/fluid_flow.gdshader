// Pipe windows. COLOR is the fluid's colour (or the empty glass), UV.x the
// distance along the flow in blocks, and UV.y is 1 where the fluid moves.
shader_type spatial;
render_mode unshaded, cull_disabled;

// Blocks per second the bands travel.
uniform float speed = 1.2;
// Bands per block.
uniform float bands = 2.5;

void fragment() {
	vec3 base = COLOR.rgb;
	float d = (UV.x - TIME * speed) * bands;
	float wave = abs(fract(d) * 2.0 - 1.0);
	float aa = fwidth(d) * 2.0;
	float band = smoothstep(0.55 - aa, 0.55 + aa, wave) * UV.y;
	vec3 lit = mix(base, vec3(1.0), 0.12);
	ALBEDO = mix(lit, mix(base, vec3(1.0), 0.6), band);
}
