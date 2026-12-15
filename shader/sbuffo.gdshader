shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D atlante : source_color, filter_linear_mipmap;
uniform vec3 luce = vec3(0.86, 0.80, 0.76);
uniform vec3 ombra = vec3(0.26, 0.29, 0.38);
uniform vec3 fuoco_pos = vec3(0.0);
uniform float fuoco = 0.0;
uniform float suolo = 0.0;
uniform float rovente = 0.0;
uniform float chiaro = 0.0; // fumo bianco: colore fisso, dal grado si prende solo la trasparenza
varying float quota;
varying vec3 mondo;
void vertex() {
	float id = float(INSTANCE_ID);
	float g = (fract(id * 0.618) - 0.5) * 0.9;
	vec3 s = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), 1.0);
	mat2 r = mat2(vec2(cos(g), sin(g)), vec2(-sin(g), cos(g)));
	VERTEX.xy = r * VERTEX.xy;
	vec3 c = MODEL_MATRIX[3].xyz;
	mondo = c + INV_VIEW_MATRIX[0].xyz * VERTEX.x * s.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y * s.y;
	quota = mondo.y - suolo;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s.x, INV_VIEW_MATRIX[1] * s.y, INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	int q = INSTANCE_ID % 4;
	UV = UV * 0.5 + vec2(float(q % 2), float(q / 2)) * 0.5;
}
void fragment() {
	vec4 t = texture(atlante, UV);
	vec3 c = mix(ombra, luce, smoothstep(0.1, 0.85, t.r)) * mix(COLOR.rgb, vec3(0.97, 0.96, 0.96), chiaro);
	if (rovente > 0.5) {
		// palla di fuoco: il cuore luminoso sta nelle gobbe, le pieghe sono gia' fuliggine
		float k = clamp(COLOR.r, 0.0, 1.0);
		float q = clamp((t.r * 1.25 - 0.16) * k + (k - 0.75) * 0.3, 0.0, 1.0);
		vec3 f = mix(vec3(0.07, 0.055, 0.055), vec3(0.50, 0.12, 0.03), smoothstep(0.20, 0.50, q));
		f = mix(f, vec3(0.98, 0.50, 0.13), smoothstep(0.42, 0.72, q));
		c = mix(f, vec3(1.0, 0.82, 0.46), smoothstep(0.66, 0.95, q)) + vec3(0.10) * t.r * (1.0 - k);
	}
	vec3 d = mondo - fuoco_pos;
	c += vec3(1.0, 0.42, 0.12) * fuoco * t.r / (1.0 + dot(d, d) * 0.004);
	ALBEDO = min(c, vec3(0.95));
	ALPHA = t.a * COLOR.a * smoothstep(0.0, 2.5, quota);
}
