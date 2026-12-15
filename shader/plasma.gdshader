shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
uniform sampler2D rumore : repeat_enable, filter_linear_mipmap;
uniform float ora = 0.0; uniform float forza = 1.0;
uniform vec3 caldo : source_color = vec3(1.0, 0.66, 0.36);
uniform vec3 freddo : source_color = vec3(0.95, 0.28, 0.1);
void fragment() {
	float a = 1.0 - UV.y;      // 0 allo scudo, 1 in coda
	float n = texture(rumore, vec2(UV.x * 3.0, a * 1.1 - ora * 1.7)).r * 0.65 + texture(rumore, vec2(UV.x * 7.0, a * 2.6 - ora * 3.1)).r * 0.5;
	float b = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float k = pow(1.0 - a, 1.5) * smoothstep(0.0, 0.5, n + 0.25 - a * 0.65) * smoothstep(0.0, 0.55, b);
	ALBEDO = mix(freddo, caldo, clamp(1.0 - a * 2.2, 0.0, 1.0)) * k * forza * 0.62;
}
