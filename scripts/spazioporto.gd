class_name Spazioporto
extends Scena
## Lo spazioporto della nazione: officine, hangar, centro addestramento e rampe. Fa da sfondo vivo al piano dell'anno:
## i programmi avviati stanno sotto le luci, le unita' comprate in fila dietro, i razzi delle missioni previste sulle rampe.

## zona: centro, larghezza, altezza, profondita', cio' che espone, colore dell'insegna
const ZONE := {
	"razzi": {"n": "Officina dei razzi", "p": Vector3(-118, 0, -34), "l": 108.0, "h": 56.0, "d": 46.0, "ids": ["A", "B", "C", "G", "D"], "passo": 20.0},
	"capsule": {"n": "Hangar delle capsule", "p": Vector3(-20, 0, 8), "l": 48.0, "h": 15.0, "d": 22.0, "ids": ["a", "b", "c", "f", "h"], "passo": 8.6},
	"moduli": {"n": "Moduli e motori", "p": Vector3(38, 0, 8), "l": 42.0, "h": 13.0, "d": 20.0, "ids": ["e", "d", "F", "att"], "passo": 9.0},
	"satelliti": {"n": "Laboratorio satelliti", "p": Vector3(120, 0, 12), "l": 30.0, "h": 11.0, "d": 16.0, "ids": ["sat", "int", "son"], "passo": 8.4},
	"uomini": {"n": "Centro addestramento", "p": Vector3(84, 0, 12), "l": 24.0, "h": 8.0, "d": 14.0, "ids": ["ast", "eva"], "passo": 9.0},
	"rampe": {"n": "Rampe di lancio", "p": Vector3(130, 0, -120), "l": 0.0, "h": 60.0, "d": 0.0, "ids": ["rampa"], "passo": 0.0}}
const ORD := ["razzi", "capsule", "moduli", "satelliti", "uomini", "rampe"]
const RAMPE_P := [Vector3(64, 0, -120), Vector3(142, 0, -132), Vector3(220, 0, -120)]
var mot: Motore; var io := 0; var zona := ""; var nodi := {}; var firme := {}; var rampe_n: Array = []; var firme_r := ["", "", ""]; var guarda := Vector3.ZERO; var bandiere: Array = []; var cadenti: Array = []; var furgoni: Array = []; var lavoro_t := -9.0; var lavoro_p := Vector3.ZERO; var pronto := false; var fumi: Array = []; var missione_k := 0; var lampo: OmniLight3D; var fasci: Array = []; var libero := 0.0

static func di_cosa(id: String) -> String:
	for z in ZONE: if id in ZONE[z].ids: return z
	return "rampe"

func monta() -> void:
	cielo_aperto([1, 0, 3, 1][caso % 4], 0.0, 0.00055); sole.directional_shadow_max_distance = 330; cam.pavimento = 1.2; cam.min_d = 12; cam.max_d = 420
	var ter := PlaneMesh.new(); ter.size = Vector2(9000, 9000); var mt := ShaderMaterial.new(); mt.shader = load("res://shader/terreno.gdshader"); mt.set_shader_parameter("piazzale", load("res://tex/piazzale.jpg")); mt.set_shader_parameter("rumore", load("res://tex/rumore.png")); mt.set_shader_parameter("con_mare", 0.0); Utile.pezzo(self, ter, mt)
	var asf := Utile.mat(Color(0.27, 0.27, 0.265), 0.95); var ch := Utile.mat(Color(0.40, 0.39, 0.37), 0.95); var ri := Utile.mat(Color(0.72, 0.60, 0.22), 0.9)
	for q in [[Vector3(0, 0, 40), Vector3(330, 0.12, 44), ch], [Vector3(-118, 0, 14), Vector3(126, 0.14, 60), ch], [Vector3(60, 0, -18), Vector3(14, 0.16, 150), asf], [Vector3(142, 0, -78), Vector3(240, 0.15, 12), asf], [Vector3(0, 0, 66), Vector3(420, 0.15, 11), asf]]: Utile.scatola(self, q[1], q[0] + Vector3(0, 0.02, 0), q[2])
	for k in 30: Utile.scatola(self, Vector3(6, 0.1, 0.5), Vector3(-200 + k * 14, 0.16, 66), ri)
	for z in ORD: if z != "rampe": _capannone(z)
	for k in 3: Utile.scatola(self, Vector3(62, 0.2, 62), RAMPE_P[k] + Vector3(0, 0.02, 0), ch); Utile.scatola(self, Vector3(9, 0.2, 40), RAMPE_P[k] + Vector3(0, 0.04, 34), asf)
	_torre_controllo(Vector3(-52, 0, 52)); _antenna(Vector3(-40, 0, -70)); _flotta(); _verde()
	lampo = OmniLight3D.new(); lampo.light_color = Color(0.75, 0.88, 1.0); lampo.omni_range = 12; lampo.light_energy = 0; add_child(lampo)
	guarda = Vector3(0, 10, -40); cam.inquadra(0.12, 0.27, 272, 42); pronto = true

func soggetto() -> Vector3: return guarda

func _capannone(z: String) -> void:
	var q: Dictionary = ZONE[z]; var n := Node3D.new(); n.position = q.p; add_child(n); nodi[z] = n; var l: float = q.l; var h: float = q.h; var d: float = q.d
	var pe := Utile.mat(Nave.PELLE[naz].lerp(Color(0.62, 0.64, 0.66), 0.55).darkened(0.10), 0.85); var se := Utile.mat(Nave.SEGNO[naz], 0.6); var sc := Utile.mat(Color(0.20, 0.21, 0.22), 0.9); var pav := Utile.mat(Color(0.46, 0.46, 0.45), 0.55, 0.05); var fo := Utile.mat(Color(0.33, 0.36, 0.38), 0.85)
	Utile.scatola(n, Vector3(l, h, 0.6), Vector3(0, h / 2, -d / 2), fo)
	for s in [-1.0, 1.0]: Utile.scatola(n, Vector3(0.6, h, d), Vector3(s * l / 2, h / 2, 0), pe); Utile.scatola(n, Vector3(h * 0.10 + 0.8, h, 0.9), Vector3(s * (l / 2 - h * 0.05 + 0.2), h / 2, d / 2), pe)
	Utile.scatola(n, Vector3(l + 1.6, h * 0.02 + 0.5, d + 1.6), Vector3(0, h, 0), pe); Utile.scatola(n, Vector3(l + 1.7, h * 0.06 + 1.5, 0.8), Vector3(0, h - 0.2, d / 2 + 0.5), se); Utile.scatola(n, Vector3(l, 0.12, d + 6), Vector3(0, 0.16, 1), pav)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var tr := maxi(4, int(l / 10.0))
	for k in tr + 1: var x := -l / 2 + l * k / tr; Utile.trave(st, Vector3(x, 0, -d / 2 + 0.5), Vector3(x, h, -d / 2 + 0.5), h * 0.008 + 0.16); Utile.trave(st, Vector3(x, h * 0.97, -d / 2), Vector3(x, h * 0.97, d / 2), h * 0.008 + 0.14)
	for k in range(1, 5): Utile.trave(st, Vector3(-l / 2, h * k / 5.0, -d / 2 + 0.5), Vector3(l / 2, h * k / 5.0, -d / 2 + 0.5), h * 0.006 + 0.12)
	Utile.trave(st, Vector3(-l / 2, h * 0.90, 0), Vector3(l / 2, h * 0.90, 0), h * 0.012 + 0.2); Utile.pezzo(n, st.commit(), Utile.mat(Color(0.50, 0.46, 0.34), 0.7, 0.1))
	var lu := Utile.mat(Color(1, 0.95, 0.82)); lu.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for k in q.ids.size(): Utile.scatola(n, Vector3(q.passo * 0.35, 0.14, 0.5), Vector3(_xk(q, k), h * 0.94, d * 0.18), lu)
	var o := OmniLight3D.new(); o.light_color = Color(1.0, 0.94, 0.82); o.light_energy = 0.95; o.omni_range = maxf(l, h) * 0.9; o.position = Vector3(0, h * 0.72, d * 0.25); n.add_child(o)
	var ins := Label3D.new(); ins.text = q.n.to_upper(); ins.font = Stile.titoli; ins.font_size = 96; ins.outline_size = 0; ins.pixel_size = (h * 0.05 + 0.75) / 100.0; ins.modulate = Color("fff4e0"); ins.position = Vector3(0, h - 0.2, d / 2 + 0.95); ins.double_sided = false; n.add_child(ins)
	for k in q.ids.size():      # i piedistalli
		var pp := Vector3(_xk(q, k), 0, _zk(z)); var rr: float = q.passo * 0.40; Utile.pezzo(n, Utile.tornio([Vector2(rr, 0.15), Vector2(rr, 0.42), Vector2(0, 0.44)], 40), sc, pp); Utile.pezzo(n, Utile.tornio([Vector2(rr + 0.02, 0.24), Vector2(rr + 0.02, 0.34)], 40), Utile.mat(Color(0.82, 0.62, 0.18), 0.6), pp)

func _xk(q: Dictionary, k: int) -> float: return (k - (q.ids.size() - 1) / 2.0) * q.passo
func _zk(z: String) -> float: return ZONE[z].d * 0.22

func _torre_controllo(p: Vector3) -> void:
	var n := Node3D.new(); n.position = p; add_child(n); var c := Utile.mat(Color(0.66, 0.66, 0.63), 0.9); var v := Utile.mat(Color(0.10, 0.16, 0.20), 0.15, 0.3)
	Utile.scatola(n, Vector3(16, 5, 10), Vector3(0, 2.5, 0), c); Utile.scatola(n, Vector3(16.1, 1.2, 10.1), Vector3(0, 3.2, 0), v); Utile.pezzo(n, Utile.tornio([Vector2(2.2, 5), Vector2(1.9, 19), Vector2(4.2, 21)], 24), c); Utile.pezzo(n, Utile.tornio([Vector2(4.2, 21), Vector2(4.8, 24)], 24), v); Utile.pezzo(n, Utile.tornio([Vector2(5.2, 24), Vector2(5.0, 24.6), Vector2(0, 25.4)], 24), Utile.mat(Nave.SEGNO[naz], 0.6))
	var b := Node3D.new(); b.position = Vector3(-11, 0, 6); n.add_child(b); Utile.scatola(b, Vector3(0.18, 13, 0.18), Vector3(0, 6.5, 0), c); var t := PlaneMesh.new(); t.size = Vector2(5.4, 3.4); t.subdivide_width = 12
	var m := Utile.mat(Color.WHITE, 0.9, 0.0, load("res://tex/band_%s.jpg" % naz)); m.cull_mode = BaseMaterial3D.CULL_DISABLED; var te := Utile.pezzo(b, t, m, Vector3(2.8, 11.0, 0), Vector3(PI / 2, 0, 0)); bandiere.append(te)

func _antenna(p: Vector3) -> void:
	var n := Node3D.new(); n.position = p; add_child(n); var c := Utile.mat(Color(0.78, 0.78, 0.76), 0.6); Utile.pezzo(n, Utile.tornio([Vector2(3.2, 0), Vector2(1.6, 7), Vector2(0, 7.1)], 20), c)
	var d := Node3D.new(); d.position.y = 8.4; d.rotation = Vector3(0.7, -0.5, 0); n.add_child(d); Utile.pezzo(d, Utile.tornio([Vector2(0.2, 0), Vector2(3.8, 0.9), Vector2(7.0, 3.0)], 36, 0, TAU, true), c); Utile.scatola(d, Vector3(0.2, 4.4, 0.2), Vector3(0, 2.2, 0), c); fasci.append(d)

func _verde() -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var cs := SphereMesh.new(); cs.radius = 1.0; cs.height = 1.7; cs.radial_segments = 7; cs.rings = 4; mm.mesh = cs; mm.instance_count = 700; var r := RandomNumberGenerator.new(); r.seed = 9
	for k in 700:
		var p := Vector3(r.randf_range(-420, 460), 0, r.randf_range(-420, 84) if k % 3 else r.randf_range(-420, -190)); var via := p.z > -190 and p.z < 76 and p.x > -190 and p.x < 290
		var s := 0.01 if via else r.randf_range(1.0, 3.6); mm.set_instance_transform(k, Transform3D(Basis().scaled(Vector3(s * 1.2, s, s * 1.2)), p)); mm.set_instance_color(k, Color(0.10, 0.14, 0.06).lerp(Color(0.21, 0.22, 0.10), r.randf()))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; var mv := Utile.mat(Color.WHITE, 1.0); mv.vertex_color_use_as_albedo = true; mi.material_override = mv; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)

func _flotta() -> void:          # camion, furgoni e gente che si muove
	for k in 5:
		var n := Node3D.new(); add_child(n); var c := Utile.mat([Color(0.74, 0.74, 0.72), Nave.SEGNO[naz], Color(0.62, 0.50, 0.20), Color(0.36, 0.42, 0.36), Color(0.7, 0.7, 0.7)][k], 0.5); var s := Utile.mat(Color(0.07, 0.08, 0.09), 0.5)
		Utile.scatola(n, Vector3(5.2, 2.0, 2.3), Vector3(-0.7, 1.7, 0), c); Utile.scatola(n, Vector3(1.7, 1.8, 2.2), Vector3(2.9, 1.5, 0), c); Utile.scatola(n, Vector3(0.9, 0.7, 2.25), Vector3(3.4, 2.0, 0), s)
		for q in [Vector3(-2.2, 0.5, 1.1), Vector3(-2.2, 0.5, -1.1), Vector3(2.6, 0.5, 1.1), Vector3(2.6, 0.5, -1.1)]: var ru := CylinderMesh.new(); ru.top_radius = 0.5; ru.bottom_radius = 0.5; ru.height = 0.35; ru.radial_segments = 12; Utile.pezzo(n, ru, s, q, Vector3(PI / 2, 0, 0))
		furgoni.append({"n": n, "v": 9.0 + k * 1.6, "z": 64.0 if k % 2 else 68.6, "v0": -1.0 if k % 2 else 1.0, "x": -190.0 + k * 83.0})

# ------------------------------------------------------------------ cio' che cambia
## rifa' solo quello che e' cambiato. bozza: le missioni in progetto; k: quella sotto mano
func aggiorna(m: Motore, i: int, bozza: Array, k := 0) -> void:
	mot = m; io = i; missione_k = k; var x := m.g(i)
	for z in ORD:
		if z == "rampe": continue
		for j in ZONE[z].ids.size():
			var id: String = ZONE[z].ids[j]; var ha: bool = m.ha(i, id); var n := m.scorta(i, id) if ha and int(Dati.PROG[id].uni) > 0 else 0
			if id == "ast": n = m.astro_pronti(i).size() if ha else 0
			var f := "%s %d" % [ha, mini(n, 7)]
			if firme.get(id, "") == f: continue
			var nuovo: bool = firme.has(id); firme[id] = f; _esponi(z, j, id, ha, n, nuovo)
	for r in 3:
		var q: Dictionary = bozza[r] if r < bozza.size() else {}; var guasta: bool = r < x.rampe.size() and int(x.rampe[r]) > 0
		var f := "%s|%s|%s" % [r < x.rampe.size(), guasta, "" if q.is_empty() else "%s%s%s%s%s" % [q.razzo, q.get("aus", false), q.get("caps", ""), q.tipo, q.get("mod", "")]]
		if firme_r[r] != f: firme_r[r] = f; _prepara_rampa(r, r < x.rampe.size(), guasta, q)

func _lucido(n: Node, c: Color) -> void:        # progetto sulla carta: sagoma trasparente
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.cull_mode = BaseMaterial3D.CULL_BACK
	for q in n.find_children("*", "MeshInstance3D", true, false):
		q.material_override = m; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for s in q.get_surface_override_material_count(): q.set_surface_override_material(s, null)

func _pezzo_vero(id: String) -> Array:         # [nodo, quota di base, scala]
	var q: Dictionary = ZONE[di_cosa(id)]
	if id in ["A", "B", "C", "G"]:
		var r := Razzo.new(); r.caps = {"A": "a", "B": "b", "C": "c", "G": ""}[id]; add_child(r); r.costruisci(naz, {"A": 1, "B": 2, "C": 3, "G": 4}[id]); remove_child(r); return [r, 0.5, 0.60]
	if id == "D": var s := Node3D.new(); var r := Razzo.new(); r.naz = naz; r._booster(s, 26.0, 2.2); for f in r.fiamme: f.visible = false; r.free(); return [s, 1.2, 1.0]
	if id == "ast": return [Nave.crea("ast", naz), 0.45, 1.5]
	if id == "eva": return [Nave.crea("eva", naz), 0.45, 1.5]
	var v := Nave.crea(id, naz); var alta := v.alto - v.basso; var sc := minf(float(q.h) * 0.52 / alta, {"int": 0.78, "att": 0.8, "c": 0.74 if naz in ["usa"] else 0.60, "d": 0.82, "e": 1.2, "h": 0.62, "b": 1.0 if naz == "usa" else 0.72, "son": 1.5, "sat": 1.6, "f": 1.0}.get(id, 1.1)); return [v, 0.5 - v.basso * sc, sc]

func _esponi(z: String, j: int, id: String, ha: bool, n: int, nuovo: bool) -> void:
	var cas: Node3D = nodi[z]; var vecchio := cas.get_node_or_null("e_" + id)
	if vecchio: cas.remove_child(vecchio); vecchio.queue_free()
	var o := Node3D.new(); o.name = "e_" + id; cas.add_child(o); var q: Dictionary = ZONE[z]; o.position = Vector3(_xk(q, j), 0, _zk(z)); var uni: bool = int(Dati.PROG[id].uni) > 0
	var quanti := 1 if n == 0 else (mini(n, 5 if id != "ast" else 7))
	for k in quanti:
		var e := _pezzo_vero(id); var v: Node3D = e[0]; o.add_child(v); v.scale = Vector3.ONE * e[2]
		var pos := Vector3(0, e[1], 0)
		if id == "ast":
			pos = Vector3((k - (quanti - 1) / 2.0) * (1.15 if quanti < 5 else 0.95), e[1], -0.4 * (k % 2))
			if v is Nave: v.gesto = ["fermo", "saluta", "fermo", "fermo", "saluta", "fermo", "fermo"][k] if ha else "fermo"
		elif k > 0: pos = Vector3((0.36 if k % 2 else -0.36) * q.passo, e[1] - 0.28, -q.d * (0.20 + 0.15 * ((k - 1) / 2)))          # il magazzino, dietro
		v.position = pos
		if not v is Razzo and id not in ["ast", "eva"]: v.rotation.y = 0.5
		if not ha: _lucido(v, Color(0.10, 0.26, 0.42, 1.0) * 0.55)
		elif uni and n == 0 and id != "ast": _lucido(v, Color(0.46, 0.34, 0.12, 1.0) * 0.55)
		elif nuovo and k == quanti - 1 and n > 0 and id != "ast": cadenti.append([v, pos.y, 0.0, q.h * 0.55]); v.position.y += q.h * 0.55; suona("strappo", -16)
	if ha and uni and n == 0 and id != "ast":          # avviato ma senza unita': impalcatura
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var a: float = q.passo * 0.30; var hh: float = q.h * (0.42 if z != "razzi" else 0.5)
		for s in [-1.0, 1.0]:
			for t2 in [-1.0, 1.0]: Utile.trave(st, Vector3(s * a, 0.4, t2 * a), Vector3(s * a, hh, t2 * a), 0.02 * q.passo)
			for g_ in 4: var y := hh * (g_ + 1) / 4.0; Utile.trave(st, Vector3(-a, y, s * a), Vector3(a, y, s * a), 0.014 * q.passo); Utile.trave(st, Vector3(s * a, y, -a), Vector3(s * a, y, a), 0.014 * q.passo)
		Utile.pezzo(o, st.commit(), Utile.mat(Color(0.78, 0.58, 0.16), 0.7))

func _prepara_rampa(r: int, c_e: bool, guasta: bool, q: Dictionary) -> void:
	while rampe_n.size() <= r: rampe_n.append(null)
	if rampe_n[r]: rampe_n[r].queue_free(); rampe_n[r] = null
	if not c_e: return
	var o := Node3D.new(); o.position = RAMPE_P[r]; add_child(o); rampe_n[r] = o; var ra := Rampa.new(); ra.spoglia = true; o.add_child(ra); var rz := Razzo.new(); rz.caps = q.get("caps", ""); rz.ausiliari = q.get("aus", false); rz.carico = "navetta" if q.get("caps", "") == "f" else ("ogiva" if not q.has("caps") else ""); o.add_child(rz)
	rz.costruisci(naz, ScenaLancio.TIPI.get(q.get("razzo", "A"), 1)); rz.position.y = Rampa.PIANO; ra.adatta(rz); o.set_meta("alto", rz.altezza); o.set_meta("pieno", not q.is_empty())
	if q.is_empty(): rz.visible = false
	else:
		var v: CPUParticles3D = fx.em.vapore.duplicate(); o.add_child(v); v.emission_box_extents = Vector3(rz.raggio, rz.altezza * 0.2, rz.raggio); v.position = Vector3(0, Rampa.PIANO + rz.altezza * 0.3, 0); v.amount = 36; v.emitting = true
	if guasta:
		rz.visible = false; var ne: CPUParticles3D = fx.em.nero.duplicate(); o.add_child(ne); ne.position = Vector3(0, 7, 0); ne.amount = 60; ne.scale_amount_min = 1.0; ne.scale_amount_max = 2.4; ne.emitting = true
		for c in ra.torre.find_children("*", "MeshInstance3D", true, false): c.material_override = Utile.mat(Color(0.10, 0.09, 0.085), 0.95)
		ra.torre.rotation.z = 0.06

# ------------------------------------------------------------------ le inquadrature
## "" panoramica, una zona, oppure "missione" (la rampa del lancio k). riga: quota sullo schermo dove poggiano i pezzi
func vai(z: String, dur := 1.6) -> void:
	zona = z; var as_ := get_viewport().get_visible_rect().size.aspect(); cam.automatica = true
	match z:
		"": _su(Vector3(0, 10, -40), 0.12, 0.27, 272.0 * maxf(1.0, 1.6 / as_), 42, dur)
		"missione":
			var p: Vector3 = RAMPE_P[clampi(missione_k, 0, 2)]; var alto := 40.0
			if missione_k < rampe_n.size() and rampe_n[missione_k]: alto = rampe_n[missione_k].get_meta("alto", 40.0)
			_su(p + Vector3(cos(0.42), 0, -sin(0.42)) * alto * 0.2 + Vector3(0, 6 - alto * 0.14, 0), 0.42, 0.10, 12 + alto * 3.7, 42, dur)
		"rampe": _su(RAMPE_P[1] + Vector3(0, 20, 0), 0.22, 0.07, 178 * maxf(1.0, 1.6 / as_), 42, dur)
		_:
			var q: Dictionary = ZONE[z]; var d := _dist(z)
			_su(q.p + Vector3(0, quota_vista(z, d), _zk(z)), 0.0, 0.055, d, 40, dur)
## distanza giusta per vedere tutta la fila, e tutta l'altezza sui telefoni larghi e bassi
func _largo(z: String) -> float: return ZONE[z].ids.size() * float(ZONE[z].passo) / (2.0 * tan(deg_to_rad(20.0)) * get_viewport().get_visible_rect().size.aspect()) * 1.02
func _dist(z: String) -> float: return maxf(_largo(z), {"razzi": 47.0, "capsule": 10.0, "moduli": 8.5}.get(z, 6.0) / (2.0 * tan(deg_to_rad(20.0)) * 0.60))
## quanta parte della larghezza occupa la fila: le schede stanno sotto i pezzi
func frazione(z: String) -> float: return clampf(_largo(z) / _dist(z), 0.4, 1.0) if z != "rampe" else 1.0
## i pezzi poggiano a un quarto dal fondo: sotto ci stanno le schede
func quota_vista(_z: String, d: float) -> float: return d * tan(deg_to_rad(20.0)) * 0.17
func _su(p: Vector3, y: float, i: float, d: float, f: float, dur: float) -> void:
	if dur <= 0.0: guarda = p; _g0 = p
	_g0 = guarda; _g1 = p; _gt = 0.0; _gd = maxf(dur, 0.01); cam.inquadra(y, i, d, f, Vector3.ZERO, dur)
var _g0 := Vector3.ZERO; var _g1 := Vector3.ZERO; var _gt := 1.0; var _gd := 1.0

func lavora(id: String) -> void:         # la ricerca: scintille sul pezzo
	var z := di_cosa(id); if z == "rampe": return
	var q: Dictionary = ZONE[z]; lavoro_p = q.p + Vector3(_xk(q, q.ids.find(id)), q.h * 0.2, _zk(z) + q.passo * 0.18); lavoro_t = t; suona("strappo", -18)
	var e: CPUParticles3D = fx.em.faville; var k: float = q.passo / 9.0; e.global_position = lavoro_p; e.amount = 60; e.emission_box_extents = Vector3.ONE * 0.1 * k; e.scale_amount_min = 0.025 * k; e.scale_amount_max = 0.07 * k; e.direction = Vector3(0, 0.6, 1); e.spread = 60; e.initial_velocity_min = 2 * k; e.initial_velocity_max = 6 * k; e.gravity = Vector3(0, -9, 0); e.lifetime = 1.1; e.one_shot = true; e.restart(); e.emitting = true

func avanza(dt: float) -> void:
	if _gt < 1.0: _gt = minf(1.0, _gt + dt / _gd); guarda = _g0.lerp(_g1, smoothstep(0.0, 1.0, _gt))
	elif cam.automatica and zona in ["", "rampe", "missione"]: cam.yaw += sin(t * 0.12) * dt * 0.010
	for f in furgoni:
		f.x += f.v * f.v0 * dt
		if absf(f.x) > 215.0: f.x = -215.0 * f.v0
		f.n.position = Vector3(f.x, 0.1, f.z); f.n.rotation.y = 0.0 if f.v0 > 0 else PI
	for b in bandiere: b.rotation.x = PI / 2 + 0.10 * sin(t * 2.1); b.rotation.y = 0.12 * sin(t * 1.7)
	for d in fasci: d.rotation.y = -0.5 + 0.6 * sin(t * 0.15)
	for c in cadenti.duplicate():
		if not is_instance_valid(c[0]): cadenti.erase(c); continue
		c[2] += dt / 1.1; c[0].position.y = c[1] + c[3] * (1.0 - smoothstep(0.0, 1.0, minf(1.0, c[2])))
		if c[2] >= 1.0: cadenti.erase(c)
	lampo.position = lavoro_p + Vector3(0, 0.5, 1.5); lampo.omni_range = 22.0; lampo.light_energy = (1.6 * absf(sin(t * 47.0)) if t - lavoro_t < 1.0 else 0.0)
