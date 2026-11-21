// The Ice Snake's skin (user, 2026-11-21): overlapping steel-blue scales with frosted edges,
// a paler belly underneath, an icy rim glow and a faint inner shimmer. Works on any mesh with UVs.
shader_type spatial;

uniform vec3 back_color : source_color = vec3(0.42, 0.62, 0.78);
uniform vec3 edge_color : source_color = vec3(0.88, 0.96, 1.0);  // frost on each scale's rim
uniform vec3 gap_color : source_color = vec3(0.12, 0.22, 0.34);  // the dark seams between scales
uniform vec3 belly_color : source_color = vec3(0.86, 0.93, 0.98);
uniform vec3 glow_color : source_color = vec3(0.45, 0.85, 1.0);
uniform vec2 scale_count = vec2(10.0, 14.0);  // scales around the body, scales along it
uniform float rim_power : hint_range(0.5, 8.0) = 3.0;
uniform float glow_strength : hint_range(0.0, 3.0) = 0.6;
uniform float shimmer_speed : hint_range(0.0, 5.0) = 1.2;

varying float belly;

void vertex() {
	belly = smoothstep(-0.2, -0.6, NORMAL.y);  // faces pointing down in the model are belly
}

void fragment() {
	vec2 g = UV * scale_count;
	g.x += mod(floor(g.y), 2.0) * 0.5;  // every other row shifts half a scale: they interlock
	vec2 cell = fract(g) - vec2(0.5, 0.0);
	// A rounded scale shape: wide at its free tip (y=1), tucked under the row before at y=0.
	float d = length(vec2(cell.x * 1.3, (1.0 - cell.y) * 0.9));
	float scale_mask = 1.0 - smoothstep(0.55, 0.62, d);
	float rim = smoothstep(0.35, 0.58, d) * scale_mask;  // frost builds up toward the edge
	float shade = mix(0.65, 1.0, cell.y);  // each scale is darker where it tucks under

	vec3 scales = mix(back_color * shade, edge_color, rim * 0.7);
	scales = mix(gap_color, scales, scale_mask);
	vec3 col = mix(scales, belly_color * mix(0.85, 1.0, fract(g.y)), belly);

	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	float shimmer = 0.5 + 0.5 * sin(TIME * shimmer_speed + floor(g.x) * 1.7 + floor(g.y) * 2.3);

	ALBEDO = col;
	METALLIC = 0.2;
	ROUGHNESS = mix(0.15, 0.45, rim);  // glossy ice, frosted edges
	SPECULAR = 0.8;
	EMISSION = glow_color * (fres * glow_strength + rim * shimmer * 0.15 * glow_strength);
}
