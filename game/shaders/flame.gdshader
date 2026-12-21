shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
// Chunky smooth fire and its smoke (build hub 0.4, user 2026-12-21): solid shapes in flat bands of
// colour, `core` where you look straight into it and `edge` round the outside. Solid, so it costs little.
// A particle's alpha is its life left: as it runs out the core closes and the flame turns to its edge colour.

uniform vec3 core : source_color = vec3(1.0, 0.93, 0.62);
uniform vec3 middle : source_color = vec3(1.0, 0.42, 0.04);
uniform vec3 edge : source_color = vec3(0.62, 0.05, 0.02);
uniform float core_glow = 1.7;
varying flat float life;

void vertex() {
	life = COLOR.a;
}

void fragment() {
	// Solid, but thinned out right by the lens so it can't cover the screen (user, 2026-12-03).
	if (fract(52.98 * fract(dot(FRAGCOORD.xy, vec2(0.0671, 0.00584)))) > smoothstep(0.8, 2.5, -VERTEX.z)) {
		discard;
	}
	float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0) - (1.0 - life) * 0.75;
	ALBEDO = facing > 0.78 ? core * core_glow : (facing > 0.35 ? middle : edge);
}
