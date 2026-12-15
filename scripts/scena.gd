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
var g := {}            # il guasto da mostrare (vedi Guasti): m = motivo, a e b = voci
var caso := 0          # cambia inquadrature, luce e paesaggio da un volo all'altro, uguale per tutti gli schermi

static func per(u_: Dictionary, x_: Dictionary, n: String, c := {}) -> Scena:
	var s: Scena
	match str(u_.passo):
		"decollo": s = ScenaLancio.new()
		"discesa", "foto", "allunaggio", "passeggiata", "decluna": s = ScenaLuna.new()
		"rientro", "recupero": s = ScenaRientro.new()
		_: s = ScenaSpazio.new()
	if u_.scena == "soccorso": s = ScenaSpazio.new()
	var caso_: int = absi(int(c.get("caso", 0))); var gu := {} if c.get("attesa", false) else Guasti.di(u_, x_, caso_); var mt := str(gu.get("m", "")); var umani: bool = x_.has("caps") and x_.get("umana", true)
	if u_.scena != "soccorso":
		if mt.begins_with("c:"): s = ScenaCabina.new(); c.motivo = mt
		elif gu.is_empty() and umani and u_.ok and int(u_.get("grav", 0)) == 0 and not c.get("attesa", false):
			# quando tutto va bene, ogni tanto si guarda da dentro
			if u_.passo in ["attivita", "viaggio", "viaggio2", "attluna", "attterra"] and caso_ % 5 < 3: s = ScenaCabina.new(); c.motivo = "c:vita"; c.caso = caso_ / 5
			elif u_.passo == "rientro" and caso_ % 3 == 1: s = ScenaCabina.new(); c.motivo = "c:rientro"
	s.g = gu; s.caso = caso_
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

## ore del giorno per le scene all'aperto: tramonto, giorno, notte, alba, tempesta
const ORE := [
	{"alto": Color(0.10, 0.17, 0.32), "medio": Color(0.36, 0.42, 0.55), "basso": Color(0.80, 0.56, 0.42), "cs": Color(0.42, 0.22, 0.08), "no": Color(0.46, 0.42, 0.48), "nc": Color(0.86, 0.62, 0.50), "sole": Color(1.0, 0.80, 0.62), "es": 0.82, "amb": Color(0.56, 0.62, 0.78), "ea": 0.55, "neb": Color(0.60, 0.52, 0.50), "dir": Vector3(0.9, 0.16, -0.4), "da": Vector3(90, 46, 60)},
	{"alto": Color(0.07, 0.19, 0.42), "medio": Color(0.22, 0.42, 0.66), "basso": Color(0.60, 0.70, 0.78), "cs": Color(0.20, 0.17, 0.12), "no": Color(0.55, 0.60, 0.66), "nc": Color(0.84, 0.85, 0.86), "sole": Color(1.0, 0.95, 0.86), "es": 0.92, "amb": Color(0.58, 0.68, 0.86), "ea": 0.55, "neb": Color(0.55, 0.64, 0.72), "dir": Vector3(0.5, 0.75, -0.3), "da": Vector3(60, 90, 50)},
	{"alto": Color(0.006, 0.010, 0.028), "medio": Color(0.014, 0.024, 0.055), "basso": Color(0.045, 0.065, 0.11), "cs": Color(0.0, 0.0, 0.0), "no": Color(0.03, 0.035, 0.05), "nc": Color(0.07, 0.08, 0.11), "sole": Color(0.55, 0.66, 0.95), "es": 0.20, "amb": Color(0.35, 0.45, 0.75), "ea": 0.20, "neb": Color(0.035, 0.05, 0.085), "dir": Vector3(-0.3, 0.3, -0.9), "da": Vector3(-40, 70, 80)},
	{"alto": Color(0.16, 0.20, 0.38), "medio": Color(0.48, 0.42, 0.56), "basso": Color(0.86, 0.60, 0.56), "cs": Color(0.36, 0.20, 0.14), "no": Color(0.46, 0.40, 0.52), "nc": Color(0.88, 0.66, 0.64), "sole": Color(1.0, 0.78, 0.72), "es": 0.72, "amb": Color(0.62, 0.60, 0.80), "ea": 0.55, "neb": Color(0.62, 0.52, 0.56), "dir": Vector3(-0.85, 0.12, -0.5), "da": Vector3(-90, 36, 60)},
	{"alto": Color(0.06, 0.07, 0.09), "medio": Color(0.14, 0.16, 0.18), "basso": Color(0.24, 0.26, 0.27), "cs": Color(0.0, 0.0, 0.0), "no": Color(0.10, 0.11, 0.13), "nc": Color(0.22, 0.24, 0.26), "sole": Color(0.75, 0.82, 0.90), "es": 0.30, "amb": Color(0.45, 0.52, 0.60), "ea": 0.45, "neb": Color(0.20, 0.22, 0.24), "dir": Vector3(0.3, 0.5, -0.6), "da": Vector3(30, 90, 40)}]
var ora_g := 0
func cielo_aperto(k: int, quota_ := 0.0, nebbia := 0.00038) -> ShaderMaterial:
	ora_g = k; var o: Dictionary = ORE[k]; var c := ShaderMaterial.new(); c.shader = load("res://shader/cielo.gdshader")
	c.set_shader_parameter("nuvole", load("res://tex/nuvole.jpg")); c.set_shader_parameter("luna", load("res://tex/luna.png")); c.set_shader_parameter("quota", quota_); c.set_shader_parameter("notte", 1.0 if k == 2 else 0.0); c.set_shader_parameter("coperto", 0.55 if k == 4 else 0.0); c.set_shader_parameter("dir_sole", o.dir)
	for q in [["c_alto", "alto"], ["c_medio", "medio"], ["c_basso", "basso"], ["c_sole", "cs"], ["c_nube_o", "no"], ["c_nube_c", "nc"]]: var v: Color = o[q[1]]; c.set_shader_parameter(q[0], Vector3(v.r, v.g, v.b))
	var s := Sky.new(); s.sky_material = c; s.radiance_size = Sky.RADIANCE_SIZE_64; s.process_mode = Sky.PROCESS_MODE_QUALITY
	amb = Environment.new(); amb.background_mode = Environment.BG_SKY; amb.sky = s; amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; amb.ambient_light_color = o.amb; amb.ambient_light_energy = o.ea
	amb.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; amb.tonemap_mode = Environment.TONE_MAPPER_FILMIC; amb.tonemap_exposure = 1.0; amb.tonemap_white = 1.6
	amb.fog_enabled = true; amb.fog_light_color = o.neb; amb.fog_density = nebbia * (2.5 if k == 4 else 1.0); amb.fog_sky_affect = 0.0; amb.fog_aerial_perspective = 0.0
	var w := WorldEnvironment.new(); w.environment = amb; add_child(w)
	sole = DirectionalLight3D.new(); sole.light_color = o.sole; sole.light_energy = o.es; add_child(sole); sole.look_at_from_position(o.da, Vector3.ZERO); sole.shadow_enabled = true; sole.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sole.shadow_blur = 1.2; sole.shadow_opacity = 0.85
	return c
func faro(p: Vector3, verso: Vector3, en := 3.0, portata := 90.0, ang := 26.0, c := Color(1.0, 0.94, 0.82)) -> SpotLight3D:
	var l := SpotLight3D.new(); l.light_color = c; l.light_energy = en; l.spot_range = portata; l.spot_angle = ang; l.spot_attenuation = 0.6; add_child(l); l.look_at_from_position(p, verso); return l
func persona(p: Vector3, gir := 0.0, tipo := "ast", sc := 1.0) -> Nave:
	var o := Nave.crea(tipo, naz); add_child(o); o.position = p; o.rotation.y = gir; o.scale = Vector3.ONE * sc; gente.append(o); return o
var gente: Array = []
## chi ha una meta ci va a piedi (o di corsa)
func muovi_gente(dt: float) -> void:
	for o in gente:
		if not o.has_meta("meta"): continue
		var m: Vector3 = o.get_meta("meta"); var d := Vector2(m.x - o.position.x, m.z - o.position.z); var vv: float = o.get_meta("passo", 1.6)
		if d.length() < vv * 0.15: o.remove_meta("meta"); o.gesto = o.get_meta("poi", "fermo"); continue
		o.position += Vector3(d.x, 0, d.y).normalized() * vv * dt; o.rotation.y = lerp_angle(o.rotation.y, atan2(d.x, d.y), dt * 6.0); o.gesto = "cammina"; o.ritmo = 2.2 + vv * 1.5; o.ampio = clampf(vv * 0.4, 0.5, 1.2)
