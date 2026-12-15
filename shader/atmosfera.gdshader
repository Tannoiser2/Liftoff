shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_draw_never, fog_disabled, shadows_disabled;
uniform vec3 aria : source_color = vec3(0.3, 0.55, 1.0);
uniform vec3 sole = vec3(0.6, 0.4, 0.7);
varying vec3 nm;
void vertex() { nm = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz; }
void fragment() {
	vec3 n = normalize(nm); vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float k = max(-dot(n, v), 0.0); ALBEDO = aria * pow(k, 2.2) * 4.0 * smoothstep(-0.3, 0.4, dot(n, normalize(sole))); 
}
