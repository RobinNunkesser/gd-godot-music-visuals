shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, specular_schlick_ggx;

uniform float u_time = 0.0;
uniform float u_low = 0.0;
uniform float u_mid = 0.0;
uniform float u_kick = 0.0;
uniform float u_flash = 0.0;
uniform vec3 u_grid_color : source_color = vec3(0.18, 0.72, 0.98);
uniform vec3 u_pulse_color : source_color = vec3(0.92, 0.28, 0.78);

varying vec3 v_world_pos;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 xz = v_world_pos.xz;
	float dist = length(xz);

	// Moving perspective grid
	vec2 uv = xz * 0.45 + vec2(0.0, u_time * 0.65);
	vec2 grid = abs(fract(uv - 0.5) - 0.5) / fwidth(uv);
	float line = 1.0 - min(min(grid.x, grid.y), 1.0);

	// Radial kick wave
	float wave = sin(dist * 0.85 - u_time * 4.5);
	float wave_mask = smoothstep(0.65, 1.0, wave) * (0.25 + u_kick * 0.95 + u_low * 0.5);

	float fade = exp(-dist * 0.042);
	vec3 col = mix(u_grid_color, u_pulse_color, wave_mask);

	ALBEDO = vec3(0.015, 0.02, 0.045);
	METALLIC = 0.6;
	ROUGHNESS = 0.25;
	EMISSION = col * line * fade * (0.75 + u_mid * 0.9 + u_kick * 1.1 + u_flash * 1.4)
	         + u_pulse_color * wave_mask * fade * 0.22;
}
