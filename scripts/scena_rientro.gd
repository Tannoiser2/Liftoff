class_name ScenaRientro
extends Scena
## Il ritorno: muro di fuoco nell'atmosfera, paracadute, mare o steppa, e la pista per la navetta.

const SUOI := ["scudo_lento", "scudo", "mosso", "lontano", "disperso", "ossidrica", "affonda", "affonda_subito", "attorcigliato", "squarcio", "soffio", "nessuno", "gomma", "fuori_pista", "mezzi", "fuocherello", "incendio", "rogo", "duro", "pancia", "schianto", "lunga", "oltre", "riserva", "turbolenza", "corta", "tempesta"]

var nave: Nave; var perno: Node3D; var plasma: MeshInstance3D; var cielo: ShaderMaterial; var luce: OmniLight3D
var p := Vector3.ZERO; var v := Vector3.ZERO; var fuoco := 0.0; var fuoco_v := 0.0; var giro := Vector3.ZERO
var para: Array[Node3D] = []; var aperto := 0.0; var apri := false; var mare := true; var scena := ""; var esplosa := false
var a_terra := false; var elic: Node3D; var pale: Node3D; var affonda := 0.0; var navetta := false; var quota_alta := 1.0; var nuv: CPUParticles3D; var globo: Node3D; var danno := 1.0

var motivo := ""; var lato := 1.0; var gg := 0; var modo := "elic"; var fiotto := 1.0; var frena := 9.0; var rulla := ""; var fumo_da := ""; var nave_s: Node3D; var gommone: Node3D; var mat_mare: ShaderMaterial

func monta() -> void:
	motivo = str(g.get("m", "")).trim_prefix("r:"); lato = -1.0 if caso % 2 else 1.0; gg = [1, 0, 3, 1][caso % 4]; modo = ["elic", "nave", "gommone"][caso % 3]
	if motivo == "tempesta": gg = 4
	if motivo in ["disperso", "mosso"]: gg = 4 if motivo == "disperso" or caso % 2 else 1
	scena = u.scena; navetta = x.get("caps", "") == "f"; mare = naz in ["usa", "europa"] and not navetta
	nave = Nave.crea(x.get("caps", "a"), naz); perno = Node3D.new(); add_child(perno); perno.add_child(nave); cam.min_d = 5.0; cam.max_d = 400
	luce = OmniLight3D.new(); luce.light_color = Color(1.0, 0.5, 0.2); luce.omni_range = 30; luce.light_energy = 0; add_child(luce)
	if not navetta: _solo_capsula()
	if u.passo == "rientro": _rientro()
	else: _recupero()
	if contesto.get("attesa", false): eventi.clear(); voce.emit(""); fuoco_v = 0.8; v = Vector3(1.2, -1.2, 0.4)

func _solo_capsula() -> void:      # in casa torna solo il cono
	perno.remove_child(nave); nave.free(); nave = Nave.new(); nave.naz = naz; nave.id = "x"
	var r: float = {"a": 0.95, "b": 1.15, "c": 1.75, "h": 2.3}.get(x.get("caps", "a"), 1.0); nave.raggio = r; nave.alto = nave.cabina_vera(x.get("caps", "a"), r); perno.add_child(nave)

func _cielo(q: float) -> void:
	cielo = cielo_aperto(gg, q, 0.0011); sole.directional_shadow_max_distance = 120

func soggetto() -> Vector3: return perno.position

func _rientro() -> void:
	var dir := Vector3(0.6, 0.5, 0.6); spazio_nero(dir); cam.pavimento = -1e9; cam.min_i = -1.2
	globo = pianeta("terra", 900.0, dir, 0.3); add_child(globo); globo.position = Vector3(-80, -960, -320); globo.rotation = Vector3(0.7, {"usa": 2.9, "urss": 0.9, "europa": 1.6, "asia": 0.1}[naz], 0.3)
	perno.rotation = Vector3(0.0, 0.3, -1.05) if not navetta else Vector3(0, 0.3, -1.9)      # scudo in avanti e in basso
	var m := ShaderMaterial.new(); m.shader = load("res://shader/plasma.gdshader"); m.set_shader_parameter("rumore", load("res://tex/rumore.png")); var r := nave.raggio * (1.25 if not navetta else 1.6)
	plasma = Utile.pezzo(perno, Utile.tornio([Vector2(0.05, -0.35 * r), Vector2(r * 0.7, -0.22 * r), Vector2(r * 1.06, 0.15 * r), Vector2(r * 1.25, 1.6 * r), Vector2(r * 1.1, 4.5 * r), Vector2(r * 0.7, 9.0 * r)], 40), m)
	if navetta: plasma.position.y = -1.0; plasma.rotation.x = 0.4
	plasma.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rg: Array = [[0.6, 0.15, 6.0, 1.1, 0.05, 4.5], [-0.9, 0.4, 7.5, -0.5, 0.1, 4.2], [2.0, 0.0, 5.0, 1.4, 0.3, 6.5]][caso % 3]
	cam.inquadra(rg[0], rg[1], 10 + r * rg[2], 45); cam.inquadra(rg[3], rg[4], 8 + r * rg[5], 45, Vector3.ZERO, 8.0); di(["Scudo in avanti. Comincia il rientro.", "Si tocca l'atmosfera. Tenetevi.", "Angolo di rientro corretto. Ci siamo."][caso % 3])
	_a(1.6, func(): fuoco_v = 1.0; suona("motori", -12); di("Lo scudo è incandescente. Silenzio radio."))
	if scena in ["brucia", "perso"]:
		_a(4.8, func(): allarme.emit(true); suona("allarme", -10); fuoco_v = 1.9; giro = Vector3(0.9, 0.5, 1.1); di("Lo scudo cede!"); cam.scossa = 1.2)
		_a(6.6, func(): _esplodi(Vector3(6, -3, 0))); _a(8.2, func(): di("Nessun segnale dalla capsula.")); fine(11.4); return
	if motivo == "scudo_lento":
		for k in 5: _a(3.4 + k * 0.6, func(): var sc := Utile.scatola(self, Vector3(0.5, 0.08, 0.4) * r, perno.position + Vector3(0.3 * k - 0.5, 0.3, 0.8), Utile.mat(Color(0.5, 0.2, 0.08), 0.9)); (sc.material_override as StandardMaterial3D).emission_enabled = true; (sc.material_override as StandardMaterial3D).emission = Color(1.0, 0.35, 0.08); schegge.append({"n": sc, "v": -perno.global_basis.y * -9.0 + Vector3(0, 1.0 + k * 0.4, 1.0 - k * 0.5), "w": Vector3(4, 3, k)}); cam.scossa = 0.8)
		_a(3.4, func(): di(g.a); allarme.emit(true); suona("allarme", -13)); _a(7.0, func(): allarme.emit(false); fuoco_v = 0.0; suoni.motori.volume_db = -20; di(g.b)); fine(9.8); return
	if scena != "ok" or not u.ok: _a(4.2, func(): allarme.emit(true); suona("allarme", -13); di("Temperatura oltre il limite. Tenere duro!"); fuoco_v = 1.35; cam.scossa = 0.7)
	_a(7.0, func(): allarme.emit(false); fuoco_v = 0.0; suoni.motori.volume_db = -20; di("Il fuoco si spegne... li sentiamo di nuovo!")); fine(9.6)

func _recupero() -> void:
	_cielo(0.0); var ter := PlaneMesh.new(); ter.size = Vector2(9000, 9000)
	if mare: ter.subdivide_width = 0; ter.subdivide_depth = 0
	var mt := ShaderMaterial.new()
	if mare:
		mt.shader = load("res://shader/mare.gdshader"); var st := PlaneMesh.new(); st.size = Vector2(400, 400); st.subdivide_width = 120; st.subdivide_depth = 120; mt.set_shader_parameter("rumore", load("res://tex/rumore.png"))
		mat_mare = mt; mt.set_shader_parameter("onda", 3.2 if motivo in ["mosso", "soffio"] else (2.2 if gg == 4 else 1.0)); Utile.pezzo(self, st, mt); Utile.pezzo(self, ter, mt, Vector3(0, -0.75, 0))
	else:
		mt.shader = load("res://shader/terreno.gdshader"); mt.set_shader_parameter("piazzale", load("res://tex/piazzale.jpg")); mt.set_shader_parameter("con_mare", 0.0); mt.set_shader_parameter("rumore", load("res://tex/rumore.png")); Utile.pezzo(self, ter, mt, Vector3(0, 0, 0))
	if navetta: _pista(); return
	perno.position = Vector3(-18, 62, -6); p = perno.position
	var origine := Vector3(0, 0, 0) if mare else Vector3(-900, 0, 700)
	if not mare: perno.position += origine; p = perno.position
	nuv = null; _paracadute(); _elicottero(origine)
	cam.inquadra(0.5 * lato, [-0.02, 0.25, -0.05][caso % 3], 50, 45, Vector3(0, 8, 0)); cam.inquadra(0.2 * lato, 0.06, 42, 45, Vector3(0, 6, 0), 6.0)
	if motivo != "nessuno": di(["Paracadute principali aperti!", "Eccoli! Tre vele bianche nel cielo!" if nave.raggio > 1.5 else "Eccolo! Una vela bianca nel cielo!", "Paracadute in vista."][caso % 3])
	suona("strappo", -8); apri = true; v = Vector3(2.4, -8.5, 0.8)
	if modo == "nave" and mare: _portaelicotteri()
	if motivo != "": _recupero_guasto(); return
	if scena == "perso": scena = "affonda"
	if scena in ["impatto", "affonda"] and u.grav >= 2 and not mare and scena == "affonda": scena = "impatto"
	if scena == "impatto": _a(1.8, func(): danno = 0.45; v = Vector3(3, -14, 1); allarme.emit(true); suona("allarme", -12); di("Un paracadute si attorciglia! Scende troppo in fretta!"))
	else: _a(2.6, func(): di("Le squadre di recupero li vedono." if scena != "fuori_rotta" else "Molto fuori rotta. Nessuno in vista."))
	if scena == "fuori_rotta" or scena == "affonda": elic.visible = false

func _paracadute() -> void:
	var n := 3 if nave.raggio > 1.5 else 1
	for k in n:
		var o := Node3D.new(); perno.add_child(o); o.position.y = nave.alto; para.append(o); var rp := 7.0; var q := PackedVector2Array()
		for j in 11: var an := deg_to_rad(-12 + j * 102.0 / 10.0); q.append(Vector2(cos(an) * rp * (1.0 if j < 10 else 0.05), sin(an) * rp * 0.62 + rp * 2.2))
		q[10] = Vector2(rp * 0.06, q[10].y)
		Utile.pezzo(o, Utile.tornio(q, 40, 0, TAU, true), Utile.mat(Color(0.95, 0.95, 0.95), 0.9, 0, load("res://tex/paracadute.jpg")))
		var sf := SurfaceTool.new(); sf.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in 14: var a := TAU * j / 14.0; Utile.trave(sf, Vector3.ZERO, Vector3(cos(a) * q[0].x, q[0].y, sin(a) * q[0].x), 0.05)
		Utile.pezzo(o, sf.commit(), Utile.mat(Color(0.75, 0.73, 0.68)))
		if n > 1: o.rotation = Vector3(cos(TAU * k / 3) * 0.42, 0, sin(TAU * k / 3) * 0.42)

func _elicottero(o: Vector3) -> void:
	elic = Node3D.new(); add_child(elic); elic.position = o + Vector3(46, 22, -30); elic.set_meta("o", o); var m := Utile.mat(Color(0.30, 0.34, 0.30) if naz != "usa" else Color(0.82, 0.83, 0.84), 0.5, 0.1); var sc := Utile.mat(Color(0.08, 0.09, 0.1), 0.2, 0.2)
	var c := CapsuleMesh.new(); c.radius = 1.3; c.height = 6.0; Utile.pezzo(elic, c, m, Vector3.ZERO, Vector3(0, 0, PI / 2)); Utile.scatola(elic, Vector3(6.0, 0.6, 0.5), Vector3(5.2, 0.5, 0), m); Utile.scatola(elic, Vector3(0.9, 2.2, 0.2), Vector3(8.0, 1.2, 0), Utile.mat(Nave.SEGNO[naz], 0.6))
	var s := SphereMesh.new(); s.radius = 1.15; s.height = 2.2; Utile.pezzo(elic, s, sc, Vector3(-2.1, 0.25, 0)); Utile.scatola(elic, Vector3(0.3, 1.0, 0.3), Vector3(0, 1.6, 0), sc); pale = Node3D.new(); pale.position.y = 2.1; elic.add_child(pale)
	for k in 2: var b := Utile.scatola(pale, Vector3(14, 0.06, 0.45), Vector3.ZERO, sc); b.rotation.y = k * PI / 2

func _pista() -> void:
	var o := Vector3(-1200, 0, 900); var corta := motivo == "corta"; if corta: o.x += 620.0
	if motivo == "oltre": o.x -= 1130.0
	if motivo == "lunga": o.x -= 1050.0
	var asf := Utile.mat(Color(0.20, 0.20, 0.205), 0.95); var bi := Utile.mat(Color(0.75, 0.75, 0.72), 0.9)
	Utile.scatola(self, Vector3(1800, 0.1, 46), o + Vector3(600, 0, 0), asf); for k in 60: Utile.scatola(self, Vector3(14, 0.12, 0.8), o + Vector3(-260 + k * 28, 0.01, 0), bi)
	for s in [-1.0, 1.0]: Utile.scatola(self, Vector3(1800, 0.12, 0.6), o + Vector3(600, 0.01, s * 21), bi)
	p = Vector3(-1330, 34, 900); perno.position = p; v = Vector3(46, -7.5, 0); perno.rotation = Vector3(0, 0, 0); nave.rotation = Vector3(-PI / 2, 0, -PI / 2); nave.rotation_order = EULER_ORDER_YXZ
	nave.basis = Basis(Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0))
	cam.inquadra(0.9 * lato, [0.06, 0.2, 0.03][caso % 3], 26, 45); cam.inquadra(0.3 * lato, 0.10, 20, 45, Vector3.ZERO, 7.0); di(["Navetta allineata alla pista.", "Carrello fuori. Finale.", "Quota trecento, velocità buona."][caso % 3]); para.clear(); carrello = Node3D.new(); perno.add_child(carrello)
	for q in [Vector3(2.3, -1.0, 0), Vector3(-1.4, -1.0, 0.9), Vector3(-1.4, -1.0, -0.9)]: Utile.scatola(carrello, Vector3(0.12, 0.8, 0.12), q + Vector3(0, 0.45, 0), Utile.mat(Color(0.6, 0.6, 0.6), 0.4, 0.4)); var ru := CylinderMesh.new(); ru.top_radius = 0.26; ru.bottom_radius = 0.26; ru.height = 0.3; Utile.pezzo(carrello, ru, Utile.mat(Color(0.06, 0.06, 0.06), 0.9), q + Vector3(0, 0.1, 0), Vector3(PI / 2, 0, 0))
	if motivo != "": _pista_guasto(); return
	if scena in ["impatto", "perso", "schianto"]: _a(2.2, func(): allarme.emit(true); suona("allarme", -10); di("Comandi bloccati!"); giro = Vector3(0.5, 0, -0.2))

func _esplodi(vv: Vector3) -> void:
	esplosa = true; perno.visible = false; fuoco_v = 0.0; suoni.motori.stop(); sbriciola(perno.position, vv, 9.0, [Nave.PELLE[naz], Color(0.2, 0.14, 0.1), Color(0.5, 0.5, 0.5)], nave.raggio)
	for n in ["palla", "bagliore"]: fx.em[n].scale_amount_min = 0.8; fx.em[n].scale_amount_max = 1.2 + nave.raggio
	if u.passo == "rientro": fx.vuoto()
	fx.scoppio(perno.position, Vector3.ONE * nave.raggio, 10.0, Vector3.ZERO); luce.position = perno.position + Vector3(0, 2, 2); luce.omni_range = 50; luce.light_energy = 4; suona("esplosione", -4); cam.scossa = 2.0; cam.inquadra(cam.yaw + 0.3, cam.incl, 40, 45, Vector3.ZERO, 4.0)

func avanza(dt: float) -> void:
	if elic: pale.rotate_y(dt * 22.0)
	if u.passo == "rientro":
		fuoco = move_toward(fuoco, fuoco_v, dt * 0.6); var m := plasma.material_override as ShaderMaterial; m.set_shader_parameter("ora", t); m.set_shader_parameter("forza", fuoco); plasma.visible = fuoco > 0.02
		globo.get_node("globo").rotate_y(dt * 0.012); perno.rotation += giro * dt
		if not esplosa: luce.position = perno.position - perno.global_basis.y * 2.5 + Vector3(0, 0, 1); luce.light_energy = fuoco * (1.7 + 0.2 * sin(t * 31)); cam.scossa = maxf(cam.scossa, fuoco * 0.35)
		else: luce.light_energy = maxf(0, luce.light_energy - dt * 3)
		muovi_schegge(dt, 2.0 if esplosa else 0.0)
		return
	if esplosa: luce.light_energy = maxf(0, luce.light_energy - dt * 3); muovi_schegge(dt, 9.8, 0.3); return
	if navetta: _atterra_navetta(dt); return
	muovi_gente(dt); muovi_schegge(dt, 9.8, 0.1)
	for o in galleggia: o.position.y = o.get_meta("q", 0.0) + 0.25 * sin(t * 1.2 + o.position.x) * fiotto; o.rotation.z = 0.06 * sin(t * 1.4 + o.position.x)
	aperto = minf(1.0, aperto + dt * 0.9); var f := smoothstep(0.0, 1.0, aperto)
	for k in para.size():
		var d: float = danno if k == 0 or para.size() == 1 else (1.0 if danno == 1.0 else 0.75); para[k].scale = Vector3(0.12 + 0.88 * f * d, 0.5 + 0.5 * f, 0.12 + 0.88 * f * d)
	if not a_terra:
		p += v * dt; perno.position = p; perno.rotation = Vector3(0.07 * sin(t * 1.3), 0, 0.08 * sin(t * 1.05))
		if p.y <= 0.2: _tocca()
	else:
		for o in para: o.scale.y = move_toward(o.scale.y, 0.05, dt * 0.35); o.rotation.z = move_toward(o.rotation.z, -1.35, dt * 0.6)
		if mare: perno.position.y = 0.1 + 0.3 * sin(t * 1.3) - affonda; perno.rotation = Vector3(0.10 * sin(t * 1.1), 0, 0.12 * sin(t * 1.5) + minf(affonda * 0.35, 1.2))
		if scena == "affonda": affonda += dt * (0.25 if affonda < 1.2 else 0.9) * rapida
		if fiotto > 1.0 and mare: perno.position.y += (fiotto - 1.0) * 0.5 * sin(t * 0.9); perno.rotation *= fiotto * 1.2
	if elic and elic.visible:
		var meta: Vector3 = elic.get_meta("o") + (Vector3(perno.position.x - elic.get_meta("o").x + 7, 17, perno.position.z - elic.get_meta("o").z - 7) if a_terra else Vector3(34, 24, -24)); var d := meta - elic.position
		elic.position += d * dt * 0.5; elic.rotation = Vector3(0, 0.5, clampf(d.x * 0.01, -0.25, 0.25))

func _tocca() -> void:
	a_terra = true; p.y = 0.0; perno.position = p; suona("strappo", -4); cam.scossa = 1.3 if scena == "impatto" else 0.5
	var a: CPUParticles3D = fx.em.suolo; a.global_position = p + Vector3(0, 0.4, 0); a.scale_amount_min = 0.5; a.scale_amount_max = 1.6; a.initial_velocity_min = 4; a.initial_velocity_max = 14; a.lifetime = 2.2; a.flatness = 0.6; a.gravity = Vector3(0, -2, 0); a.restart(); a.emitting = true; _a(t + 0.5, func(): fx.vai("suolo", false))
	cam.inquadra(0.35, 0.16, 26, 42, Vector3(0, 2, 0), 4.0)
	if motivo != "": _dopo_guasto(); return
	if u.ok: _festa()
	match scena:
		"affonda": di("La capsula imbarca acqua!"); allarme.emit(true); suona("allarme", -12); _a(t + 4.5, func(): di("È affondata." if u.grav >= 3 else "Sono fuori! La capsula affonda.")); fine(t + 7.5)
		"impatto": di("Impatto violento!"); _a(t + 3.0, func(): di("I soccorsi corrono al portello.")); fine(t + 6.0)
		"fuori_rotta": di("Giù, ma in mezzo al nulla."); _a(t + 2.6, func(): di("Dopo una lunga attesa, il recupero.")); fine(t + 5.6)
		_: di(["Ammaraggio perfetto! Bentornati a casa.", "Splendido ammaraggio. Li vediamo dalla nave!", "Sono a casa!"][caso % 3] if mare else ["A terra! Bentornati a casa.", "Atterraggio morbido nella steppa.", "Sono a casa!"][caso % 3]); fine(t + 6.4)

func _atterra_navetta(dt: float) -> void:
	if motivo != "": _navetta_guasto(dt); return
	perno.rotation += giro * dt
	if p.y > 1.02: p += v * dt; v.y = -maxf(1.2, p.y * 0.30) if scena != "impatto" or t < 2.2 else v.y - 6 * dt
	elif scena in ["impatto", "perso", "schianto"]: _esplodi(Vector3(20, 4, 0)); di("Schianto sulla pista."); fine(t + 5.0); return
	else:
		if not a_terra: a_terra = true; suona("strappo", -8); cam.scossa = 0.5; di("Ruote a terra!" if u.ok else "Contatto duro, ma ci sono!"); fine(t + 6.0); cam.inquadra(0.5, 0.2, 24, 45, Vector3.ZERO, 4.0)
		p.x += v.x * dt; v.x = move_toward(v.x, 0.0, dt * 9.0)
	perno.position = p
	if giro == Vector3.ZERO: perno.rotation.z = 0.12 * clampf(p.y / 12.0, 0, 1)

var carrello: Node3D; var rapida := 1.0; var galleggia: Array = []

func _portaelicotteri() -> void:      # la nave di recupero all'orizzonte, poi piu' vicina
	nave_s = Node3D.new(); add_child(nave_s); nave_s.position = Vector3(-95 * lato, 0, -150); nave_s.rotation.y = 0.5 * lato; var gr := Utile.mat(Color(0.42, 0.45, 0.48), 0.7); var sc := Utile.mat(Color(0.16, 0.17, 0.18), 0.9)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); Utile.trave(st, Vector3(-46, 2.4, 0), Vector3(46, 2.4, 0), 6.0, 13.0); Utile.trave(st, Vector3(46, 3.6, 0), Vector3(60, 5.4, 0), 3.0, 8.0); Utile.pezzo(nave_s, st.commit(), gr)
	Utile.scatola(nave_s, Vector3(104, 0.5, 18), Vector3(4, 6.0, 0), sc); Utile.scatola(nave_s, Vector3(15, 7, 4.5), Vector3(6, 9.6, -6), gr); Utile.scatola(nave_s, Vector3(8, 4, 3.6), Vector3(7, 14.6, -6), gr); Utile.scatola(nave_s, Vector3(0.4, 12, 0.4), Vector3(7, 21, -6), sc); Utile.scatola(nave_s, Vector3(100, 0.06, 0.6), Vector3(2, 6.3, 2), Utile.mat(Color(0.75, 0.74, 0.68), 0.9))
	nave_s.set_meta("q", 0.0); galleggia.append(nave_s)

func _gommone(q: Vector3, n := 2, gesto := "saluta") -> void:
	gommone = Node3D.new(); add_child(gommone); gommone.position = q; gommone.set_meta("q", 0.35); galleggia.append(gommone); var m := Utile.mat(Color(0.82, 0.40, 0.10), 0.7)
	var to := TorusMesh.new(); to.inner_radius = 1.15; to.outer_radius = 1.75; Utile.pezzo(gommone, to, m).scale = Vector3(1.4, 1.2, 1.0); Utile.scatola(gommone, Vector3(3.4, 0.12, 2.0), Vector3(0, -0.1, 0), Utile.mat(Color(0.25, 0.25, 0.26), 0.9))
	for k in n: var o := Nave.crea("ast", naz); gommone.add_child(o); o.position = Vector3(-0.8 + k * 0.8, -0.35, 0); o.rotation.y = 0.4 * lato; o.gesto = gesto

func _festa() -> void:        # portello aperto: chi e' tornato saluta
	var n := mini(int(contesto.get("eq", 1)), 3)
	if mare and modo == "gommone": _a(t + 1.8, func(): _gommone(p + Vector3(3.6 * lato, 0, 3.2), n))
	elif not mare: _a(t + 2.0, func(): for k in n: var o := persona(p + Vector3(2.0 + k * 0.5, 0, 1.6), 0.4); o.set_meta("meta", p + Vector3(3.4 + k * 1.2, 0, 4.4)); o.set_meta("poi", "saluta"))

func _recupero_guasto() -> void:
	match motivo:
		"lontano", "disperso", "affonda_subito", "affonda", "squarcio": elic.visible = false
	if motivo in ["lontano", "disperso"] and nave_s: nave_s.visible = false
	match motivo:
		"mosso": fiotto = 2.4; _a(2.4, func(): di(g.a))
		"lontano": _a(2.4, func(): di(g.a))
		"disperso": _a(2.0, func(): di(g.a); allarme.emit(true); cam.inquadra(0.1 * lato, 0.05, 90, 45, Vector3(0, 6, 0), 5.0))
		"attorcigliato", "squarcio", "soffio": _a(1.8, func(): danno = 0.45; v = Vector3(3, -14, 1); allarme.emit(true); suona("allarme", -12); di(g.a)); if motivo == "soffio": fiotto = 1.8
		"nessuno": for o in para: o.visible = false; v = Vector3(3.0, -13.0, 1.0); perno.rotation.z = 0.6; _a(0.6, func(): allarme.emit(true); suona("allarme", -10); di(g.a); v.y = -22.0)
		_: _a(2.6, func(): di(["Le squadre di recupero li vedono.", "Velocità di discesa regolare."][caso % 2]))

func _dopo_guasto() -> void:
	match motivo:
		"mosso": _a(t + 2.4, func(): di(g.b)); cam.inquadra(0.35 * lato, 0.12, 22, 42, Vector3(0, 1, 0), 4.0); fine(t + 6.4)
		"lontano": di("Giù, in mezzo al nulla."); _a(t + 0.5, func(): cam.inquadra(0.6 * lato, 0.22, 85, 42, Vector3(0, 2, 0), 5.0)); _a(t + 3.4, func(): di(g.b); if elic: elic.visible = true; elic.position = p + Vector3(70, 30, -50)); fine(t + 8.0)
		"disperso": amb.fog_density = 0.006; rapida = 0.0; _a(t + 0.5, func(): cam.inquadra(0.2 * lato, 0.2, 120, 42, Vector3(0, 2, 0), 6.0); allarme.emit(false); densa = true); _a(t + 3.6, func(): di(g.b); perno.visible = false); fine(t + 7.0)
		"ossidrica":
			di(g.a); if not mare: for k in 2: var o := persona(p + Vector3(8 + k, 0, 7 - k), 3.6); o.set_meta("meta", p + Vector3(2.4 * cos(k * 1.1), 0, 2.4 * sin(k * 1.1 + 0.4))); o.set_meta("poi", "lavora")
			else: _gommone(p + Vector3(2.9 * lato, 0, 1.6), 2, "lavora")
			for k in 5: _a(t + 1.8 + k * 0.6, func(): var e: CPUParticles3D = fx.em.faville; e.global_position = perno.position + Vector3(0.8 * lato, nave.alto * 0.45, 1.0); e.amount = 60; e.emission_box_extents = Vector3.ONE * 0.05; e.scale_amount_min = 0.02; e.scale_amount_max = 0.06; e.direction = Vector3(0.5 * lato, 0.5, 1); e.spread = 40; e.initial_velocity_min = 2; e.initial_velocity_max = 6; e.gravity = Vector3(0, -9, 0); e.lifetime = 0.8; e.restart(); e.emitting = true; luce.position = e.global_position + Vector3(0.4, 0.4, 1); luce.light_color = Color(0.8, 0.9, 1.0); luce.light_energy = 2.0; suona("strappo", -20))
			_a(t + 5.4, func(): luce.light_energy = 0.0; di(g.b)); cam.inquadra(0.4 * lato, 0.16, 13, 42, Vector3(0, 1, 0), 4.0); fine(t + 8.2)
		"affonda", "affonda_subito", "squarcio":
			scena = "affonda" if mare else "impatto"; rapida = 1.0 if motivo == "affonda" else 2.6; di(g.a if motivo != "squarcio" else "Impatto violento!"); allarme.emit(true); suona("allarme", -12)
			if motivo == "affonda" or int(u.get("grav", 0)) < 3: _a(t + 1.4, func(): if mare: _gommone(p + Vector3(4.2 * lato, 0, 3.4), maxi(1, mini(2, int(contesto.get("eq", 2)))), "fermo"))
			if not mare: _a(t + 1.0, func(): _incendio_al_suolo())
			_a(t + 4.6, func(): di(g.b)); fine(t + 7.6)
		"attorcigliato", "soffio":
			di("Impatto violento!"); cam.scossa = 2.4; if motivo == "soffio": _a(t + 1.6, func(): if mare: scena = "affonda"; _gommone(p + Vector3(4.0 * lato, 0, 3.2), 2, "molle"))
			_a(t + 3.2, func(): di(g.b); allarme.emit(false)); fine(t + 6.4)
		"nessuno":
			suona("esplosione", -6); cam.scossa = 3.0
			if mare: scena = "affonda"; rapida = 4.0; affonda = 1.0
			else: _incendio_al_suolo()
			_a(t + 2.8, func(): di(g.b)); fine(t + 6.0)
		_: di(g.b); fine(t + 6.0)
var densa := false
func _incendio_al_suolo() -> void:
	var e: CPUParticles3D = fx.em.nero; e.global_position = perno.position + Vector3(0, 0.6, 0); e.scale_amount_min = 0.8; e.scale_amount_max = 2.0; e.restart(); e.emitting = true; perno.rotation.z = 0.5

# ------------------------------------------------------------------ la pista, quando qualcosa va storto
func _pista_guasto() -> void:
	_a(1.6 if motivo in ["turbolenza", "tempesta", "riserva", "corta", "duro", "schianto"] else 3.0, func(): if not a_terra: di(g.a); allarme.emit(true); suona("allarme", -12))
	match motivo:
		"lunga": frena = 5.5
		"oltre": frena = 3.2
		"riserva": v.y = 5.0
		"mezzi":
			var tr := rampa_mezzo(); tr.position = Vector3(-1200 + 330, 0, 900 + 3); tr.name = "camion"
		"tempesta": amb.fog_density = 0.004

func rampa_mezzo() -> Node3D:
	var n := Node3D.new(); add_child(n); var r := Utile.mat(Color(0.72, 0.52, 0.12), 0.5); var s := Utile.mat(Color(0.09, 0.09, 0.1), 0.8)
	Utile.scatola(n, Vector3(5.4, 2.0, 2.4), Vector3(-0.8, 1.7, 0), r); Utile.scatola(n, Vector3(1.8, 2.2, 2.3), Vector3(2.9, 1.8, 0), r); Utile.scatola(n, Vector3(1.0, 0.8, 2.35), Vector3(3.4, 2.3, 0), s)
	for x_ in [-2.4, 2.6]: for z in [-1.1, 1.1]: var c := CylinderMesh.new(); c.top_radius = 0.6; c.bottom_radius = 0.6; c.height = 0.4; Utile.pezzo(n, c, s, Vector3(x_, 0.6, z), Vector3(PI / 2, 0, 0))
	return n

func _scia_pista(nome: String, q: Vector3, dim := 0.5) -> void:
	var e: CPUParticles3D = fx.em[nome]; e.global_position = perno.position + q; e.scale_amount_min = dim * 0.4; e.scale_amount_max = dim; if not e.emitting: e.emitting = true

func _navetta_guasto(dt: float) -> void:
	var fatale := motivo in ["schianto", "corta", "tempesta"]
	if not a_terra:
		p += v * dt; var sotto: float = p.y - 1.1
		match motivo:
			"turbolenza": perno.rotation.x = 0.30 * sin(t * 4.0) * clampf(p.y / 14.0, 0, 1); p.y += 1.6 * sin(t * 5.3) * dt * clampf(p.y / 10.0, 0, 1); v.y = -maxf(1.4, p.y * 0.30)
			"tempesta": perno.rotation.x = 0.5 * sin(t * 3.1); perno.rotation.z = -0.05 * t; v.y = -maxf(4.0, p.y * 0.36); if int(t * 2.0) % 3 == 0 and fmod(t, 0.5) < dt: sole.light_energy = 1.6; suona("esplosione", -16)
			"riserva":
				if t < 3.4: v.y = lerpf(v.y, 6.0, dt); perno.rotation.z = 0.22; perno.rotation.x = -0.4 * sin(t * 0.9)
				else: v.y = -maxf(1.4, (p.y - 1.0) * 0.36); perno.rotation = perno.rotation.lerp(Vector3.ZERO, dt)
			"schianto": v.y = -p.y * 0.3 if t < 2.2 else v.y - 6.0 * dt; perno.rotation += Vector3(0.5, 0, -0.2) * dt * (1.0 if t > 2.2 else 0.0)
			"duro", "pancia": v.y = -maxf(5.2, p.y * 0.42)
			_: v.y = -maxf(1.4, p.y * 0.34)
		if motivo != "turbolenza" and motivo != "tempesta" and motivo != "riserva" and motivo != "schianto": perno.rotation.z = 0.12 * clampf(p.y / 12.0, 0, 1)
		sole.light_energy = move_toward(sole.light_energy, ORE[gg].es, dt * 5.0)
		if sotto <= 0.0:
			a_terra = true; p.y = 1.1; v.y = 0.0; suona("strappo", -6); cam.scossa = 2.2 if motivo in ["duro", "pancia"] else 0.6; cam.inquadra(0.5 * lato, 0.2, 24, 45, Vector3.ZERO, 3.0)
			if fatale: perno.position = p; _esplodi(Vector3(20, 4, 0)); _a(t + 1.6, func(): di(g.b)); fine(t + 5.2); return
			t_terra = t
			if not motivo in ["turbolenza", "riserva", "duro"]: _a(t + 0.6, func(): di(g.a); allarme.emit(true); suona("allarme", -12))
			_a(t + 4.2, func(): di(g.b); if int(u.get("grav", 0)) < 2: allarme.emit(false)); fine(t + (7.6 if not motivo in ["oltre", "lunga"] else 9.4))
	else:
		var k := t - t_terra; v.x = move_toward(v.x, 0.0, dt * frena); p.x += v.x * dt; var corre := v.x > 2.0; perno.rotation.x = lerpf(perno.rotation.x, 0.0, dt * 2.0)
		match motivo:
			"gomma": p.z += sin(k * 2.2) * 1.4 * dt; perno.rotation.x = 0.07; perno.rotation.y = 0.05 * sin(k * 2.2); if corre: _scia_pista("faville", Vector3(-1.4, -0.9, 0.9), 0.1)
			"fuori_pista": perno.rotation.y = -0.26 * smoothstep(0.4, 2.0, k) * lato; p.z += v.x * sin(0.26 * smoothstep(0.4, 2.0, k)) * lato * dt; if corre and k > 2.0: _scia_pista("suolo", Vector3(-2, -0.8, 0), 1.6)
			"mezzi":
				var cm: Node3D = get_node("camion")
				if p.x > cm.position.x - 5.0 and not urto: urto = true; cam.scossa = 2.4; suona("esplosione", -10); sbriciola(cm.position + Vector3(0, 1.5, 0), Vector3(14, 5, 0), 6.0, [Color(0.72, 0.52, 0.12), Color(0.1, 0.1, 0.1)], 0.6); v.x *= 0.45
				if urto: cm.position += Vector3(12, 0, 7) * dt * maxf(0.0, 1.6 - (k - 1.0)); cm.rotation.y += 1.6 * dt * maxf(0.0, 2.2 - k * 0.5); perno.rotation.y = move_toward(perno.rotation.y, 0.3, dt * 0.4); _scia_pista("nero", Vector3(1, 0.6, 1.5), 1.2)
			"fuocherello":
				if k < 4.0: _scia_pista("nero", Vector3(-3.4, 0.4, 0), 1.0)
				else: fx.vai("nero", false)
			"incendio", "rogo":
				_scia_pista("nero", Vector3(-3.2, 1.0, 0), 2.2); _scia_pista("fuoco", Vector3(-3.2, 0.2, 0), 1.3 if motivo == "incendio" else 2.4); fx.em.fuoco.emission_sphere_radius = 0.8 if motivo == "incendio" else 1.8; luce.position = p + Vector3(-3, 2, 2); luce.light_energy = 1.6 + 0.4 * sin(t * 19.0)
				if motivo == "incendio" and k > 4.4: fx.vai("fuoco", false); luce.light_energy = 0.0
				if motivo == "rogo" and k > 3.4 and not esplosa: perno.position = p; _esplodi(Vector3(v.x * 0.5, 3, 0)); return
			"duro": p.y = 1.1 + 1.3 * absf(sin(k * 2.6)) * maxf(0.0, 1.0 - k * 0.5); if k < 1.6: _scia_pista("faville", Vector3(-1.5, -0.9, 0), 0.1)
			"pancia":
				if k > 0.5: carrello.visible = false; p.y = move_toward(p.y, 0.45, dt * 2.5); perno.rotation.z = -0.03; if corre: _scia_pista("faville", Vector3(-1.0, -0.4, 0.6), 0.14); _scia_pista("nero", Vector3(-3, 0, 0), 1.0)
			"oltre": if p.x > -836.0: _scia_pista("suolo", Vector3(-2, -0.8, 0), 1.8); perno.rotation.z = -0.05
		if not corre:
			for n in ["faville", "suolo"]: fx.vai(n, false)
	perno.position = p; muovi_schegge(dt, 9.8, 0.2)
var t_terra := 0.0; var urto := false
