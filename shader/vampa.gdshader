shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D atlante : source_color, filter_linear_mipmap;
void vertex() {
	vec3 s = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), 1.0);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s.x, INV_VIEW_MATRIX[1] * s.y, INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	int q = INSTANCE_ID % 4;
	UV = UV * 0.5 + vec2(float(q % 2), float(q / 2)) * 0.5;
}
void fragment() {
	vec4 t = texture(atlante, UV);
	ALBEDO = COLOR.rgb * (0.35 + t.r) * t.a * COLOR.a;
}
