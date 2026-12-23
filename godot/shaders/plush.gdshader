shader_type spatial;
// One cloth for the whole world. COLOR.rgb is the paint, COLOR.a the cloth:
// 0 felt, .25 knit, .5 wood, .625 wound yarn, .75 glossy, 1 metal. The pattern is only light
// and shade on top of the paint, so far away it melts into a clean colour.
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 dye : source_color = vec4(1.0, 1.0, 1.0, 0.0);  // yarn of another colour: a says how much
uniform vec4 flash : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform float knit_scale = 1.0;
uniform float knit_depth = 1.0;
uniform float glow = 0.0;

varying vec3 local_pos;
varying vec3 local_n;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec3 x) {
	vec3 i = floor(x), f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	local_pos = VERTEX;
	local_n = NORMAL;
}

// Height of a knitted surface: columns of V-shaped stitches.
float knit(vec2 uv) {
	float col = fract(uv.x) - 0.5;
	float v = fract(uv.y + abs(col) * 1.1);
	float ridge = smoothstep(0.0, 0.35, v) * smoothstep(1.0, 0.6, v);
	return ridge * smoothstep(0.5, 0.3, abs(col)) * smoothstep(0.0, 0.1, abs(col));
}

// A ball of yarn: bands of strands wound over each other in several directions.
float wound(vec3 n) {
	const vec3 axes[6] = { vec3(0.2, 0.95, 0.25), vec3(0.9, 0.3, -0.3), vec3(-0.5, 0.35, 0.79), vec3(0.6, -0.62, 0.5), vec3(-0.75, -0.62, 0.2), vec3(0.1, 0.1, 0.99) };
	float shade = 0.75;
	for (int i = 0; i < 6; i++) {
		float d = dot(n, normalize(axes[i]));
		float w = 0.3 + 0.05 * float(i);
		if (abs(d) < w) {
			float s = abs(fract(d * 9.0 + 0.5) - 0.5) * 2.0;
			shade = mix(1.12, 0.5, s * s) * smoothstep(w, w - 0.05, abs(d)) + 0.45 * smoothstep(w - 0.05, w, abs(d));
		}
	}
	return shade;
}

void fragment() {
	float m = COLOR.a;
	float is_knit = step(0.12, m) * step(m, 0.37);
	float is_felt = step(m, 0.12);
	float is_yarn = step(0.58, m) * step(m, 0.67);
	float is_gloss = step(0.68, m) * step(m, 0.87);
	float is_metal = step(0.87, m);
	vec3 c = mix(COLOR.rgb, dot(COLOR.rgb, vec3(0.5, 0.4, 0.1)) * 1.9 * dye.rgb, dye.a) * tint.rgb;

	if (is_knit > 0.5) {
		float rows = UV.y * 15.0 * knit_scale;
		float k = knit(vec2(UV.x * 26.0 * knit_scale, rows));
		float far = clamp(1.0 - fwidth(rows) * 1.3, 0.0, 1.0);
		float pole = smoothstep(0.97, 0.75, abs(local_n.y));
		c *= mix(1.0, 0.72 + 0.42 * k, far * pole * knit_depth);
	}
	if (is_felt + is_knit > 0.5) {
		float fz = noise(local_pos * 38.0) * 0.6 + noise(local_pos * 90.0) * 0.4;
		c *= mix(1.0, 0.86 + 0.28 * fz, max(is_felt, is_knit * 0.5));
	} else if (abs(m - 0.5) < 0.07) {
		c *= 0.85 + 0.25 * noise(local_pos * vec3(9.0, 60.0, 9.0));
	}
	if (is_yarn > 0.5) c *= wound(normalize(local_pos));

	// loose fibres catch the light along the edge
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	float cloth = max(is_felt, max(is_knit, is_yarn));
	ALBEDO = mix(c + (c * 0.8 + 0.06) * rim * cloth, flash.rgb, flash.a);
	EMISSION = c * glow + flash.rgb * flash.a * 0.6;
	ROUGHNESS = mix(1.0, 0.22, max(is_gloss, is_metal * 0.9));
	SPECULAR = mix(0.05, 0.6, max(is_gloss, is_metal));
	METALLIC = is_metal * 0.35;
}

void light() {
	// soft wrapped light: cloth never turns black on its dark side
	float d = clamp((dot(NORMAL, LIGHT) + 0.35) / 1.35, 0.0, 1.0);
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * d / PI;
	vec3 h = normalize(LIGHT + VIEW);
	float s = pow(clamp(dot(NORMAL, h), 0.0, 1.0), mix(90.0, 6.0, ROUGHNESS));
	SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * s * SPECULAR_AMOUNT * (1.0 - ROUGHNESS) * 1.4;
}
