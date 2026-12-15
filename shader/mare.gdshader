shader_type spatial;
uniform sampler2D rumore : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float onda = 1.0;
varying vec3 m;
void vertex() { m = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; VERTEX.y += onda * (sin(m.x * 0.11 + TIME * 1.1) * 0.35 + sin(m.z * 0.17 + m.x * 0.05 + TIME * 1.4) * 0.28) * smoothstep(900.0, 60.0, length(m.xz)); }
void fragment() {
	vec2 p = m.xz; float l = smoothstep(0.4, 3.0, length(fwidth(p)));
	float a = texture(rumore, p / 23.0 + TIME * vec2(0.012, 0.018)).r, b = texture(rumore, p / 9.0 - TIME * vec2(0.03, 0.012)).r, g = texture(rumore, p / 310.0).r;
	float e = 0.6; vec2 d = vec2(texture(rumore, (p + vec2(e, 0.0)) / 15.0 + TIME * 0.02).r - texture(rumore, (p - vec2(e, 0.0)) / 15.0 + TIME * 0.02).r, texture(rumore, (p + vec2(0.0, e)) / 15.0 + TIME * 0.02).r - texture(rumore, (p - vec2(0.0, e)) / 15.0 + TIME * 0.02).r) * mix(1.5, 0.25, l);
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(-d.x, 1.0, -d.y)), 0.0)).xyz);
	vec3 c = mix(vec3(0.02, 0.075, 0.11), vec3(0.05, 0.15, 0.18), g * 0.6 + a * 0.4); c += smoothstep(0.74, 0.92, a * 0.6 + b * 0.5) * 0.28 * (1.0 - l);
	ALBEDO = c; ROUGHNESS = 0.3; SPECULAR = 0.28;
}
