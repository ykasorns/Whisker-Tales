shader_type canvas_item;
// An item being knitted: finished rows below, a row in progress, nothing above.
uniform float t = 0.0;
uniform vec4 glow : source_color = vec4(1.0);
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float rows = 16.0;
	float at = t * (rows + 1.0);
	float row = floor((1.0 - UV.y) * rows);
	float x = mod(row, 2.0) < 1.0 ? UV.x : 1.0 - UV.x;
	float done = row < floor(at) ? 1.0 : (row == floor(at) ? step(x, fract(at)) : 0.0);
	vec3 raw = mix(vec3(dot(c.rgb, vec3(0.33))) + 0.25, c.rgb, smoothstep(0.75, 1.0, t));
	COLOR = vec4(mix(raw, glow.rgb, 0.7 * smoothstep(0.9, 1.0, t) * (1.0 - smoothstep(1.0, 1.25, t))), c.a * done);
}
