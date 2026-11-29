shader_type spatial;
render_mode blend_mix, cull_back, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.152941, 0.701961, 0.690196, 1.0);
uniform vec4 deep_color : source_color = vec4(0.054902, 0.435294, 0.478431, 1.0);
uniform sampler2D normal_noise : hint_normal;
uniform float uv_scale = 4.0;
uniform float normal_strength = 0.6;
uniform vec2 flow_a = vec2(0.03, 0.01);
uniform vec2 flow_b = vec2(-0.02, 0.025);
uniform float roughness_value = 0.08;
uniform float alpha_value = 0.85;
uniform float fresnel_power = 3.0;

void fragment() {
	vec2 uv = UV * uv_scale;
	vec3 n1 = texture(normal_noise, uv + TIME * flow_a).rgb;
	vec3 n2 = texture(normal_noise, uv * 0.7 + TIME * flow_b).rgb;
	NORMAL_MAP = mix(n1, n2, 0.5);
	NORMAL_MAP_DEPTH = normal_strength;
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), fresnel_power);
	ALBEDO = mix(deep_color.rgb, shallow_color.rgb, fres);
	ROUGHNESS = roughness_value;
	METALLIC = 0.0;
	ALPHA = alpha_value;
}