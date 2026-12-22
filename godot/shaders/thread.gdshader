shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Two-ply yarn: slanted light and dark strands, white-hot when it snaps.
uniform vec4 color : source_color = vec4(0.94, 0.39, 0.32, 1.0);
void fragment() {
	float s = fract(UV.x * 7.0 + UV.y * 0.9);
	float ply = 0.72 + 0.42 * smoothstep(0.0, 0.35, s) * smoothstep(1.0, 0.65, s);
	float round_ = 1.0 - 0.45 * pow(abs(UV.y * 2.0 - 1.0), 2.0);
	ALBEDO = mix(color.rgb * ply * round_, vec3(1.0, 0.97, 0.85), COLOR.r);
	ALPHA = COLOR.a;
}
