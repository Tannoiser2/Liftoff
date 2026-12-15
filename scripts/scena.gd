class_name Scena
extends Node3D
## Base delle scene di volo: copione a tempo, regia, suoni, luce. Chi la usa ascolta `finita`, `voce`, `allarme`, `ora`.

signal finita
signal voce(t: String)
signal allarme(si: bool)
signal ora(t: float)

var cam: Regia
var amb: Environment
var sole: DirectionalLight3D
var fx: Effetti
var u := {}; var x := {}; var naz := "usa"; var contesto := {}
var t := 0.0; var eventi: Array = []; var chiusa := false; var ferma_tutto := false
var suoni := {}

static func per(u_: Dictionary, x_: Dictionary, n: String, c := {}) -> Scena:
	var s: Scena
	match str(u_.passo):
		"decollo": s = ScenaLancio.new()
		"discesa", "foto", "allunaggio", "passeggiata", "decluna": s = ScenaLuna.new()
		"rientro", "recupero": s = ScenaRientro.new()
		_: s = ScenaSpazio.new()
	if u_.scena == "soccorso": s = ScenaSpazio.new()
	s.u = u_; s.x = x_; s.naz = n; s.contesto = c
	return s

func _ready() -> void:
	cam = Regia.new(); add_child(cam); cam.current = true
	for n in ["motori", "esplosione", "bip", "allarme", "vapore", "strappo"]:
		var p := AudioStreamPlayer.new(); var w: AudioStreamWAV = load("res://suoni/%s.wav" % n)
		if n in ["motori", "vapore"]: w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_end = int(w.get_length() * w.mix_rate)
		p.stream = w; add_child(p); suoni[n] = p
	fx = Effetti.new(); add_child(fx)
	monta()

func monta() -> void: pass
func avanza(_dt: float) -> void: pass
func soggetto() -> Vector3: return Vector3.ZERO

func _a(quando: float, f: Callable) -> void: eventi.append([quando, f])
func di(s: String) -> void: voce.emit(s)
func suona(n: String, db := 0.0) -> void: suoni[n].volume_db = db; suoni[n].play()
func fine(quando: float) -> void:
	_a(quando, func(): chiusa = true; allarme.emit(false); finita.emit())

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	if not ferma_tutto: t += dt
	var pronti := eventi.filter(func(e): return e[0] <= t)
	if pronti.size():
		eventi = eventi.filter(func(e): return e[0] > t)
		pronti.sort_custom(func(a, b): return a[0] < b[0])
		for e in pronti: e[1].call()
	avanza(dt); fx.anima(dt); cam.aggiorna(dt, soggetto())

func spazio_nero(dir: Vector3) -> void:
	var sh := ShaderMaterial.new(); sh.shader = load("res://shader/stelle.gdshader"); sh.set_shader_parameter("dir_sole", dir)
	var s := Sky.new(); s.sky_material = sh; s.radiance_size = Sky.RADIANCE_SIZE_32
	amb = Environment.new(); amb.background_mode = Environment.BG_SKY; amb.sky = s
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; amb.ambient_light_color = Color(0.50, 0.58, 0.75); amb.ambient_light_energy = 0.26
	amb.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	amb.tonemap_mode = Environment.TONE_MAPPER_FILMIC; amb.tonemap_white = 1.7
	var w := WorldEnvironment.new(); w.environment = amb; add_child(w)
	sole = DirectionalLight3D.new(); sole.light_color = Color(1.0, 0.97, 0.92); sole.light_energy = 0.95; add_child(sole)
	sole.look_at_from_position(dir.normalized() * 50.0, Vector3.ZERO)

static func pianeta(nome: String, r: float, dir: Vector3, dett := 0.0) -> Node3D:
	var n := Node3D.new(); var s := SphereMesh.new(); s.radius = r; s.height = r * 2; s.radial_segments = 128; s.rings = 64
	var m := ShaderMaterial.new(); m.shader = load("res://shader/pianeta.gdshader"); m.set_shader_parameter("mappa", load("res://tex/%s.jpg" % nome)); m.set_shader_parameter("sole", dir); m.set_shader_parameter("rumore", load("res://tex/rumore.png"))
	var aria: Color = {"terra": Color(0.40, 0.58, 0.92), "luna_mappa": Color(0, 0, 0), "marte": Color(0.9, 0.5, 0.35), "venere": Color(1.0, 0.85, 0.55)}[nome]
	m.set_shader_parameter("aria", aria); m.set_shader_parameter("forza_aria", 0.0 if nome == "luna_mappa" else 1.0); m.set_shader_parameter("dettaglio", dett)
	if nome == "terra": m.set_shader_parameter("ha_nuvole", 1.0); m.set_shader_parameter("nuvole", load("res://tex/terra_nuvole.jpg"))
	var i := Utile.pezzo(n, s, m); i.name = "globo"; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if nome != "luna_mappa":
		var a := SphereMesh.new(); a.radius = r * 1.028; a.height = r * 2.056; a.radial_segments = 96; a.rings = 48
		var ma := ShaderMaterial.new(); ma.shader = load("res://shader/atmosfera.gdshader"); ma.set_shader_parameter("aria", aria); ma.set_shader_parameter("sole", dir)
		Utile.pezzo(n, a, ma).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n

## frammenti di un veicolo che esplode (senza gravita')
func sbriciola(p: Vector3, vel: Vector3, forza: float, colori: Array, r := 1.5, seme := 3) -> void:
	var g := RandomNumberGenerator.new(); g.seed = seme
	for k in 34:
		var ap := g.randf_range(0.5, 1.8); var l := g.randf_range(0.3, 1.5); var rr := r * g.randf_range(0.6, 1.1)
		var m: Mesh = Utile.tornio([Vector2(rr, -l / 2), Vector2(rr * 0.95, 0), Vector2(rr, l / 2)], 6, 0, ap, true) if k % 3 else BoxMesh.new()
		if m is BoxMesh: m.size = Vector3(g.randf_range(0.1, 0.7), g.randf_range(0.1, 0.5), g.randf_range(0.1, 0.9))
		var n := Utile.pezzo(self, m, Utile.mat(colori[k % colori.size()], 0.5, 0.3), p + Vector3(g.randf_range(-1, 1), g.randf_range(-1, 1), g.randf_range(-1, 1)) * r, Vector3(g.randf() * 6, g.randf() * 6, g.randf() * 6))
		var d := Vector3(g.randf_range(-1, 1), g.randf_range(-1, 1), g.randf_range(-1, 1)).normalized()
		schegge.append({"n": n, "v": vel + d * forza * g.randf_range(0.2, 1.0), "w": Vector3(g.randf_range(-3, 3), g.randf_range(-3, 3), g.randf_range(-3, 3))})
var schegge: Array = []
func muovi_schegge(dt: float, grav := 0.0, suolo := -1e9) -> void:
	for s in schegge:
		if s.n.position.y <= suolo and s.v.y <= 0: continue
		s.v.y -= grav * dt; s.n.position += s.v * dt; s.n.rotation += s.w * dt
