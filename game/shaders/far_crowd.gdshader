shader_type spatial;
render_mode cull_disabled;
// Distant soldiers (FarCrowd): one draw for all of a kind. Each vertex is posed here on the GPU
// from `bones` (every clip's bone matrices, one row a frame, 3 texels a bone) and placed from
// `soldiers` (one row a soldier, written by FarCrowd.put).

uniform sampler2D bones : filter_nearest, repeat_disable;
uniform sampler2D soldiers : filter_nearest, repeat_disable;
uniform float now = 0.0;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform vec4 albedo : source_color = vec4(1.0);
uniform bool vertex_colors = false;
uniform bool vertex_srgb = false;
uniform bool flat_color = false;
uniform float rough = 0.9;
uniform float metal = 0.0;
const float FPS = 30.0;
const float FADE = 0.12;

varying vec3 here;
varying flat vec4 tint;
varying flat float blood;

mat4 bone_at(int b, int row) {
	vec4 x = texelFetch(bones, ivec2(b * 3, row), 0);
	vec4 y = texelFetch(bones, ivec2(b * 3 + 1, row), 0);
	vec4 z = texelFetch(bones, ivec2(b * 3 + 2, row), 0);
	return mat4(vec4(x.x, y.x, z.x, 0.0), vec4(x.y, y.y, z.y, 0.0), vec4(x.z, y.z, z.z, 0.0), vec4(x.w, y.w, z.w, 1.0));
}

mat4 pose(vec4 ids, vec4 weights, float row) {
	int r = int(row);
	float f = fract(row);
	mat4 m = mat4(0.0);
	for (int i = 0; i < 4; i++) {
		if (weights[i] > 0.0) {
			m += bone_at(int(ids[i]), r) * (weights[i] * (1.0 - f));
			if (f > 0.0) {
				m += bone_at(int(ids[i]), r + 1) * (weights[i] * f);
			}
		}
	}
	return m;
}

// The row (with fraction) a clip has reached: (first row, length in s, start time, speed; length < 0 loops).
float row_of(vec4 clip, float t) {
	float at = max((t - clip.z) * clip.w, 0.0);
	float len = abs(clip.y);
	at = clip.y < 0.0 ? mod(at, len) : min(at, len);
	return clip.x + at * FPS;
}

void vertex() {
	vec4 from = texelFetch(soldiers, ivec2(0, INSTANCE_ID), 0);
	vec4 to = texelFetch(soldiers, ivec2(1, INSTANCE_ID), 0);
	vec4 step_info = texelFetch(soldiers, ivec2(2, INSTANCE_ID), 0);  // start, length, shown, blood
	if (step_info.z < 0.5) {
		VERTEX = vec3(0.0);  // on its real model: nothing to draw
	} else {
		vec4 clip = texelFetch(soldiers, ivec2(3, INSTANCE_ID), 0);
		tint = texelFetch(soldiers, ivec2(4, INSTANCE_ID), 0);
		vec4 last = texelFetch(soldiers, ivec2(5, INSTANCE_ID), 0);  // the row left behind, when
		blood = step_info.w;
		mat4 m = pose(CUSTOM0, CUSTOM1, row_of(clip, now));
		float fade = (now - last.y) / FADE;
		if (fade < 1.0) {
			m = pose(CUSTOM0, CUSTOM1, last.x) * (1.0 - fade) + m * fade;
		}
		here = VERTEX;
		float k = clamp((now - step_info.x) / step_info.y, 0.0, 1.0);
		float yaw = mix(from.w, to.w, k);
		float c = cos(yaw);
		float s = sin(yaw);
		mat3 turn = mat3(vec3(c, 0.0, -s), vec3(0.0, 1.0, 0.0), vec3(s, 0.0, c));
		VERTEX = turn * (m * vec4(VERTEX, 1.0)).xyz + mix(from.xyz, to.xyz, k);
		NORMAL = normalize(turn * mat3(m) * NORMAL);
	}
}

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

void fragment() {
	vec4 c = albedo * texture(albedo_tex, UV);
	if (vertex_colors) {
		c.rgb *= vertex_srgb ? pow(COLOR.rgb, vec3(2.2)) : COLOR.rgb;
		c.a *= COLOR.a;
	}
	if (c.a < 0.5) {
		discard;
	}
	if (flat_color) {
		ALBEDO = vec3(0.0);
		EMISSION = c.rgb;
		SPECULAR = 0.0;
		AO = 0.0;
	} else {
		float wet = blood > 0.0 ? step(1.0 - blood * 0.85, hash(floor(here * 9.0))) : 0.0;
		ALBEDO = mix(mix(c.rgb, vec3(0.3, 0.01, 0.01), wet * 0.9), tint.rgb, tint.a);
		ROUGHNESS = rough;
		METALLIC = metal;
	}
}
