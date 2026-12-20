// The backdrop: wide soft diagonal stripes in screen space that drift slowly.
shader_type canvas_item;

uniform vec4 band_color : source_color = vec4(0.769, 0.906, 1.0, 1.0);
uniform vec4 gap_color : source_color = vec4(0.863, 0.945, 1.0, 1.0);
// Width of one band, in screen pixels.
uniform float band_width = 40.0;
// How far the stripes drift each second, in bands.
uniform float drift = 0.111;

void fragment() {
	// Stripes run bottom-left to top-right; d is the distance across them.
	float d = (FRAGCOORD.x + FRAGCOORD.y) * 0.70710678 / band_width - TIME * drift;
	float wave = abs(fract(d * 0.5) * 2.0 - 1.0);  // 0 to 1 across a band pair
	float aa = fwidth(d);
	float band = smoothstep(0.5 - aa, 0.5 + aa, wave);
	COLOR = mix(gap_color, band_color, band);
}
