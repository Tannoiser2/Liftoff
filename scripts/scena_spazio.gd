class_name ScenaSpazio
extends Scena
## Tutto cio' che accade nel vuoto: accensioni, orbite, attracchi, passeggiate, viaggio, guasti, soccorsi.

const DIR := Vector3(0.75, 0.42, 0.55)
var nave: Nave; var perno: Node3D        # il perno ruota e deriva, la nave ci sta sopra distesa
var astro: Node3D; var vicino := "terra"; var R := 520.0
var altro: Nave; var pa := Vector3.ZERO; var va := Vector3.ZERO
var omino: Nave; var cavo: MeshInstance3D; var po := Vector3.ZERO; var vo := Vector3.ZERO
var spinta := 0.0; var giro := Vector3.ZERO; var vel := Vector3.ZERO; var gira := 0.010
var esplosa := false; var brucia := 0.0; var bagliore: OmniLight3D; var rosso := 0.0; var plasma: MeshInstance3D
var passo := ""; var allontana := 0.0

func monta() -> void:
	spazio_nero(DIR); passo = u.passo; cam.pavimento = -1e9; cam.min_i = -1.2; cam.min_d = 4.0; cam.max_d = 260.0
	var p := passo
	vicino = "terra"
	if p in ["orbluna", "attluna", "attracco2", "rottaterra"] or (p == "aggancio" and contesto.get("dove", "") in ["orbluna", "luna"]): vicino = "luna_mappa"
	if p in ["orbpian", "attpian"]: vicino = "marte" if x.tipo == "marte" else "venere"
	var lontani: bool = p in ["viaggio", "viaggio2"] or (p == "attracco" and x.tipo == "all") or (p == "aggancio" and contesto.get("dove", "") == "viaggio")
	astro = pianeta(vicino, R, DIR, 0.9 if vicino == "luna_mappa" else 0.35); add_child(astro)
	astro.position = Vector3(-60, -R - (74 if vicino == "terra" else 70), -170)
	astro.rotation = Vector3({"usa": 0.75, "urss": 0.9, "europa": 0.8, "asia": 0.6}[naz], {"usa": 2.9, "urss": 0.9, "europa": 1.6, "asia": 0.1}[naz], 0.35) if vicino == "terra" else Vector3(0.5, 1.2, 0.2)
	if lontani:          # a meta' strada: la Terra da una parte, la Luna dall'altra
		astro.position = Vector3(-900, -260, -2300); astro.rotation = Vector3(0.4, 2.2, 0.3)
		var l := pianeta("luna_mappa", 150.0, DIR, 0.5); add_child(l); l.position = Vector3(1500, 420, -2300); gira = 0.004
	elif vicino != "terra" and not p in ["orbpian", "attpian"]:
		var ter := pianeta("terra", 120.0, DIR); add_child(ter); ter.position = Vector3(1400, 420, -3000)
	elif vicino == "terra":
		var l := pianeta("luna_mappa", 60.0, DIR, 0.5); add_child(l); l.position = Vector3(1500, 800, -3000)
	var con_mod: bool = x.tipo == "all" and p in ["orbluna"] or (x.tipo == "all" and p == "attracco" and false)
	nave = Nave.insieme(x, naz, con_mod); perno = Node3D.new(); add_child(perno); perno.add_child(nave)
	if p in ["attluna"] and x.tipo == "all" and x.caps == "h" and nave.discesa: nave.discesa.visible = false
	if p in ["attracco2", "rottaterra", "viaggio2", "orbterra", "attterra", "deorb"] and nave.discesa: nave.discesa.visible = false
	nave.rotation = Vector3(0, 0, -PI / 2)          # muso verso +X
	perno.rotation = Vector3(0.25, 0.35, 0.10)
	bagliore = OmniLight3D.new(); bagliore.light_color = Color(0.7, 0.8, 1.0); bagliore.omni_range = 26; bagliore.light_energy = 0; add_child(bagliore)
	if contesto.get("attesa", false): cam.inquadra(0.5, 0.18, 24, 45); return
	var s: String = u.scena
	if s == "soccorso": _soccorso(); return
	match p:
		"orbita", "rotta", "orbluna", "rottaterra", "orbterra", "deorb", "rottap", "orbpian": _accensione(s)
		"acceso", "attracco", "attracco2", "aggancio": _attracco(s)
		"eva": _eva(s)
		_: _crociera(s)

func soggetto() -> Vector3:
	if omino and contesto.get("_segui", "") == "omino": return omino.global_position
	if altro and altro.visible and not esplosa and passo in ["attracco", "attracco2", "aggancio", "acceso"]: return (perno.position + altro.position) * 0.5
	return perno.position

const FRASI := {"orbita": ["Accensione orbitale. Motore in spinta.", "Orbita raggiunta!"], "rotta": ["Accensione translunare. Si va verso la Luna!", "Rotta confermata. La Terra si allontana."],
	"orbluna": ["Accensione di frenata dietro la Luna.", "Siamo in orbita lunare!"], "rottaterra": ["Accensione per il ritorno. Si torna a casa!", "Rotta verso la Terra confermata."],
	"orbterra": ["Accensione di frenata, la Terra si avvicina.", "Di nuovo in orbita terrestre."], "deorb": ["Accensione dei retrorazzi.", "Si esce dall'orbita, scudo in avanti."],
	"rottap": ["Accensione interplanetaria.", "In viaggio. L'arrivo è previsto l'anno prossimo."], "orbpian": ["Il pianeta riempie le telecamere. Frenata.", "Orbita attorno al pianeta!"]}

func _accensione(s: String) -> void:
	var f: Array = FRASI[passo]; var L := nave.alto - nave.basso
	var dist := 10.0 + L * 1.6
	if passo in ["orbluna", "orbterra", "deorb", "orbpian"]: perno.rotation.y += PI     # si frena con il motore in avanti
	cam.inquadra(0.9, 0.22, dist * 1.25, 45); cam.inquadra(0.45, 0.12, dist, 45, Vector3.ZERO, 5.0)
	di("Assetto corretto. Pronti all'accensione.")
	if s in ["bloccato"]:
		_a(2.6, func(): di("Accensione... nessuna risposta."); suona("strappo", -14); nave.accendi(true); spinta = 0.4)
		_a(3.1, func(): _spegni()); _alla_deriva(4.4); return
	_a(2.4, func(): nave.accendi(true); suona("motori", -10); di(f[0]); cam.scossa = 0.25)
	_a(2.4, func(): vel = perno.global_basis.x * 0.9)
	if s in ["perso", "brucia"]:
		_a(4.6, func(): di("Pressione fuori scala!"); allarme.emit(true); suona("allarme", -12); cam.scossa = 0.8)
		_a(6.2, func(): _esplodi()); _a(7.6, func(): di("Contatto perduto con il veicolo.")); fine(11.5); return
	if s == "annullato":
		_a(4.4, func(): _spegni(); allarme.emit(true); suona("allarme", -12); di("Spinta insufficiente! Motore spento."); cam.inquadra(0.9, 0.3, dist * 0.8, 45, Vector3.ZERO, 3.0))
		_a(7.4, func(): di("Missione annullata. Si torna a casa."); giro = Vector3(0, 0.35, 0)); _a(10.0, func(): giro = Vector3.ZERO); fine(11.0); return
	if s == "problema":
		_a(4.0, func(): _spegni(); allarme.emit(true); suona("allarme", -14); di("Il motore tossisce. L'equipaggio ci lavora."))
		_a(6.6, func(): nave.accendi(true); suona("motori", -10); allarme.emit(false); di("Motore ripartito!"))
	_a(5.0, func(): cam.inquadra(-0.9, 0.26, dist * 1.0, 48); cam.inquadra(-0.45, 0.12, dist * 1.35, 46, Vector3.ZERO, 5.5))
	_a(6.0, func(): allontana = 1.0 if passo in ["rotta", "rottap", "rottaterra"] else -0.2)
	_a(9.0, func(): _spegni(); di(f[1])); fine(11.6)

func _crociera(s: String) -> void:
	var L := nave.alto - nave.basso; var d := 8.0 + L * 1.3
	cam.inquadra(0.2, 0.28, d * 1.7, 42); cam.inquadra(0.75, 0.06, d, 45, Vector3.ZERO, 8.0); giro = Vector3(0.05, 0.0, 0.0)
	di({"viaggio": "In viaggio. Davanti la Luna, dietro la Terra.", "viaggio2": "Viaggio di ritorno. La Terra si fa più grande.", "attluna": "In orbita lunare. Controllo dei sistemi.", "attpian": "Le telecamere trasmettono le prime immagini."}.get(passo, "In orbita. Controllo dei sistemi di bordo."))
	if s in ["perso", "brucia"]:
		_a(2.6, func(): allarme.emit(true); suona("allarme", -10); di("Fiamme a bordo!")); _a(4.8, func(): _esplodi()); _a(6.2, func(): di("Silenzio radio.")); fine(10.0); return
	if s == "bloccato":
		_a(2.4, func(): _sfiato(); di("Uno scoppio! Perdiamo pressione!")); _alla_deriva(4.4); return
	if s in ["problema", "annullato"] or not u.ok:
		_a(2.4, func(): allarme.emit(true); suona("allarme", -14); _sfiato(); di("Spia rossa sul pannello. Verifica in corso."); cam.inquadra(1.0, 0.15, d * 0.75, 45, Vector3.ZERO, 3.0))
		_a(5.6, func(): allarme.emit(false); di("Missione annullata: si torna a casa." if s == "annullato" else "Sotto controllo. Si prosegue.")); fine(8.4); return
	_a(3.4, func(): di("Tutti i parametri sono regolari.")); fine(6.4)

func _attracco(s: String) -> void:
	var t2 := "att"
	if passo == "attracco" and x.tipo == "all": t2 = x.mod
	if passo == "attracco2": t2 = x.mod
	if passo == "aggancio": t2 = contesto.get("caps", "c")
	altro = Nave.crea(t2, contesto.get("naz2", naz) if passo == "aggancio" else naz); add_child(altro)
	if passo == "attracco2" and altro.discesa: altro.discesa.visible = false
	perno.rotation = Vector3(0.0, 0.0, 0.0); nave.rotation = Vector3(0, 0, -PI / 2)
	var contatto := nave.alto + altro.alto
	altro.rotation = Vector3(0, 0.0, PI / 2)
	pa = Vector3(contatto + 16.0, 1.6, 0.8); altro.position = pa
	cam.inquadra(0.35, 0.18, 34, 45); cam.inquadra(0.15, 0.10, 24, 45, Vector3.ZERO, 8.0)
	if passo == "acceso":
		di("Segnale di accensione al modulo d'attracco.")
		if s in ["ok", "problema"]: _a(2.4, func(): di("Il modulo risponde. Luci accese, stabilizzato."); suona("bip", -10); altro.accendi(true); bagliore.position = altro.position; bagliore.light_energy = 1.2)
		else: _a(2.4, func(): di("Nessuna risposta: il modulo è morto."); allarme.emit(true); suona("allarme", -14)); altro.rotation.z += 0.4
		fine(5.6); return
	di("Avvicinamento. Sedici metri.")
	_a(0.2, func(): va = Vector3(-2.6, -0.26, -0.13))
	if s in ["ok", "problema"] and u.ok or passo == "aggancio" and contesto.get("salvati", false):
		_a(3.4, func(): di("Cinque metri. Piano... piano..."); cam.inquadra(0.55, 0.22, 17, 42, Vector3.ZERO, 3.0))
		_a(30.0, func(): pass)
	else:
		_a(4.2, func(): di("Disallineati! Allontanarsi!"); allarme.emit(true); suona("allarme", -12); va = Vector3(-0.8, 1.6, 1.2); giro = Vector3(0.1, 0, 0.12))
		_a(7.6, func(): di("Attracco mancato." if s != "bloccato" else "Non riescono a rientrare. Sono soli.")); fine(10.4)

func _eva(s: String) -> void:
	omino = Nave.crea("eva", naz); add_child(omino); contesto._segui = "omino"; perno.rotation = Vector3(0.1, 0.5, 0.2)
	cavo = MeshInstance3D.new(); cavo.material_override = Utile.mat(Color(0.8, 0.66, 0.3), 0.6); add_child(cavo)
	po = Vector3(1.5, 1.4, 2.4); vo = Vector3(0.28, 0.30, 0.42); omino.position = po
	cam.inquadra(0.2, 0.05, 11, 45); cam.inquadra(0.75, 0.18, 8, 45, Vector3.ZERO, 8.0)
	di("Portello aperto. Primo passo nel vuoto."); suona("vapore", -26)
	_a(3.0, func(): vo *= 0.3; di("La Terra, là sotto... è un incanto."))
	if s in ["perso_uno", "perso"]:
		_a(4.6, func(): allarme.emit(true); suona("allarme", -10); di("Ho un problema alla tuta!"); cavo.visible = false; vo = Vector3(1.0, 0.7, 1.6); giro_o = Vector3(0.7, 0.4, 0.9); cam.inquadra(1.2, 0.2, 14, 45, Vector3.ZERO, 5.0))
		_a(7.4, func(): di("Risponda! Risponda!")); _a(9.6, func(): di("...")); fine(11.4); return
	if s in ["problema", "annullato", "bloccato"] or not u.ok:
		_a(4.6, func(): allarme.emit(true); suona("allarme", -13); di("Fatica a rientrare, la tuta si è gonfiata."); giro_o = Vector3(0.3, 0.2, 0.3))
		_a(7.4, func(): vo = (Vector3(1.2, 1.2, 2.0) - po) * 0.5; giro_o = Vector3.ZERO; allarme.emit(false); di({"annullato": "Di nuovo a bordo. Passeggiata annullata.", "bloccato": "Il portello non si chiude!"}.get(s, "Ce l'ha fatta, passeggiata completata!"))); fine(9.8); return
	_a(6.0, func(): vo = (Vector3(1.2, 1.2, 2.0) - po) * 0.4; di("Passeggiata completata, si rientra.")); fine(8.8)
var giro_o := Vector3.ZERO

func _soccorso() -> void:
	contesto.salvati = u.get("salvati", true)
	altro = Nave.crea(contesto.get("caps2", "c"), contesto.get("naz2", naz)); add_child(altro); altro.rotation.z = PI / 2; altro.position = Vector3(nave.alto + altro.alto + 0.1, 0, 0); perno.rotation = Vector3.ZERO
	passo = "attracco"; cam.inquadra(0.2, 0.2, 26, 45); cam.inquadra(1.0, 0.1, 18, 45, Vector3.ZERO, 6.0); di("Agganciati. L'equipaggio passa sull'altra nave: sono salvi!"); fine(6.5)

func _spegni() -> void: nave.accendi(false); suoni.motori.stop(); spinta = 0.0
func _alla_deriva(t0: float) -> void:
	_a(t0, func(): allarme.emit(true); suona("allarme", -12); giro = Vector3(0.22, 0.10, 0.16); di("Nessuna risposta dai motori. Siamo bloccati."); cam.inquadra(0.75, 0.22, 30, 42, Vector3.ZERO, 6.0))
	_a(t0 + 4.2, func(): allarme.emit(false); di("Houston... Mosca... qualcuno ci sente?")); fine(t0 + 7.0)

func _sfiato() -> void:
	var v: CPUParticles3D = fx.em.vapore
	v.emission_box_extents = Vector3(0.1, 0.1, 0.1); v.scale_amount_min = 0.15; v.scale_amount_max = 0.4; v.gravity = Vector3.ZERO; v.direction = Vector3(0.2, 1, 0.5); v.spread = 14; v.initial_velocity_min = 5; v.initial_velocity_max = 8
	v.global_position = perno.position + perno.global_basis.y * nave.raggio; v.restart(); v.emitting = true; suona("vapore", -16); cam.scossa = 0.5
	_a(t + 3.0, func(): fx.vai("vapore", false); suoni.vapore.stop())

func _esplodi() -> void:
	esplosa = true; _spegni(); var c := perno.position
	sbriciola(c, vel, 14.0, [Nave.PELLE[naz], Color(0.7, 0.5, 0.18), Color(0.15, 0.15, 0.16)], nave.raggio)
	perno.visible = false
	for n in ["palla", "bagliore"]: fx.em[n].scale_amount_min = 0.5 + nave.raggio * 0.4; fx.em[n].scale_amount_max = 1.2 + nave.raggio
	fx.vuoto(); fx.scoppio(c, Vector3.ONE * nave.raggio, 9.0, Vector3.ZERO)
	bagliore.light_color = Color(1.0, 0.7, 0.4); bagliore.position = c + Vector3(0, 2, 3); bagliore.light_energy = 5.0; suona("esplosione", -5); cam.scossa = 2.0; allarme.emit(true)
	cam.inquadra(cam.yaw + 0.4, 0.2, 46, 46, Vector3.ZERO, 4.0)

func avanza(dt: float) -> void:
	astro.get_node("globo").rotate_y(gira * dt * 1.2)
	if allontana != 0.0: astro.position += Vector3(-26, -20, -46) * allontana * dt * minf(1.0, (t - 6.0) * 0.5)
	if perno.visible:
		var acc: bool = nave.fiamme.any(func(f): return f.visible)
		spinta = move_toward(spinta, 1.0 if acc else 0.0, dt * 2.0)
		perno.position += vel * spinta * dt; perno.rotation += giro * dt
		nave.anima(dt, 0.4 + 0.8 * spinta)
		if not esplosa and passo != "acceso":
			bagliore.position = perno.position - perno.global_basis.x * 5.0; bagliore.light_energy = spinta * 1.6
	if esplosa: bagliore.light_energy = maxf(0.0, bagliore.light_energy - dt * 3.0); muovi_schegge(dt)
	if altro and va != Vector3.ZERO:
		var contatto := nave.alto + altro.alto; var buono: bool = (u.ok or contesto.get("salvati", false)) and passo != "acceso"
		if buono:
			var d := altro.position.x - contatto; var v := clampf(d * 0.42, 0.35, 4.0)
			altro.position.x = maxf(contatto, altro.position.x - v * dt); altro.position.y = 1.6 * clampf(d / 16.0, 0, 1); altro.position.z = 0.8 * clampf(d / 16.0, 0, 1)
			if d <= 0.02:
				va = Vector3.ZERO; suona("strappo", -8); cam.scossa = 0.4; di("Contatto! Agganciati!" if passo != "attracco2" else "Agganciati! Tutti di nuovo insieme."); fine(t + 2.8)
		else: altro.position += va * dt; altro.rotation += giro * dt
	if omino:
		po += vo * dt; omino.position = po; omino.rotation += giro_o * dt; omino.rotation.y += dt * 0.12
		if cavo.visible:
			var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var a := Vector3(0.6, 0.9, 0.9); var b := po + Vector3(0, 1.1, 0.2); var prec := a
			for k in range(1, 13):
				var f := k / 12.0; var q := a.lerp(b, f) + Vector3(sin(f * 9.0 + t) * 0.12, sin(f * PI) * (0.5 + 0.1 * sin(t)), cos(f * 7.0) * 0.12) * sin(f * PI); Utile.trave(st, prec, q, 0.05); prec = q
			cavo.mesh = st.commit()
