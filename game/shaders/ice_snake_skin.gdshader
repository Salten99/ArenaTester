// The Ice Snake's skin (user, 2026-11-21, from their reference pattern): pointed shield scales in
// overlapping rows, a diamond pattern of white scales on light blue ones, each scale bevelled,
// a paler belly, an icy rim glow and a faint shimmer. Works on any mesh with UVs
// (U around the body, V along it, head at V = 0).
shader_type spatial;
render_mode cull_disabled;  // the code-built body tube is seen from either side

uniform vec3 dark_color : source_color = vec3(0.42, 0.64, 0.86);   // the light blue scales
uniform vec3 light_color : source_color = vec3(0.97, 0.99, 1.0);  // the diamonds' edge scales
uniform vec3 core_color : source_color = vec3(0.82, 0.92, 0.99);   // the diamonds' darker middle
uniform vec3 bevel_color : source_color = vec3(1.0, 1.0, 1.0);   // frost on each scale's edge
uniform vec3 belly_color : source_color = vec3(0.86, 0.93, 0.98);
uniform vec3 glow_color : source_color = vec3(0.45, 0.85, 1.0);
uniform vec2 scale_count = vec2(16.0, 22.0);  // scales around the body, rows along it
uniform float diamond_size : hint_range(2.0, 12.0, 1.0) = 4.0;  // scales from a diamond's middle to its tip
uniform float rim_power : hint_range(0.5, 8.0) = 3.0;
uniform float glow_strength : hint_range(0.0, 3.0) = 0.6;
uniform bool projected = false;  // lay the scales on by shape, not UVs (the head model)
uniform float shimmer_speed : hint_range(0.0, 5.0) = 1.2;

varying float belly;

void vertex() {
	belly = smoothstep(-0.2, -0.6, NORMAL.y);  // faces pointing down in the model are belly
	if (projected) {  // round the model's long axis (Z), along it
		UV = vec2(atan(VERTEX.x, VERTEX.y) / TAU + 0.5, VERTEX.z * 0.12);
	}
}

// How far `q` (x across a scale, y from its base 0 to its point 1.5) is from the scale's middle: 1 at its edge.
float shield(vec2 q) {
	float w = 0.5 * (q.y < 0.8 ? 1.0 : max(1.5 - q.y, 0.0) / 0.7);  // straight sides, then a point
	return q.y < 0.0 || q.y > 1.5 ? 2.0 : abs(q.x) / max(w, 0.001);
}

void fragment() {
	vec2 g = UV * scale_count;
	// Each scale is 1.5 rows long, so its point lies over the next row: try the row in front first.
	float row = floor(g.y) - 1.0;
	vec2 q = vec2(fract(g.x + mod(row, 2.0) * 0.5) - 0.5, g.y - row);
	float d = shield(q);
	if (d > 1.0) {
		row += 1.0;
		q = vec2(fract(g.x + mod(row, 2.0) * 0.5) - 0.5, g.y - row);
		d = shield(q);
	}
	float column = floor(g.x + mod(row, 2.0) * 0.5);

	// Diamonds: a checkerboard along the two diagonals of the scale grid.
	vec2 diag = vec2(column + row * 0.5, column - row * 0.5) / diamond_size;
	bool light = mod(floor(diag.x) + floor(diag.y), 2.0) < 1.0;
	float from_middle = max(abs(fract(diag.x) - 0.5), abs(fract(diag.y) - 0.5)) * 2.0;  // 0 middle, 1 edge
	vec3 base = light ? mix(core_color, light_color, from_middle) : dark_color;

	float bevel = smoothstep(0.7, 0.95, d) * (q.x < 0.0 ? 1.0 : 0.35);  // lit from the left like the reference
	float shade = mix(0.78, 1.05, clamp(q.y / 1.5, 0.0, 1.0));
	vec3 col = mix(base * shade, bevel_color, bevel * (light ? 0.8 : 0.6));
	col = mix(col * 0.5, col, 1.0 - smoothstep(0.95, 1.0, d));  // the dark seam round each scale
	col = mix(col, belly_color * mix(0.85, 1.0, fract(g.y)), belly);

	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	float shimmer = 0.5 + 0.5 * sin(TIME * shimmer_speed + column * 1.7 + row * 2.3);

	ALBEDO = col;
	METALLIC = 0.2;
	ROUGHNESS = mix(0.15, 0.4, bevel);  // glossy ice, frosted edges
	SPECULAR = 0.8;
	EMISSION = glow_color * (fres * glow_strength + bevel * shimmer * 0.15 * glow_strength);
}
