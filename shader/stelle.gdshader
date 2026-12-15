shader_type sky;
uniform vec3 dir_sole = vec3(0.6, 0.4, 0.7);
uniform float luce_sole = 1.0;
float h(vec3 p) { return fract(sin(dot(p, vec3(12.99, 78.23, 37.7))) * 43758.5); }
void sky() {
	vec3 d = normalize(EYEDIR); vec3 c = vec3(0.004, 0.006, 0.012);
	for (int k = 0; k < 2; k++) {
		vec3 q = d * (k == 0 ? 90.0 : 190.0); vec3 i = floor(q); float s = h(i + float(k) * 7.0);
		float b = step(k == 0 ? 0.985 : 0.975, s) * smoothstep(0.32, 0.02, length(fract(q) - 0.5));
		c += b * mix(vec3(0.55, 0.68, 1.0), vec3(1.0, 0.86, 0.66), h(i + 3.0)) * (k == 0 ? 0.95 : 0.45);
	}
	float via = exp(-pow(dot(d, normalize(vec3(0.3, 0.85, -0.4))) * 3.6, 2.0)); c += vec3(0.030, 0.034, 0.052) * via;
	float s = max(dot(d, normalize(dir_sole)), 0.0);
	c += (vec3(1.0, 0.95, 0.85) * smoothstep(0.99965, 0.9998, s) + vec3(0.35, 0.28, 0.20) * pow(s, 700.0) + vec3(0.05, 0.045, 0.05) * pow(s, 24.0)) * luce_sole;
	COLOR = c;
}
