shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Warning shapes sewn on the ground: ring (0) or lane (1), filling up with time.
uniform int shape = 0;
uniform float fill = 0.0;
uniform float ratio = 1.0;
uniform vec4 color : source_color = vec4(0.93, 0.35, 0.29, 1.0);
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float al = 0.0;
	if (shape == 0) {
		float r = length(p);
		al = 0.16 * step(r, 1.0) + 0.3 * step(r, fill);
		float an = atan(p.y, p.x) / 6.28318;
		al = max(al, 0.9 * smoothstep(0.94, 0.955, r) * step(r, 1.0) * step(0.35, fract(an * 26.0)));
	} else if (shape == 2) { // landed: a splash that fades, or a patch that stays
		float r = length(p) + 0.05 * sin(atan(p.y, p.x) * 7.0);
		al = 0.62 * smoothstep(1.0, 0.93, r) * smoothstep(1.0, 0.8, fill);
	} else {
		vec2 q = vec2(p.x, UV.y * ratio);
		al = 0.16 + 0.3 * step(UV.y, fill);
		al = max(al, 0.9 * step(0.88, abs(p.x)) * step(0.35, fract(q.y * 2.6)));
		al *= smoothstep(1.0, 0.75, UV.y);
	}
	ALBEDO = color.rgb;
	ALPHA = al * color.a;
}
