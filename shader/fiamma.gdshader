shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D rumore : repeat_enable, filter_linear_mipmap;
uniform float forza = 1.0;
uniform vec3 caldo : source_color = vec3(1.0, 0.82, 0.5);
uniform vec3 freddo : source_color = vec3(1.0, 0.34, 0.08);
uniform float ora = 0.0;
void fragment() {
	float v = UV.y; // 0 = ugello, 1 = coda
	float n = texture(rumore, vec2(UV.x * 2.0, v * 0.7 - ora * 2.6)).r;
	float m = texture(rumore, vec2(UV.x * 3.0 + 0.4, v * 1.6 - ora * 4.1)).r;
	float bordo = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 1.3);
	float a = bordo * smoothstep(1.0, 0.15, v + (n - 0.5) * 0.7) * (0.55 + 0.6 * m);
	ALBEDO = mix(caldo, freddo, smoothstep(0.0, 0.55, v)) * a * forza * 0.9;
}
