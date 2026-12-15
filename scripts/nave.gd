class_name Nave
extends Node3D
## Veicoli spaziali costruiti a codice: capsule, moduli, satelliti, astronauti. L'asse lungo e' Y, il muso guarda in alto.
## Servono alle scene dei voli e alle miniature dei programmi.

const PELLE := {"usa": Color(0.86, 0.87, 0.88), "urss": Color(0.55, 0.62, 0.50), "europa": Color(0.82, 0.86, 0.92), "asia": Color(0.90, 0.80, 0.62)}
const SEGNO := {"usa": Color(0.70, 0.16, 0.14), "urss": Color(0.70, 0.15, 0.10), "europa": Color(0.16, 0.30, 0.62), "asia": Color(0.72, 0.20, 0.12)}
var id := ""; var naz := "usa"
var fiamme: Array[MeshInstance3D] = []
var pannelli: Array[Node3D] = []
var gambe: Array[Node3D] = []
var alto := 2.0          # quota del muso
var basso := 0.0         # quota della coda
var raggio := 1.0
var discesa: Node3D      # stadio di discesa (resta sulla Luna)
var salita: Node3D
var _ora := 0.0

static func crea(quale: String, n := "usa") -> Nave:
	var v := Nave.new(); v.id = quale; v.naz = n
	match quale:
		"a": v._sfera() if n == "urss" else v._mercury()
		"b": v._soyuz(0.62) if n == "urss" else v._gemini()
		"c": v._soyuz(0.86) if n in ["urss", "asia"] else v._apollo()
		"h": v._quattro()
		"f": v._navetta()
		"e": v._modulo1()
		"d": v._modulo2()
		"sat": v._satellite()
		"int": v._inter()
		"son": v._sonda()
		"att": v._bersaglio()
		"F": v._spinta(1.0)
		"eva": v._tuta("tuta_spazio")
		"luna": v._tuta("tuta_luna")
		"ast": v._tuta("tuta_cabina")
		"foto": v._camera()
	return v

func _m(c: Color, ruv := 0.55, met := 0.1, t := "") -> StandardMaterial3D:
	return Utile.mat(c, ruv, met, load("res://tex/%s" % t) if t != "" else null)
func _pelle() -> StandardMaterial3D: return _m(PELLE[naz], 0.5, 0.15)
func _oro() -> StandardMaterial3D: return _m(Color(0.72, 0.50, 0.16), 0.38, 0.55)
func _scuro() -> StandardMaterial3D: return _m(Color(0.13, 0.14, 0.15), 0.6, 0.2)
func _ferro() -> StandardMaterial3D: return _m(Color(0.46, 0.47, 0.49), 0.42, 0.55)
func _sole() -> StandardMaterial3D: return _m(Color(0.10, 0.15, 0.36), 0.3, 0.4)
func _segno() -> StandardMaterial3D: return _m(SEGNO[naz], 0.55)

func _fiamma(p: Vector3, sc: float, padre: Node3D = self) -> void:
	var m := ShaderMaterial.new(); m.shader = load("res://shader/fiamma.gdshader")
	m.set_shader_parameter("rumore", load("res://tex/rumore.png")); m.set_shader_parameter("caldo", Color(0.85, 0.9, 1.0)); m.set_shader_parameter("freddo", Color(0.42, 0.45, 0.85))
	var f := Utile.pezzo(padre, Utile.tornio([Vector2(0.4, -9), Vector2(1.5, -6), Vector2(1.6, -3), Vector2(0.75, 0)], 20), m, p)
	f.scale = Vector3.ONE * sc; f.set_meta("sc", sc); f.visible = false; f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; fiamme.append(f)

func _ugello(p: Vector3, r: float, padre: Node3D = self) -> void:
	Utile.pezzo(padre, Utile.tornio([Vector2(r, -r * 1.5), Vector2(r * 0.8, -r * 0.9), Vector2(r * 0.36, 0.0)], 24, 0, TAU, true), _ferro(), p)
	_fiamma(p + Vector3(0, -r * 1.4, 0), r, padre)

func _ali(y: float, r: float, lungo: float, largo: float, n := 2, padre: Node3D = self) -> void:
	for k in n:
		var a := TAU * k / n
		var o := Node3D.new(); o.rotation.y = a; o.position.y = y; padre.add_child(o); pannelli.append(o)
		Utile.scatola(o, Vector3(lungo, largo, 0.05), Vector3(r + 0.25 + lungo / 2, 0, 0), _sole())
		for q in 5: Utile.scatola(o, Vector3(0.035, largo + 0.04, 0.07), Vector3(r + 0.25 + lungo * q / 4.0, 0, 0), _ferro())
		Utile.scatola(o, Vector3(lungo, 0.035, 0.07), Vector3(r + 0.25 + lungo / 2, 0, 0), _ferro())
		Utile.scatola(o, Vector3(0.5, 0.07, 0.07), Vector3(r + 0.1, 0, 0), _ferro())

func _cabina(r: float, h: float, y: float, padre: Node3D = self) -> void:
	# la capsula di rientro: cono occidentale, campana sovietica
	var mc := _m(PELLE[naz].lightened(0.1), 0.5, 0.25, "capsula.jpg")
	mc.albedo_color = {"usa": Color(1.6, 1.6, 1.62), "urss": Color(1.5, 1.6, 1.35), "europa": Color(1.9, 1.95, 2.0), "asia": Color(2.0, 1.75, 1.4)}[naz]
	Utile.pezzo(padre, Utile.tornio([Vector2(0.0, -0.18 * r), Vector2(r * 0.6, -0.11 * r), Vector2(r, 0.03)], 36), _m(Color(0.24, 0.16, 0.11), 0.9), Vector3(0, y, 0))
	if naz == "urss": Utile.pezzo(padre, Utile.tornio([Vector2(r, 0.0), Vector2(r, h * 0.35), Vector2(r * 0.86, h * 0.65), Vector2(r * 0.5, h * 0.93), Vector2(r * 0.34, h)], 40), mc, Vector3(0, y, 0))
	else: Utile.pezzo(padre, Utile.tornio([Vector2(r, 0.0), Vector2(r * 0.4, h * 0.82), Vector2(r * 0.36, h)], 40), mc, Vector3(0, y, 0))
	Utile.pezzo(padre, Utile.tornio([Vector2(r * 0.37, h), Vector2(r * 0.35, h + r * 0.3), Vector2(0, h + r * 0.34)], 28), _ferro(), Vector3(0, y, 0))
	alto = maxf(alto, y + h + r * 0.34)

func _capsula(r: float, h: float, servizio: float) -> void:
	raggio = r
	if servizio > 0.0:
		var sm := _m(Color(1.9, 1.9, 1.9) if naz != "urss" else Color(1.0, 1.1, 0.95), 0.4, 0.3, "capsula.jpg")
		Utile.pezzo(self, Utile.tornio([Vector2(r * 0.92, -servizio), Vector2(r, -servizio + 0.15), Vector2(r, -0.1)], 40), sm)
		Utile.pezzo(self, Utile.tornio([Vector2(0, -servizio + 0.02), Vector2(r * 0.92, -servizio)], 32, 0, TAU, true), _scuro())
		Utile.pezzo(self, Utile.tornio([Vector2(r + 0.02, -servizio * 0.5 - 0.12), Vector2(r + 0.02, -servizio * 0.5 + 0.12)], 40), _segno())
		for k in 4:
			var a := TAU * k / 4 + 0.4
			Utile.scatola(self, Vector3(0.18, 0.4, 0.18), Vector3(cos(a) * (r + 0.06), -servizio * 0.28, sin(a) * (r + 0.06)), _ferro())
		_ugello(Vector3(0, -servizio, 0), r * 0.42)
		basso = -servizio - r * 0.6
		if naz != "usa": _ali(-servizio * 0.5, r, r * 2.6, servizio * 0.4)
	else: basso = -0.2 * r
	_cabina(r, h, 0.0)
	if id == "a":
		for k in 3: var a := TAU * k / 3; _ugello(Vector3(cos(a) * 0.3, -0.32, sin(a) * 0.3), 0.17)
		Utile.pezzo(self, Utile.tornio([Vector2(0.62, -0.5), Vector2(0.66, -0.18)], 24), _ferro()); basso = -0.6

func _quattro() -> void:
	raggio = 2.4; discesa = Node3D.new(); salita = Node3D.new(); add_child(discesa); add_child(salita)
	var b := _m(Color(1.8, 1.8, 1.8) if naz != "urss" else Color(1.0, 1.1, 0.95), 0.45, 0.2, "capsula.jpg")
	Utile.pezzo(discesa, Utile.tornio([Vector2(2.1, -7.5), Vector2(2.4, -7.2), Vector2(2.4, -4.2), Vector2(2.2, -4.0)], 40), _oro())
	Utile.pezzo(discesa, Utile.tornio([Vector2(0, -7.45), Vector2(2.1, -7.5)], 32, 0, TAU, true), _scuro())
	_ugello(Vector3(0, -7.4, 0), 0.8, discesa)
	for k in 4: _gamba(discesa, TAU * k / 4 + PI / 4, 2.3, -4.6, 4.6, -9.6)
	Utile.pezzo(salita, Utile.tornio([Vector2(2.1, -3.9), Vector2(2.3, -3.7), Vector2(2.3, -0.1)], 40), b)
	Utile.pezzo(salita, Utile.tornio([Vector2(2.32, -2.1), Vector2(2.32, -1.7)], 40), _segno())
	_ugello(Vector3(0, -3.9, 0), 0.6, salita)
	_cabina(2.3, 2.6, 0.0, salita); basso = -9.7

func _gamba(p: Node3D, a: float, r: float, y: float, r2: float, y2: float) -> void:
	var g := Node3D.new(); p.add_child(g); gambe.append(g)
	var d := Vector3(cos(a), 0, sin(a)); var t := d.cross(Vector3.UP)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var piede := d * r2 + Vector3(0, y2, 0)
	Utile.trave(st, d * r + Vector3(0, y, 0), piede, 0.14)
	for s in [-1.0, 1.0]: Utile.trave(st, d * r * 0.9 + t * s * r * 0.45 + Vector3(0, y - (y - y2) * 0.4, 0), d * r2 * 0.88 + Vector3(0, y2 + (y - y2) * 0.2, 0), 0.08)
	Utile.pezzo(g, st.commit(), _oro())
	Utile.pezzo(g, Utile.tornio([Vector2(0.0, -0.06), Vector2(0.42, 0.0), Vector2(0.34, 0.1), Vector2(0, 0.14)], 20), _oro(), piede)

func _modulo2() -> void:
	raggio = 2.1; discesa = Node3D.new(); salita = Node3D.new(); add_child(discesa); add_child(salita)
	var d := _glb("lem", discesa); var sp: Node3D = d["su"]; discesa.remove_child(sp); salita.add_child(sp)
	_fiamma(Vector3(0, -2.2, 0), 0.75, discesa); _fiamma(Vector3(0, 0.0, 0), 0.42, salita); alto = 3.9; basso = -2.55

func _modulo1() -> void:
	raggio = 1.3; discesa = Node3D.new(); salita = Node3D.new(); add_child(discesa); add_child(salita)
	Utile.pezzo(discesa, Utile.tornio([Vector2(1.0, -1.2), Vector2(1.3, -1.1), Vector2(1.3, -0.5), Vector2(1.0, -0.4), Vector2(0, -0.38)], 6), _oro())
	_ugello(Vector3(0, -1.2, 0), 0.5, discesa)
	for k in 4: _gamba(discesa, TAU * k / 4 + PI / 4, 1.1, -0.5, 2.5, -2.6)
	var s := SphereMesh.new(); s.radius = 1.05; s.height = 2.1; Utile.pezzo(salita, s, _pelle(), Vector3(0, 0.7, 0))
	var v := SphereMesh.new(); v.radius = 0.62; v.height = 0.8; Utile.pezzo(salita, v, _m(Color(0.05, 0.07, 0.10), 0.12, 0.3), Vector3(0, 0.9, 0.62))
	Utile.pezzo(salita, Utile.tornio([Vector2(1.07, -0.12), Vector2(1.07, 0.06)], 32), _segno(), Vector3(0, 0.55, 0))
	Utile.pezzo(salita, Utile.tornio([Vector2(0.42, 1.6), Vector2(0.4, 2.0), Vector2(0, 2.02)], 24), _ferro())
	for k in 2: var t := SphereMesh.new(); t.radius = 0.42; t.height = 0.84; Utile.pezzo(salita, t, _oro(), Vector3(1.1 if k else -1.1, 0.1, -0.3))
	_ugello(Vector3(0, -0.3, 0), 0.3, salita); alto = 2.0; basso = -2.6

func _navetta() -> void:
	raggio = 1.5; var d := _glb("navetta"); for k in d: d[k].rotation.y = PI
	for q in [Vector3(0, -3.5, 0.5), Vector3(0.4, -3.5, -0.1), Vector3(-0.4, -3.5, -0.1)]: _fiamma(q, 0.3)
	alto = 3.6; basso = -3.7

func _satellite() -> void:
	var s := SphereMesh.new(); s.radius = 0.6; s.height = 1.2; raggio = 0.6
	Utile.pezzo(self, s, _m(PELLE[naz].lightened(0.05), 0.28, 0.6)); Utile.pezzo(self, Utile.tornio([Vector2(0.61, -0.05), Vector2(0.61, 0.05)], 32), _ferro())
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 4: var a := TAU * k / 4 + 0.4; Utile.trave(st, Vector3(cos(a) * 0.4, -0.3, sin(a) * 0.4), Vector3(cos(a) * 1.5, -2.3, sin(a) * 1.5), 0.045)
	Utile.pezzo(self, st.commit(), _ferro()); alto = 0.6; basso = -2.3

func _parabola(p: Vector3, r: float, rot: Vector3) -> void:
	Utile.pezzo(self, Utile.tornio([Vector2(0.04, 0), Vector2(r * 0.55, r * 0.16), Vector2(r, r * 0.45)], 28, 0, TAU, true), _pelle(), p, rot)

func _inter() -> void:
	raggio = 0.9; _glb("orbiter"); _ugello(Vector3(0, -2.2, 0), 0.25); alto = 1.5; basso = -2.6

func _sonda() -> void:
	raggio = 1.0
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 3:
		var a := TAU * k / 3; var b := TAU * (k + 1) / 3
		for y in [-0.6, 0.5]: Utile.trave(st, Vector3(cos(a), 0, sin(a)) * 0.9 + Vector3(0, y, 0), Vector3(cos(b), 0, sin(b)) * 0.9 + Vector3(0, y, 0), 0.09)
		Utile.trave(st, Vector3(cos(a) * 0.9, -0.6, sin(a) * 0.9), Vector3(cos(a) * 0.9, 0.5, sin(a) * 0.9), 0.09)
		Utile.trave(st, Vector3(cos(a) * 0.9, 0.5, sin(a) * 0.9), Vector3(0, 1.5, 0), 0.07)
		_gamba(self, a, 0.9, -0.3, 1.9, -1.5)
	Utile.trave(st, Vector3(0, 1.4, 0), Vector3(0, 2.6, 0), 0.09); Utile.pezzo(self, st.commit(), _ferro())
	var t := SphereMesh.new(); t.radius = 0.55; t.height = 1.1; Utile.pezzo(self, t, _oro())
	Utile.scatola(self, Vector3(1.1, 1.0, 0.06), Vector3(0.62, 2.5, 0), _sole()); _parabola(Vector3(-0.5, 2.3, 0), 0.45, Vector3(0, 0, 0.6))
	Utile.scatola(self, Vector3(0.45, 0.4, 0.4), Vector3(0.5, 0.0, 0.6), _segno()); _ugello(Vector3(0, -0.6, 0), 0.3); alto = 2.9; basso = -1.5

func _bersaglio() -> void:
	raggio = 0.75; _glb("agena"); alto = 1.25; basso = -6.2; _fiamma(Vector3(0, -6.0, 0), 0.35)
	if naz in ["europa", "asia"]: _ali(-3.0, 0.75, 2.2, 0.9)

func _spinta(r: float) -> void:
	raggio = r
	Utile.pezzo(self, Utile.tornio([Vector2(r * 0.8, -1.3), Vector2(r, -1.1), Vector2(r, 0.9), Vector2(r * 0.9, 1.0), Vector2(0, 1.01)], 32), _pelle())
	Utile.pezzo(self, Utile.tornio([Vector2(0, -1.29), Vector2(r * 0.8, -1.3)], 32, 0, TAU, true), _scuro()); Utile.pezzo(self, Utile.tornio([Vector2(r + 0.01, 0.4), Vector2(r + 0.01, 0.65)], 32), _segno())
	for k in 4: var a := TAU * k / 4; var t := SphereMesh.new(); t.radius = 0.32; t.height = 0.64; Utile.pezzo(self, t, _oro(), Vector3(cos(a) * r, -0.6, sin(a) * r))
	_ugello(Vector3(0, -1.3, 0), r * 0.55); alto = 1.0; basso = -2.2

func _camera() -> void:
	Utile.scatola(self, Vector3(1.6, 1.1, 0.9), Vector3.ZERO, _pelle()); Utile.pezzo(self, Utile.tornio([Vector2(0.42, 0), Vector2(0.5, 0.9), Vector2(0.42, 0.9), Vector2(0.38, 0.6)], 32, 0, TAU, true), _scuro(), Vector3(0, 0, 0.4), Vector3(PI / 2, 0, 0))
	var v := SphereMesh.new(); v.radius = 0.4; v.height = 0.3; Utile.pezzo(self, v, _m(Color(0.1, 0.14, 0.3), 0.1, 0.5), Vector3(0, 0, 1.0), Vector3(PI / 2, 0, 0))
	Utile.scatola(self, Vector3(0.6, 0.3, 0.5), Vector3(-0.3, 0.7, 0), _ferro()); Utile.scatola(self, Vector3(1.62, 0.16, 0.92), Vector3(0, -0.3, 0), _segno()); alto = 0.9; basso = -0.6

# ------------------------------------------------------------------ i modelli veri della NASA (vedi tools/modelli_nasa.py)
static var _pronti := {}
## aggiunge i pezzi di un modello; chiave = nome del pezzo. tinta schiarisce o colora le superfici chiare secondo la nazione.
func _glb(nome: String, padre: Node3D = self, sc := 1.0, pos := Vector3.ZERO) -> Dictionary:
	if not _pronti.has(nome): _pronti[nome] = load("res://modelli/%s.glb" % nome)
	var r: Node3D = _pronti[nome].instantiate(); var d := {}
	for c in r.find_children("*", "MeshInstance3D", true, false):
		if c.skin: continue
		c.owner = null; c.get_parent().remove_child(c); padre.add_child(c); c.transform = Transform3D(Basis.from_scale(Vector3.ONE * sc), pos) * c.transform; d[str(c.name)] = c; _vernice(c)
	r.free(); return d
const TINTA := {"usa": Color(1, 1, 1), "urss": Color(0.88, 0.93, 0.80), "europa": Color(0.88, 0.95, 1.0), "asia": Color(1.0, 0.93, 0.80)}
static var _vernici := {}        # una sola copia per materiale e nazione
func _vernice(c: MeshInstance3D, t := Color(0, 0, 0, 0)) -> void:
	if t.a == 0: t = TINTA[naz]
	for k in c.mesh.get_surface_count():
		var m := c.mesh.surface_get_material(k) as BaseMaterial3D
		if m == null: continue
		var ch := [m, t, naz]
		if not _vernici.has(ch):
			var q: BaseMaterial3D = m.duplicate()
			if m.albedo_texture:      # scritte e bandiere della nazione giusta (tools/insegne.py)
				var ins := "res://tex/ins_%s_%s.jpg" % [naz, m.albedo_texture.resource_path.get_file().get_basename()]
				if ResourceLoader.exists(ins): q.albedo_texture = load(ins)
			q.albedo_color = Color(m.albedo_color.r * t.r, m.albedo_color.g * t.g, m.albedo_color.b * t.b, m.albedo_color.a)
			if "guscio" in m.resource_name: q.albedo_color = {"usa": Color(0.80, 0.82, 0.84), "urss": Color(0.82, 0.40, 0.14), "europa": Color(0.16, 0.30, 0.58), "asia": Color(0.80, 0.74, 0.60)}[naz]
			q.metallic = minf(m.metallic, 0.35); q.roughness = maxf(m.roughness, 0.42); q.metallic_specular = 0.35; q.cull_mode = BaseMaterial3D.CULL_DISABLED; _vernici[ch] = q
		c.set_surface_override_material(k, _vernici[ch])
func _fascia(y: float, r: float, h := 0.10) -> void: Utile.pezzo(self, Utile.tornio([Vector2(r, y - h), Vector2(r, y + h)], 40), _segno())

func _mercury() -> void:
	_glb("mercury"); raggio = 0.95; alto = 2.3; basso = -0.55
	for k in 3: var a := TAU * k / 3; _fiamma(Vector3(cos(a) * 0.2, -0.42, sin(a) * 0.2), 0.16)
func _gemini() -> void:
	_glb("gemini"); raggio = 1.1; alto = 3.0; basso = -2.5; _fiamma(Vector3(0, -2.3, 0), 0.42)
	if naz != "usa": _ali(-1.6, 1.25, 2.6, 0.9)
func _apollo() -> void:
	_glb("apollo"); raggio = 1.75; alto = 2.05; basso = -6.1; _fiamma(Vector3(0, -5.9, 0), 0.75)
	if naz != "usa": _ali(-2.6, 1.8, 4.0, 1.5)
func _soyuz(q: float) -> void:
	_glb("soyuz", self, q); raggio = 1.35 * q; alto = 4.3 * q; basso = -3.4 * q; _fiamma(Vector3(0, -3.2 * q, 0), 0.5 * q)
func _sfera() -> void:          # la prima capsula sovietica: sfera, strumenti, retrorazzo
	raggio = 1.15; var s := SphereMesh.new(); s.radius = 1.15; s.height = 2.3; s.radial_segments = 48; s.rings = 24
	var m := _m(Color(1.25, 1.28, 1.22), 0.45, 0.25, "capsula.jpg"); Utile.pezzo(self, s, m, Vector3(0, 0.9, 0))
	for a in [0.0, 2.1, 4.2]: var o := Utile.pezzo(self, Utile.tornio([Vector2(0, 0.03), Vector2(0.28, 0.0), Vector2(0.34, -0.06)], 24), _ferro()); o.rotation = Vector3(PI / 2 - 0.2, a, 0); o.position = Vector3(0, 0.9, 0) + Vector3(sin(a) * 0.98, 0.2, cos(a) * 0.98) * 1.15
	Utile.pezzo(self, Utile.tornio([Vector2(0.55, -1.75), Vector2(1.15, -0.75), Vector2(1.2, -0.55), Vector2(0.95, -0.15)], 40), _m(Color(0.42, 0.46, 0.40), 0.5, 0.35))
	Utile.pezzo(self, Utile.tornio([Vector2(1.21, -0.72), Vector2(1.21, -0.58)], 40), _segno())
	for k in 14: var a := TAU * k / 14; var b := SphereMesh.new(); b.radius = 0.17; b.height = 0.34; b.radial_segments = 16; b.rings = 8; Utile.pezzo(self, b, _pelle() if k % 3 else _oro(), Vector3(cos(a) * 0.98, -0.22, sin(a) * 0.98))
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 4: var a := TAU * k / 4 + 0.4; Utile.trave(st, Vector3(cos(a) * 1.0, -0.4, sin(a) * 1.0), Vector3(cos(a) * 2.3, 0.5, sin(a) * 2.3), 0.03)
	for k in 4: var a := TAU * k / 4 + 1.2; Utile.trave(st, Vector3(cos(a) * 1.0, -0.2, sin(a) * 1.0), Vector3(cos(a) * 0.9, 1.75, sin(a) * 0.9) * 1.06, 0.05)
	Utile.pezzo(self, st.commit(), _ferro()); _ugello(Vector3(0, -1.7, 0), 0.34); alto = 2.1; basso = -2.2

var ossa: Skeleton3D
var _riposo := {}
func _tuta(nome: String) -> void:
	raggio = 0.5; alto = 1.95; basso = 0.0
	if not _pronti.has(nome): _pronti[nome] = load("res://modelli/%s.glb" % nome)
	var r: Node3D = _pronti[nome].instantiate(); add_child(r); ossa = r.find_children("*", "Skeleton3D", true, false)[0]
	var t: Color = {"usa": Color(1, 1, 1), "urss": Color(0.94, 0.90, 0.80), "europa": Color(0.88, 0.95, 1.0), "asia": Color(1.0, 0.93, 0.80)}[naz]
	for c in r.find_children("*", "MeshInstance3D", true, false): _vernice(c, t)
	for k in ossa.get_bone_count(): _riposo[ossa.get_bone_name(k)] = k
## il gesto in corso: si cambia con `gesto`, il corpo ci arriva da solo con dolcezza
var gesto := "fermo"; var ritmo := 1.0; var ampio := 1.0; var _fase := 0.0; var _dolce := 1.0
func _process(dt: float) -> void:
	if ossa == null: set_process(false); return
	_fase += dt * ritmo; posa(gesto, _fase, ampio, minf(1.0, dt * 6.0) if _fase > dt * ritmo * 1.5 + 0.0001 else 1.0)
## ruota un osso attorno agli assi del corpo: x avanti/indietro, y torsione, z di lato
func osso(n: String, rot: Vector3) -> void:
	if not _riposo.has(n): return
	var k: int = _riposo[n]; var gl := ossa.get_bone_global_rest(k).basis.orthonormalized(); var lo := ossa.get_bone_rest(k).basis.orthonormalized()
	var qt := (lo * gl.inverse() * Basis.from_euler(rot) * gl).get_rotation_quaternion()
	ossa.set_bone_pose_rotation(k, ossa.get_bone_pose_rotation(k).slerp(qt, _dolce))
## pose: fermo, cammina (f = fase), galleggia, seduto, saluta, molle, lavora, aggrappa
func posa(q: String, f := 0.0, a := 1.0, dolce := 1.0) -> void:
	if ossa == null: return
	_dolce = dolce
	var g: float = {"eva": -1.05, "luna": 0.0, "ast": 0.05}[id]   # nella tuta da passeggiata le braccia nascono aperte: si abbassano
	for s in [["S", 1.0], ["D", -1.0]]:
		var l: String = s[0]; var v: float = s[1]; var br := Vector3(0, 0, g * v); var av := Vector3.ZERO; var co := Vector3.ZERO; var ti := Vector3.ZERO; var o := sin(f) * v
		match q:
			"cammina": co = Vector3(-0.55 * o * a, 0, 0); ti = Vector3(maxf(0.0, 0.15 + 0.75 * sin(f + 1.2) * v) * a, 0, 0); br += Vector3(0.45 * o * a, 0, 0); av = Vector3(-0.35, 0, 0)
			"galleggia": co = Vector3(-0.42 + 0.10 * sin(f * 0.6 + v), 0, 0.14 * v); ti = Vector3(0.62 + 0.10 * sin(f * 0.5 + v * 2.0), 0, 0); br += Vector3(-0.45 + 0.12 * sin(f * 0.7 + v), 0, 0.35 * v); av = Vector3(-0.45, 0, 0)
			"seduto": co = Vector3(-1.45, 0, 0.06 * v); ti = Vector3(1.35, 0, 0); br += Vector3(-0.35, 0, -0.1 * v); av = Vector3(-0.75, 0, 0)
			"saluta":
				co = Vector3(-0.3, 0, 0.08 * v); ti = Vector3(0.4, 0, 0)
				if v > 0 and id == "eva": br = Vector3(0, 0, 0.75 + 0.12 * sin(f * 4.0)); av = Vector3(0, 0, 0.9 + 0.35 * sin(f * 4.0))
				elif v > 0: br = Vector3(-1.55, 0, 0.35); av = Vector3(-0.9, 0, 0.35 * sin(f * 4.0))
			"molle": co = Vector3(-0.2 + 0.05 * sin(f), 0, 0.2 * v); ti = Vector3(0.35, 0, 0); br += Vector3(-0.8, 0, 0.5 * v); av = Vector3(-0.5, 0, 0)
			"lavora": co = Vector3(-0.35, 0, 0.12 * v); ti = Vector3(0.5, 0, 0); br += Vector3((-1.2 if id != "luna" else -0.55) + 0.12 * sin(f * 3.0 + v), 0, 0); av = Vector3(-0.35 + 0.2 * sin(f * 4.0 + v * 2.0), 0, 0)
			"aggrappa": co = Vector3(-0.25 + 0.25 * sin(f * 3.0 + v), 0, 0.1 * v); ti = Vector3(0.6, 0, 0); br += Vector3(-1.7 + 0.15 * sin(f * 5.0), 0, 0); av = Vector3(-0.3, 0, 0)
			_: br += Vector3(-0.08, 0, 0); av = Vector3(-0.18, 0, 0)
		osso("braccio" + l, br); osso("avambraccio" + l, av); osso("coscia" + l, co); osso("tibia" + l, ti)
	osso("testa", {"molle": Vector3(0.45, 0, 0.2), "seduto": Vector3(0.05, 0.05 * sin(f), 0)}.get(q, Vector3.ZERO)); osso("spina", Vector3(0.10 * a if q == "cammina" else 0.0, 0, 0))

## solo la cabina di rientro, con il fondo a quota 0 e raggio r; restituisce l'altezza
func cabina_vera(caps: String, r: float, padre: Node3D = self) -> float:
	if caps == "a" and naz == "urss":
		var sf := SphereMesh.new(); sf.radius = r; sf.height = r * 2; Utile.pezzo(padre, sf, _m(Color(1.25, 1.28, 1.22), 0.45, 0.25, "capsula.jpg"), Vector3(0, r * 0.9, 0)); return r * 1.9
	var q: Array = {"a": ["mercury", 0.944, 2.31], "b": ["gemini", 1.15, 2.98] if naz != "urss" else ["soyuz", 1.12, 2.1], "c": ["apollo", 1.77, 2.01] if not naz in ["urss", "asia"] else ["soyuz", 1.12, 2.1]}.get(caps, [])
	if q.is_empty(): _cabina(r, r * 1.6, 0.0, padre); return r * 1.94
	var k: float = r / q[1]; var d := _glb(q[0], padre, k)
	for n in d: if n != "capsula": padre.remove_child(d[n]); d[n].free()
	Utile.pezzo(padre, Utile.tornio([Vector2(0.0, -0.16 * r), Vector2(r * 0.6, -0.10 * r), Vector2(r * 0.98, 0.02)], 36, 0, TAU, true), _m(Color(0.24, 0.16, 0.11), 0.9)); return q[2] * k

## l'astronave di una missione: motore di spinta, capsula, modulo agganciato al muso
static func insieme(x: Dictionary, n: String, con_modulo := true) -> Nave:
	var c: String = x.get("caps", "")
	if c == "": return crea({"sat": "sat", "mod": "att", "flyby": "int", "marte": "int", "venere": "int", "sonda": "son"}.get(str(x.tipo), "sat"), n)
	var v := crea(c, n)
	if x.get("kick", false):
		var k := crea("F", n); k.name = "kick"; k.position.y = v.basso - 0.2; k.scale = Vector3.ONE * maxf(1.0, v.raggio); v.add_child(k); v.basso = k.position.y - 2.0
		v.fiamme = k.fiamme
	if con_modulo and x.get("mod", "") != "" and c != "h":
		var m := crea(x.mod, n); m.name = "modulo"; m.rotation.x = PI; m.position.y = v.alto + m.alto; v.add_child(m)
		for g in m.gambe: g.scale = Vector3(0.75, 0.9, 0.75)
	return v

func accendi(si: bool, quali: Node3D = null) -> void:
	for f in fiamme: f.visible = si and (quali == null or quali.is_ancestor_of(f))

func anima(dt: float, forza := 1.0) -> void:
	_ora += dt
	for f in fiamme:
		if f.visible:
			var s: float = f.get_meta("sc"); f.scale = Vector3(s, s * forza * (0.45 + 0.05 * sin(_ora * 51.0)), s)
			(f.material_override as ShaderMaterial).set_shader_parameter("ora", _ora)
