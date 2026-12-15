class_name ScenaLuna
extends Scena
## Sul suolo lunare: discesa, ricognizione, allunaggio, passeggiata, ripartenza.

var DIR := Vector3(-0.72, 0.34, 0.50); var motivo := ""; var lato := 1.0
const SUOI := ["esita", "scarsa", "sito", "massi", "duro", "zampa", "extremis", "radura", "ribalta", "programma", "ripartito", "fiacco", "spento", "niente_sito", "cresta", "risale", "cade", "bloccati", "esplode"]
var mod: Nave; var p := Vector3.ZERO; var v := Vector3.ZERO; var inclin := 0.0; var inc_v := 0.0
var omini: Array = []; var bandiera: Node3D; var telo: MeshInstance3D; var rng := RandomNumberGenerator.new()
var crateri: Array = []; var polvere: CPUParticles3D; var esplosa := false; var luce: OmniLight3D; var guarda := "mod"; var salito := false
var base := 0.0; var tocco := -1.0; var scena := ""

func quota(q: Vector2) -> float:
	var h := 1.3 * sin(q.x * 0.013 + 1.0) * cos(q.y * 0.011) + 0.5 * sin(q.x * 0.05) * sin(q.y * 0.043 + 2.0)
	h *= smoothstep(10.0, 60.0, q.length())
	for c in crateri:
		var d: float = q.distance_to(c[0]) / c[1]
		if d < 2.4: h += c[1] * (0.30 * (d * d - 1.0) + 0.09 if d < 1.0 else 0.09 * exp(-(d - 1.0) * 3.0))
	var lon := q.length()
	if lon > 420.0: h += (lon - 420.0) * 0.16 * (0.55 + 0.45 * sin(q.angle() * 5.0 + 1.0) * cos(q.angle() * 3.0)) 
	return h

func monta() -> void:
	lato = -1.0 if caso % 2 else 1.0; DIR = [Vector3(-0.72, 0.34, 0.50), Vector3(0.78, 0.30, 0.42), Vector3(-0.40, 0.62, 0.60), Vector3(0.50, 0.22, 0.80)][caso % 4]
	spazio_nero(DIR); scena = u.scena; rng.seed = [12, 47, 91, 138][caso % 4]; motivo = str(g.get("m", ""))
	amb.ambient_light_color = Color(0.62, 0.62, 0.66); amb.ambient_light_energy = 0.20; sole.light_energy = 0.92; sole.shadow_enabled = true; sole.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sole.directional_shadow_max_distance = 150
	for k in 46:
		var c := Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * 380.0; var r := 3.0 + 34.0 * pow(rng.randf(), 3.0)
		if c.length() > r * 1.5 + 13.0: crateri.append([c, r])
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var N := 170
	var co := func(k: int) -> float: var f := (k - N / 2.0) / (N / 2.0); return signf(f) * (absf(f) * 150.0 + pow(absf(f), 4.0) * 1100.0)
	for i in N + 1:
		for j in N + 1:
			var q := Vector2(co.call(i), co.call(j)); st.set_uv(q / 46.0); st.add_vertex(Vector3(q.x, quota(q), q.y))
	for i in N:
		for j in N:
			var a := i * (N + 1) + j
			for e in [a, a + N + 1, a + 1, a + 1, a + N + 1, a + N + 2]: st.add_index(e)
	st.generate_normals()
	var m := Utile.mat(Color(0.92, 0.91, 0.90), 1.0, 0.0, load("res://tex/suolo_luna.jpg")); m.metallic_specular = 0.05; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	Utile.pezzo(self, st.commit(), m)
	var sasso := SphereMesh.new(); sasso.radius = 1.0; sasso.height = 1.5; sasso.radial_segments = 7; sasso.rings = 4; var ms := Utile.mat(Color(0.36, 0.355, 0.35), 1.0)
	for k in 90:
		var q := Vector2.from_angle(rng.randf() * TAU) * (9.0 + 120.0 * pow(rng.randf(), 1.6)); var s := rng.randf_range(0.1, 0.6) * (1.0 + q.length() / 60.0)
		var n := Utile.pezzo(self, sasso, ms, Vector3(q.x, quota(q), q.y), Vector3(rng.randf() * 3, rng.randf() * 3, 0)); n.scale = Vector3(s, s * rng.randf_range(0.5, 0.9), s * rng.randf_range(0.7, 1.2))
	var ter := pianeta("terra", 130.0, DIR); add_child(ter); ter.position = Vector3(-520, 640, -2500); ter.rotation = Vector3(0.4, {"usa": 2.9, "urss": 0.9, "europa": 1.6, "asia": 0.1}[naz], 0.2)
	mod = Nave.crea("son" if x.tipo == "sonda" else ("h" if x.get("caps", "") == "h" else x.get("mod", "d")), naz); add_child(mod); base = -mod.basso + 0.02
	polvere = fx.em.suolo; polvere.scale_amount_min = 1.2; polvere.scale_amount_max = 2.6; polvere.initial_velocity_min = 5; polvere.initial_velocity_max = 17; polvere.damping_min = 2; polvere.damping_max = 5; polvere.gravity = Vector3(0, -0.5, 0); polvere.lifetime = 2.6; polvere.flatness = 0.97
	polvere.color_ramp = fx._gr([[0, Color(0.45, 0.45, 0.45, 0)], [0.15, Color(0.42, 0.42, 0.42, 0.16)], [1, Color(0.5, 0.5, 0.5, 0)]])
	luce = OmniLight3D.new(); luce.light_color = Color(0.8, 0.86, 1.0); luce.omni_range = 18; luce.light_energy = 0; add_child(luce)
	cam.min_d = 5.0; cam.max_d = 300.0; cam.pavimento = 1.2
	if contesto.get("attesa", false): p = Vector3(0, base, 0); mod.position = p; cam.inquadra(0.6, 0.12, 22, 45); return
	if motivo.begins_with("t:") and u.passo == "passeggiata": _tuta(motivo.trim_prefix("t:")); mod.position = p; return
	if motivo in ["m:radura", "m:massi", "m:niente_sito"]: _massi()
	match str(u.passo):
		"discesa": _discesa()
		"foto": _foto()
		"allunaggio": _allunaggio()
		"passeggiata": _passeggiata()
		"decluna": _riparte()
	mod.position = p

func soggetto() -> Vector3:
	if guarda == "omino" and omini.size(): return omini[0].position + Vector3(0, 1.0, 0)
	return p

func _motore(si: bool) -> void:
	mod.accendi(si, mod.discesa if mod.discesa and not salito else (mod.salita if mod.salita else null))
	if si: suona("motori", -12)
	else: suoni.motori.stop(); fx.vai("suolo", false)

func _discesa() -> void:
	p = Vector3(-230, 330, -60); v = Vector3(26, -8, 5); inclin = -1.1; inc_v = 0.10
	cam.inquadra(0.5 * lato, [0.35, 0.1, 0.7][caso % 3], 34, 46); cam.inquadra(0.9 * lato, [0.12, 0.3, 0.2][caso % 3], 26, 46, Vector3.ZERO, 7.0); di("Accensione del motore di discesa."); _a(0.4, func(): _motore(true))
	if scena in ["perso", "schianto"]:
		_a(4.6, func(): _scoppia()); fine(8.5); return
	if scena == "annullato":
		_a(3.6, func(): _motore(false); allarme.emit(true); suona("allarme", -12); di(_va("Il motore si spegne! Risalire!"))); _a(5.6, func(): allarme.emit(false); _motore(true); v = Vector3(14, 14, 4); inc_v = 0.0; di(_vb("Discesa annullata. Si torna alla capsula."))); fine(9.0); return
	if motivo == "m:scarsa": _a(2.6, func(): di(g.a); allarme.emit(true); suona("allarme", -14); debole = 0.3; acc = -1.4); _a(5.8, func(): di(g.b); allarme.emit(false))
	elif motivo == "m:esita":
		for k in 3: _a(1.6 + k * 0.7, func(): _motore(false)); _a(1.9 + k * 0.7, func(): _motore(true); cam.scossa = 0.5)
		_a(1.7, func(): di(g.a); allarme.emit(true)); _a(5.0, func(): di(g.b); allarme.emit(false))
	elif scena != "ok": _a(3.4, func(): allarme.emit(true); suona("allarme", -14); di("Spinta irregolare. Ci si lavora.")); _a(5.6, func(): allarme.emit(false); di("Motore di nuovo stabile."))
	else: _a(3.6, func(): di("Trecento metri. I crateri si avvicinano."))
	fine(8.2)

func _foto() -> void:
	p = Vector3(-110, 125, 20); v = Vector3(15, -3.5, -3); inclin = -0.3; inc_v = 0.03
	_motore(true); cam.pavimento = -50; cam.inquadra(1.2, 1.15, 40, 50); cam.inquadra(1.0, 0.95, 58, 50, Vector3(10, -20, 0), 6.0); di(["Si cerca un posto dove posarsi.", "Crateri a ore due. Più a sinistra.", "Sembra liscio, laggiù..."][caso % 3])
	if scena in ["schianto", "perso"]: _a(3.0, func(): v.y = -30.0; di(_va("Troppo bassi! Troppo bassi!")); allarme.emit(true)); _schianta_quando = true; return
	if scena == "annullato": _a(3.4, func(): di(_va("Solo massi e crateri.")); allarme.emit(true); suona("allarme", -14); v = Vector3(10, 16, 0)); _a(5.2, func(): di(_vb("Allunaggio annullato."))); fine(8.0); return
	if motivo == "m:sito": _a(1.8, func(): di(g.a); v = Vector3(26, 2.5, 8 * lato); inclin = -0.5); _a(4.6, func(): di(g.b); v = Vector3(12, -4, 2)); fine(7.6); return
	if motivo == "m:massi": _a(1.8, func(): di(g.a); v = Vector3(8, -2, 0); allarme.emit(true); cam.inquadra(0.4 * lato, 0.5, 34, 48, Vector3(12, -14, 0), 4.0)); _a(5.0, func(): di(g.b); allarme.emit(false)); fine(7.8); return
	_a(3.4, func(): di("Laggiù, una piana libera. Si scende!" if u.ok else "Terreno accidentato, ma si può tentare.")); fine(6.2)
var _schianta_quando := false

func _allunaggio() -> void:
	p = Vector3(-13, 46, 5); v = Vector3(1.7, -6.0, -0.65); inclin = -0.14; inc_v = 0.018
	_motore(true); var rg: Array = [[0.55, 0.05, 42.0, 0.8, 0.10, 27.0], [-0.7, 0.30, 46.0, -0.4, 0.06, 24.0], [1.6, 0.03, 34.0, 1.2, 0.14, 30.0]][caso % 3]
	cam.inquadra(rg[0], rg[1], rg[2], 46); cam.inquadra(rg[3], rg[4], rg[5], 44, Vector3.ZERO, 8.0); di(["Quaranta metri. Giù a sei al secondo.", "Contatto radar. Quaranta metri e si scende.", "Carburante al dieci per cento. Quaranta metri."][caso % 3])
	if scena in ["schianto", "perso"]:
		_schianta_quando = true; _a(3.0, func(): allarme.emit(true); suona("allarme", -10); di(_va("Perdiamo il controllo!")); _motore(false); inc_v = 0.35; v.x = 3.0); return
	if scena == "annullato":
		_a(3.4, func(): allarme.emit(true); suona("allarme", -12); di(_va("Retrorazzi in avaria! Interrompere!")); salito = true; _stacca(); v = Vector3(0, 12, 0)); _a(6.2, func(): di(_vb("Si risale in orbita."))); fine(8.4); return
	var mt := motivo.trim_prefix("m:"); _atterra = true
	if mt in ["duro", "zampa", "ribalta"]: _a(3.0, func(): di(g.a); allarme.emit(true); suona("allarme", -12); duro = 2.0); return
	if mt == "extremis": _a(2.6, func(): di(g.a); allarme.emit(true); suona("allarme", -12); sbanda = 1.0); _a(5.2, func(): sbanda = 0.0; allarme.emit(false)); return
	if mt == "radura": _atterra = false; _a(2.8, func(): di(g.a); v = Vector3(7.5, 0.0, 3.0 * lato); inclin = -0.32; inc_v = 0.05); _a(6.4, func(): v = Vector3(1.0, -3, 0); _atterra = true; inc_v = 0.0); return
	_a(3.2, func(): di("Venti metri. Alziamo un po' di polvere." if u.ok else "Duro! Duro! Tenetevi!"))
var _atterra := false

func _omino(q: Vector2, gir: float) -> Nave:
	var o := Nave.crea("luna", naz); add_child(o); o.position = Vector3(q.x, quota(q), q.y); o.rotation.y = gir; omini.append(o); return o

func _passeggiata() -> void:
	p = Vector3(0, base, 0); var o := _omino(Vector2(4.0, 5.0), 0.4); cam.inquadra(0.35, 0.10, 11, 45); cam.inquadra(0.65, 0.06, 14, 45, Vector3(0, 0.6, 0), 7.0); guarda = "omino"
	o.set_meta("meta", Vector3(8.5, 0, 11.0)); di(["Un piccolo passo...", "Cammino sulla Luna. Cammino sulla Luna!", "La polvere è fine come farina.", "Il silenzio, qui, è assoluto."][caso % 4]); suona("bip", -20)
	if scena in ["perso_uno", "perso"]:
		_a(3.4, func(): allarme.emit(true); suona("allarme", -10); di("La tuta perde aria!"); o.remove_meta("meta"); o.set_meta("cade", true)); _a(6.4, func(): di("Non risponde più.")); fine(9.0); return
	if scena == "bloccato" or scena == "annullato" or not u.ok:
		_a(3.4, func(): allarme.emit(true); suona("allarme", -13); di("Problema alla tuta.")); _a(6.0, func(): allarme.emit(false); di("Passeggiata interrotta, si rientra." if scena == "annullato" else "Sistemato. Si continua!"))
	if u.ok:
		if caso % 3 == 1:        # raccolta dei campioni
			o.set_meta("poi", "lavora"); _pianta(Vector3(-5.0, 0, 8.0)); for k in 5: var cs := Utile.scatola(self, Vector3(0.22, 0.18, 0.2), Vector3(9.0 + k * 0.4, quota(Vector2(9, 11.6)) + 0.08, 11.8 + 0.3 * (k % 2)), Utile.mat(Color(0.35, 0.34, 0.33), 1.0)); cs.rotation = Vector3(k, k * 2.0, k * 0.5)
			Utile.scatola(self, Vector3(0.7, 0.35, 0.4), Vector3(7.6, quota(Vector2(7.6, 12.0)) + 0.2, 12.0), Utile.mat(Color(0.65, 0.66, 0.68), 0.4, 0.4)); _a(4.4, func(): di("Campioni nel contenitore. Guarda questo!")); cam.inquadra(-0.4, 0.14, 9, 45, Vector3.ZERO, 6.0)
		elif caso % 3 == 2:      # il salto col saluto
			o.set_meta("poi", "saluta"); _pianta(Vector3(9.6, 0, 11.8)); _a(4.6, func(): o.remove_meta("meta"); o.set_meta("salta", true); di("Un salto e un saluto a casa!"))
		else: o.set_meta("poi", "saluta"); _a(3.6, func(): _pianta(Vector3(9.6, 0, 11.8)); di("La bandiera è sulla Luna."))
	if int(contesto.get("lem", 2)) > 1: _a(2.0, func(): _omino(Vector2(3.4, 4.4), 0.9).set_meta("meta", Vector3(6.4, 0, 12.6)))
	fine(9.4)

func _pianta(q: Vector3) -> void:
	bandiera = Node3D.new(); add_child(bandiera); bandiera.position = Vector3(q.x, quota(Vector2(q.x, q.z)), q.z); bandiera.rotation.y = 0.5
	Utile.scatola(bandiera, Vector3(0.05, 2.5, 0.05), Vector3(0, 1.25, 0), Utile.mat(Color(0.8, 0.8, 0.8), 0.4, 0.5))
	var t2 := Image.create(96, 64, false, Image.FORMAT_RGB8); var c: Color = Nave.SEGNO[naz]; t2.fill(Color(0.92, 0.92, 0.90)); t2.fill_rect(Rect2i(0, 20, 96, 24), c)
	if naz == "urss": t2.fill(c); t2.fill_rect(Rect2i(10, 8, 18, 14), Color(0.92, 0.76, 0.25))
	elif naz == "europa": t2.fill(c); for k in 12: var a := TAU * k / 12; t2.fill_rect(Rect2i(int(48 + cos(a) * 20) - 2, int(32 + sin(a) * 20) - 2, 5, 5), Color(0.95, 0.82, 0.3))
	elif naz == "asia": t2.fill(c); t2.fill_rect(Rect2i(36, 20, 24, 24), Color(0.95, 0.80, 0.35))
	elif naz == "usa":
		for k in 7: t2.fill_rect(Rect2i(0, k * 10, 96, 5), Color(0.70, 0.16, 0.16)); 
		t2.fill_rect(Rect2i(0, 0, 42, 35), Color(0.14, 0.2, 0.42))
	var m := Utile.mat(Color.WHITE, 0.9, 0, ImageTexture.create_from_image(t2)); m.cull_mode = BaseMaterial3D.CULL_DISABLED
	Utile.scatola(bandiera, Vector3(1.5, 0.04, 0.04), Vector3(0.75, 2.46, 0), Utile.mat(Color(0.8, 0.8, 0.8), 0.4, 0.5)); var qd := QuadMesh.new(); qd.size = Vector2(1.45, 0.95); Utile.pezzo(bandiera, qd, m, Vector3(0.75, 1.98, 0))

func _stacca() -> void:
	if not mod.discesa: return
	var d := mod.discesa; d.reparent(self, true); salito = true; if u.passo == "allunaggio": schegge.append({"n": d, "v": Vector3(0.5, -5, 0), "w": Vector3(0.2, 0, 0.3)})
	mod.accendi(true, mod.salita); suona("motori", -10)

func _riparte() -> void:
	p = Vector3(0, base, 0); _pianta(Vector3(9.6, 0, 11.8)); cam.inquadra(0.5, 0.08, 25, 45); cam.inquadra(0.8, 0.05, 21, 45, Vector3(0, -0.5, 0), 4.0); di(["Pronti a ripartire. Tre, due, uno...", "Addio, Luna. Accensione fra tre, due, uno...", "Ultimo sguardo intorno. Tre, due, uno..."][caso % 3])
	if scena == "bloccato":
		_a(3.0, func(): suona("strappo", -12); di("...")); _a(4.4, func(): allarme.emit(true); suona("allarme", -12); di(_vb("Il motore non parte. Siamo bloccati qui.")); cam.inquadra(1.3, 0.22, 70, 40, Vector3.ZERO, 7.0)); fine(10.5); return
	if scena in ["schianto", "perso"]: _a(3.0, func(): _scoppia()); fine(7.6); return
	var mt := motivo.trim_prefix("m:"); var t0 := 3.2
	if mt in ["programma", "ripartito"]:
		_a(2.6, func(): di(g.a); allarme.emit(true); suona("allarme", -13); if mt == "ripartito": suona("strappo", -14); polvere.global_position = Vector3(0, 1.0, 0); cam.inquadra(1.1 * lato, 0.15, 17, 45, Vector3.ZERO, 3.0)); for k in 3: _a(3.6 + k * 0.7, func(): suona("bip", -12)); t0 = 6.4
	if mt == "fiacco": _a(3.4, func(): di(g.a); debole = 0.4; acc = 1.1; allarme.emit(true)); _a(8.6, func(): debole = 1.0; acc = 5.0)
	if scena != "ok" and u.ok == false: _a(2.0, func(): allarme.emit(true); di("Spinta bassa... aspetta..."))
	_a(t0, func(): allarme.emit(false); _stacca(); v = Vector3(0, 2.0 if mt != "fiacco" else 0.5, 0); acc = 5.5; cam.scossa = 0.6; di(_vb("Decollo dalla Luna!") if mt != "fiacco" else "Via!"); polvere.global_position = Vector3(0, 1.0, 0); fx.vai("suolo"))
	_a(t0 + 1.2, func(): fx.vai("suolo", false)); _a(t0 + 2.4, func(): cam.inquadra(0.3, -0.10, 34, 45, Vector3.ZERO, 3.0); if mt == "fiacco": _a(t + 3.0, func(): di(g.b))); fine(t0 + (6.2 if mt != "fiacco" else 8.6))
var acc := 0.0

func _scoppia() -> void:
	esplosa = true; _motore(false); mod.visible = false; allarme.emit(true)
	sbriciola(p, v * 0.3 + Vector3(0, 3, 0), 13.0, [Nave.PELLE[naz], Color(0.7, 0.5, 0.18), Color(0.15, 0.15, 0.16)], 1.6)
	for n in ["palla", "bagliore"]: fx.em[n].scale_amount_min = 1.0; fx.em[n].scale_amount_max = 2.6
	fx.scoppio(p, Vector3.ONE * 1.8, 11.0); polvere.global_position = Vector3(p.x, 1.0, p.z); fx.vai("suolo"); _a(t + 0.8, func(): fx.vai("suolo", false))
	luce.light_color = Color(1, 0.6, 0.3); luce.position = p + Vector3(0, 3, 2); luce.omni_range = 60; luce.light_energy = 4.0; suona("esplosione", -3); cam.scossa = 2.2; di("Segnale interrotto."); cam.inquadra(cam.yaw + 0.3, 0.2, 60, 45, Vector3.ZERO, 5.0)

func avanza(dt: float) -> void:
	muovi_schegge(dt, 1.6, 0.3)
	if telo: pass
	if not esplosa:
		v.y += acc * dt; p += v * dt; inclin += inc_v * dt; if resta != 0.0: inclin = move_toward(inclin, resta, dt * (0.5 if absf(resta) < 1.0 else 0.35 + absf(inclin) * 0.8))
		mod.position = p; mod.rotation.z = inclin; mod.anima(dt, 0.9 * debole)
		var sotto := quota(Vector2(p.x, p.z)) + base
		if _atterra:
			var h := p.y - sotto; v.y = -clampf(h * 0.42 * duro, (1.1 if u.ok else 2.6) * duro, 6.0 * duro); v.x += sbanda * sin(t * 2.2) * 9.0 * dt; inclin += sbanda * cos(t * 2.2) * 0.5 * dt; v.x = lerpf(v.x, 0.0, dt * 0.35); v.z = lerpf(v.z, 0.0, dt * 0.35); inclin = lerpf(inclin, 0.0, dt * 0.6)
			if h < 22.0 and tocco < 0: polvere.global_position = Vector3(p.x, quota(Vector2(p.x, p.z)) + 0.6, p.z); fx.vai("suolo")
			if h <= 0.02 and tocco < 0:
				tocco = t; _atterra = false; v = Vector3.ZERO; inc_v = 0.0; p.y = sotto; _motore(false); cam.scossa = 0.3 if u.ok else 1.4; suona("strappo", -10)
				_toccata()
		if _schianta_quando and p.y <= sotto + 0.2 and t > 1.0: _schianta_quando = false; p.y = sotto; _scoppia(); fine(t + 4.6)
		if _schianta_quando and t > 3.0: v.y -= 5.0 * dt
		var acceso: bool = mod.fiamme.any(func(f): return f.visible)
		luce.position = p + Vector3(0, mod.basso * 0.8, 0); luce.light_energy = 1.4 if acceso else 0.0
	else: luce.light_energy = maxf(0.0, luce.light_energy - dt * 2.0)
	for o in omini:
		if o.has_meta("meta"):
			var m: Vector3 = o.get_meta("meta"); var d := Vector2(m.x - o.position.x, m.z - o.position.z)
			if d.length() > 0.15:
				var q := Vector2(o.position.x, o.position.z) + d.normalized() * 1.25 * dt; var salto := absf(sin(t * 3.0)) * 0.28
				o.position = Vector3(q.x, quota(q) + salto, q.y); o.rotation.y = lerp_angle(o.rotation.y, atan2(d.x, d.y), dt * 3.0)
				o.gesto = "cammina"; o.ritmo = 3.0; o.ampio = 0.8
			else: o.remove_meta("meta"); o.gesto = o.get_meta("poi", "fermo"); o.ritmo = 1.0
		elif o.has_meta("salta"): o.position.y = quota(Vector2(o.position.x, o.position.z)) + 1.1 * absf(sin(t * 1.5)); o.gesto = "saluta"
		elif o.has_meta("cade"): o.gesto = "molle"; o.rotation.x = move_toward(o.rotation.x, PI / 2 * 0.95, dt * 0.9); o.position.y = quota(Vector2(o.position.x, o.position.z)) + 0.22

var debole := 1.0; var duro := 1.0; var sbanda := 0.0; var resta := 0.0
func _va(q: String) -> String: return g.a if str(g.get("a", "")) != "" else q
func _vb(q: String) -> String: return g.b if str(g.get("b", "")) != "" else q

func _massi() -> void:          # un campo di massi grandi dove si doveva scendere
	var s := SphereMesh.new(); s.radius = 1.0; s.height = 1.6; s.radial_segments = 8; s.rings = 5; var ms := Utile.mat(Color(0.38, 0.375, 0.37), 1.0)
	for k in 46:
		var q := Vector2(rng.randf_range(-34, 22), rng.randf_range(-26, 26)); var z := rng.randf_range(0.8, 2.6)
		if u.passo == "allunaggio" and q.distance_to(Vector2(17, 8 * lato)) < 9.0: continue
		var n := Utile.pezzo(self, s, ms, Vector3(q.x, quota(q) + z * 0.2, q.y), Vector3(rng.randf() * 3, rng.randf() * 3, rng.randf())); n.scale = Vector3(z, z * rng.randf_range(0.6, 1.0), z * rng.randf_range(0.7, 1.2))

func _toccata() -> void:
	var mt := motivo.trim_prefix("m:")
	match mt:
		"duro": cam.scossa = 2.4; suona("strappo", -2); _a(t + 1.2, func(): di(g.b); allarme.emit(false)); fine(t + 5.0)
		"zampa": cam.scossa = 2.6; suona("strappo", -2); resta = 0.20 * lato; _a(t + 1.4, func(): di(g.b); allarme.emit(false)); cam.inquadra(cam.yaw, 0.05, 20, 44, Vector3.ZERO, 3.0); fine(t + 5.4)
		"ribalta": cam.scossa = 2.0; suona("strappo", -2); resta = 1.62 * lato; _a(t + 2.6, func(): cam.scossa = 2.5; suona("esplosione", -12); polvere.global_position = Vector3(p.x - 2 * lato, 1.0, p.z); fx.vai("suolo"); p.y -= 1.0; sbriciola(p, Vector3(0, 2, 0), 4.0, [Nave.PELLE[naz], Color(0.7, 0.5, 0.18), Color(0.2, 0.2, 0.2)], 0.5)); _a(t + 3.6, func(): fx.vai("suolo", false); di(g.b)); fine(t + 6.6)
		_: di(_vb("Contatto! Siamo sulla Luna!") if x.tipo != "sonda" else "La sonda è sul suolo lunare!"); fine(t + 4.6)

## le disavventure con la tuta, sul suolo lunare
func _tuta(q: String) -> void:
	p = Vector3(0, base, 0); var T: Array = ScenaSpazio.TUTE.get(q, ScenaSpazio.TUTE.annullata); var o := _omino(Vector2(4.0, 5.0), 0.4); guarda = "omino"; var casa_ := Vector3(2.8, 0, 4.2)
	cam.inquadra(0.35 * lato, 0.10, 10, 45); cam.inquadra(0.7 * lato, 0.08, 8, 45, Vector3(0, -0.1, 0), 6.0); if caso % 2 == 0: _pianta(Vector3(9.6, 0, 11.8))
	if T[3] == 4: o.visible = false; guarda = "mod"; cam.inquadra(0.5 * lato, 0.06, 15, 45); for k in 4: _a(1.4 + k * 1.1, func(): suona("strappo", -18))
	elif T[3] in [2, 3, 5]: o.position = Vector3(casa_.x + 0.6, quota(Vector2(3.4, 4.8)), 4.8); o.rotation.y = -2.4; o.gesto = "aggrappa"
	else: o.set_meta("meta", Vector3(8.0, 0, 10.0)); di(["Un piccolo passo...", "Cammino sulla Luna!", "La polvere è fine come farina."][caso % 3])
	_a(2.8, func(): di(g.a); allarme.emit(true); suona("allarme", -12); if not T[3] in [2, 3, 4, 5]: o.remove_meta("meta"); o.gesto = "fermo"; cam.scossa = 0.2)
	if T[0] > 0:
		var j: CPUParticles3D = fx.em.vapore; j.emission_box_extents = Vector3.ONE * 0.04; j.scale_amount_min = 0.05; j.scale_amount_max = 0.12 if T[0] < 3 else 0.24; j.gravity = Vector3.ZERO; j.direction = Vector3(0.6, 0.5, 0.6); j.spread = 14; j.initial_velocity_min = 1.2; j.initial_velocity_max = 2.4; j.lifetime = 1.2
		_a(2.8, func(): j.global_position = o.position + Vector3(0.3, 1.25, 0.2); j.restart(); j.emitting = true; suona("vapore", -20)); if T[3] > 0: _a(5.6, func(): j.emitting = false; suoni.vapore.stop())
	if T[1]: _a(4.2, func(): o.remove_meta("meta"); o.set_meta("cade", true))
	if T[2] > 0:
		_a(3.6, func(): var c := _omino(Vector2(2.6, 3.8), 0.8); c.set_meta("meta", o.position + Vector3(-0.7, 0, -0.5) * (1.0 if T[2] == 1 else 4.5)); c.set_meta("poi", "lavora" if T[2] == 1 else "molle"))
		if T[2] == 1: _a(8.4, func(): o.remove_meta("cade"); o.gesto = "fermo"; o.rotation.x = 0.0; o.set_meta("meta", casa_))
	elif T[3] == 1: _a(5.4, func(): o.gesto = "fermo"; o.set_meta("meta", casa_); o.set_meta("poi", "aggrappa") if not q in ["riparata", "fatica"] else o.set_meta("meta", Vector3(8.0, 0, 10.0)))
	elif T[3] == 2: _a(6.2, func(): o.gesto = "saluta"; suona("strappo", -10))
	_a(6.8, func(): di(g.b); if int(u.get("grav", 0)) < 3: allarme.emit(false)); fine(10.4)
