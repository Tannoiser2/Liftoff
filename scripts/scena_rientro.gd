class_name ScenaRientro
extends Scena
## Il ritorno: muro di fuoco nell'atmosfera, paracadute, mare o steppa, e la pista per la navetta.

var nave: Nave; var perno: Node3D; var plasma: MeshInstance3D; var cielo: ShaderMaterial; var luce: OmniLight3D
var p := Vector3.ZERO; var v := Vector3.ZERO; var fuoco := 0.0; var fuoco_v := 0.0; var giro := Vector3.ZERO
var para: Array[Node3D] = []; var aperto := 0.0; var apri := false; var mare := true; var scena := ""; var esplosa := false
var a_terra := false; var elic: Node3D; var pale: Node3D; var affonda := 0.0; var navetta := false; var quota_alta := 1.0; var nuv: CPUParticles3D; var globo: Node3D; var danno := 1.0

func monta() -> void:
	scena = u.scena; navetta = x.get("caps", "") == "f"; mare = naz in ["usa", "europa"] and not navetta
	nave = Nave.crea(x.get("caps", "a"), naz); perno = Node3D.new(); add_child(perno); perno.add_child(nave); cam.min_d = 5.0; cam.max_d = 400
	luce = OmniLight3D.new(); luce.light_color = Color(1.0, 0.5, 0.2); luce.omni_range = 30; luce.light_energy = 0; add_child(luce)
	if not navetta: _solo_capsula()
	if u.passo == "rientro": _rientro()
	else: _recupero()
	if contesto.get("attesa", false): eventi.clear(); voce.emit(""); fuoco_v = 0.8; v = Vector3(1.2, -1.2, 0.4)

func _solo_capsula() -> void:      # in casa torna solo il cono
	perno.remove_child(nave); nave.free(); nave = Nave.new(); nave.naz = naz; nave.id = "x"
	var r: float = {"a": 0.95, "b": 1.15, "c": 1.75, "h": 2.3}.get(x.get("caps", "a"), 1.0); nave.raggio = r; nave._cabina(r, r * 1.6, 0.0); perno.add_child(nave)

func _cielo(q: float) -> void:
	cielo = ShaderMaterial.new(); cielo.shader = load("res://shader/cielo.gdshader"); cielo.set_shader_parameter("nuvole", load("res://tex/nuvole.jpg")); cielo.set_shader_parameter("luna", load("res://tex/luna.png")); cielo.set_shader_parameter("quota", q)
	var s := Sky.new(); s.sky_material = cielo; s.radiance_size = Sky.RADIANCE_SIZE_64; s.process_mode = Sky.PROCESS_MODE_QUALITY
	amb = Environment.new(); amb.background_mode = Environment.BG_SKY; amb.sky = s; amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; amb.ambient_light_color = Color(0.56, 0.62, 0.78); amb.ambient_light_energy = 0.55
	amb.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; amb.tonemap_mode = Environment.TONE_MAPPER_FILMIC; amb.tonemap_white = 1.6
	amb.fog_enabled = true; amb.fog_light_color = Color(0.60, 0.54, 0.53); amb.fog_density = 0.0011; amb.fog_sky_affect = 0.0
	var w := WorldEnvironment.new(); w.environment = amb; add_child(w)
	sole = DirectionalLight3D.new(); sole.light_color = Color(1.0, 0.82, 0.64); sole.light_energy = 0.85; add_child(sole); sole.look_at_from_position(Vector3(90, 46, 60), Vector3.ZERO); sole.shadow_enabled = true; sole.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sole.directional_shadow_max_distance = 120

func soggetto() -> Vector3: return perno.position

func _rientro() -> void:
	var dir := Vector3(0.6, 0.5, 0.6); spazio_nero(dir); cam.pavimento = -1e9; cam.min_i = -1.2
	globo = pianeta("terra", 900.0, dir, 0.3); add_child(globo); globo.position = Vector3(-80, -960, -320); globo.rotation = Vector3(0.7, {"usa": 2.9, "urss": 0.9, "europa": 1.6, "asia": 0.1}[naz], 0.3)
	perno.rotation = Vector3(0.0, 0.3, -1.05) if not navetta else Vector3(0, 0.3, -1.9)      # scudo in avanti e in basso
	var m := ShaderMaterial.new(); m.shader = load("res://shader/plasma.gdshader"); m.set_shader_parameter("rumore", load("res://tex/rumore.png")); var r := nave.raggio * (1.25 if not navetta else 1.6)
	plasma = Utile.pezzo(perno, Utile.tornio([Vector2(0.05, -0.35 * r), Vector2(r * 0.7, -0.22 * r), Vector2(r * 1.06, 0.15 * r), Vector2(r * 1.25, 1.6 * r), Vector2(r * 1.1, 4.5 * r), Vector2(r * 0.7, 9.0 * r)], 40), m)
	if navetta: plasma.position.y = -1.0; plasma.rotation.x = 0.4
	plasma.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam.inquadra(0.6, 0.15, 10 + r * 6, 45); cam.inquadra(1.1, 0.05, 8 + r * 4.5, 45, Vector3.ZERO, 8.0); di("Scudo in avanti. Comincia il rientro.")
	_a(1.6, func(): fuoco_v = 1.0; suona("motori", -12); di("Lo scudo è incandescente. Silenzio radio."))
	if scena in ["brucia", "perso"]:
		_a(4.8, func(): allarme.emit(true); suona("allarme", -10); fuoco_v = 1.9; giro = Vector3(0.9, 0.5, 1.1); di("Lo scudo cede!"); cam.scossa = 1.2)
		_a(6.6, func(): _esplodi(Vector3(6, -3, 0))); _a(8.2, func(): di("Nessun segnale dalla capsula.")); fine(11.4); return
	if scena != "ok" or not u.ok: _a(4.2, func(): allarme.emit(true); suona("allarme", -13); di("Temperatura oltre il limite. Tenere duro!"); fuoco_v = 1.35; cam.scossa = 0.7)
	_a(7.0, func(): allarme.emit(false); fuoco_v = 0.0; suoni.motori.volume_db = -20; di("Il fuoco si spegne... li sentiamo di nuovo!")); fine(9.6)

func _recupero() -> void:
	_cielo(0.0); var ter := PlaneMesh.new(); ter.size = Vector2(9000, 9000)
	if mare: ter.subdivide_width = 0; ter.subdivide_depth = 0
	var mt := ShaderMaterial.new()
	if mare:
		mt.shader = load("res://shader/mare.gdshader"); var st := PlaneMesh.new(); st.size = Vector2(400, 400); st.subdivide_width = 120; st.subdivide_depth = 120; mt.set_shader_parameter("rumore", load("res://tex/rumore.png"))
		Utile.pezzo(self, st, mt); Utile.pezzo(self, ter, mt, Vector3(0, -0.75, 0))
	else:
		mt.shader = load("res://shader/terreno.gdshader"); mt.set_shader_parameter("piazzale", load("res://tex/piazzale.jpg")); mt.set_shader_parameter("con_mare", 0.0); mt.set_shader_parameter("rumore", load("res://tex/rumore.png")); Utile.pezzo(self, ter, mt, Vector3(0, 0, 0))
	if navetta: _pista(); return
	perno.position = Vector3(-18, 62, -6); p = perno.position
	var origine := Vector3(0, 0, 0) if mare else Vector3(-900, 0, 700)
	if not mare: perno.position += origine; p = perno.position
	nuv = null; _paracadute(); _elicottero(origine)
	cam.inquadra(0.5, -0.02, 50, 45, Vector3(0, 8, 0)); cam.inquadra(0.2, 0.06, 42, 45, Vector3(0, 6, 0), 6.0)
	di("Paracadute principali aperti!"); suona("strappo", -8); apri = true; v = Vector3(2.4, -8.5, 0.8)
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
	var y0 := 0.06; var o := Vector3(-1200, 0, 900); var asf := Utile.mat(Color(0.20, 0.20, 0.205), 0.95); var bi := Utile.mat(Color(0.75, 0.75, 0.72), 0.9)
	Utile.scatola(self, Vector3(1800, 0.1, 46), o + Vector3(600, 0, 0), asf); for k in 60: Utile.scatola(self, Vector3(14, 0.12, 0.8), o + Vector3(-260 + k * 28, 0.01, 0), bi)
	for s in [-1.0, 1.0]: Utile.scatola(self, Vector3(1800, 0.12, 0.6), o + Vector3(600, 0.01, s * 21), bi)
	p = o + Vector3(-130, 34, 0); perno.position = p; v = Vector3(46, -7.5, 0); perno.rotation = Vector3(0, 0, 0); nave.rotation = Vector3(-PI / 2, 0, -PI / 2); nave.rotation_order = EULER_ORDER_YXZ
	nave.basis = Basis(Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0))
	cam.inquadra(0.9, 0.06, 26, 45); cam.inquadra(0.3, 0.10, 20, 45, Vector3.ZERO, 7.0); di("Navetta allineata alla pista."); para.clear()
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
		else: luce.light_energy = maxf(0, luce.light_energy - dt * 3); muovi_schegge(dt, 2.0)
		return
	if esplosa: luce.light_energy = maxf(0, luce.light_energy - dt * 3); muovi_schegge(dt, 9.8, 0.3); return
	if navetta: _atterra_navetta(dt); return
	aperto = minf(1.0, aperto + dt * 0.9); var f := smoothstep(0.0, 1.0, aperto)
	for k in para.size():
		var d: float = danno if k == 0 or para.size() == 1 else (1.0 if danno == 1.0 else 0.75); para[k].scale = Vector3(0.12 + 0.88 * f * d, 0.5 + 0.5 * f, 0.12 + 0.88 * f * d)
	if not a_terra:
		p += v * dt; perno.position = p; perno.rotation = Vector3(0.07 * sin(t * 1.3), 0, 0.08 * sin(t * 1.05))
		if p.y <= 0.2: _tocca()
	else:
		for o in para: o.scale.y = move_toward(o.scale.y, 0.05, dt * 0.35); o.rotation.z = move_toward(o.rotation.z, -1.35, dt * 0.6)
		if mare: perno.position.y = 0.1 + 0.3 * sin(t * 1.3) - affonda; perno.rotation = Vector3(0.10 * sin(t * 1.1), 0, 0.12 * sin(t * 1.5) + minf(affonda * 0.35, 1.2))
		if scena == "affonda": affonda += dt * (0.25 if affonda < 1.2 else 0.9)
	if elic and elic.visible:
		var meta: Vector3 = elic.get_meta("o") + (Vector3(perno.position.x - elic.get_meta("o").x + 7, 17, perno.position.z - elic.get_meta("o").z - 7) if a_terra else Vector3(34, 24, -24)); var d := meta - elic.position
		elic.position += d * dt * 0.5; elic.rotation = Vector3(0, 0.5, clampf(d.x * 0.01, -0.25, 0.25))

func _tocca() -> void:
	a_terra = true; p.y = 0.0; perno.position = p; suona("strappo", -4); cam.scossa = 1.3 if scena == "impatto" else 0.5
	var a: CPUParticles3D = fx.em.suolo; a.global_position = p + Vector3(0, 0.4, 0); a.scale_amount_min = 0.5; a.scale_amount_max = 1.6; a.initial_velocity_min = 4; a.initial_velocity_max = 14; a.lifetime = 2.2; a.flatness = 0.6; a.gravity = Vector3(0, -2, 0); a.restart(); a.emitting = true; _a(t + 0.5, func(): fx.vai("suolo", false))
	cam.inquadra(0.35, 0.16, 26, 42, Vector3(0, 2, 0), 4.0)
	match scena:
		"affonda": di("La capsula imbarca acqua!"); allarme.emit(true); suona("allarme", -12); _a(t + 4.5, func(): di("È affondata." if u.grav >= 3 else "Sono fuori! La capsula affonda.")); fine(t + 7.5)
		"impatto": di("Impatto violento!"); _a(t + 3.0, func(): di("I soccorsi corrono al portello.")); fine(t + 6.0)
		"fuori_rotta": di("Giù, ma in mezzo al nulla."); _a(t + 2.6, func(): di("Dopo una lunga attesa, il recupero.")); fine(t + 5.6)
		_: di("Ammaraggio perfetto! Bentornati a casa." if mare else "A terra! Bentornati a casa."); fine(t + 5.0)

func _atterra_navetta(dt: float) -> void:
	perno.rotation += giro * dt
	if p.y > 1.02: p += v * dt; v.y = -maxf(1.2, p.y * 0.30) if scena != "impatto" or t < 2.2 else v.y - 6 * dt
	elif scena in ["impatto", "perso", "schianto"]: _esplodi(Vector3(20, 4, 0)); di("Schianto sulla pista."); fine(t + 5.0); return
	else:
		if not a_terra: a_terra = true; suona("strappo", -8); cam.scossa = 0.5; di("Ruote a terra!" if u.ok else "Contatto duro, ma ci sono!"); fine(t + 6.0); cam.inquadra(0.5, 0.2, 24, 45, Vector3.ZERO, 4.0)
		p.x += v.x * dt; v.x = move_toward(v.x, 0.0, dt * 9.0)
	perno.position = p
	if giro == Vector3.ZERO: perno.rotation.z = 0.12 * clampf(p.y / 12.0, 0, 1)
