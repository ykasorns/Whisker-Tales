shader_type spatial;
render_mode unshaded, depth_test_disabled, shadows_disabled;
uniform float v = 1.0;
void fragment() {
	vec2 p = (UV - 0.5) * vec2(0.8, 0.13);
	vec2 q = abs(p) - vec2(0.4, 0.065) + 0.06;
	float d = length(max(q, 0.0)) - 0.06;
	float inside = step(d, -0.018);
	vec3 c = UV.x < v ? vec3(0.93, 0.38, 0.32) : vec3(0.95, 0.9, 0.8);
	ALBEDO = pow(mix(vec3(0.27, 0.19, 0.15), c, inside), vec3(2.2));
	ALPHA = smoothstep(0.0, -0.008, d);
}
