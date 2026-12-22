shader_type spatial;
render_mode specular_disabled;
// The open page: a quilt sewn onto paper. All in page units.
uniform vec2 half_size = vec2(4.3, 6.0);
uniform vec4 a : source_color = vec4(0.55, 0.72, 0.36, 1.0);
uniform vec4 b : source_color = vec4(0.62, 0.77, 0.42, 1.0);
uniform vec4 c : source_color = vec4(0.49, 0.67, 0.35, 1.0);
uniform vec4 thread : source_color = vec4(0.95, 0.93, 0.8, 1.0);
uniform vec4 paper : source_color = vec4(0.97, 0.92, 0.81, 1.0);
varying vec3 wp;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float rrect(vec2 p, vec2 h, float r) {
	vec2 q = abs(p) - h + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz;
	float d = rrect(p, half_size, 1.1) + (noise(p * 5.0) - 0.5) * 0.07;
	// quilt patches, every other row shifted
	vec2 g = p / vec2(2.15, 1.75) + vec2(0.5, 0.5);
	g.x += 0.5 * mod(floor(g.y), 2.0);
	vec2 id = floor(g), f = fract(g) - 0.5;
	float h = hash(id + 3.0);
	vec3 cloth = h < 0.4 ? a.rgb : (h < 0.72 ? b.rgb : c.rgb);
	float fine = noise(p * 34.0) * 0.6 + noise(p * 80.0) * 0.4;
	cloth *= 0.9 + 0.2 * fine;
	if (h > 0.55 && h < 0.8) { // a few patches carry little dots
		vec2 q = fract(p * 3.2) - 0.5;
		cloth = mix(cloth, thread.rgb, 0.4 * smoothstep(0.15, 0.11, length(q)));
	}
	vec2 e = (0.5 - abs(f)) * vec2(2.15, 1.75);
	float seam = min(e.x, e.y);
	cloth *= mix(0.8, 1.0, smoothstep(0.0, 0.09, seam));
	float along = e.x < e.y ? p.y : p.x;
	float dash = smoothstep(0.32, 0.26, abs(fract(along * 4.2) - 0.5));
	cloth = mix(cloth, thread.rgb, dash * smoothstep(0.028, 0.014, abs(seam - 0.11)) * 0.75);
	// blanket stitch round the edge
	float ang = abs(p.x) / half_size.x > abs(p.y) / half_size.y ? p.y : p.x;
	float leg = smoothstep(0.1, 0.06, abs(fract(ang * 2.6) - 0.5) * 0.77) * step(-0.3, d) * step(d, 0.03);
	float edge = smoothstep(0.045, 0.02, abs(d + 0.02));
	cloth = mix(cloth, thread.rgb, max(leg, edge));
	vec3 pa = paper.rgb * (0.955 + 0.05 * noise(p * 14.0) + 0.02 * noise(p * vec2(3.0, 90.0)));
	pa *= mix(0.72, 1.0, smoothstep(0.0, 0.4, d)); // soft shade under the quilt
	vec3 col = mix(cloth, pa, smoothstep(-0.005, 0.015, d));
	ALBEDO = col;
	ROUGHNESS = 1.0;
}
void light() {
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * clamp(dot(NORMAL, LIGHT), 0.0, 1.0) / PI;
}
