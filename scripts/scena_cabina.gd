class_name ScenaCabina
extends Scena
## Dentro la capsula: pannello, finestrini sul mondo, equipaggio. Qui si vedono i guasti che da fuori non si vedono.

const MOTIVI := ["computer", "incendio", "ripara", "strumenti", "radio_aiuto", "strumenti_morti", "corrente", "buio", "radio", "radio_ripara", "arco", "lancetta", "spie", "polvere", "filtro", "co2", "vuoto", "fischio", "malati", "acqua", "allagata", "caldo", "fumo_rientro", "vita", "rientro", "richiamo"]
const VITA := [["Guarda, galleggia tutto!", "La mela torna indietro. Qui ci si diverte."], ["Un saluto a tutti, laggiù.", "Vi vediamo benissimo, anche senza vedervi."], ["Pranzo in tubetto.", "Sa di cartone, ma è il panorama che conta."], ["Guardate fuori...", "Non ci sono confini, da quassù."]]
var lampade: Array = []; var aghi: Array = []; var schermo: MeshInstance3D; var fondo: Control; var oggetti: Array = []
var luci: Array = []; var forza := 1.0; var forza_v := 1.0; var trem := 0.0; var tinta := Color(0.92, 0.95, 1.0); var tinta_v := Color(0.92, 0.95, 1.0)
var lam_mod := "verde"; var ago_mod := "calmo"; var vis := "onda"; var vibra := 0.0; var torcia: SpotLight3D; var mondo_: Node3D; var bolle := 0.0; var risucchio := 0.0; var fuoco := 0.0; var plasma := 0.0; var motivo := "vita"; var riparatore := -1; var sch_mat: ShaderMaterial

func _l(c: Color, e := 1.0) -> StandardMaterial3D: var m := Utile.mat(c, 0.4); m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = e; return m

func monta() -> void:
	motivo = str(contesto.get("motivo", "c:vita")).trim_prefix("c:"); var rientra: bool = u.passo == "rientro"
	var d := Vector3(0.5, 0.35, -0.75); spazio_nero(d); sole.light_energy = 0.28; amb.ambient_light_energy = 0.10
	cam.min_d = 0.8; cam.max_d = 3.4; cam.min_i = -0.4; cam.pavimento = -1e9; cam.near = 0.05
	var ps: String = u.passo; var luna := ps in ["attluna", "orbluna", "rottaterra"]; var via := ps in ["viaggio", "viaggio2", "rotta"]
	mondo_ = pianeta("luna_mappa" if luna else "terra", 500.0, Vector3(0.75 if int(contesto.get("caso", 0)) % 2 else -0.75, 0.5, 0.55), 0.5); add_child(mondo_); mondo_.position = Vector3(-120 + 240 * (int(contesto.get("caso", 0)) % 2), -300, -880) if not via else Vector3(-900, 300, -4200); mondo_.rotation = Vector3(0.5, float(contesto.get("caso", 0) % 6), 0.2)
	_stanza(); _equipaggio(maxi(1, int(contesto.get("eq", 2))))
	for k in 2:
		var o := OmniLight3D.new(); o.position = Vector3(-0.9 + 1.8 * k, 1.35, 0.5); o.omni_range = 5.5; o.light_energy = 0.75; add_child(o); luci.append(o)
	torcia = SpotLight3D.new(); torcia.light_energy = 0.0; torcia.spot_range = 6; torcia.spot_angle = 24; torcia.light_color = Color(1, 0.95, 0.8); torcia.position = Vector3(0.4, 0.5, 0.8); add_child(torcia)
	for n in ["nero", "vapore", "fuoco", "faville"]:
		var p: CPUParticles3D = fx.em[n]; p.gravity = Vector3.ZERO; p.visibility_aabb = AABB(Vector3(-4, -4, -4), Vector3(8, 8, 8))
	var g: int = contesto.get("caso", 0)
	if contesto.get("attesa", false): cam.inquadra(0.55, 0.12, 2.9, 62); return
	if g % 2: cam.inquadra(0.85, 0.20, 3.0, 60); cam.inquadra(0.45, 0.10, 2.4, 58, Vector3.ZERO, 7.0)
	else: cam.inquadra(-0.75, 0.14, 3.0, 60); cam.inquadra(-0.30, 0.16, 2.5, 58, Vector3.ZERO, 7.0)
	_copione_cabina()

func soggetto() -> Vector3: return Vector3(0, 0.25, -0.5)

func _stanza() -> void:
	var muro := Utile.mat(Color(0.42, 0.45, 0.43), 0.75, 0.1); var scuro := Utile.mat(Color(0.12, 0.13, 0.13), 0.8); var met := Utile.mat(Color(0.55, 0.56, 0.56), 0.4, 0.5); var segno := Utile.mat(Nave.SEGNO[naz], 0.6)
	var R := 2.25; var g := Utile.pezzo(self, Utile.tornio([Vector2(R, -1.75), Vector2(R, 2.4)], 12, 0, TAU, true), muro, Vector3.ZERO, Vector3(PI / 2, 0, 0)); g.rotation.x = PI / 2
	for z in [-1.6, -0.2, 1.2]: Utile.pezzo(self, Utile.tornio([Vector2(R, -0.06), Vector2(R - 0.12, -0.04), Vector2(R - 0.12, 0.04), Vector2(R, 0.06)], 12, 0, TAU, true), met, Vector3(0, 0, z), Vector3(PI / 2, 0, 0))
	# parete davanti con due finestrini
	Utile.scatola(self, Vector3(4.6, 1.3, 0.12), Vector3(0, 1.95, -1.75), muro); Utile.scatola(self, Vector3(4.6, 2.6, 0.12), Vector3(0, -1.12, -1.75), muro); Utile.scatola(self, Vector3(4.2, 0.1, 4.2), Vector3(0, -1.75, 0.3), scuro)
	for q in [[-1.95, 1.0], [0.0, 0.42], [1.95, 1.0]]: Utile.scatola(self, Vector3(q[1], 1.2, 0.12), Vector3(q[0], 0.72, -1.75), muro)
	for s in [-1.0, 1.0]:
		var cx: float = s * 0.83
		for e in [[Vector3(1.3, 0.07, 0.2), Vector3(cx, 0.22, -1.72)], [Vector3(1.3, 0.07, 0.2), Vector3(cx, 1.30, -1.72)], [Vector3(0.07, 1.1, 0.2), Vector3(cx - 0.62, 0.76, -1.72)], [Vector3(0.07, 1.1, 0.2), Vector3(cx + 0.62, 0.76, -1.72)]]: Utile.scatola(self, e[0], e[1], met)
	Utile.scatola(self, Vector3(4.6, 4.6, 0.1), Vector3(0, 0, 2.45), muro); Utile.pezzo(self, Utile.tornio([Vector2(0.0, 0.10), Vector2(0.55, 0.10), Vector2(0.62, 0.0)], 32), met, Vector3(0, 0.5, 2.38), Vector3(-PI / 2, 0, 0)); Utile.pezzo(self, Utile.tornio([Vector2(0.14, 0.12), Vector2(0.20, 0.14), Vector2(0.20, 0.10)], 24), segno, Vector3(0, 0.5, 2.36), Vector3(-PI / 2, 0, 0))
	# pannello inclinato
	var p := Node3D.new(); p.position = Vector3(0, -0.28, -1.36); p.rotation.x = -0.55; add_child(p); Utile.scatola(p, Vector3(3.3, 0.95, 0.12), Vector3.ZERO, scuro); Utile.scatola(p, Vector3(3.4, 0.06, 0.16), Vector3(0, 0.49, 0), segno)
	for k in 6:          # quadranti
		var o := Node3D.new(); o.position = Vector3(-1.42 + (k % 3) * 0.36, 0.22 - (k / 3) * 0.40, 0.07); p.add_child(o)
		Utile.pezzo(o, Utile.tornio([Vector2(0, 0.015), Vector2(0.14, 0.015), Vector2(0.155, 0.03), Vector2(0.165, 0.0)], 24, 0, TAU, true), Utile.mat(Color(0.88, 0.86, 0.76), 0.6), Vector3.ZERO, Vector3(PI / 2, 0, 0))
		for j in 7: var a := -2.1 + j * 0.7; Utile.scatola(o, Vector3(0.012, 0.03, 0.006), Vector3(sin(a) * 0.115, cos(a) * 0.115, 0.018), scuro).rotation.z = -a
		var ag := Node3D.new(); ag.position.z = 0.026; o.add_child(ag); Utile.scatola(ag, Vector3(0.014, 0.12, 0.008), Vector3(0, 0.05, 0), Utile.mat(Color(0.75, 0.16, 0.08), 0.5)); ag.rotation.z = 0.8 - k * 0.3; aghi.append([ag, 0.8 - k * 0.3])
	for k in 40:         # spie
		var q := Utile.scatola(p, Vector3(0.075, 0.05, 0.03), Vector3(0.55 + (k % 8) * 0.115, 0.36 - (k / 8) * 0.085, 0.07), _l(Color(0.30, 0.75, 0.35), 0.8)); lampade.append(q)
	for k in 14: Utile.scatola(p, Vector3(0.025, 0.07, 0.07), Vector3(0.55 + k * 0.066, -0.20, 0.08), met).rotation.x = 0.5 if (k * 7) % 3 else -0.5
	for k in 14: Utile.scatola(p, Vector3(0.03, 0.03, 0.04), Vector3(0.55 + k * 0.066, -0.34, 0.07), segno if k % 4 == 0 else met)
	var sh := Shader.new(); sh.code = "shader_type spatial; render_mode unshaded; uniform int modo = 0; uniform float luce = 1.0; uniform sampler2D rumore : repeat_enable;\nvoid fragment(){ vec2 p = UV; vec3 c = vec3(0.01,0.05,0.03); float g = step(0.96, fract(p.x*8.0)) + step(0.94, fract(p.y*6.0)); c += vec3(0.0,0.10,0.05)*min(g,1.0);\n if (modo == 0) { float y = 0.5 + 0.28*sin(p.x*9.0 - TIME*2.2)*cos(p.x*3.0+TIME*0.4); c += vec3(0.25,0.95,0.45)*smoothstep(0.030,0.0,abs(p.y-y)); }\n else if (modo == 1) { float n = texture(rumore, p*vec2(3.0,9.0)+vec2(fract(TIME*13.7), fract(TIME*7.3))).r; c = vec3(0.65)*smoothstep(0.35,0.75,n); }\n else if (modo == 2) { float b = step(0.5, fract(TIME*2.0)); float r = step(0.25, fract(p.y*6.0))*step(hash(floor(p.y*6.0)), 1.0)*step(p.x, 0.3+0.6*hash(floor(p.y*6.0)+3.0)); c += vec3(0.95,0.55,0.12)*r*(0.35+0.65*b); }\n else if (modo == 3) { c += vec3(0.95,0.12,0.06)*step(abs(p.y-0.5),0.012); }\n else c = vec3(0.004);\n ALBEDO = c*luce; }".replace("uniform sampler2D rumore : repeat_enable;", "uniform sampler2D rumore : repeat_enable; float hash(float n){ return fract(sin(n*12.9898)*43758.5453); }")
	sch_mat = ShaderMaterial.new(); sch_mat.shader = sh; sch_mat.set_shader_parameter("rumore", load("res://tex/rumore.png"))
	Utile.scatola(p, Vector3(0.82, 0.66, 0.06), Vector3(0.02, 0.06, 0.06), met); var qm := QuadMesh.new(); qm.size = Vector2(0.72, 0.56); schermo = Utile.pezzo(p, qm, sch_mat, Vector3(0.02, 0.06, 0.095))
	# leva, tubi, armadietti
	for s in [-1.0, 1.0]:
		for k in 3: Utile.scatola(self, Vector3(0.22, 0.55, 0.75), Vector3(s * 1.98, 0.95 - k * 0.62, -0.1 + 0.15 * k), Utile.mat(Color(0.50, 0.53, 0.50), 0.7)); Utile.scatola(self, Vector3(0.05, 0.06, 0.22), Vector3(s * 1.85, 0.95 - k * 0.62, -0.1 + 0.15 * k), met)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 4: Utile.trave(st, Vector3(-0.6 + k * 0.4, 2.05, -1.7), Vector3(-0.6 + k * 0.4, 2.1, 2.0), 0.06)
	Utile.pezzo(self, st.commit(), met)

func _equipaggio(n: int) -> void:
	n = mini(n, 3); var xs: Array = {1: [0.0], 2: [-0.72, 0.72], 3: [-1.1, 0.0, 1.1]}[n]; var sedile := Utile.mat(Color(0.23, 0.25, 0.22), 0.85)
	for k in n:
		var o := Nave.crea("ast", naz); add_child(o); o.scale = Vector3.ONE * 0.80; o.position = Vector3(xs[k], -1.32, 0.15 + 0.12 * absf(xs[k])); o.rotation.y = PI - xs[k] * 0.16; gente.append(o); o.set_meta("p", o.position); o.set_meta("r", o.rotation)
		o.posa("seduto")
		Utile.scatola(self, Vector3(0.50, 0.95, 0.10), Vector3(xs[k], -0.50, 0.62 + 0.12 * absf(xs[k])), sedile); Utile.scatola(self, Vector3(0.62, 0.12, 0.6), Vector3(xs[k], -0.92, 0.35), sedile)

func _oggetto(tipo: String, p: Vector3, v: Vector3) -> Node3D:
	var o := Node3D.new(); o.position = p; add_child(o)
	match tipo:
		"mela": var s := SphereMesh.new(); s.radius = 0.06; s.height = 0.11; Utile.pezzo(o, s, Utile.mat(Color(0.72, 0.14, 0.10), 0.4)); Utile.scatola(o, Vector3(0.01, 0.04, 0.01), Vector3(0, 0.07, 0), Utile.mat(Color(0.3, 0.2, 0.1)))
		"penna": Utile.scatola(o, Vector3(0.015, 0.16, 0.015), Vector3.ZERO, Utile.mat(Color(0.85, 0.66, 0.2), 0.3, 0.6))
		"libro": Utile.scatola(o, Vector3(0.20, 0.27, 0.03), Vector3.ZERO, Utile.mat(Color(0.86, 0.84, 0.76), 0.9)); Utile.scatola(o, Vector3(0.205, 0.05, 0.032), Vector3(0, 0.08, 0), Utile.mat(Nave.SEGNO[naz]))
		"tubetto": Utile.pezzo(o, Utile.tornio([Vector2(0.03, -0.07), Vector2(0.035, 0.05), Vector2(0.012, 0.07), Vector2(0.012, 0.10)], 12), Utile.mat(Color(0.8, 0.8, 0.8), 0.3, 0.5))
		"filtro": Utile.scatola(o, Vector3(0.30, 0.26, 0.26), Vector3.ZERO, Utile.mat(Color(0.82, 0.80, 0.72), 0.9)); Utile.scatola(o, Vector3(0.31, 0.06, 0.27), Vector3(0, 0.03, 0), Utile.mat(Color(0.60, 0.61, 0.62), 0.4, 0.4)); Utile.pezzo(o, Utile.tornio([Vector2(0.06, 0.12), Vector2(0.06, 0.42)], 12), Utile.mat(Color(0.25, 0.26, 0.27), 0.6))
		"bolla":
			var s := SphereMesh.new(); s.radius = 0.05; s.height = 0.1; var m := StandardMaterial3D.new(); m.albedo_color = Color(0.62, 0.78, 0.90, 0.42); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = 0.05; m.metallic_specular = 0.9; m.rim_enabled = true; m.rim = 0.6; Utile.pezzo(o, s, m)
	oggetti.append({"n": o, "v": v, "w": Vector3(v.y, v.z, v.x) * 6.0 + Vector3(0.3, 0.5, 0.2), "t": tipo, "f": randf() * TAU}); return o

func _fumo(p: Vector3, nero := true, q := 1.0) -> void:
	var e: CPUParticles3D = fx.em.nero if nero else fx.em.vapore
	e.global_position = p; e.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; e.emission_sphere_radius = 0.12; e.scale_amount_min = 0.10 * q; e.scale_amount_max = 0.24 * q; e.direction = Vector3(0, 0.6, 1); e.spread = 50; e.initial_velocity_min = 0.25; e.initial_velocity_max = 0.9; e.damping_min = 0.1; e.damping_max = 0.3; e.lifetime = 4.0; e.restart(); e.emitting = true
func _scintille(p: Vector3) -> void:
	var e: CPUParticles3D = fx.em.faville; e.global_position = p; e.amount = 40; e.emission_box_extents = Vector3.ONE * 0.03; e.scale_amount_min = 0.008; e.scale_amount_max = 0.02; e.lifetime = 0.9; e.direction = Vector3(0, 0.4, 1); e.spread = 60; e.initial_velocity_min = 0.8; e.initial_velocity_max = 2.6; e.gravity = Vector3.ZERO; e.restart(); e.emitting = true
	fx.luce.light_color = Color(0.8, 0.88, 1.0); fx.luce.global_position = p + Vector3(0, 0.1, 0.2); fx.luce.omni_range = 3.0; fx.luce.light_energy = 2.2; suona("strappo", -18)
func _rosso(si := true) -> void: allarme.emit(si); if si: suona("allarme", -13)
func _ripara(k: float) -> void:       # uno si stacca dal sedile e va al pannello
	_a(k, func(): riparatore = gente.size() - 1)

func _copione_cabina() -> void:
	var g := Guasti.di(u, x, contesto.get("caso", 0)); var va: String = g.get("a", ""); var vb: String = g.get("b", ""); var q: int = contesto.get("caso", 0); var fatale: bool = int(u.get("grav", 0)) >= 3 and not motivo in ["buio"]
	_oggetto("penna", Vector3(0.5, 0.35, -0.4), Vector3(-0.03, 0.02, 0.02))
	if motivo in ["vita", "rientro"]: va = VITA[q % 4][0]; vb = VITA[q % 4][1]
	if motivo == "rientro": va = "Ci siamo. Reggetevi."; vb = "Fuori è tutto arancione... ora si spegne. Siamo a casa!"
	_a(1.4 if motivo != "vita" else 0.6, func(): di(va))
	var durata := 8.6
	match motivo:
		"vita":
			match q % 4:
				0: _oggetto("mela", Vector3(-0.9, 0.2, -0.3), Vector3(0.22, 0.05, -0.04)); _oggetto("libro", Vector3(0.9, 0.5, -0.6), Vector3(-0.06, 0.02, 0.0))
				1: _a(2.0, func(): cam.inquadra(PI - 0.35, 0.16, 1.35, 72, Vector3(0, -0.05, 0.75)); cam.inquadra(PI + 0.25, 0.12, 1.25, 66, Vector3(0, -0.05, 0.75), 5.0)); _saluta = true
				2: for k in 3: _oggetto("tubetto", Vector3(-0.5 + k * 0.5, 0.15 + 0.12 * k, -0.35), Vector3(0.05 - 0.04 * k, 0.03, 0.02))
				3: _a(1.5, func(): cam.inquadra(0.15, 0.05, 1.3, 60, Vector3(0.55, 0.45, -0.4), 5.0)); _oggetto("libro", Vector3(-0.9, 0.2, -0.3), Vector3(0.05, 0.03, 0))
			durata = 8.0
		"rientro": plasma = 0.01; _a(1.0, func(): vibra = 1.0; suona("motori", -13)); _a(6.2, func(): vibra = 0.15; suoni.motori.stop(); plasma = -1.0); durata = 9.2
		"fumo_rientro": plasma = 0.01; vibra = 0.6; suona("motori", -15); _a(1.4, func(): _rosso(); lam_mod = "rosso"; _fumo(Vector3(-0.8, -0.3, -1.0), true, 1.6); tinta_v = Color(1.0, 0.75, 0.5)); _a(5.0, func(): _fumo(Vector3(0.6, -0.2, -0.9), true, 2.0)); durata = 9.4
		"strumenti": _a(1.4, func(): _rosso(); ago_mod = "pazzo"; lam_mod = "caso"; vis = "neve"); _a(5.2, func(): _rosso(false); ago_mod = "calmo"; lam_mod = "verde"; vis = "onda"; suona("bip", -14))
		"strumenti_morti": _a(1.4, func(): _rosso(); ago_mod = "zero"; lam_mod = "spente"; vis = "nero"); _a(3.0, func(): cam.inquadra(-0.2, 0.28, 1.7, 55, Vector3(-0.4, -0.2, -0.3), 3.0))
		"lancetta": _a(1.4, func(): _rosso(); ago_mod = "uno"; lam_mod = "una"; cam.inquadra(0.1, 0.25, 1.3, 50, Vector3(-0.9, -0.25, -0.5), 2.0)); _ripara(2.6); _a(5.0, func(): suona("strappo", -20); ago_mod = "calmo"; lam_mod = "verde"; _rosso(false))
		"spie": _a(1.4, func(): lam_mod = "due"; suona("bip", -10); cam.inquadra(-0.25, 0.28, 1.5, 52, Vector3(0.85, -0.2, -0.5), 2.5)); _a(3.6, func(): suona("bip", -12))
		"computer": _a(1.4, func(): _rosso(); vis = "errore"; lam_mod = "ambra"; cam.inquadra(0.0, 0.22, 1.5, 54, Vector3(0, -0.2, -0.5), 2.2)); _a(5.4, func(): _rosso(false); vis = "onda")
		"ripara", "radio_ripara", "radio_aiuto":
			_a(1.4, func(): _rosso(); lam_mod = "spente"; ago_mod = "zero"; vis = "neve" if motivo != "ripara" else "nero")
			if motivo == "radio_aiuto": _saluta = false; _a(3.2, func(): vis = "onda"; suona("bip", -12)); _a(4.2, func(): lam_mod = "caso")
			_ripara(2.0); _a(3.2, func(): _scintille(Vector3(0.7, -0.15, -1.15))); _a(4.4, func(): _scintille(Vector3(0.55, -0.1, -1.15))); _a(5.8, func(): _rosso(false); lam_mod = "verde"; ago_mod = "calmo"; vis = "onda"; suona("bip", -12))
			_oggetto("libro", Vector3(-0.3, 0.3, -0.5), Vector3(0.02, 0.02, 0.02))
		"richiamo": _a(1.0, func(): suona("bip", -10); lam_mod = "ambra"; cam.inquadra(-0.2, 0.2, 1.9, 56, Vector3(0, 0, 0.1), 5.0)); _a(4.6, func(): lam_mod = "verde"; suona("bip", -12); _saluta = false; dorme = 0.35)
		"corrente": _a(1.2, func(): trem = 1.0; suona("strappo", -18)); _a(2.4, func(): trem = 0.0; forza_v = 0.06; lam_mod = "spente"; vis = "nero"; torcia.light_energy = 1.4); _a(5.4, func(): forza_v = 1.0; lam_mod = "verde"; vis = "onda"; torcia.light_energy = 0.0; suona("bip", -12))
		"buio": _a(1.2, func(): trem = 1.0; _rosso(); suona("strappo", -14)); _a(2.6, func(): trem = 0.0; forza_v = 0.02; lam_mod = "spente"; vis = "nero"; ago_mod = "zero"; allarme.emit(false); suoni.allarme.stop()); _a(3.8, func(): torcia.light_energy = 1.5); durata = 9.6
		"radio": _a(1.4, func(): vis = "neve"; suona("vapore", -22); lam_mod = "una"); _a(5.4, func(): suoni.vapore.stop()); if not int(u.get("grav", 0)) >= 2: _a(5.6, func(): vis = "onda"; lam_mod = "verde"; suona("bip", -12))
		"arco", "incendio":
			_a(1.6, func(): _scintille(Vector3(-0.7, -0.1, -1.1))); _a(2.5, func(): _scintille(Vector3(-0.5, -0.15, -1.1)); _rosso(); lam_mod = "rosso")
			_a(3.4, func(): fuoco = 1.0; var e: CPUParticles3D = fx.em.fuoco; e.global_position = Vector3(-0.6, -0.1, -1.0); e.emission_sphere_radius = 0.3; e.scale_amount_min = 0.15; e.scale_amount_max = 0.45; e.initial_velocity_min = 0.4; e.initial_velocity_max = 1.4; e.direction = Vector3(0.2, 0.4, 1); e.spread = 50; e.emitting = true; _fumo(Vector3(-0.5, 0.2, -0.9), true, 2.0); suona("motori", -18); vibra = 0.3; tinta_v = Color(1.0, 0.55, 0.28))
			_a(6.2, func(): _spento()); durata = 9.6
		"polvere": for k in 26: _oggetto("bolla", Vector3(randf_range(-1.5, 1.5), randf_range(-0.6, 1.2), randf_range(-1.2, 0.8)), Vector3(randf_range(-0.04, 0.04), randf_range(-0.03, 0.03), 0)).scale = Vector3.ONE * randf_range(0.10, 0.28); _a(1.5, func(): _fumo(Vector3(1.3, 0.9, -0.4), false, 0.8)); _ripara(3.0)
		"filtro", "co2":
			_a(1.2, func(): tinta_v = Color(0.95, 0.80, 0.52); lam_mod = "ambra"; suona("bip", -12); dorme = 0.4)
			if motivo == "filtro": _a(2.8, func(): _oggetto("filtro", Vector3(-1.1, -0.1, -0.5), Vector3(0.28, 0.10, -0.02)); cam.inquadra(0.2, 0.15, 1.9, 56, Vector3.ZERO, 3.0)); _ripara(3.4); _a(6.0, func(): tinta_v = Color(0.92, 0.95, 1.0); lam_mod = "verde"; suona("bip", -12); dorme = 0.0)
			if motivo == "co2": _a(3.6, func(): dorme = 1.0; _rosso())
		"malati": _a(1.0, func(): dorme = 1.0; tinta_v = Color(0.85, 0.95, 0.78)); for k in 6: _oggetto("bolla", Vector3(randf_range(-0.8, 0.8), randf_range(0.0, 0.8), -0.5), Vector3(randf_range(-0.05, 0.05), 0.02, 0.02))
		"acqua": for k in 7: _oggetto("bolla", Vector3(-0.6 + k * 0.2, 0.25 + 0.08 * (k % 3), -0.45), Vector3(0.05, 0.015 * (k - 3), 0.03)).scale = Vector3.ONE * randf_range(0.5, 1.4)
		"allagata": _a(1.4, func(): _rosso(); bolle = 2.6); _a(4.2, func(): _scintille(Vector3(0.9, -0.2, -1.1)); lam_mod = "caso")
		"caldo": _a(1.2, func(): tinta_v = Color(1.0, 0.58, 0.36); _rosso(); ago_mod = "pazzo"; _fumo(Vector3(1.2, -0.4, -0.8), false, 1.4)); _a(5.6, func(): if int(u.get("grav", 0)) < 2: tinta_v = Color(0.92, 0.95, 1.0); ago_mod = "calmo"; _rosso(false))
		"fischio", "vuoto":
			for k in 5: _oggetto(["penna", "libro", "mela", "tubetto", "libro"][k], Vector3(-1.0 + k * 0.5, 0.1 + 0.15 * (k % 3), -0.3), Vector3.ZERO)
			_a(1.4, func(): _rosso(); risucchio = 0.35 if motivo == "fischio" else 1.0; suona("vapore", -10); _fumo(Vector3(1.6, 0.7, 0.1), false, 1.2); vibra = 0.4)
			if motivo == "fischio": _ripara(2.6); _a(5.4, func(): risucchio = 0.0; suoni.vapore.stop(); fx.vai("vapore", false); _rosso(false); vibra = 0.0)
			else: _a(4.0, func(): tinta_v = Color(0.60, 0.75, 1.0); forza_v = 0.45); _a(6.2, func(): suoni.vapore.stop(); fx.vai("vapore", false); if fatale: _spento())
	_a(durata - 3.0, func(): di(vb)); fine(durata)
var _saluta := false; var dorme := 0.0; var sonno := 0.0
func _spento() -> void: suoni.motori.stop(); suoni.allarme.stop(); vibra = 0.0; forza_v = 0.0; lam_mod = "spente"; vis = "nero"; ago_mod = "zero"; fuoco = 0.0; fx.vai("fuoco", false); fx.vai("nero", false); allarme.emit(false); cam.scossa = 1.0

func avanza(dt: float) -> void:
	mondo_.get_node("globo").rotate_y(dt * 0.02)
	forza = move_toward(forza, forza_v, dt * 1.6); tinta = tinta.lerp(tinta_v, dt * 1.4); sonno = move_toward(sonno, dorme, dt * 0.4)
	var f := forza
	if trem > 0: f *= 1.0 if sin(t * 23.0) * sin(t * 9.1) + 0.5 > 0.35 else 0.25
	if plasma > 0: plasma = minf(1.0, plasma + dt * 0.4)
	elif plasma < 0: plasma = minf(0.0, plasma + dt * 0.5)
	var pl := absf(plasma); var cc := tinta.lerp(Color(1.0, 0.52, 0.22), pl * 0.75)
	if fuoco > 0: cc = cc.lerp(Color(1, 0.4, 0.12), 0.7); f = 1.0 + 0.35 * sin(t * 17.0) * sin(t * 29.0)
	if motivo in ["rientro", "fumo_rientro"]: amb.background_energy_multiplier = 1.0; f *= 1.0 + 0.25 * pl * sin(t * 37.0) * sin(t * 23.0); _vetri(pl)
	for o in luci: o.light_energy = 0.75 * f; o.light_color = cc
	amb.ambient_light_energy = 0.04 + 0.10 * f
	if fx.luce.light_energy > 0: fx.luce.light_energy = maxf(0, fx.luce.light_energy - dt * 7.0)
	if torcia.light_energy > 0: torcia.look_at_from_position(torcia.position, Vector3(sin(t * 0.9) * 1.1, -0.2 + 0.3 * sin(t * 0.6), -1.4))
	if vibra > 0: cam.scossa = maxf(cam.scossa, vibra * 0.9)
	sch_mat.set_shader_parameter("modo", {"onda": 0, "neve": 1, "errore": 2, "piatto": 3, "nero": 4}[vis]); sch_mat.set_shader_parameter("luce", 0.8)
	var lam := fmod(t, 0.7) < 0.35
	for k in lampade.size():
		var c := Color(0.30, 0.75, 0.35); var e := 0.8
		match lam_mod:
			"spente": e = 0.0
			"rosso": c = Color(0.95, 0.18, 0.08); e = 1.0 if lam else 0.1
			"ambra": c = Color(0.95, 0.60, 0.14); e = 1.0 if (int(t * 9.0) + k) % 5 < 2 else 0.15
			"caso": c = [Color(0.95, 0.18, 0.08), Color(0.95, 0.6, 0.14), Color(0.3, 0.75, 0.35)][(k * 7 + int(t * 5.0)) % 3]; e = 1.0 if (k * 13 + int(t * 7.0)) % 4 else 0.0
			"una": if k == 11: c = Color(0.95, 0.18, 0.08); e = 1.4 if lam else 0.0
			"due": if k in [18, 19]: c = Color(0.98, 0.65, 0.14); e = 1.4 if lam else 0.2
		if k % 5 == 3 and lam_mod == "verde": c = Color(0.85, 0.80, 0.6); e = 0.5
		var m: StandardMaterial3D = lampade[k].material_override; m.emission = c; m.emission_energy_multiplier = e; m.albedo_color = c * (0.25 + 0.4 * e)
	for k in aghi.size():
		var a: Node3D = aghi[k][0]; var z: float = aghi[k][1] + 0.05 * sin(t * 2.0 + k)
		if ago_mod == "pazzo": z = 1.9 * sin(t * (5.0 + k) + k * 2.0)
		elif ago_mod == "zero" or (ago_mod == "uno" and k == 1): z = 2.1
		a.rotation.z = lerp_angle(a.rotation.z, z, minf(1.0, dt * 7.0))
	for k in gente.size():
		var o: Nave = gente[k]; var p: Vector3 = o.get_meta("p"); var r: Vector3 = o.get_meta("r")
		if k == riparatore: p = Vector3(0.62, -0.95, -0.42); r = Vector3(0.18, PI + 0.1, 0.12 * sin(t * 3.0))
		o.gesto = "lavora" if k == riparatore else ("saluta" if _saluta else ("molle" if sonno > 0.5 else "seduto"))
		if _saluta: r = Vector3(0, PI - float(p.x) * 0.2, 0.04 * sin(t * 2.0 + k)); p.y = -1.18 + 0.05 * sin(t + k)
		elif false: r = Vector3(0, 0.25 + 0.1 * sin(t * 4.0), 0.07 * sin(t * 5.0))
		r.x -= sonno * 0.0; r.z += sonno * (0.28 if k % 2 else -0.28); r.y += 0.05 * sin(t * 0.7 + k * 2.0)
		if fuoco > 0 or risucchio > 0: r.z += 0.10 * sin(t * 8.0 + k)
		o.position = o.position.lerp(p + Vector3(0, 0.012 * sin(t * 1.1 + k), 0), dt * 1.8); o.rotation = o.rotation.lerp(r, dt * 2.0)
	if bolle > 0 and oggetti.size() < 46:
		bolle -= dt; for k in 2: _oggetto("bolla", Vector3(1.3, 0.1, -0.9), Vector3(randf_range(-0.7, 0.0), randf_range(-0.3, 0.45), randf_range(0.0, 0.5))).scale = Vector3.ONE * randf_range(0.4, 1.7)
	var foro := Vector3(2.0, 0.85, 0.1)
	for q in oggetti:
		if risucchio > 0: q.v += (foro - q.n.position).normalized() * risucchio * dt * 2.2
		q.v *= 1.0 - dt * (0.35 if q.t == "bolla" else 0.05); q.n.position += q.v * dt; q.n.rotation += q.w * dt * 0.6
		if q.t == "bolla": q.n.position += Vector3(sin(t + q.f), cos(t * 0.8 + q.f), 0) * dt * 0.02
		if q.n.position.distance_to(foro) < 0.25 and risucchio > 0: q.n.visible = false
		for e in [[0, 1.8], [1, 1.5], [2, 1.5]]:
			if absf(q.n.position[e[0]]) > e[1]: q.n.position[e[0]] = signf(q.n.position[e[0]]) * e[1]; q.v[e[0]] *= -0.5

var _vetro: Array = []
func _vetri(f: float) -> void:
	if _vetro.is_empty():
		for s in [-1.0, 1.0]:
			var qm := QuadMesh.new(); qm.size = Vector2(1.3, 1.15); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; Utile.pezzo(self, qm, m, Vector3(s * 0.83, 0.76, -1.80)); _vetro.append(m)
	for k in 2: _vetro[k].albedo_color = Color(1.0, 0.45 + 0.14 * sin(t * 21.0 + k * 2.0) * sin(t * 13.0), 0.14, clampf(f * 1.2, 0, 0.92))
