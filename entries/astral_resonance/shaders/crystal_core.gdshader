shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, specular_schlick_ggx;

uniform float u_time = 0.0;
uniform float u_low = 0.0;
uniform float u_mid = 0.0;
uniform float u_high = 0.0;
uniform float u_kick = 0.0;
uniform float u_flash = 0.0;
uniform vec3 u_base_color : source_color = vec3(0.10, 0.35, 0.85);
uniform vec3 u_rim_color : source_color = vec3(0.85, 0.25, 0.95);

varying float v_disp;

void vertex() {
	vec3 n = normalize(NORMAL);
	float w1 = sin(VERTEX.x * 3.2 + u_time * 2.4) * cos(VERTEX.y * 3.5 - u_time * 1.9);
	float w2 = sin(VERTEX.z * 5.0 + u_time * 3.8);
	float disp = (w1 * 0.6 + w2 * 0.4) * (0.08 + u_low * 0.28 + u_kick * 0.32);
	v_disp = disp;
	VERTEX += n * disp;
}

void fragment() {
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.8);
	vec3 iri = mix(u_base_color, u_rim_color, fresnel + 0.35 * sin(v_disp * 12.0 + u_time));
	ALBEDO = iri * 0.35;
	METALLIC = 0.85;
	ROUGHNESS = 0.14;
	float pulse = 0.65 + u_mid * 1.2 + u_kick * 1.6 + u_flash * 2.0;
	EMISSION = iri * (fresnel * 2.4 + 0.35 + max(v_disp, 0.0) * 2.5) * pulse;
}
