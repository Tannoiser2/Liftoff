class_name Traiettoria
extends Scena
## Il volo visto dalla mappa: il missile vero va da un punto all'altro della rotta, la camera lo segue e si avvicina.

const TC := Vector3(-8, -1.5, 0); const LC := Vector3(26, 3.6, -6); const RT := 8.0; const RL := 3.0
## i passi in cui ci si sposta davvero: solo prima di questi si mostra il tratto
const SPOSTA := ["orbita", "rotta", "rottap", "viaggio", "orbluna", "orbpian", "discesa", "decluna", "rottaterra", "viaggio2", "orbterra", "deorb"]
const NOMI := {"orbita": "Verso l'orbita terrestre", "rotta": "Si lascia l'orbita: rotta per la Luna", "rottap": "Si lascia l'orbita: rotta interplanetaria", "viaggio": "Quattrocentomila chilometri di vuoto", "orbluna": "La Luna si avvicina", "orbpian": "Il pianeta si avvicina", "discesa": "Giù, verso il suolo lunare", "decluna": "Dalla Luna all'orbita", "rottaterra": "Rotta verso casa", "viaggio2": "La Terra si fa più grande", "orbterra": "Di nuovo attorno alla Terra", "deorb": "Si esce dall'orbita"}
var passi: Array = []; var k := 0; var durata := 3.4; var fermo := false
var terra: Node3D; var meta: Node3D; var nave: Nave; var punti: Array = []; var lung: Array = []; var inizio := 0.0; var fine_ := 0.0; var f := 0.0; var pianeti := false; var altro_mondo := ""; var scia: MeshInstance3D; var scia_n := -1; var guida: MeshInstance3D; var pp := Vector3.ZERO; var etich: Array = []; var strato: CanvasLayer

func monta() -> void:
	var d := Vector3(0.55, 0.45, 0.75); spazio_nero(d); cam.pavimento = -1e9; cam.min_i = -1.0; cam.min_d = 4; cam.max_d = 90
	pianeti = x.tipo in ["marte", "venere"]; altro_mondo = x.tipo if pianeti else "luna_mappa"
	terra = pianeta("terra", RT, d, 0.2); add_child(terra); terra.position = TC; terra.rotation = Vector3(0.35, {"usa": 2.9, "urss": 0.9, "europa": 1.6, "asia": 0.1}[naz], 0.2)
	meta = pianeta(altro_mondo, RL, d, 0.4); add_child(meta); meta.position = LC
	_percorso(); var si := Utile.mat(Color(0.75, 0.70, 0.55), 0.6); si.emission_enabled = true; si.emission = Color(0.55, 0.45, 0.25)
	guida = MeshInstance3D.new(); guida.material_override = si; add_child(guida); _tratteggio()
	scia = MeshInstance3D.new(); var ms := Utile.mat(Stile.naz(naz), 0.5); ms.emission_enabled = true; ms.emission = Stile.naz(naz).lightened(0.25) * 0.9; scia.material_override = ms; add_child(scia)
	for q in passi.size():          # i punti di controllo, gli stessi della barra in basso
		var s := SphereMesh.new(); s.radius = 0.16; s.height = 0.32; var mt := Utile.mat(Stile.CREMA if q >= k else Stile.AMBRA, 0.5); mt.emission_enabled = true; mt.emission = mt.albedo_color * 0.5; Utile.pezzo(self, s, mt, punti[int(lung[q + 1])])
	var dove_: String = passi[k] if k < passi.size() and not fermo else (passi[k - 1] if k > 0 else "")
	nave = Nave.crea(x.mod, naz) if dove_ in ["discesa", "foto", "allunaggio", "passeggiata", "decluna"] and x.get("mod", "") != "" and x.get("caps", "") != "h" else Nave.insieme(x, naz, false); add_child(nave)
	if dove_ == "decluna" and nave.discesa: nave.discesa.visible = false
	nave.scale = Vector3.ONE * (1.5 / maxf(1.0, nave.alto - nave.basso))
	inizio = float(lung[k]); fine_ = float(lung[k + 1]) if k < passi.size() else inizio
	strato = CanvasLayer.new(); strato.layer = 0; add_child(strato)
	for q in [["Terra", TC + Vector3(0, -RT - 1.3, 0)], [{"marte": "Marte", "venere": "Venere"}.get(altro_mondo, "Luna"), LC + Vector3(0, -RL - 1.1, 0)]]:
		var l := Stile.lab(q[0], 17, Stile.CREMA, Stile.grasso); l.add_theme_constant_override("outline_size", 6); l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85)); strato.add_child(l); etich.append([l, q[1]])
	if fermo: f = 1.0; inizio = float(lung[k]); fine_ = inizio; _posa(0.01); cam.inquadra(0.12, 0.2, 44.0 * maxf(1.0, 1.6 / get_viewport().get_visible_rect().size.aspect()), 40, (Vector3(8.5, 1.2, 0) - pp) * 0.85); cam.inquadra(0.22, 0.2, 16, 42, Vector3.ZERO, 5.0); return
	_posa(0.0); var largo: bool = punti[int(inizio)].distance_to(punti[int(fine_)]) > 8.0
	cam.inquadra(0.10, 0.22, 44 if largo else 26, 38, (Vector3(8.5, 1.2, 0) - pp) * (0.8 if largo else 0.25)); cam.inquadra(0.32, 0.16, 11, 42, Vector3.ZERO, durata * 0.62)
	_a(0.15, func(): di(NOMI.get(passi[k], ""))); _a(0.1, func(): suona("motori", -20)); fine(durata)

func soggetto() -> Vector3: return pp

# ------------------------------------------------------------------ la geometria della rotta
func _orb(c: Vector3, r: float, a: float, incl := 0.35) -> Vector3: return c + Vector3(cos(a) * r, sin(a) * r * sin(incl), sin(a) * r * cos(incl))
func _bez(a: Vector3, b: Vector3, c: Vector3, e: Vector3, q: float) -> Vector3: return a.bezier_interpolate(b, c, e, q)
func _via(p: String, q: float) -> Vector3:
	var t0 := _orb(TC, 10.6, -0.5); var l0 := _orb(LC, 4.6, 2.5)
	match p:
		"decollo": return _orb(TC, lerpf(8.0, 9.4, q), lerpf(1.2, 1.9, q))
		"orbita": return _orb(TC, lerpf(9.4, 10.6, minf(1.0, q * 2.0)), lerpf(1.9, TAU - 0.9, q))
		"attivita", "acceso", "attracco", "eva", "attterra", "aggancio":
			if p == "attracco" and _visto("rotta"): return _out(lerpf(0.86, 0.90, q))
			return _orb(TC, 10.6, lerpf(TAU - 0.9, TAU - 0.9 + 0.35, q))
		"rotta", "rottap": return _out(lerpf(0.0, 0.34, q))
		"viaggio": return _out(lerpf(0.34, 0.86, q))
		"orbluna", "orbpian": return _out(lerpf(0.86, 1.0, q * 2.0)) if q < 0.5 else _orb(LC, 4.6, lerpf(2.5, 5.2, q * 2.0 - 1.0))
		"attluna", "attpian", "attracco2": return _orb(LC, 4.6, lerpf(5.2, 5.6, q))
		"discesa": return _orb(LC, lerpf(4.6, 3.6, q), lerpf(5.2, 7.1, q))
		"foto": return _orb(LC, lerpf(3.6, 3.3, q), lerpf(7.1, 7.4, q))
		"allunaggio", "passeggiata": return _orb(LC, lerpf(3.3, 3.06, q) if p == "allunaggio" else 3.06, lerpf(7.4, 7.6, q if p == "allunaggio" else 1.0))
		"decluna": return _orb(LC, lerpf(3.06, 4.6, q), lerpf(7.6, 10.2, q))
		"rottaterra": return _in(lerpf(0.0, 0.30, q))
		"viaggio2": return _in(lerpf(0.30, 0.88, q))
		"orbterra": return _in(lerpf(0.88, 1.0, q * 2.0)) if q < 0.5 else _orb(TC, 10.6, lerpf(0.4, 2.4, q * 2.0 - 1.0))
		"deorb": return _orb(TC, lerpf(10.6, 9.4, q), lerpf(2.4, 3.6, q))
		"rientro": return _orb(TC, lerpf(9.4, 8.35, q), lerpf(3.6, 4.1, q))
		"recupero": return _orb(TC, lerpf(8.35, 8.02, q), lerpf(4.1, 4.2, q))
	return t0.lerp(l0, 0.0)
func _visto(p: String) -> bool: return p in passi.slice(0, _qui)
var _qui := 0
func _out(q: float) -> Vector3: var a := _orb(TC, 10.6, TAU - 0.9); var b := _orb(LC, 4.6, 2.5); return _bez(a, a + Vector3(9, 6.5, 5), b + Vector3(-9, 7, 5), b, q)
func _in(q: float) -> Vector3: var a := _orb(LC, 4.6, 10.2 if _visto("decluna") else 5.6); var b := _orb(TC, 10.6, 0.4); return _bez(a, a + Vector3(-7, -8, 5), b + Vector3(12, -7, 7), b, q)

func _percorso() -> void:
	punti = [_via("decollo", 0.0)]; lung = [0]; var p0: Vector3 = punti[0]
	for z in passi.size():
		_qui = z; var n := 26 if passi[z] in SPOSTA else 8; var sal: Vector3 = p0 - _via(passi[z], 0.0)
		for j in range(1, n + 1): var q := j / float(n); punti.append(_via(passi[z], q) + sal * (1.0 - smoothstep(0.0, 0.7, q)))
		p0 = punti[-1]; lung.append(punti.size() - 1)

func _tratteggio() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(int(lung[mini(k, passi.size())]), punti.size() - 1): if j % 2 == 0 and punti[j].distance_to(punti[j + 1]) > 0.02: Utile.trave(st, punti[j], punti[j].lerp(punti[j + 1], 0.8), 0.05)
	Utile.trave(st, Vector3(0, -200, 0), Vector3(0, -200.1, 0), 0.01); guida.mesh = st.commit()
func _dove(s: float) -> Vector3: var a := clampi(int(s), 0, punti.size() - 1); var b := mini(a + 1, punti.size() - 1); return (punti[a] as Vector3).lerp(punti[b], s - a)

func _posa(dt: float) -> void:
	var s := lerpf(inizio, fine_, smoothstep(0.0, 1.0, f)); pp = _dove(s); var av := (_dove(minf(s + 0.6, punti.size() - 1.0)) - _dove(maxf(0.0, s - 0.6))); av = av.normalized() if av.length() > 0.001 else Vector3.RIGHT
	var lat := av.cross(Vector3.UP).normalized() if absf(av.y) < 0.98 else Vector3.RIGHT; var sc := nave.scale.x; nave.basis = Basis(lat, av, lat.cross(av)).orthonormalized().scaled(Vector3.ONE * sc); nave.position = pp
	nave.accendi(not fermo); nave.anima(dt, 0.8)
	if int(s) != scia_n:
		scia_n = int(s); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); Utile.trave(st, Vector3(0, -200, 0), Vector3(0, -200.1, 0), 0.01)
		for j in range(0, scia_n): if punti[j].distance_to(punti[j + 1]) > 0.02: Utile.trave(st, punti[j], punti[j + 1], 0.10)
		scia.mesh = st.commit()

func avanza(dt: float) -> void:
	terra.get_node("globo").rotate_y(dt * 0.02); meta.get_node("globo").rotate_y(dt * 0.01)
	if not fermo: f = clampf((t - 0.2) / maxf(0.1, durata - 0.5), 0.0, 1.0)
	_posa(dt)
	if t < 0.12: return
	for e in etich: e[0].visible = not cam.is_position_behind(e[1]); e[0].position = cam.unproject_position(e[1]) - e[0].size / 2
