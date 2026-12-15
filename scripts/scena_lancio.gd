class_name ScenaLancio
extends Scena
## Il decollo: montaggio in rampa, conto alla rovescia, e tutti gli esiti della Tabella A.

const TIPI := {"A": 1, "B": 2, "C": 3, "G": 4}
var rz: Razzo; var rampa: Rampa
var cielo: ShaderMaterial; var tipo := 1; var esito := {}; var scena := ""
var vola := false; var spinta := 0.0; var spinta_v := 0.0
var fermo := false; var tappa := 0.0
var cap_libera := false; var cap_v := Vector3.ZERO; var cap_t := 0.0; var cap_aperto := 0.0; var torre_v := Vector3.ZERO; var torre_lib: Node3D
var stadio_lib: Node3D; var stadio_v := Vector3.ZERO
var fuoco_f := 0.0; var fuoco_v := 0.0; var fuoco_p := Vector3.ZERO
var seguo := "razzo"; var ultimo_bip := 99
var punto_fermo := Vector3.ZERO; var cap_dir := Vector3.UP

func monta() -> void:
	_ambiente()
	var ter := PlaneMesh.new(); ter.size = Vector2(44000, 44000)
	var mt := ShaderMaterial.new(); mt.shader = load("res://shader/terreno.gdshader")
	mt.set_shader_parameter("piazzale", load("res://tex/piazzale.jpg")); mt.set_shader_parameter("rumore", load("res://tex/rumore.png"))
	Utile.pezzo(self, ter, mt)
	rampa = Rampa.new(); add_child(rampa)
	rz = Razzo.new(); add_child(rz); tipo = TIPI[x.razzo]
	rz.ausiliari = x.get("aus", false)
	rz.carico = "navetta" if x.get("caps", "") == "f" else ("ogiva" if not x.has("caps") else "")
	esito = {"scena": u.scena, "para": u.get("para", "ok"), "in_volo": u.get("in_volo", false), "accensione": u.get("accensione", false), "poi": "", "senza": not x.has("caps") or not x.get("umana", true)}
	if u.get("ripresa", false): esito.poi = u.scena; esito.scena = "rinvio"
	if esito.scena in ["ok", "problema", "annullato"]: esito.scena = "riuscito"
	elif esito.scena == "perso": esito.scena = "salita"
	if esito.scena == "espulsione" and rz.carico != "": esito.scena = "incendio"
	_azzera()
	if contesto.get("attesa", false):      # in rampa, prima del via
		cam.inquadra(0.62, 0.05, 34.0 + rz.altezza * 1.65, 42, Vector3(0, -rz.altezza * 0.12, 0)); return
	t = -9.0; _copione(esito.scena, true)

func parti(u_: Dictionary) -> void: pass
func soggetto() -> Vector3:
	var s := Vector3(0, Rampa.PIANO + rz.altezza * 0.5, 0)
	match seguo:
		"razzo": s = rz.global_position + _direzione() * rz.altezza * (0.5 if not stadio_lib else 0.75)
		"capsula": s = rz.capsula.global_position
		"fermo": s = punto_fermo
	return s

func _ambiente() -> void:
	cielo = ShaderMaterial.new(); cielo.shader = load("res://shader/cielo.gdshader")
	cielo.set_shader_parameter("nuvole", load("res://tex/nuvole.jpg")); cielo.set_shader_parameter("luna", load("res://tex/luna.png"))
	var s := Sky.new(); s.sky_material = cielo; s.radiance_size = Sky.RADIANCE_SIZE_64; s.process_mode = Sky.PROCESS_MODE_QUALITY
	amb = Environment.new(); amb.background_mode = Environment.BG_SKY; amb.sky = s
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; amb.ambient_light_color = Color(0.56, 0.62, 0.78); amb.ambient_light_energy = 0.55
	amb.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	amb.tonemap_mode = Environment.TONE_MAPPER_FILMIC; amb.tonemap_exposure = 1.0; amb.tonemap_white = 1.6
	amb.fog_enabled = true; amb.fog_light_color = Color(0.60, 0.52, 0.50); amb.fog_density = 0.00038; amb.fog_sky_affect = 0.0; amb.fog_aerial_perspective = 0.0
	var w := WorldEnvironment.new(); w.environment = amb; add_child(w)
	sole = DirectionalLight3D.new(); sole.light_color = Color(1.0, 0.80, 0.62); sole.light_energy = 0.82
	add_child(sole); sole.look_at_from_position(Vector3(90, 46, 60), Vector3.ZERO)
	sole.shadow_enabled = true; sole.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sole.directional_shadow_max_distance = 260; sole.shadow_blur = 1.2; sole.shadow_opacity = 0.85

func _azzera() -> void:
	rz.costruisci(naz, tipo)
	rz.position = Vector3(0, Rampa.PIANO, 0)
	rampa.adatta(rz); fx.spegni(); _quota(0.0)
	var v: CPUParticles3D = fx.em.vapore
	v.emission_box_extents = Vector3(rz.raggio, rz.altezza * 0.22, rz.raggio); v.global_position = Vector3(0, Rampa.PIANO + rz.altezza * 0.3, 0)
	fx.vai("vapore")

func _copione(s: String, dal_via: bool) -> void:
	scena = s; eventi.clear()
	var H := rz.altezza; var B := Vector3(0, Rampa.PIANO, 0)
	if dal_via:
		_a(-9.0, func(): di("Sequenza finale avviata. Nove secondi al via."); suona("vapore", -20); cam.inquadra(0.75, 0.02, 30 + H * 1.5, 42); cam.inquadra(0.35, 0.10, 24 + H * 1.2, 42, Vector3.ZERO, 5.0))
		_a(-4.8, func(): di("Bracci di servizio in apertura."); cam.inquadra(1.15, 0.30, H * 0.75 + 6, 48, Vector3(0, H * 0.26, 0)); cam.inquadra(1.0, 0.22, H * 0.8 + 6, 48, Vector3(0, H * 0.22, 0), 2.6))
	if s == "rinvio":
		var f := -1.0 if esito.accensione else -3.0
		if esito.accensione: _a(-2.0, func(): _accendi(0.35))
		_a(f, func(): _ferma())
		return
	_a(-2.2, func(): cam.inquadra(0.35, -0.02, 22 + H * 0.35, 55, Vector3(0, -H * 0.40, 0)))
	if s == "incendio":
		_a(-2.0, func(): _accendi(0.3); di("Accensione."))
		_a(-0.9, func(): _spegni_motori(); fuoco_p = Vector3(2.5, 4.0, 3.5); fuoco_v = 0.55; suona("allarme", -10); di("Fiamme alla base! Spegnere i motori!"); allarme.emit(true); fx.vai("nero"))
		_a(1.2, func(): cam.inquadra(0.5, 0.16, 46 + H * 0.7, 45, Vector3(-4, -H * 0.2, 0)); cam.inquadra(0.15, 0.2, 40 + H * 0.7, 45, Vector3(-6, -H * 0.25, 0), 7.0); di(("" if esito.senza else "Equipaggio fuori. ") + "Squadre antincendio in rampa."))
		_a(6.6, func(): fx.vai("acqua0"); fx.vai("acqua1"); suona("vapore", -12))
		_a(8.5, func(): fuoco_v = 0.25)
		_a(10.5, func(): fuoco_v = 0.0; fx.vai("nero", false); fx.vai("suolo"); fx.em.suolo.speed_scale = 0.5; di("Incendio domato."))
		_a(12.0, func(): fx.vai("suolo", false); fx.vai("acqua0", false); fx.vai("acqua1", false); allarme.emit(false))
		_a(15.0, func(): _fin())
		return
	if s == "espulsione" and not esito.in_volo:
		_a(-2.0, func(): _accendi(0.4); di("Accensione."))
		_a(-0.8, func(): _spegni_motori(); fuoco_p = Vector3(0, 5.0, 0); fuoco_v = 1.0; fx.vai("nero"); suona("allarme", -8); di("Grande incendio in rampa!"); allarme.emit(true); cam.inquadra(0.5, 0.06, 30 + H * 1.3, 46))
		_a(1.6, func(): _espelli(Vector3(0.25, 1, 0.12)); cam.inquadra(0.7, 0.04, 30 + H * 1.1, 52))
		_a(2.9, func(): _esplodi(Vector3.ZERO, 22.0))
		_dopo_espulsione(1.6)
		return
	_a(-2.0, func(): _accendi(1.0); di("Accensione. Motori in spinta."))
	if s == "esplosione":
		_a(0.0, func(): di("Contatto interrotto... decollo!"); cam.inquadra(0.55, 0.03, 34 + H * 1.5, 46))
		_a(1.3, func(): di("Perde spinta. Sta ricadendo!"); spinta_v = 0.25; allarme.emit(true))
		_a(2.5, func(): _esplodi(Vector3.ZERO, 26.0); cam.inquadra(0.62, 0.05, 60 + H * 1.9, 46, Vector3(0, 4, 0), 3.5))
		_a(5.5, func(): fuoco_p = Vector3(0, 5, 0); fuoco_v = 0.8; fx.vai("nero"); di("La rampa e' in fiamme.".replace("e'", "è")); cam.inquadra(0.2, 0.22, 90 + H * 1.6, 44, Vector3(0, 8, 0), 7.0))
		_a(13.5, func(): _fin())
		return
	# --- scene in volo ---
	_a(0.0, func(): vola = true; di("Decollo!"); suona("strappo", -8); cam.inquadra(0.42, 0.0, 26 + H * 1.35, 50); cam.inquadra(0.55, -0.08, 34 + H * 1.5, 46, Vector3.ZERO, 3.5))
	_a(3.6, func(): di("Torre superata."); cam.inquadra(2.3, 0.42, H * 1.5 + 12, 50, Vector3(0, -H * 0.3, 0)); cam.inquadra(1.9, 0.7, H * 1.7 + 14, 52, Vector3(0, -H * 0.4, 0), 4.0))
	_a(5.5, func(): fx.vai("suolo", false))
	_a(7.8, func(): di("Programma di rotta inserito."); cam.inquadra(0.25, -0.06, H * 2.7, 32); cam.inquadra(0.1, -0.02, H * 2.3, 34, Vector3.ZERO, 5.0))
	if s == "salita":
		_a(10.6, func(): di("Vibrazioni anomale..."); cam.scossa = 1.0)
		_a(12.0, func(): _esplodi(_direzione() * rz.velocita, 34.0))
		_a(12.6, func(): di("Contatto perduto. Il veicolo è esploso."); cam.inquadra(0.1, -0.02, H * 5.5, 40, Vector3.ZERO, 5.0))
		_a(19.5, func(): _fin())
		return
	if s == "espulsione":
		_a(10.4, func(): di("Mancata separazione! Espulsione!"); allarme.emit(true); spinta_v = 0.35; suona("allarme", -10))
		_a(11.2, func(): _espelli(_direzione() + Vector3(0.1, 0.2, 0.3)); cam.inquadra(0.35, 0.0, 34 + H * 0.9, 48))
		_a(12.6, func(): _esplodi(_direzione() * rz.velocita * 0.5, 26.0))
		_dopo_espulsione(11.2)
		return
	if tipo > 1:
		_a(13.6, func(): di("Spegnimento primo stadio. Separazione."); _spegni_motori(); _separa(); cam.inquadra(0.9, 0.2, H * 1.15, 44); cam.inquadra(1.3, 0.12, H * 1.3, 44, Vector3.ZERO, 5.0))
		_a(15.0, func(): di("Accensione secondo stadio."); rz.accendi(1, true); spinta_v = 1.0; suona("motori", -14); fx.vai("scia"))
	else:
		_a(13.6, func(): di("Tutti i parametri sono regolari."); cam.inquadra(0.9, 0.25, H * 1.5, 44); cam.inquadra(1.4, 0.1, H * 1.7, 44, Vector3.ZERO, 6.0))
	_a(18.0, func(): di("Torre di salvataggio sganciata." if rz.torre else "Carenatura sganciata."); _sgancia_torre())
	_a(20.0, func(): cam.inquadra(2.2, 0.55, H * 2.0, 50, Vector3.ZERO, 5.0); di("Decollo riuscito. Si passa all'accensione orbitale."))
	_a(25.0, func(): _fin())

func _dopo_espulsione(t0: float) -> void:
	_a(t0 + 1.4, func(): cam.inquadra(0.5, -0.05, 26 + rz.raggio * 4.0, 50, Vector3(0, -3, 0), 1.0))
	_a(t0 + 3.2, func(): di("Capsula libera. Torre di salvataggio sganciata."); _sgancia_torre(); allarme.emit(false); cam.inquadra(0.9, 0.12, 24, 46))
	if esito.para == "chiuso":
		_a(t0 + 6.5, func(): di("I paracadute non rispondono..."); suona("allarme", -10); cam.inquadra(1.0, 0.5, 40, 46, Vector3.ZERO, 3.0))
		_a(t0 + 9.0, func(): _fin())
		return
	_a(t0 + 5.6, func(): rz.para.visible = true; suona("strappo", -4); di("Paracadute aperto!" if esito.para == "ok" else "Paracadute danneggiato! Scende troppo in fretta."); cam.inquadra(0.8, 0.02, 62, 42, Vector3(0, 12, 0)); cam.inquadra(0.3, -0.04, 58, 42, Vector3(0, 12, 0), 7.0))
	_a(t0 + 12.5, func(): cam.inquadra(0.55, 0.10, 74, 40, Vector3(0, 10, 0), 5.0); di("Squadre di recupero in movimento."))
	_a(t0 + 18.5, func(): _fin())

func _fin() -> void:
	chiusa = true; finita.emit()

func _direzione() -> Vector3: return rz.global_basis.y

func _accendi(f: float) -> void:
	rz.accendi(0, true); spinta = 0.15; spinta_v = f
	fx.em.suolo.global_position = Vector3(0, 3.0, 0); fx.em.suolo.emission_sphere_radius = 2.5 + rz.raggio
	fx.vai("suolo"); fx.vai("vapore", false); suona("motori", -4); cam.scossa = 0.5

func _spegni_motori() -> void:
	for i in rz.stadi.size(): rz.accendi(i, false)
	spinta = 0.0; spinta_v = 0.0; suoni.motori.stop(); fx.vai("suolo", false); fx.vai("scia", false)

func _ferma() -> void:
	fermo = true; ferma_tutto = true; tappa = 0.0; suona("allarme", -10); allarme.emit(true)
	if esito.accensione: _spegni_motori()
	di("Conto alla rovescia fermato!")
	var H := rz.altezza
	cam.inquadra(0.5, 0.04, 26 + H * 1.4, 44); cam.inquadra(0.2, 0.12, 22 + H * 1.1, 44, Vector3.ZERO, 8.0)

func _esplodi(vel: Vector3, forza: float) -> void:
	var c := rz.global_position + _direzione() * rz.altezza * 0.4
	_spegni_motori(); vola = false
	fx.frantuma(rz, vel, forza); rz.visible = false
	for n in ["palla", "bagliore"]:
		fx.em[n].scale_amount_min = 1.2 + rz.altezza * 0.085; fx.em[n].scale_amount_max = 2.6 + rz.altezza * 0.17
	fx.scoppio(c, Vector3(rz.raggio * 1.5, rz.altezza * 0.3, rz.raggio * 1.5), 16.0 + rz.altezza * 0.35, vel)
	fx.luce.global_position = c + Vector3(0, 4, 0); fx.luce.light_energy = 3.2; fx.luce.omni_range = 120.0
	suona("esplosione", -1); cam.scossa = 3.0; allarme.emit(true)
	if c.y < 80.0:
		rampa.torre.visible = true; fx.vai("suolo"); fx.em.suolo.global_position = Vector3(0, 4, 0)
		eventi.append([t + 1.4, func(): fx.vai("suolo", false)])
	seguo = "fermo" if seguo == "razzo" else seguo
	punto_fermo = c


func _espelli(dir: Vector3) -> void:
	cap_v = _direzione() * rz.velocita
	rz.capsula.reparent(self, true); cap_libera = true; cap_t = 0.0; cap_dir = dir.normalized()
	rz.fiamma_torre.visible = true; suona("strappo", 0); seguo = "capsula"; di("Espulsione!"); cam.scossa = 1.0


func _sgancia_torre() -> void:
	if not rz.torre: return
	torre_lib = rz.torre; torre_lib.reparent(self, true); rz.torre = null
	var b: Node3D = rz.capsula if cap_libera else rz
	torre_v = (cap_v if cap_libera else _direzione() * rz.velocita) + b.global_basis.y * 26.0 + b.global_basis.z * 7.0
	rz.fiamma_torre.visible = true
	eventi.append([t + 0.9, func(): if torre_lib: rz.fiamma_torre.visible = false])

func _separa() -> void:
	stadio_lib = rz.stadi[0]; stadio_lib.reparent(self, true)
	stadio_v = _direzione() * rz.velocita

func _quota(y: float) -> void:
	var q := clampf(y / 1150.0, 0.0, 1.0); q = q * q * (3.0 - 2.0 * q)
	cielo.set_shader_parameter("quota", q); amb.fog_density = lerpf(0.00038, 0.00016, q)
	amb.fog_light_color = Color(0.60, 0.52, 0.50).lerp(Color(0.42, 0.50, 0.62), q)

func avanza(dt: float) -> void:
	if scena != "": _avanza(dt)
	rz.anima(dt, spinta)
	# luce e bagliore dei motori sul fumo
	var base := rz.global_position
	if spinta > 0.02:
		fx.bagliore_fumo(base, 0.75 * spinta)
		fx.luce.global_position = base + Vector3(0, -2.5, 0); fx.luce.omni_range = 70.0
		fx.luce.light_energy = (2.0 + 0.3 * sin(t * 61.0)) * spinta
	elif fuoco_f > 0.02:
		fx.bagliore_fumo(fuoco_p, 0.8 * fuoco_f); fx.luce.global_position = fuoco_p + Vector3(0, 2, 2); fx.luce.omni_range = 60.0
		fx.luce.light_energy = fuoco_f * (1.7 + 0.5 * sin(t * 17.0) * sin(t * 23.0))
	else:
		fx.luce.light_energy = maxf(0.0, fx.luce.light_energy - dt * (1.0 + fx.luce.light_energy * 1.6)); fx.bagliore_fumo(punto_fermo, fx.luce.light_energy * 0.25)
	_quota(cam.global_position.y)

func _avanza(dt: float) -> void:
	if fermo:
		tappa += dt
		rampa.apri_bracci(clampf((-3.0 + 4.8) / 4.0, 0, 1) * (1.0 - smoothstep(1.5, 5.0, tappa)))
		if tappa > 6.0 and esito.poi != "":
			fermo = false; ferma_tutto = false; allarme.emit(false); di("Problema risolto. Il conto riprende.")
			var p: String = esito.poi; var e := esito.duplicate(); e.poi = ""
			t = -4.8; ultimo_bip = 99; var vecchio := esito; esito = e; _copione(p, false); esito = vecchio
			if p == "rinvio": esito = e
			cam.inquadra(0.35, 0.1, 24 + rz.altezza * 1.2, 44, Vector3.ZERO, 1.5)
		elif tappa > 7.0 and not chiusa:
			di("Lancio annullato." + ("" if esito.senza else " Equipaggio al sicuro.")); allarme.emit(false); _fin()
		return
	ora.emit(t)
	if fermo: return
	if t < 0.5 and t > -9.0:
		var c := int(ceil(-t))
		if c != ultimo_bip and c > 0: ultimo_bip = c; suona("bip", -16)
	if t < 2.0 and scena != "": rampa.apri_bracci(clampf((t + 4.8) / 3.0, 0, 1))
	spinta = move_toward(spinta, spinta_v, dt * 0.9)
	fuoco_f = move_toward(fuoco_f, fuoco_v, dt * 0.7)
	var ff: CPUParticles3D = fx.em.fuoco
	ff.emitting = fuoco_f > 0.05
	if ff.emitting:
		ff.global_position = fuoco_p; ff.emission_sphere_radius = 1.0 + 3.0 * fuoco_f; ff.scale_amount_max = 1.2 + 2.2 * fuoco_f; fx.em.nero.global_position = fuoco_p + Vector3(0, 3, 0)
	if scena == "incendio":
		rampa.muovi_mezzi((t - 1.5) / 5.0)
		for k in 2:
			var a: CPUParticles3D = fx.em["acqua%d" % k]; var o: Vector3 = rampa.mezzi[k].position + Vector3(1, 3.4, 0); a.global_position = o
			var d := fuoco_p - o; a.direction = Vector3(d.x, Vector2(d.x, d.z).length() * 0.36, d.z).normalized()
	if vola:
		var p := smoothstep(7.5, 34.0, t) * 1.25
		rz.rotation.z = -p
		rz.velocita = 2.5 * pow(maxf(t, 0.0), 1.25)
		rz.position += _direzione() * rz.velocita * dt
		var sc: CPUParticles3D = fx.em.scia
		sc.global_position = rz.global_position + _direzione() * ((rz.stadi[1].position.y if stadio_lib else 0.0) - 5.0)
		sc.direction = -_direzione(); sc.emission_sphere_radius = rz.raggio * 0.7; sc.scale_amount_max = 1.3 + rz.raggio
		if not stadio_lib: sc.emitting = spinta > 0.2 and t > 1.0
		suoni.motori.volume_db = lerpf(-3.0, -15.0, clampf(t / 22.0, 0, 1)); cam.scossa = maxf(cam.scossa, 0.35 * clampf(1.0 - t / 9.0, 0, 1))
	elif scena == "esplosione" and rz.visible and t > 0.0:
		rz.position.y = Rampa.PIANO + (3.4 * sin(clampf(t / 2.5, 0, 1) * PI * 1.06) if t > 0 else 0.0)
		rz.rotation.z = 0.05 * smoothstep(1.2, 2.5, t)
	if stadio_lib:
		stadio_v.y -= 9.8 * dt; stadio_lib.position += stadio_v * dt; stadio_lib.rotate_object_local(Vector3.RIGHT, dt * 0.22)
	if torre_lib:
		torre_v.y -= 9.8 * dt; torre_lib.position += torre_v * dt; torre_lib.rotate_object_local(Vector3.FORWARD, dt * 0.7)
	if cap_libera: _capsula(dt)

func _capsula(dt: float) -> void:
	cap_t += dt
	var c := rz.capsula
	if cap_t < 1.5: cap_v += cap_dir * 46.0 * dt
	elif rz.torre and rz.fiamma_torre.visible: rz.fiamma_torre.visible = false
	cap_v.y -= 9.8 * dt
	cap_v *= 1.0 - 0.10 * dt
	if rz.para.visible:
		cap_aperto = minf(1.0, cap_aperto + dt * 0.9)
		var f := smoothstep(0.0, 1.0, cap_aperto)
		var danno := 0.45 if esito.para == "bruciato" else 1.0
		rz.para.scale = Vector3(0.12 + 0.88 * f * danno, 0.5 + 0.5 * f, 0.12 + 0.88 * f * (danno * 0.8 if danno < 1.0 else 1.0))
		var lim := Vector3(5.0, -7.5 if danno == 1.0 else -17.0, 1.5)
		cap_v = cap_v.lerp(lim, dt * 1.3 * f)
		c.rotation = c.rotation.lerp(Vector3(0.07 * sin(cap_t * 1.3), 0, 0.08 * sin(cap_t * 1.05)), dt * 2.0)
	elif cap_t > 2.2:
		c.rotate_object_local(Vector3.RIGHT, dt * 0.35)
	else:
		c.quaternion = c.quaternion.slerp(Quaternion(Vector3.UP, cap_dir), dt * 2.0)
	c.position += cap_v * dt
	if c.position.y < 0.6:
		c.position.y = 0.6; cap_v = Vector3.ZERO
