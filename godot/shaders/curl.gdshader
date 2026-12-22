shader_type canvas_item;
// Turning the page: the old picture rolls up over a moving cylinder.
uniform sampler2D page : filter_linear, repeat_disable;
uniform float t = 0.0;
uniform float ratio = 2.0; // height / width
uniform vec4 paper : source_color = vec4(0.96, 0.91, 0.8, 1.0);
bool inside(vec2 p) { return p.x >= 0.0 && p.x <= 1.0 && p.y >= 0.0 && p.y <= ratio; }
vec4 back(vec2 p, float light) {
	vec3 ghost = texture(page, p / vec2(1.0, ratio)).rgb;
	return vec4(mix(paper.rgb, ghost, 0.12) * light, 1.0);
}
void fragment() {
	vec2 p = UV * vec2(1.0, ratio);
	vec2 d = normalize(vec2(1.0, mix(0.55, 0.1, t)));
	float r = mix(0.1, 0.17, sin(t * 3.14159));
	float far = dot(vec2(1.0, ratio), d);
	float s = dot(p, d) - mix(far + 0.02, -0.75, t);
	vec4 c = vec4(0.0);
	if (s > r) {
		c = vec4(0.12, 0.07, 0.04, 0.42 * smoothstep(r * 2.6, r, s));
	} else if (s > 0.0) {
		float a = asin(clamp(s / r, 0.0, 1.0));
		vec2 b = p + d * (r * (3.14159 - a) - s);
		vec2 f = p + d * (r * a - s);
		if (inside(b)) c = back(b, 0.74 + 0.3 * cos(a * 1.1 - 0.5));
		else if (inside(f)) c = vec4(texture(page, f / vec2(1.0, ratio)).rgb * (1.0 - 0.45 * s / r), 1.0);
		else c = vec4(0.12, 0.07, 0.04, 0.3);
	} else {
		vec2 b = p + d * (3.14159 * r - 2.0 * s);
		if (inside(b)) c = back(b, 1.0);
		else c = vec4(texture(page, p / vec2(1.0, ratio)).rgb, 1.0);
	}
	COLOR = c;
}
