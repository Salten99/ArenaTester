shader_type spatial;
render_mode unshaded, cull_disabled;
// Quicksand (sand overhaul step 9): a sunken disc of sand with a spiral turning in toward its middle.

uniform vec4 light_col : source_color = vec4(0.88, 0.75, 0.48, 1.0);
uniform vec4 dark_col : source_color = vec4(0.45, 0.34, 0.2, 1.0);
uniform float arms = 3.0;
uniform float turn_speed = 3.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	float swirl = sin(atan(p.y, p.x) * arms + d * 12.0 + TIME * turn_speed) * 0.5 + 0.5;
	ALBEDO = mix(dark_col.rgb, light_col.rgb, swirl * 0.6 + 0.2) * mix(0.55, 1.0, d);  // darker deeper in
	ALPHA = smoothstep(1.0, 0.85, d) * 0.85;
}
