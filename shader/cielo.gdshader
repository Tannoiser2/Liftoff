shader_type sky;
uniform sampler2D nuvole : repeat_enable, filter_linear_mipmap;
uniform sampler2D luna : source_color, filter_linear_mipmap;
uniform float quota = 0.0;
uniform vec3 dir_luna = vec3(-0.33, 0.30, -0.95);
uniform vec3 dir_sole = vec3(0.9, 0.16, -0.4);
uniform vec3 c_alto = vec3(0.10, 0.17, 0.32);
uniform vec3 c_medio = vec3(0.36, 0.42, 0.55);
uniform vec3 c_basso = vec3(0.80, 0.56, 0.42);
uniform vec3 c_sole = vec3(0.42, 0.22, 0.08);
uniform vec3 c_nube_o = vec3(0.46, 0.42, 0.48);
uniform vec3 c_nube_c = vec3(0.86, 0.62, 0.50);
uniform float notte = 0.0;
uniform float coperto = 0.0;
void sky() {
	vec3 d = normalize(EYEDIR);
	float y = max(d.y, 0.0);
	vec3 alto = mix(c_alto, vec3(0.008, 0.012, 0.03), quota);
	vec3 medio = mix(c_medio, vec3(0.05, 0.10, 0.24), quota);
	vec3 basso = mix(c_basso, vec3(0.42, 0.52, 0.66), quota);
	vec3 c = mix(basso, medio, smoothstep(0.0, mix(0.22, 0.07, quota), y));
	c = mix(c, alto, smoothstep(0.1, mix(0.75, 0.3, quota), y));
	float s = max(dot(d, normalize(dir_sole)), 0.0);
	c += c_sole * pow(s, 6.0) * (1.0 - quota * 0.7) * (1.0 - y);
	vec3 ld = normalize(dir_luna);
	vec3 lx = normalize(cross(vec3(0.0, 1.0, 0.0), ld));
	vec3 ly = cross(ld, lx);
	vec2 lp = vec2(dot(d, lx), dot(d, ly)) / 0.085;
	if (dot(d, ld) > 0.0 && length(lp) < 1.0) {
		vec4 l = textureLod(luna, lp * vec2(0.5, -0.5) + 0.5, 0.0);
		c = mix(c, l.rgb * 0.82 + c * 0.25, l.a * 0.9);
	}
	if (d.y > 0.0) {
		vec2 p = d.xz / (d.y + 0.16);
		float n = textureLod(nuvole, p * 0.13 + TIME * 0.0006, 0.0).r * textureLod(nuvole, p * 0.31 + 0.3, 0.0).r * 1.5;
		n += textureLod(nuvole, vec2(p.x * 0.07, p.y * 0.33) + 0.6, 0.0).r * 0.4;
		vec3 cn = mix(c_nube_o, c_nube_c, clamp(0.35 + s, 0.0, 1.0));
		c = mix(c, cn, clamp(n + coperto, 0.0, 0.62 + coperto * 0.3) * smoothstep(0.02, 0.2, d.y) * (1.0 - quota));
		vec3 cella = d * 120.0; float st = fract(sin(dot(floor(cella), vec3(12.99, 78.23, 37.7))) * 43758.5);
		c += vec3(step(0.992, st)) * smoothstep(0.22, 0.05, length(fract(cella) - 0.5)) * 0.7 * smoothstep(0.35, 0.9, quota + y * 0.25 + notte);
	} else {
		c = mix(basso, mix(vec3(0.16, 0.22, 0.28), vec3(0.02, 0.03, 0.05), notte), smoothstep(0.0, 0.25, -d.y));
	}
	COLOR = c;
}
