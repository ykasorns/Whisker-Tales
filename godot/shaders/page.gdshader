shader_type spatial;
render_mode specular_disabled;
// The page as the player sees it: the baked quilt (see tests/bake.gd) on plain paper.
uniform sampler2D quilt : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 size = vec2(9.2, 12.6);
uniform vec4 paper : source_color = vec4(0.97, 0.92, 0.81, 1.0);
varying vec2 p;
void vertex() { p = VERTEX.xz / size + 0.5; }
void fragment() {
	vec2 e = min(p, 1.0 - p) * size;
	float inside = smoothstep(0.0, 0.12, min(e.x, e.y));
	ALBEDO = mix(paper.rgb * 0.98, texture(quilt, p).rgb, inside);
	ROUGHNESS = 1.0;
}
void light() {
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * clamp(dot(NORMAL, LIGHT), 0.0, 1.0) / PI;
}
