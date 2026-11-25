shader_type spatial;
// The avatar's placeholder armor (user, 2026-11-24): blackened iron, heated at the rims as if it
// sits on lava. The rim is where the surface turns away from the camera (fresnel).

uniform vec4 iron : source_color = vec4(0.07, 0.065, 0.06, 1.0);
uniform vec4 heat : source_color = vec4(1.0, 0.35, 0.05, 1.0);
uniform float heat_strength = 3.0;
uniform float rim_power = 3.0;

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	ALBEDO = iron.rgb;
	METALLIC = 0.85;
	ROUGHNESS = 0.45;
	EMISSION = heat.rgb * rim * heat_strength;
}
