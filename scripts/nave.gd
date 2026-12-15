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
		"a": v._capsula(0.95, 1.9, 0.0)
		"b": v._capsula(1.15, 2.3, 2.0)
		"c": v._capsula(1.75, 2.1, 4.2)
		"h": v._quattro()
		"f": v._navetta()
		"e": v._modulo1()
		"d": v._modulo2()
		"sat": v._satellite()
		"int": v._inter()
		"son": v._sonda()
		"att": v._bersaglio()
		"F": v._spinta(1.0)
		"eva", "ast": v._astronauta()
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
	Utile.pezzo(discesa, Utile.tornio([Vector2(1.9, -1.9), Vector2(2.1, -1.8), Vector2(2.1, -0.3), Vector2(1.9, -0.2)], 8), _oro())
	for y in [-1.9, -0.2]: Utile.pezzo(discesa, Utile.tornio([Vector2(0, y + 0.02), Vector2(1.9, y)] if y < -1 else [Vector2(1.9, y), Vector2(0, y + 0.01)], 8, 0, TAU, true), _scuro())
	_ugello(Vector3(0, -1.9, 0), 0.65, discesa)
	for k in 4: _gamba(discesa, TAU * k / 4 + PI / 4, 2.0, -0.4, 3.9, -3.6)
	var p := _m(PELLE[naz].darkened(0.1), 0.6, 0.25)
	Utile.pezzo(salita, Utile.tornio([Vector2(1.2, -0.1), Vector2(1.65, 0.35), Vector2(1.65, 1.5), Vector2(1.1, 2.1), Vector2(0.5, 2.15)], 10), p)
	Utile.pezzo(salita, Utile.tornio([Vector2(0.5, 2.15), Vector2(0.5, 2.5), Vector2(0.0, 2.52)], 24), _ferro())
	Utile.scatola(salita, Vector3(1.0, 1.2, 0.7), Vector3(0, 0.75, 1.5), p)
	for s in [-1.0, 1.0]:
		var v := Utile.scatola(salita, Vector3(0.42, 0.36, 0.05), Vector3(s * 0.75, 1.5, 1.42), _m(Color(0.04, 0.05, 0.07), 0.15, 0.3)); v.rotation = Vector3(-0.3, s * 0.45, s * 0.3)
		Utile.scatola(salita, Vector3(0.75, 1.1, 1.1), Vector3(s * 1.7, 0.8, -0.2), _oro())
		Utile.scatola(salita, Vector3(0.3, 0.3, 0.3), Vector3(s * 1.5, 1.4, 1.2), _segno())
	Utile.scatola(salita, Vector3(0.9, 1.0, 0.05), Vector3(0, 0.6, 1.87), _scuro())
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); Utile.trave(st, Vector3(0.9, 2.0, -0.5), Vector3(1.5, 3.0, -0.8), 0.05)
	for k in 7: Utile.trave(st, Vector3(-0.28, -3.3 + k * 0.45, 2.55 - k * 0.08), Vector3(0.28, -3.3 + k * 0.45, 2.55 - k * 0.08), 0.05)
	Utile.pezzo(salita, st.commit(), _ferro())
	Utile.pezzo(salita, Utile.tornio([Vector2(0.05, 0), Vector2(0.5, 0.3)], 20, 0, TAU, true), _ferro(), Vector3(1.5, 3.0, -0.8), Vector3(0.6, 0, -0.5))
	_ugello(Vector3(0, -0.05, 0), 0.42, salita); alto = 2.5; basso = -3.6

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
	raggio = 1.5
	var b := _pelle(); b.albedo_color = b.albedo_color.darkened(0.16); b.roughness = 0.75; b.metallic = 0.0; var n := _scuro(); b.cull_mode = BaseMaterial3D.CULL_DISABLED; n.cull_mode = BaseMaterial3D.CULL_DISABLED
	var corpo := Utile.pezzo(self, Utile.tornio([Vector2(1.2, -3.6), Vector2(1.3, -2.0), Vector2(1.25, 0.8), Vector2(0.85, 2.2), Vector2(0.35, 3.0), Vector2(0.02, 3.2)], 32), b); corpo.scale.z = 0.8
	Utile.pezzo(self, Utile.tornio([Vector2(0, -3.58), Vector2(1.2, -3.6)], 24, 0, TAU, true), n).scale.z = 0.8
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.0, 1.0]:
		for f in [[Vector3(s * 0.8, 1.2, -0.45), Vector3(s * 3.4, -3.0, -0.5), Vector3(s * 0.8, -3.4, -0.45)], [Vector3(s * 3.4, -3.0, -0.5), Vector3(s * 3.4, -3.7, -0.5), Vector3(s * 0.8, -3.4, -0.45)],
				[Vector3(s * 3.3, -2.8, -0.5), Vector3(s * 3.7, -3.9, 0.9), Vector3(s * 3.4, -3.7, -0.5)]]:
			for o in [[0, 1, 2], [0, 2, 1]]:
				st.set_normal((f[1] - f[0]).cross(f[2] - f[0]).normalized() * (1 if o[1] == 1 else -1))
				for q in o: st.add_vertex(f[q])
	for f in [[Vector3(0, -1.6, 0.9), Vector3(0, -3.7, 2.6), Vector3(0, -3.5, 0.8)]]:
		for o in [[0, 1, 2], [0, 2, 1]]:
			st.set_normal(Vector3.RIGHT * (1 if o[1] == 1 else -1))
			for q in o: st.add_vertex(f[q])
	Utile.pezzo(self, st.commit(), b)
	var pan := Utile.pezzo(self, Utile.tornio([Vector2(1.22, -3.5), Vector2(1.33, -2.0), Vector2(1.28, 0.8), Vector2(0.88, 2.2), Vector2(0.37, 3.02)], 16, PI + 0.5, TAU - 0.5, true), n); pan.scale.z = 0.8
	for s in [-1.0, 0.0, 1.0]: var v := Utile.scatola(self, Vector3(0.4, 0.32, 0.06), Vector3(s * 0.45, 1.75, 0.80 - absf(s) * 0.12), _m(Color(0.04, 0.05, 0.07), 0.15, 0.3)); v.rotation = Vector3(-0.35, s * 0.5, 0)
	Utile.scatola(self, Vector3(1.6, 0.25, 0.04), Vector3(0, -0.6, 1.04), _segno())
	for s in [-1.0, 1.0]: _ugello(Vector3(s * 0.5, -3.5, 0), 0.32)
	alto = 3.2; basso = -4.0

func _satellite() -> void:
	var s := SphereMesh.new(); s.radius = 0.6; s.height = 1.2; raggio = 0.6
	Utile.pezzo(self, s, _m(PELLE[naz].lightened(0.05), 0.28, 0.6)); Utile.pezzo(self, Utile.tornio([Vector2(0.61, -0.05), Vector2(0.61, 0.05)], 32), _ferro())
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 4: var a := TAU * k / 4 + 0.4; Utile.trave(st, Vector3(cos(a) * 0.4, -0.3, sin(a) * 0.4), Vector3(cos(a) * 1.5, -2.3, sin(a) * 1.5), 0.045)
	Utile.pezzo(self, st.commit(), _ferro()); alto = 0.6; basso = -2.3

func _parabola(p: Vector3, r: float, rot: Vector3) -> void:
	Utile.pezzo(self, Utile.tornio([Vector2(0.04, 0), Vector2(r * 0.55, r * 0.16), Vector2(r, r * 0.45)], 28, 0, TAU, true), _pelle(), p, rot)

func _inter() -> void:
	raggio = 0.8
	Utile.pezzo(self, Utile.tornio([Vector2(0, -0.5), Vector2(0.8, -0.5), Vector2(0.8, 0.4), Vector2(0, 0.4)], 8), _oro())
	_ali(0.0, 0.8, 2.6, 1.0, 4); _parabola(Vector3(0, 0.5, 0), 0.9, Vector3(0.25, 0, 0)); _ugello(Vector3(0, -0.5, 0), 0.28); alto = 1.3; basso = -1.0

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
	raggio = 1.0
	Utile.pezzo(self, Utile.tornio([Vector2(0, -2.0), Vector2(0.9, -2.0), Vector2(1.0, -1.8), Vector2(1.0, 0.8), Vector2(0.75, 1.1)], 32), _pelle())
	Utile.pezzo(self, Utile.tornio([Vector2(0.35, 0.8), Vector2(0.75, 1.1)], 32, 0, TAU, true), _ferro())
	Utile.pezzo(self, Utile.tornio([Vector2(0.75, 1.1), Vector2(0.8, 1.2), Vector2(0.72, 1.25)], 32, 0, TAU, true), _segno())
	for y in [-1.2, 0.2]: Utile.pezzo(self, Utile.tornio([Vector2(1.02, y - 0.06), Vector2(1.02, y + 0.06)], 32), _segno())
	_ali(-0.5, 1.0, 2.2, 0.9); alto = 1.2; basso = -2.0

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

func _astronauta() -> void:
	raggio = 0.5
	var b := _m(Color(0.84, 0.84, 0.82) if naz != "urss" else Color(0.80, 0.42, 0.16), 0.85, 0.0); var s := _segno()
	var arto := func(p: Node3D, r: float, l: float, pos: Vector3, rot: Vector3) -> Node3D:
		var o := Node3D.new(); o.position = pos; o.rotation = rot; p.add_child(o)
		var c := CapsuleMesh.new(); c.radius = r; c.height = l; Utile.pezzo(o, c, b, Vector3(0, -l / 2 + r, 0)); return o
	var t := CapsuleMesh.new(); t.radius = 0.29; t.height = 0.95; var tr := Utile.pezzo(self, t, b, Vector3(0, 1.15, 0)); tr.scale.z = 0.85
	var e := SphereMesh.new(); e.radius = 0.27; e.height = 0.54; Utile.pezzo(self, e, _m(Color(0.88, 0.88, 0.87), 0.4), Vector3(0, 1.78, 0))
	var v := SphereMesh.new(); v.radius = 0.22; v.height = 0.36; Utile.pezzo(self, v, _m(Color(0.62, 0.42, 0.12), 0.15, 0.7), Vector3(0, 1.79, 0.1))
	Utile.scatola(self, Vector3(0.52, 0.72, 0.28), Vector3(0, 1.25, -0.33), _m(Color(0.72, 0.73, 0.74), 0.6)); Utile.scatola(self, Vector3(0.28, 0.2, 0.1), Vector3(0, 1.15, 0.27), _ferro())
	for k in [-1.0, 1.0]:
		var br: Node3D = arto.call(self, 0.11, 0.55, Vector3(k * 0.34, 1.45, 0), Vector3(-0.5, 0, k * 0.25)); arto.call(br, 0.10, 0.48, Vector3(0, -0.38, 0), Vector3(-0.8, 0, 0)); Utile.pezzo(br, Utile.tornio([Vector2(0.125, -0.2), Vector2(0.125, -0.12)], 14), s)
		var ga: Node3D = arto.call(self, 0.14, 0.62, Vector3(k * 0.16, 0.78, 0), Vector3(-0.12, 0, k * 0.06)); var pi: Node3D = arto.call(ga, 0.13, 0.6, Vector3(0, -0.4, 0), Vector3(0.2, 0, 0)); Utile.scatola(pi, Vector3(0.2, 0.12, 0.36), Vector3(0, -0.46, 0.06), _m(Color(0.55, 0.56, 0.58), 0.8)); gambe.append(ga)
	alto = 2.05; basso = -0.05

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
