shader_type sky;

uniform float u_time = 0.0;
uniform float u_rms = 0.0;
uniform float u_mid = 0.0;
uniform float u_high = 0.0;
uniform float u_kick = 0.0;
uniform float u_flash = 0.0;
uniform vec3 u_color_a : source_color = vec3(0.03, 0.05, 0.14);
uniform vec3 u_color_b : source_color = vec3(0.28, 0.10, 0.48);
uniform vec3 u_accent : source_color = vec3(0.20, 0.78, 0.95);

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise3(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash31(i + vec3(0,0,0)), hash31(i + vec3(1,0,0)), f.x),
		    mix(hash31(i + vec3(0,1,0)), hash31(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash31(i + vec3(0,0,1)), hash31(i + vec3(1,0,1)), f.x),
		    mix(hash31(i + vec3(0,1,1)), hash31(i + vec3(1,1,1)), f.x), f.y),
		f.z
	);
}

float fbm(vec3 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise3(p);
		p = p * 2.03 + vec3(0.17, 0.31, 0.11);
		a *= 0.5;
	}
	return v;
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float horizon = exp(-abs(dir.y) * 5.5);

	// Slow cosmic drift
	vec3 p = dir * 2.6 + vec3(u_time * 0.03, u_time * 0.015, -u_time * 0.02);
	float neb = fbm(p);
	float neb2 = fbm(p * 1.8 + vec3(neb * 1.2));

	vec3 col = mix(u_color_a, u_color_b, smoothstep(0.28, 0.82, neb));
	col += u_accent * pow(smoothstep(0.50, 0.94, neb2), 2.0) * (0.22 + u_mid * 0.45);
	col += u_accent * horizon * (0.18 + u_kick * 0.25 + u_rms * 0.20);

	// Crisp starfield
	vec3 star_cell = floor(dir * 190.0);
	float star_rnd = hash31(star_cell);
	if (star_rnd > 0.992) {
		float twinkle = 0.5 + 0.5 * sin(u_time * 3.5 + star_rnd * 120.0);
		float star = smoothstep(0.992, 1.0, star_rnd) * (0.4 + 0.6 * twinkle) * (0.7 + u_high * 1.4);
		col += vec3(0.85, 0.92, 1.0) * star * 1.8;
	}

	col += u_accent * u_flash * 0.45;
	COLOR = col;
}
