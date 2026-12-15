shader_type spatial;
uniform sampler2D piazzale : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D rumore : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float con_mare = 1.0;
varying vec3 m;
void vertex() { m = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = m.xz;
	float a = texture(rumore, p / 340.0).r, b = texture(rumore, p / 37.0).r, g = texture(rumore, p / 2600.0).r;
	float lont = smoothstep(0.6, 5.0, length(fwidth(p)));
	b = mix(b, 0.5, lont);
	vec3 t = mix(vec3(0.17, 0.20, 0.10), vec3(0.34, 0.33, 0.21), clamp(a * 0.9 + (b - 0.5) * 0.5, 0.0, 1.0));
	float costa = 330.0 + (g - 0.5) * 420.0 + (a - 0.5) * 60.0;
	float lag = smoothstep(0.63, 0.65, g + (a - 0.5) * 0.12) * step(260.0, length(p));
	vec2 u = p / 400.0 + 0.5;
	float den = step(max(abs(p.x), abs(p.y)), 199.5) * con_mare;
	vec3 pz = texture(piazzale, u).rgb; pz = pz * pz;
	float sf = smoothstep(150.0, 198.0, max(abs(p.x), abs(p.y)));
	float strada = con_mare * max(step(abs(p.y), 6.0) * step(p.x, 0.0), step(abs(p.x), 9.0) * step(0.0, p.y)) * step(1.0 - den, 1.0);
	vec3 asf = vec3(0.17, 0.165, 0.155) * (0.8 + 0.4 * b);
	t = mix(t, asf, strada * step(length(p), 1500.0));
	t = mix(t, pz, den * (1.0 - sf * (1.0 - strada)));
	float sab = smoothstep(costa - 26.0, costa - 8.0, p.x);
	t = mix(t, vec3(0.50, 0.43, 0.32), sab * con_mare);
	float acqua = max(smoothstep(costa - 1.0, costa + 1.0, p.x), lag * (1.0 - den));
	acqua *= con_mare;
	float sch = smoothstep(0.55, 0.75, texture(rumore, p / 24.0 + TIME * 0.01).r) * smoothstep(costa + 26.0, costa, p.x) * step(costa, p.x);
	vec3 mare = mix(vec3(0.045, 0.10, 0.13), vec3(0.07, 0.15, 0.17), a) + sch * 0.35;
	ALBEDO = mix(t, mare, acqua);
	ROUGHNESS = mix(0.95, 0.32, acqua);
	SPECULAR = mix(0.15, 0.5, acqua);
}
