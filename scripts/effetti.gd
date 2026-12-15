class_name Effetti
extends Node3D
# Fumo, fuoco, acqua, detriti. Tutto CPUParticles3D: regge anche nel browser e su iPad.

var mats: Array[ShaderMaterial] = []
var em := {}
var luce: OmniLight3D
var detriti: Array = []
var _mesh_quad: QuadMesh

func _ready() -> void:
	_mesh_quad = QuadMesh.new(); _mesh_quad.size = Vector2(2, 2)
	luce = OmniLight3D.new(); luce.light_color = Color(1.0, 0.55, 0.25); luce.omni_range = 90; luce.light_energy = 0; add_child(luce)
	# nome, n, vita, dim(min,max), curva crescita, gradiente, tipo
	_crea("suolo", 300, 9.0, 5.0, 9.0, [0.45, 2.1], _gr([[0, Color(0.95, 0.9, 0.85, 0)], [0.06, Color(1, 0.96, 0.92, 0.85)], [0.55, Color(0.95, 0.94, 0.95, 0.6)], [1, Color(0.9, 0.9, 0.95, 0)]]))
	_crea("scia", 190, 5.0, 1.3, 2.4, [0.5, 4.2], _gr([[0, Color(1, 0.9, 0.8, 0)], [0.04, Color(1, 0.95, 0.9, 0.8)], [0.5, Color(0.95, 0.95, 0.97, 0.42)], [1, Color(0.9, 0.9, 0.95, 0)]]))
	_crea("vapore", 70, 3.2, 0.6, 1.2, [0.4, 2.6], _gr([[0, Color(1, 1, 1, 0)], [0.12, Color(1, 1, 1, 0.38)], [1, Color(1, 1, 1, 0)]]))
	_crea("nero", 150, 8.0, 2.0, 4.0, [0.4, 3.0], _gr([[0, Color(0.3, 0.2, 0.16, 0)], [0.08, Color(0.22, 0.19, 0.18, 0.85)], [0.6, Color(0.26, 0.25, 0.26, 0.55)], [1, Color(0.35, 0.35, 0.38, 0)]]))
	_crea("fuoco", 110, 1.1, 1.2, 2.6, [0.7, 0.9], _gr([[0, Color(1, 0.75, 0.35, 0)], [0.12, Color(0.8, 0.38, 0.1, 0.5)], [0.6, Color(0.55, 0.14, 0.03, 0.4)], [1, Color(0.3, 0.05, 0, 0)]]), true)
	_crea("palla", 130, 6.0, 3.5, 7.5, [0.35, 1.8], _gr([[0, Color(1, 1, 1, 1)], [0.08, Color(0.88, 1, 1, 1)], [0.2, Color(0.60, 1, 1, 0.95)], [0.36, Color(0.24, 1, 1, 0.85)], [0.75, Color(0.1, 1, 1, 0.55)], [1, Color(0.05, 1, 1, 0)]]))
	_crea("bagliore", 46, 1.3, 4.0, 8.0, [0.5, 1.5], _gr([[0, Color(0.8, 0.45, 0.18, 0.45)], [0.4, Color(0.6, 0.18, 0.05, 0.3)], [1, Color(0.2, 0.04, 0, 0)]]), true)
	_crea("faville", 130, 2.6, 0.16, 0.42, [1, 0.3], _gr([[0, Color(1, 0.85, 0.55, 1)], [0.6, Color(1, 0.45, 0.1, 1)], [1, Color(0.5, 0.1, 0, 0)]]), true)
	for k in 2:
		_crea("acqua%d" % k, 110, 1.9, 0.35, 0.7, [0.5, 3.4], _gr([[0, Color(0.9, 0.97, 1, 0.75)], [0.6, Color(0.9, 0.95, 1, 0.5)], [1, Color(0.95, 0.97, 1, 0)]]))
	(em.palla.material_override as ShaderMaterial).set_shader_parameter("rovente", 1.0)
	var p: CPUParticles3D = em.suolo
	p.direction = Vector3(1, 0.0, 0); p.spread = 180; p.flatness = 0.93; p.initial_velocity_min = 6; p.initial_velocity_max = 38; p.damping_min = 5; p.damping_max = 9; p.gravity = Vector3(0.6, 1.1, 0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = 3.5
	p = em.scia; p.direction = Vector3.DOWN; p.spread = 9; p.initial_velocity_min = 10; p.initial_velocity_max = 18; p.damping_min = 6; p.damping_max = 9; p.gravity = Vector3(0.8, 0.2, 0); p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = 0.8
	p = em.vapore; p.direction = Vector3(0, -0.3, 1); p.spread = 60; p.initial_velocity_min = 1.5; p.initial_velocity_max = 4; p.gravity = Vector3(0.9, -0.7, 0); p.damping_min = 1; p.damping_max = 2; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p = em.nero; p.direction = Vector3.UP; p.spread = 14; p.initial_velocity_min = 6; p.initial_velocity_max = 11; p.gravity = Vector3(1.6, 0.8, 0); p.damping_min = 0.4; p.damping_max = 0.8; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = 2.6
	p = em.fuoco; p.direction = Vector3.UP; p.spread = 16; p.initial_velocity_min = 4; p.initial_velocity_max = 9; p.gravity = Vector3(0.8, 4, 0); p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = 2.4
	for n in ["palla", "bagliore", "faville"]:
		p = em[n]; p.one_shot = true; p.explosiveness = 0.93; p.direction = Vector3.UP; p.spread = 180; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	for k in 2:
		p = em["acqua%d" % k]; p.spread = 2.5; p.initial_velocity_min = 25; p.initial_velocity_max = 28; p.gravity = Vector3(0, -12, 0)
	spegni()

func _gr(v: Array) -> Gradient:
	var g := Gradient.new(); var o := PackedFloat32Array(); var c := PackedColorArray()
	for q in v: o.append(q[0]); c.append(q[1])
	g.offsets = o; g.colors = c
	return g

func _crea(nome: String, n: int, vita: float, d0: float, d1: float, cresce: Array, g: Gradient, additivo := false) -> void:
	var p := CPUParticles3D.new()
	p.emitting = false; p.amount = n; p.lifetime = vita; p.scale_amount_min = d0; p.scale_amount_max = d1
	var c := Curve.new(); c.max_value = 5.0; c.add_point(Vector2(0, cresce[0])); c.add_point(Vector2(0.35, lerpf(cresce[0], cresce[1], 0.62))); c.add_point(Vector2(1, cresce[1]))
	p.scale_amount_curve = c; p.color_ramp = g; p.local_coords = false; p.randomness = 0.3
	p.draw_order = CPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	var m := ShaderMaterial.new()
	m.shader = load("res://shader/vampa.gdshader" if additivo else "res://shader/sbuffo.gdshader")
	m.set_shader_parameter("atlante", load("res://tex/sbuffi.png"))
	if not additivo:
		mats.append(m); m.set_shader_parameter("chiaro", 0.0 if nome in ["nero", "palla"] else 1.0)
	p.mesh = _mesh_quad; p.material_override = m
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-400, -400, -400), Vector3(800, 800, 800))
	p.custom_aabb = p.visibility_aabb if "custom_aabb" in p else p.visibility_aabb
	add_child(p); em[nome] = p

func spegni() -> void:
	for k in em:
		if em[k].emitting: em[k].restart()
		em[k].emitting = false; em[k].speed_scale = 1.0
	for d in detriti: d.n.queue_free()
	detriti.clear(); luce.light_energy = 0.0
	bagliore_fumo(Vector3.ZERO, 0.0)

func vai(nome: String, si := true) -> void:
	em[nome].emitting = si

func bagliore_fumo(p: Vector3, f: float) -> void:
	for m in mats:
		m.set_shader_parameter("fuoco_pos", p); m.set_shader_parameter("fuoco", f)

## nel vuoto lo scoppio si apre in tutte le direzioni e si spegne subito
var nel_vuoto := false
func vuoto() -> void:
	nel_vuoto = true; em.palla.amount = 40; em.palla.lifetime = 1.5; em.bagliore.lifetime = 1.8; em.faville.scale_amount_max = 0.22; em.faville.lifetime = 3.5

func scoppio(pos: Vector3, mezza: Vector3, vel := 18.0, deriva := Vector3.ZERO) -> void:
	for n in ["palla", "bagliore", "faville"]:
		var p: CPUParticles3D = em[n]
		p.global_position = pos; p.emission_box_extents = mezza
		var f := 1.0 if n == "palla" else (0.8 if n == "bagliore" else 2.1)
		p.initial_velocity_min = vel * 0.25 * f; p.initial_velocity_max = vel * f
		p.damping_min = 0.0 if n == "faville" else vel * 0.30; p.damping_max = 0.0 if n == "faville" else vel * 0.42
		p.gravity = Vector3(0, -9.8, 0) if n == "faville" else Vector3(1.2, 4.0, 0)
		if deriva != Vector3.ZERO:
			p.direction = deriva.normalized(); p.spread = 75
		else:
			p.direction = Vector3.UP; p.spread = 120
		if nel_vuoto: p.gravity = Vector3.ZERO; p.spread = 180; p.damping_min = 0.5; p.damping_max = 1.5
		p.restart(); p.emitting = true

func frantuma(rz: Razzo, vel: Vector3, forza: float, seme := 5) -> void:
	# lamiere curve ritagliate dalla fusoliera, con moto balistico
	var rng := RandomNumberGenerator.new(); rng.seed = seme
	for i in rz.stadi.size():
		var h: float = Razzo.STADI[rz.tipo][i][0]; var r: float = Razzo.STADI[rz.tipo][i][1]
		for k in 14:
			var a := rng.randf() * TAU; var y0 := rng.randf() * h * 0.8; var l := rng.randf_range(1.5, 5.0); var ap := rng.randf_range(0.5, 1.7)
			var n := Utile.pezzo(self, Utile.tornio([Vector2(r, -l / 2), Vector2(r * 0.97, 0), Vector2(r, l / 2)], 7, a, a + ap, true), rz.mat_fus[i] if k % 3 else Utile.mat(Color(0.10, 0.09, 0.09), 0.9))
			var d := Vector3(cos(a + ap / 2), rng.randf_range(-0.1, 1.0), sin(a + ap / 2))
			n.global_transform = rz.stadi[i].global_transform * Transform3D(Basis(), Vector3(0, y0, 0))
			detriti.append({"n": n, "v": vel + (rz.global_basis * d) * forza * rng.randf_range(0.35, 1.2), "w": Vector3(rng.randf_range(-4, 4), rng.randf_range(-3, 3), rng.randf_range(-4, 4))})

func anima(dt: float) -> void:
	for d in detriti:
		var n: Node3D = d.n
		if n.position.y > 0.4 or d.v.y > 0.0:
			d.v.y -= 9.8 * dt; d.v *= 1.0 - 0.12 * dt
			n.position += d.v * dt
			n.rotation += d.w * dt
		else:
			n.position.y = 0.4
