shader_type spatial;
// The elemental avatar's body (Elemental avatar ticket, 2026-11-24): a crust in `base`
// with glowing cracks in `glow` that slowly pulse. The cracks are fixed to the model (its
// own space), so they move with the body. Rough placeholder: Fire first.

uniform vec4 base : source_color = vec4(0.08, 0.05, 0.04, 1.0);
uniform vec4 glow : source_color = vec4(1.0, 0.35, 0.05, 1.0);
uniform float glow_strength = 4.0;
uniform float crack_width : hint_range(0.0, 0.3) = 0.08;
uniform float pulse_speed = 1.5;
varying vec3 here;

vec3 hash3(vec3 p) {
	p = vec3(dot(p, vec3(127.1, 311.7, 74.7)), dot(p, vec3(269.5, 183.3, 246.1)), dot(p, vec3(113.5, 271.9, 124.6)));
	return fract(sin(p) * 43758.5453);
}

// Distance to the nearest cell edge: small near an edge, which draws the cracks.
float edge(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int z = -1; z <= 1; z++) for (int y = -1; y <= 1; y++) for (int k = -1; k <= 1; k++) {
		vec3 o = vec3(float(k), float(y), float(z));
		float d = length(o + hash3(i + o) - f);
		if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) { d2 = d; }
	}
	return d2 - d1;
}

void vertex() {
	here = VERTEX;
}

void fragment() {
	float crack = 1.0 - smoothstep(0.0, crack_width, edge(here * 9.0));
	float pulse = 0.75 + 0.25 * sin(TIME * pulse_speed + here.y * 4.0);
	ALBEDO = mix(base.rgb, glow.rgb, crack);
	ROUGHNESS = mix(0.9, 0.4, crack);
	EMISSION = glow.rgb * crack * glow_strength * pulse;
}
