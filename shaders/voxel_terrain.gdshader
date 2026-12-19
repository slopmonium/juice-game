// Cube blocks. All block textures live in one texture array; each vertex
// carries its layer in UV2.x and its ambient occlusion in COLOR.r.
shader_type spatial;
render_mode diffuse_lambert_wrap, specular_schlick_ggx;

uniform sampler2DArray block_textures : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
// How dark fully occluded corners get (0 = no occlusion).
uniform float occlusion_strength : hint_range(0.0, 1.0) = 0.5;
uniform float roughness : hint_range(0.0, 1.0) = 0.85;
uniform float specular : hint_range(0.0, 1.0) = 0.25;
// Soft sky-coloured light on faces turned towards the sky, so the rounded
// edges and shaded sides stay bright and toy-like.
uniform vec3 sky_fill : source_color = vec3(0.62, 0.74, 0.92);
uniform float sky_fill_strength : hint_range(0.0, 1.0) = 0.12;

varying float world_up;

void vertex() {
	world_up = (MODEL_MATRIX * vec4(NORMAL, 0.0)).y;
}

void fragment() {
	vec3 albedo = texture(block_textures, vec3(UV, UV2.x)).rgb;
	float occlusion = mix(1.0, COLOR.r, occlusion_strength);
	ALBEDO = albedo * occlusion;
	ROUGHNESS = roughness;
	SPECULAR = specular;
	EMISSION = albedo * sky_fill * sky_fill_strength * clamp(world_up * 0.5 + 0.5, 0.0, 1.0) * occlusion;
}
