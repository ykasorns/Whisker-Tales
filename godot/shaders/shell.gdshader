shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, blend_add;
// A soap-thin shield round Mochi: bright at the rim, a quilt pattern inside.
void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	vec2 g = abs(fract(UV * vec2(14.0, 8.0)) - 0.5);
	float stitch = smoothstep(0.44, 0.48, max(g.x, g.y)) * 0.12;
	ALBEDO = vec3(0.45, 0.95, 0.88);
	ALPHA = rim * 0.5 + stitch * 0.6;
}
