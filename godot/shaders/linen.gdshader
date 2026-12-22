shader_type canvas_item;
// Every card and button: a rounded piece of cloth with a running stitch.
uniform vec2 box = vec2(400.0, 200.0);  // size of the cloth itself
uniform float pad = 30.0;               // empty space round it for the shadow
uniform float radius = 44.0;
uniform vec4 cloth : source_color = vec4(0.98, 0.94, 0.85, 1.0);
uniform vec4 stitch : source_color = vec4(0.85, 0.45, 0.36, 1.0);
uniform float lip = 0.0;                // thickness of a button that can be pressed
uniform float inset = 16.0;
uniform float weave = 1.0;
uniform float shade = 0.28;
float rr(vec2 p, vec2 h, float r) { vec2 q = abs(p) - h + r; return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r; }
float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
void fragment() {
	vec2 full = box + 2.0 * pad;
	vec2 p = UV * full - full * 0.5;
	vec2 h = box * 0.5;
	float r = min(radius, min(h.x, h.y));
	vec2 top = vec2(h.x, h.y - lip * 0.5);
	vec2 q = p + vec2(0.0, lip * 0.5);
	float d = rr(q, top, r);
	float all = rr(p, h, r);
	vec2 w = p * 0.42;
	float thread_ = (sin(w.x * 3.14159) * sin(w.y * 3.14159)) * 0.5;
	float slub = hash(floor(vec2(p.x * 0.03, p.y * 0.42))) * 0.5 + hash(floor(vec2(p.x * 0.42, p.y * 0.03 + 9.0))) * 0.5;
	vec3 c = cloth.rgb * (1.0 + weave * (0.05 * thread_ + 0.05 * (slub - 0.5)));
	c *= 1.0 + 0.05 * smoothstep(h.y, -h.y, p.y) - 0.02;
	c = mix(c, c * 0.9, smoothstep(-9.0, 0.0, d));          // soft turned edge
	c = mix(c, c * 1.09, smoothstep(5.0, 0.0, abs(d + 6.0)) * step(q.y, 0.0));
	// running stitch that follows the corner
	float e = abs(d + inset);
	vec2 k = abs(q) - (top - r);
	float along = k.x > 0.0 && k.y > 0.0 ? atan(k.y, k.x) * (r - inset) : (k.x > k.y ? q.y : q.x);
	float dash = smoothstep(0.36, 0.3, abs(fract(along / 25.0) - 0.5));
	float st = dash * smoothstep(3.4, 2.0, e);
	c = mix(c, c * 0.8, dash * smoothstep(5.5, 3.0, abs(d + inset - 1.5)) * 0.5);
	c = mix(c, stitch.rgb, st * stitch.a);
	vec3 side = cloth.rgb * 0.66;
	vec3 col = d < 0.0 ? c : side;
	float a = smoothstep(0.8, -0.8, all);
	float sh = shade * smoothstep(pad * 0.75, -pad * 0.4, rr(p - vec2(0.0, 9.0), h, r));
	COLOR = vec4(mix(vec3(0.24, 0.14, 0.09), col, a), max(a * cloth.a, sh * (1.0 - a))) * COLOR;
}
