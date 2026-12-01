shader_type canvas_item;

uniform float vignette_intensity : hint_range(0.0, 1.0) = 0.42;
uniform float scanline_opacity : hint_range(0.0, 0.3) = 0.06;
uniform vec3 bio_tint = vec3(0.01, 0.02, 0.04);
uniform float bio_strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = UV;
	float dist = distance(uv, vec2(0.5, 0.5));
	float edge = smoothstep(0.32, 0.88, dist);
	float vignette = edge * clamp(vignette_intensity + bio_strength * 0.28, 0.0, 0.92);
	float scan = sin(FRAGCOORD.y * 1.5) * 0.5 + 0.5;
	float alpha = clamp(vignette + scan * scanline_opacity, 0.0, 0.82);
	vec3 col = mix(vec3(0.01, 0.02, 0.04), bio_tint, clamp(bio_strength * edge * 1.35, 0.0, 1.0));
	COLOR = vec4(col, alpha);
}
