shader_type spatial;
// One half of a Cleave cut: hides everything on the other side of `plane` (the mesh's own space,
// so it rides along as the half falls). Back faces seen through the cut glow: a cheap cut face.
render_mode cull_disabled;

uniform vec4 plane;  // xyz normal, w offset: kept where dot(xyz, VERTEX) - w has the sign of `side`
uniform float side = 1.0;
uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_tex : source_color, hint_default_white;
uniform bool use_vertex_color = false;
uniform vec4 glow : source_color = vec4(1.0, 0.55, 0.15, 1.0);
uniform float glow_energy = 3.0;

varying vec3 local_pos;

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	if ((dot(plane.xyz, local_pos) - plane.w) * side < 0.0) {
		discard;
	}
	if (FRONT_FACING) {
		vec4 c = albedo * texture(albedo_tex, UV);
		if (use_vertex_color) {
			c *= COLOR;
		}
		ALBEDO = c.rgb;
	} else {
		ALBEDO = glow.rgb * 0.3;
		EMISSION = glow.rgb * glow_energy;
	}
}
