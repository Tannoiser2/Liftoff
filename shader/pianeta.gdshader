shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
uniform sampler2D mappa : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D nuvole : repeat_enable, filter_linear_mipmap;
uniform sampler2D rumore : repeat_enable, filter_linear_mipmap;
uniform float ha_nuvole = 0.0;
uniform vec3 aria : source_color = vec3(0.35, 0.6, 1.0);
uniform float forza_aria = 1.0;
uniform vec3 sole = vec3(0.6, 0.4, 0.7);
uniform float dettaglio = 0.0;
varying vec3 nm;
void vertex() { nm = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz; }
void fragment() {
	vec3 n = normalize(nm); vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec3 c = texture(mappa, UV).rgb;
	if (dettaglio > 0.0) c *= mix(1.0, 0.62 + 0.76 * texture(rumore, UV * vec2(26.0, 13.0)).r * (0.6 + 0.8 * texture(rumore, UV * vec2(90.0, 45.0)).r), dettaglio);
	float l = dot(n, normalize(sole)); float g = smoothstep(-0.12, 0.5, l);
	if (ha_nuvole > 0.5) {
		vec2 w = UV * vec2(2.0, 1.0) + vec2(TIME * 0.0006, 0.0); float r1 = texture(rumore, UV * vec2(22.0, 11.0) + TIME * 0.0012).r, r2 = texture(rumore, UV * vec2(64.0, 32.0)).r;
		float k = smoothstep(0.18, 0.95, texture(nuvole, w).r * 0.75 + (r1 * 0.75 + r2 * 0.45) * 0.62 - 0.16); float om = texture(nuvole, w + vec2(0.004, 0.003)).r;
		c = mix(c * (1.0 - om * 0.45), vec3(0.80, 0.83, 0.86), k * 0.9);
	}
	float f = pow(1.0 - max(dot(n, v), 0.0), 3.0);
	c = c * (0.012 + 0.92 * g) + aria * f * forza_aria * smoothstep(-0.25, 0.4, l) * 0.55;
	ALBEDO = c;
}
