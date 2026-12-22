shader_type spatial;
render_mode specular_disabled;
// Planks of the sewing table the book lies on.
uniform vec4 wood : source_color = vec4(0.45, 0.3, 0.22, 1.0);
varying vec3 wp;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float n = floor(wp.z / 2.6);
	float f = fract(wp.z / 2.6);
	vec2 q = vec2(wp.x * 0.25 + hash(vec2(n, 3.0)) * 30.0, wp.z * 2.4);
	float g = noise(q * vec2(1.0, 2.2) + noise(q * 0.7) * 2.0) * 0.6 + noise(q * vec2(3.0, 9.0)) * 0.4;
	vec3 c = wood.rgb * (0.82 + 0.3 * g + 0.14 * (hash(vec2(n, 7.0)) - 0.5));
	c *= mix(0.55, 1.0, smoothstep(0.0, 0.03, f) * smoothstep(1.0, 0.97, f));
	c *= 1.0 - 0.45 * smoothstep(7.0, 22.0, length(wp.xz * vec2(1.3, 1.0)));
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
