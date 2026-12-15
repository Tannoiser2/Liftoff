class_name Rampa
extends Node3D
# Complesso di lancio: tavola, deflettore, torre di servizio, serbatoi, bunker, mezzi antincendio.

const PIANO := 6.2            # quota su cui poggia il razzo
var torre: Node3D
var spoglia := false            # nello spazioporto bastano tavola, torre e serbatoi
var bracci: Array[Node3D] = []
var mezzi: Array[Node3D] = []
var partenze := [Vector3(-96, 0, 2), Vector3(-104, 0, -3)]
var arrivi := [Vector3(-25, 0, 13), Vector3(-27, 0, -13)]
var lampade: Array[MeshInstance3D] = []
const COL := {"usa": Color(0.46, 0.15, 0.09), "urss": Color(0.33, 0.39, 0.33), "europa": Color(0.36, 0.43, 0.50), "asia": Color(0.60, 0.46, 0.20)}

func _ready() -> void:
	var cem := Utile.mat(Color(0.47, 0.46, 0.43), 0.95)
	var scuro := Utile.mat(Color(0.17, 0.17, 0.18), 0.8, 0.2)
	var bianco := Utile.mat(Color(0.56, 0.56, 0.53), 0.6)
	var giallo := Utile.mat(Color(0.70, 0.52, 0.13), 0.7)
	# tavola con foro
	for d in [Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
		Utile.scatola(self, Vector3(5.5, 1.5, 18), d * 6.25 + Vector3(0, 5.2, 0), cem)
		Utile.scatola(self, Vector3(1.4, 4.5, 16), d * 7.8 + Vector3(0, 2.25, 0), cem)
		Utile.scatola(self, Vector3(0.12, 1.1, 18), d * 9.0 + Vector3(0, 6.4, 0), giallo).visible = false
		var sb := Utile.scatola(self, Vector3(7, 0.6, 13), d * 11.6 + Vector3(0, 2.6, 0), cem)
		sb.rotation.z = -d.x * 0.72
	for d in [Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		Utile.scatola(self, Vector3(7, 1.5, 5.5), d * 6.25 + Vector3(0, 5.2, 0), cem)
	# deflettore
	for s in [1.0, -1.0]:
		var p := Utile.scatola(self, Vector3(12, 0.5, 8), Vector3(0, 1.9, s * 3.0), scuro)
		p.rotation.x = s * 0.62
	# ringhiere
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [1.0, -1.0]:
		for y in [6.5, 7.0]:
			Utile.trave(st, Vector3(-9, y, 8.9 * s), Vector3(9, y, 8.9 * s), 0.07)
			Utile.trave(st, Vector3(9 * s, y, -8.9), Vector3(9 * s, y, 8.9), 0.07)
		for k in 10:
			Utile.trave(st, Vector3(-9 + k * 2, 5.9, 8.9 * s), Vector3(-9 + k * 2, 7.0, 8.9 * s), 0.07)
			Utile.trave(st, Vector3(9 * s, 5.9, -9 + k * 2), Vector3(9 * s, 7.0, -9 + k * 2), 0.07)
	Utile.pezzo(self, st.commit(), giallo)
	# serbatoi sferici e tubazioni
	for q in [[Vector3(-46, 5.5, -48), 4.6], [Vector3(-33, 5.0, -56), 4.0], [Vector3(50, 5.2, -46), 4.2]]:
		var sf := SphereMesh.new(); sf.radius = q[1]; sf.height = q[1] * 2.0
		Utile.pezzo(self, sf, bianco, q[0])
		var sg := SurfaceTool.new(); sg.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in 6:
			var a := TAU * k / 6.0
			Utile.trave(sg, q[0] + Vector3(cos(a) * q[1] * 0.95, 0, sin(a) * q[1] * 0.95), Vector3(q[0].x + cos(a) * q[1], 0, q[0].z + sin(a) * q[1]), 0.3)
		Utile.trave(sg, Vector3(q[0].x, 0.7, q[0].z), Vector3(signf(q[0].x) * 9, 0.7, -9), 0.4)
		Utile.pezzo(self, sg.commit(), bianco)
	if spoglia: torre = Node3D.new(); add_child(torre); return
	# bunker di controllo
	var b := Node3D.new(); b.position = Vector3(131, 0, 0); add_child(b)
	Utile.scatola(b, Vector3(22, 4, 30), Vector3(0, 2, 0), cem)
	Utile.scatola(b, Vector3(15, 2.5, 22), Vector3(0, 5.2, 0), cem)
	Utile.scatola(b, Vector3(0.3, 0.9, 18), Vector3(-7.6, 5.3, 0), Utile.mat(Color(0.75, 0.55, 0.28), 0.3))
	# torre dell'acqua
	var a := Node3D.new(); a.position = Vector3(-58, 0, 44); add_child(a)
	var sw := SurfaceTool.new(); sw.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 6:
		var an := TAU * k / 6.0; var a2 := TAU * (k + 1) / 6.0
		var p := Vector3(cos(an) * 4.5, 0, sin(an) * 4.5); var p2 := Vector3(cos(a2) * 4.5, 0, sin(a2) * 4.5)
		Utile.trave(sw, p, p * 0.7 + Vector3(0, 24, 0), 0.35)
		Utile.trave(sw, p, p2 * 0.85 + Vector3(0, 12, 0), 0.15)
		Utile.trave(sw, p2 * 0.85 + Vector3(0, 12, 0), p * 0.7 + Vector3(0, 24, 0), 0.15)
	Utile.trave(sw, Vector3.ZERO, Vector3(0, 24, 0), 0.9)
	Utile.pezzo(a, sw.commit(), bianco)
	Utile.pezzo(a, Utile.tornio([Vector2(0.2, 22.5), Vector2(4.6, 25), Vector2(5, 28), Vector2(4.6, 30.5), Vector2(0.1, 32.5)], 28), bianco)
	# parafulmini e fari
	var sp := SurfaceTool.new(); sp.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in [Vector3(52, 0, -44), Vector3(-14, 0, -58), Vector3(-62, 0, 24)]:
		_traliccio(sp, q, 1.6, 22.0, 2.75, 0.14)
		var lm := Utile.mat(Color(1, 0.93, 0.75)); lm.emission_enabled = true; lm.emission = Color(1, 0.88, 0.65); lm.emission_energy_multiplier = 0.8
		for k in 3:
			var l := Utile.scatola(self, Vector3(0.8, 0.8, 0.4), q + Vector3(0, 22.6, (k - 1) * 1.1), lm)
			l.look_at_from_position(l.position, Vector3(0, 14, 0)); lampade.append(l)
	for q in [Vector3(-30, 0, -30), Vector3(30, 0, -8)]:
		Utile.trave(sp, q, q + Vector3(0, 62, 0), 0.45)
		for k in 3:
			var an := TAU * k / 3.0
			Utile.trave(sp, q + Vector3(0, 50, 0), q + Vector3(cos(an) * 16, 0, sin(an) * 16), 0.06)
	Utile.pezzo(self, sp.commit(), Utile.mat(Color(0.55, 0.55, 0.54), 0.6, 0.3))
	# hangar di montaggio, lontano
	var hg := Node3D.new(); hg.position = Vector3(-560, 0, 250); add_child(hg)
	Utile.scatola(hg, Vector3(80, 92, 70), Vector3(0, 46, 0), Utile.mat(Color(0.52, 0.52, 0.52), 0.9))
	Utile.scatola(hg, Vector3(60, 34, 90), Vector3(0, 17, 70), Utile.mat(Color(0.46, 0.46, 0.46), 0.9))
	for k in 3:
		Utile.scatola(hg, Vector3(0.8, 78, 12), Vector3(40.2, 40, -20 + k * 20), scuro)
	# cespugli
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true
	var cs := SphereMesh.new(); cs.radius = 1.0; cs.height = 1.5; cs.radial_segments = 7; cs.rings = 4
	mm.mesh = cs; mm.instance_count = 900
	var rng := RandomNumberGenerator.new(); rng.seed = 4
	for k in 900:
		var p := Vector3.ZERO
		while true:
			p = Vector3(rng.randf_range(-420, 250), 0, rng.randf_range(-400, 400))
			if p.length() > 78 and absf(p.z) > 12 and absf(p.x) > 14 and (p - Vector3(131, 0, 0)).length() > 44: break
		var s := rng.randf_range(0.6, 2.6)
		mm.set_instance_transform(k, Transform3D(Basis().scaled(Vector3(s * 1.3, s, s * 1.3)).rotated(Vector3.UP, rng.randf() * TAU), p))
		mm.set_instance_color(k, Color(0.09, 0.12, 0.05).lerp(Color(0.19, 0.19, 0.09), rng.randf()))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm
	var mv := Utile.mat(Color.WHITE, 1.0); mv.vertex_color_use_as_albedo = true
	mi.material_override = mv; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	for k in 2:
		mezzi.append(_autopompa())
	torre = Node3D.new(); add_child(torre)

func _traliccio(st: SurfaceTool, base: Vector3, lato: float, alt: float, passo: float, sp: float) -> void:
	var c := [Vector3(-lato, 0, -lato), Vector3(lato, 0, -lato), Vector3(lato, 0, lato), Vector3(-lato, 0, lato)]
	var n := int(ceil(alt / passo))
	for k in 4:
		var a: Vector3 = base + c[k]; var b: Vector3 = base + c[(k + 1) % 4]
		Utile.trave(st, a, a + Vector3(0, n * passo, 0), sp * 1.7)
		for l in n:
			var y0 := Vector3(0, l * passo, 0); var y1 := Vector3(0, (l + 1) * passo, 0)
			Utile.trave(st, a + y1, b + y1, sp)
			if (l + k) % 2 == 0: Utile.trave(st, a + y0, b + y1, sp * 0.8)
			else: Utile.trave(st, b + y0, a + y1, sp * 0.8)

func _autopompa() -> Node3D:
	var n := Node3D.new(); add_child(n)
	var r := Utile.mat(Color(0.60, 0.10, 0.07), 0.4); var s := Utile.mat(Color(0.09, 0.09, 0.1), 0.8); var g := Utile.mat(Color(0.68, 0.68, 0.66), 0.5)
	Utile.scatola(n, Vector3(6.0, 2.0, 2.5), Vector3(-0.8, 1.9, 0), r)
	Utile.scatola(n, Vector3(1.9, 2.3, 2.4), Vector3(3.2, 2.0, 0), r)
	Utile.scatola(n, Vector3(1.2, 0.8, 2.45), Vector3(3.6, 2.6, 0), s)
	Utile.scatola(n, Vector3(6.2, 0.2, 2.55), Vector3(-0.8, 2.1, 0), g)
	Utile.scatola(n, Vector3(1.8, 0.4, 0.4), Vector3(0.4, 3.3, 0), g)
	for x in [-2.8, -1.0, 3.0]:
		for z in [-1.15, 1.15]:
			var c := CylinderMesh.new(); c.top_radius = 0.6; c.bottom_radius = 0.6; c.height = 0.45; c.radial_segments = 14
			Utile.pezzo(n, c, s, Vector3(x, 0.6, z), Vector3(PI / 2, 0, 0))
	return n

func adatta(rz: Razzo) -> void:
	for c in torre.get_children():
		torre.remove_child(c); c.queue_free()
	bracci.clear()
	var m := Utile.mat(COL[rz.naz], 0.7, 0.1)
	var gr := Utile.mat(Color(0.33, 0.33, 0.33), 0.85)
	var lato := 2.4 + rz.raggio * 0.35
	var dx := -(rz.raggio * (2.3 if rz.naz in ["urss", "asia"] else 1.4) + lato + 3.0)
	var alt := PIANO + rz.altezza - 1.0
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_traliccio(st, Vector3(dx, 0, 0), lato, alt, 4.0, 0.2)
	Utile.pezzo(torre, st.commit(), m)
	var sg := SurfaceTool.new(); sg.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := int(ceil(alt / 4.0))
	for l in range(2, n + 1):
		Utile.trave(sg, Vector3(dx - lato, l * 4.0, 0), Vector3(dx + lato, l * 4.0, 0), 0.12, lato * 2.0)
	Utile.trave(sg, Vector3(dx - lato * 0.4, 0, lato * 0.3), Vector3(dx - lato * 0.4, alt, lato * 0.3), 1.5)
	Utile.pezzo(torre, sg.commit(), gr)
	# gru in cima
	var sc := SurfaceTool.new(); sc.begin(Mesh.PRIMITIVE_TRIANGLES)
	Utile.trave(sc, Vector3(dx - 5, n * 4.0 + 3, 0), Vector3(dx + 7, n * 4.0 + 3, 0), 0.5)
	Utile.trave(sc, Vector3(dx, n * 4.0, 0), Vector3(dx, n * 4.0 + 4.5, 0), 0.6)
	Utile.trave(sc, Vector3(dx, n * 4.0 + 4.5, 0), Vector3(dx + 7, n * 4.0 + 3, 0), 0.12)
	Utile.pezzo(torre, sc.commit(), m)
	# bracci: uno per stadio e quello dell'equipaggio
	var quote: Array = []
	for s in rz.stadi: quote.append(PIANO + s.position.y + 10.0 if s.position.y == 0.0 else PIANO + s.position.y + 4.0)
	quote.append(PIANO + rz.alt_capsula + 0.9)
	for i in quote.size():
		var b := Node3D.new(); b.position = Vector3(dx + lato, quote[i], lato * 0.8); torre.add_child(b)
		var lun := -dx - lato - rz.raggio * (0.75 if i == quote.size() - 1 else 1.0)
		var sb := SurfaceTool.new(); sb.begin(Mesh.PRIMITIVE_TRIANGLES)
		var e := Vector3(lun, 0, -lato * 0.8); var tr := Vector3(0, 1.1, 0); var w := Vector3(0, 0, 0.55)
		for q in [w, -w]:
			Utile.trave(sb, q, e + q, 0.13); Utile.trave(sb, q + tr, e + q + tr, 0.13)
			for k in 5:
				Utile.trave(sb, q + e * (k / 5.0), q + e * ((k + 1) / 5.0) + tr, 0.07)
		Utile.trave(sb, Vector3.ZERO, e, 1.1, 0.06)
		if i == quote.size() - 1: Utile.trave(sb, e * 0.8 + Vector3(0, 0.6, 0), e + Vector3(0, 0.6, 0), 1.9)
		else: Utile.trave(sb, Vector3(0, -0.35, 0), e + Vector3(0, -0.35, 0), 0.3)
		Utile.pezzo(b, sb.commit(), m)
		bracci.append(b)
	ripristina()

func apri_bracci(f: float) -> void:
	for i in bracci.size():
		bracci[i].rotation.y = -smoothstep(0.0, 1.0, f) * 1.75

func muovi_mezzi(f: float) -> void:
	for i in mezzi.size():
		var p: Vector3 = partenze[i].lerp(arrivi[i], smoothstep(0.0, 1.0, f))
		mezzi[i].position = p
		var d: Vector3 = arrivi[i] - partenze[i]
		var ang := atan2(-d.z, d.x)
		mezzi[i].rotation.y = ang

func ripristina() -> void:
	apri_bracci(0.0)
	muovi_mezzi(0.0)
	torre.visible = true
