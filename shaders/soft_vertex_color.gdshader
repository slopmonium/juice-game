// Vertex-coloured models (foliage, berries, ...) with the same soft lighting
// as the terrain.
shader_type spatial;
render_mode diffuse_lambert_wrap, specular_schlick_ggx;

uniform float roughness : hint_range(0.0, 1.0) = 0.8;
uniform float specular : hint_range(0.0, 1.0) = 0.3;
uniform vec3 sky_fill : source_color = vec3(0.62, 0.74, 0.92);
uniform float sky_fill_strength : hint_range(0.0, 1.0) = 0.12;
// Light that seems to pass through thin leaves when lit from behind.
uniform float backlight : hint_range(0.0, 1.0) = 0.0;

varying float world_up;

void vertex() {
	world_up = (MODEL_MATRIX * vec4(NORMAL, 0.0)).y;
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = roughness;
	SPECULAR = specular;
	BACKLIGHT = vec3(backlight) * COLOR.rgb;
	EMISSION = COLOR.rgb * sky_fill * sky_fill_strength * clamp(world_up * 0.5 + 0.5, 0.0, 1.0);
}
