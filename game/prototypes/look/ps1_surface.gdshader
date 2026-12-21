shader_type spatial;
render_mode vertex_lighting, specular_disabled;
// Look B (realistic PS1 era): the model's own colours, muted, with a photo texture laid over them,
// light worked out per corner, and corners that snap to a coarse grid like the PS1's did.

uniform sampler2D photo : source_color, filter_nearest_mipmap, repeat_enable;
uniform float photo_size = 2.0;  // m one picture covers
uniform float photo_mean = 0.3;  // the picture's average brightness, divided out so it only shades
uniform float strength : hint_range(0.0, 1.0) = 0.9;
uniform float saturation : hint_range(0.0, 1.5) = 0.6;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec2 snap = vec2(320.0, 240.0);  // grid the corners snap to
uniform bool in_world = false;  // ground: the picture stays put in the world

varying vec3 at;
varying vec3 facing;

void vertex() {
	at = in_world ? (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz : VERTEX;
	facing = abs(NORMAL);
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	clip.xy = round(clip.xy / clip.w * snap) / snap * clip.w;
	POSITION = clip;
}

float shade(vec2 uv) {
	return dot(texture(photo, uv / photo_size).rgb, vec3(0.3, 0.6, 0.1)) / photo_mean;
}

void fragment() {
	vec3 w = facing / (facing.x + facing.y + facing.z);
	float s = shade(at.zy * vec2(1, -1)) * w.x + shade(at.xz) * w.y + shade(at.xy * vec2(1, -1)) * w.z;
	vec3 c = COLOR.rgb * tint;
	c = mix(vec3(dot(c, vec3(0.3, 0.6, 0.1))), c, saturation);
	ALBEDO = c * mix(1.0, s, strength);
	ROUGHNESS = 1.0;
}
