class_name Razzo
extends Node3D
# Razzo componibile: nazione x numero di stadi. Ogni stadio e' un nodo a parte,
# cosi' si puo' staccare, e la capsula ha torre di salvataggio e paracadute.

const STADI := {
	1: [[17.0, 1.35]],
	2: [[19.0, 1.8], [9.0, 1.45]],
	3: [[22.0, 2.5], [12.0, 2.5], [8.0, 1.75]],
	4: [[25.0, 3.9], [16.0, 3.2], [9.0, 2.5]],
}
const R_CAP := [0.0, 0.95, 1.15, 1.75, 2.3]
var ausiliari := false
var caps := ""         # capsula vera da mettere in cima
var carico := ""       # "" capsula con torre, "ogiva" satellite sotto carenatura, "navetta"
var naz := "usa"
var tipo := 1
var stadi: Array[Node3D] = []
var fiamme: Array[MeshInstance3D] = []
var altezza := 0.0
var alt_capsula := 0.0
var raggio := 1.0
var velocita := 0.0
var capsula: Node3D
var torre: Node3D
var para: Node3D
var fiamma_torre: MeshInstance3D
var mat_fus: Array[Material] = []
var _ora := 0.0

func costruisci(n: String, k: int) -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	stadi.clear(); fiamme.clear(); mat_fus.clear(); velocita = 0.0
	naz = n; tipo = k
	var y := 0.0
	var lista: Array = STADI[k]
	raggio = lista[0][1]
	for i in lista.size():
		var h: float = lista[i][0]
		var r: float = lista[i][1]
		var r_su: float = lista[i + 1][1] if i + 1 < lista.size() else minf(r, R_CAP[k])
		var s := Node3D.new()
		s.position.y = y
		add_child(s)
		stadi.append(s)
		_stadio(s, i, h, r, r_su, lista.size())
		y += h
	alt_capsula = y
	_capsula(y, R_CAP[k])
	if ausiliari: _booster(stadi[0], lista[0][0], lista[0][1])
	altezza = y + capsula.get_meta("alto")

func _stadio(s: Node3D, i: int, h: float, r: float, r_su: float, tot: int) -> void:
	var m := Utile.mat(Color(0.92, 0.92, 0.92), 0.55, 0.05, load("res://tex/fus_%s_%d.jpg" % [naz, i + 1]))
	mat_fus.append(m)
	var scuro := Utile.mat(Color(0.16, 0.16, 0.17), 0.6, 0.3)
	var metallo := Utile.mat(Color(0.42, 0.42, 0.43), 0.42, 0.6)
	var gonna := 1.1
	Utile.pezzo(s, Utile.tornio([Vector2(r, gonna), Vector2(r, h - 1.4), Vector2(r_su, h)], 48), m)
	Utile.pezzo(s, Utile.tornio([Vector2(0.0, gonna + 0.1), Vector2(r * 0.98, gonna)], 32, 0, TAU, true), scuro)
	for yy in [gonna + 0.05, h * 0.5, h - 1.4]:
		Utile.pezzo(s, Utile.tornio([Vector2(r, yy - 0.09), Vector2(r + 0.06, yy - 0.06), Vector2(r + 0.06, yy + 0.06), Vector2(r, yy + 0.09)], 48), scuro)
	# canaline esterne
	for a in [1.7, PI + 1.7]:
		var c := Utile.scatola(s, Vector3(0.16, h * 0.82, 0.22), Vector3(cos(a) * (r + 0.05), h * 0.48, sin(a) * (r + 0.05)), m if naz == "urss" else metallo)
		c.rotation.y = -a
	# interstadio a traliccio per l'URSS
	if naz == "urss" and i > 0:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in 12:
			var a0 := TAU * k / 12.0
			var a1 := TAU * (k + 1) / 12.0
			Utile.trave(st, Vector3(cos(a0) * r, 0, sin(a0) * r), Vector3(cos(a1) * r, gonna, sin(a1) * r), 0.09)
			Utile.trave(st, Vector3(cos(a1) * r, 0, sin(a1) * r), Vector3(cos(a0) * r, gonna, sin(a0) * r), 0.09)
		Utile.pezzo(s, st.commit(), scuro)
	elif i > 0:
		Utile.pezzo(s, Utile.tornio([Vector2(r, 0), Vector2(r, gonna)], 48, 0, TAU, true), scuro)
	# ugelli
	var campana := PackedVector2Array([Vector2(1.0, 0.0), Vector2(0.86, 0.35), Vector2(0.62, 0.75), Vector2(0.34, 1.1), Vector2(0.3, 1.3)])
	var punti: Array = [Vector3.ZERO]
	var scala := r * 0.5
	if i == 0 and tipo >= 3:
		punti = [Vector3.ZERO]; scala = r * 0.3
		for k in 4:
			punti.append(Vector3(cos(PI / 4 + k * PI / 2), 0, sin(PI / 4 + k * PI / 2)) * r * 0.66)
	elif i == 0 and tipo == 2:
		punti = [Vector3(r * 0.48, 0, 0), Vector3(-r * 0.48, 0, 0)]; scala = r * 0.4
	for p in punti:
		var u := Utile.pezzo(s, Utile.tornio(campana, 24, 0, TAU, true), metallo, p + Vector3(0, gonna - scala * 1.35, 0))
		u.scale = Vector3(scala, scala, scala)
		_fiamma(s, i, p + Vector3(0, gonna - scala * 1.3, 0), scala)
	if i == 0:
		_contorno(s, h, r, m, metallo, gonna)

func _fiamma(s: Node3D, i: int, p: Vector3, scala: float) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://shader/fiamma.gdshader")
	m.set_shader_parameter("rumore", load("res://tex/rumore.png"))
	if i > 0:
		m.set_shader_parameter("caldo", Color(0.8, 0.88, 1.0)); m.set_shader_parameter("freddo", Color(0.45, 0.4, 0.75))
	var prof := PackedVector2Array([Vector2(0.15, -14), Vector2(1.0, -10), Vector2(1.5, -6), Vector2(1.35, -2.5), Vector2(0.85, 0)])
	var f := Utile.pezzo(s, Utile.tornio(prof, 20), m, p)
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.scale = Vector3.ONE * scala
	f.set_meta("scala", scala); f.set_meta("stadio", i)
	f.visible = false
	fiamme.append(f)

func _contorno(s: Node3D, h: float, r: float, m: Material, metallo: Material, gonna: float) -> void:
	var scuro := Utile.mat(Color(0.13, 0.14, 0.16), 0.6)
	if naz == "usa" or naz == "europa":
		var gr := 1.0 if naz == "usa" else 0.7
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in 4:
			var d := Vector3(cos(k * PI / 2 + PI / 4), 0, sin(k * PI / 2 + PI / 4))
			var n := d.cross(Vector3.UP)
			var q := [d * r + Vector3(0, gonna + 3.4 * gr, 0), d * (r + 1.3 * gr) + Vector3(0, gonna + 1.2 * gr, 0), d * (r + 1.3 * gr) + Vector3(0, gonna - 0.5, 0), d * r + Vector3(0, gonna, 0)]
			for l in [1.0, -1.0]:
				var o := [0, 1, 2, 0, 2, 3] if l > 0 else [0, 2, 1, 0, 3, 2]
				for e in o:
					st.set_normal(n * l); st.add_vertex(q[e] + n * l * 0.05)
		var mm := Utile.mat(Color(0.14, 0.15, 0.17) if naz == "usa" else Color(0.13, 0.24, 0.47), 0.6)
		mm.cull_mode = BaseMaterial3D.CULL_DISABLED
		Utile.pezzo(s, st.commit(), mm)
	else:
		# booster laterali: conici per l'URSS, cilindrici con ogiva per l'Asia
		for k in 4:
			var a := k * PI / 2 + PI / 4
			var rb := r * 0.62
			var hb := h * (0.72 if naz == "urss" else 0.5)
			var prof: PackedVector2Array
			if naz == "urss":
				prof = [Vector2(rb, 0.4), Vector2(rb * 0.95, hb * 0.3), Vector2(rb * 0.4, hb * 0.86), Vector2(0.04, hb)]
			else:
				prof = [Vector2(rb * 0.75, 0.4), Vector2(rb * 0.75, hb * 0.8), Vector2(rb * 0.5, hb * 0.91), Vector2(0.04, hb)]
			var d := Vector3(cos(a), 0, sin(a))
			var b := Utile.pezzo(s, Utile.tornio(prof, 28), m, d * (r + rb * (0.82 if naz == "urss" else 0.8)))
			if naz == "urss":
				b.transform.basis = Basis(d.cross(Vector3.UP).normalized(), 0.055)
			var sc := rb * 0.55
			var u := Utile.pezzo(s, Utile.tornio([Vector2(1.0, 0.0), Vector2(0.75, 0.55), Vector2(0.35, 1.1)], 20, 0, TAU, true), metallo, d * (r + rb * 0.9) + Vector3(0, 0.0, 0))
			u.scale = Vector3.ONE * sc
			_fiamma(s, 0, d * (r + rb * 0.9) + Vector3(0, 0.05, 0), sc)

func _booster(s: Node3D, h: float, r: float) -> void:
	var m := Utile.mat(Color(0.90, 0.90, 0.88), 0.55, 0.05); var segno := Utile.mat(Nave.SEGNO[naz], 0.6)
	for k in 2:
		var d := Vector3(cos(k * PI), 0, sin(k * PI)); var rb := maxf(0.85, r * 0.42); var p := d * (r + rb + 0.15)
		Utile.pezzo(s, Utile.tornio([Vector2(rb, 0.5), Vector2(rb, h * 0.72), Vector2(rb * 0.6, h * 0.8), Vector2(0.05, h * 0.86)], 28), m, p)
		Utile.pezzo(s, Utile.tornio([Vector2(rb + 0.03, h * 0.6), Vector2(rb + 0.03, h * 0.65)], 28), segno, p)
		var u := Utile.pezzo(s, Utile.tornio([Vector2(1.0, 0.0), Vector2(0.75, 0.55), Vector2(0.35, 1.1)], 20, 0, TAU, true), Utile.mat(Color(0.42, 0.42, 0.43), 0.42, 0.6), p + Vector3(0, -0.2, 0))
		u.scale = Vector3.ONE * rb * 0.8; _fiamma(s, 0, p, rb * 0.8)

func _capsula(y: float, r: float) -> void:
	capsula = Node3D.new()
	capsula.position.y = y
	add_child(capsula)
	var mc := Utile.mat(Color(1, 1, 1), 0.5, 0.25, load("res://tex/capsula.jpg"))
	if naz == "urss": mc.albedo_color = Color(1.5, 1.6, 1.35)
	elif naz == "europa": mc.albedo_color = Color(1.9, 1.95, 2.0)
	elif naz == "asia": mc.albedo_color = Color(2.0, 1.75, 1.4)
	var rosso := Utile.mat(Color(0.66, 0.13, 0.09) if naz != "europa" else Color(0.75, 0.56, 0.14), 0.55)
	var scudo := Utile.mat(Color(0.22, 0.15, 0.11), 0.9)
	var h := r * 1.75
	if caps in ["a", "b", "c"] and carico == "" and not (caps == "a" and naz == "urss"):
		var nc := Nave.new(); nc.naz = naz; capsula.add_child(nc); h = nc.cabina_vera(caps, r) - r * 0.42
	else:
		Utile.pezzo(capsula, Utile.tornio([Vector2(0.0, -0.18 * r), Vector2(r * 0.6, -0.11 * r), Vector2(r, 0.03)], 36), scudo)
		if naz == "urss":
			Utile.pezzo(capsula, Utile.tornio([Vector2(r, 0.0), Vector2(r, h * 0.35), Vector2(r * 0.86, h * 0.65), Vector2(r * 0.5, h * 0.93), Vector2(r * 0.34, h)], 40), mc)
		else:
			Utile.pezzo(capsula, Utile.tornio([Vector2(r, 0.0), Vector2(r * 0.4, h * 0.82), Vector2(r * 0.36, h)], 40), mc)
		Utile.pezzo(capsula, Utile.tornio([Vector2(r * 0.37, h), Vector2(r * 0.35, h + r * 0.4), Vector2(0, h + r * 0.46)], 28), mc)
	if carico != "":            # niente torre di salvataggio: ogiva o navetta al posto della capsula
		for c in capsula.get_children(): capsula.remove_child(c); c.queue_free()
		if carico == "navetta":
			var nv := Nave.crea("f", naz); nv.scale = Vector3.ONE * 1.5; nv.position.y = 5.4; capsula.add_child(nv)
			Utile.pezzo(capsula, Utile.tornio([Vector2(r, 0), Vector2(1.2, 1.6)], 30), mc); capsula.set_meta("alto", 10.2)
		else:
			var og := Utile.mat(Color(0.92, 0.92, 0.91), 0.45, 0.05); var ro := r * 1.12
			Utile.pezzo(capsula, Utile.tornio([Vector2(r, 0), Vector2(ro, r * 0.5), Vector2(ro, r * 2.4), Vector2(ro * 0.82, r * 3.3), Vector2(ro * 0.5, r * 4.1), Vector2(ro * 0.16, r * 4.6), Vector2(0, r * 4.7)], 36), og)
			Utile.pezzo(capsula, Utile.tornio([Vector2(ro + 0.02, r * 1.4), Vector2(ro + 0.02, r * 1.75)], 36), Utile.mat(Nave.SEGNO[naz], 0.6)); capsula.set_meta("alto", r * 4.7)
		torre = null; fiamma_torre = null; para = Node3D.new(); capsula.add_child(para); para.visible = false
		return
	torre = Node3D.new()
	torre.position.y = h + r * 0.42
	capsula.add_child(torre)
	var ht := r * 2.6
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var p0: Array = []; var p1: Array = []
	for k in 3:
		var a := TAU * k / 3.0
		p0.append(Vector3(cos(a), 0, sin(a)) * r * 0.36)
		p1.append(Vector3(cos(a), 0, sin(a)) * r * 0.2 + Vector3(0, ht, 0))
	for k in 3:
		Utile.trave(st, p0[k], p1[k], 0.07 * r)
		for l in 4:
			var f0 := l / 4.0; var f1 := (l + 1) / 4.0
			Utile.trave(st, p0[k].lerp(p1[k], f0), p0[(k + 1) % 3].lerp(p1[(k + 1) % 3], f1), 0.035 * r)
			Utile.trave(st, p0[k].lerp(p1[k], f1), p0[(k + 1) % 3].lerp(p1[(k + 1) % 3], f1), 0.035 * r)
	Utile.pezzo(torre, st.commit(), rosso)
	Utile.pezzo(torre, Utile.tornio([Vector2(r * 0.3, ht), Vector2(r * 0.2, ht + 0.25 * r), Vector2(r * 0.2, ht + r * 1.7), Vector2(r * 0.12, ht + r * 1.95), Vector2(0.02, ht + r * 2.3)], 20), rosso)
	var mf := ShaderMaterial.new()
	mf.shader = load("res://shader/fiamma.gdshader")
	mf.set_shader_parameter("rumore", load("res://tex/rumore.png"))
	fiamma_torre = Utile.pezzo(torre, Utile.tornio([Vector2(0.3, -9), Vector2(1.5, -6), Vector2(1.6, -3), Vector2(0.5, 0)], 20), mf, Vector3(0, ht, 0))
	fiamma_torre.scale = Vector3.ONE * r * 0.75
	fiamma_torre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fiamma_torre.visible = false
	capsula.set_meta("alto", h + r * 0.42 + ht + r * 2.3)
	# paracadute
	para = Node3D.new()
	para.position.y = h + r * 0.4
	capsula.add_child(para)
	var rp := 7.5 + r * 2.0
	var q := PackedVector2Array()
	for k in 11:
		var an := deg_to_rad(-12 + k * 102.0 / 10.0)
		q.append(Vector2(cos(an) * rp * (1.0 if k < 10 else 0.05), sin(an) * rp * 0.62 + rp * 2.2))
	q[10] = Vector2(rp * 0.06, q[10].y)
	Utile.pezzo(para, Utile.tornio(q, 48, 0, TAU, true), Utile.mat(Color(0.95, 0.95, 0.95), 0.9, 0, load("res://tex/paracadute.jpg")))
	var sf := SurfaceTool.new(); sf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 16:
		var a := TAU * k / 16.0
		Utile.trave(sf, Vector3.ZERO, Vector3(cos(a) * q[0].x, q[0].y, sin(a) * q[0].x), 0.05)
	Utile.pezzo(para, sf.commit(), Utile.mat(Color(0.75, 0.73, 0.68)))
	para.visible = false

func accendi(stadio: int, si: bool) -> void:
	for f in fiamme:
		if f.get_meta("stadio") == stadio:
			f.visible = si

func anima(dt: float, spinta: float) -> void:
	_ora += dt
	for f in fiamme:
		if f.visible:
			var s: float = f.get_meta("scala")
			var tr := 1.0 + 0.07 * sin(_ora * 47.0 + s * 9.0) + 0.05 * sin(_ora * 83.0)
			f.scale = Vector3(s, s * (0.25 + 0.95 * spinta) * tr, s)
			(f.material_override as ShaderMaterial).set_shader_parameter("ora", _ora)
	if fiamma_torre and fiamma_torre.visible:
		(fiamma_torre.material_override as ShaderMaterial).set_shader_parameter("ora", _ora)
