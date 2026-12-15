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
var passo := ""; var allontana := 0.0; var lato := 1.0
const SUOI := ["tosse", "muto", "fiacca", "fiacca_ok", "avvita", "sterza", "ugello", "caduta", "razzetti", "razzetti_persi", "fuori", "fuori_ko", "cella", "cella_ko", "propellente", "rovente", "serbatoio", "serbatoio_fuoco", "motori_bum", "salto", "salto_ko", "manca", "manca_duro", "modulo_muto", "ripreso", "modulo_tardi"]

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
	# ogni volo vede un altro angolo del pianeta, con un'altra luce
	if vicino == "terra" and not lontani: astro.rotation.y += [0.0, 1.4, 2.9, 4.3][caso % 4]; astro.rotation.x += [0.0, 0.25, -0.2][caso % 3]
	lato = -1.0 if caso % 2 else 1.0
	if contesto.get("attesa", false): cam.inquadra(0.5, 0.18, 24, 45); return
	var s: String = u.scena
	if s == "soccorso": _soccorso(); return
	var mt := str(g.get("m", ""))
	if mt.begins_with("t:"): _tuta(mt.trim_prefix("t:")); return
	if mt.begins_with("s:") and _speciale(mt.trim_prefix("s:")): return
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
	var reg: Array = [[0.9, 0.22, 1.25, 0.45, 0.12, 1.0], [-1.0, -0.12, 1.0, -0.6, 0.10, 1.2], [0.1, 0.55, 1.7, 0.35, 0.25, 1.1], [1.35, 0.05, 0.75, 0.8, 0.16, 1.15]][caso % 4]
	cam.inquadra(reg[0], reg[1], dist * reg[2], 45); cam.inquadra(reg[3], reg[4], dist * reg[5], 45, Vector3.ZERO, 5.0)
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
	var reg: Array = [[0.2, 0.28, 1.7, 0.75, 0.06, 1.0], [-0.9, 0.05, 1.0, -0.35, 0.30, 2.2], [0.5, -0.25, 1.1, 0.1, 0.12, 1.4]][caso % 3]
	cam.inquadra(reg[0], reg[1], d * reg[2], 42); cam.inquadra(reg[3], reg[4], d * reg[5], 45, Vector3.ZERO, 8.0); giro = Vector3(0.05 * lato, 0.0, 0.0)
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
	var reg: Array = [[0.35, 0.18, 34.0, 0.15, 0.10, 24.0], [-0.8, 0.35, 30.0, -0.4, 0.12, 20.0], [1.25, 0.10, 26.0, 0.9, 0.16, 22.0]][caso % 3]
	cam.inquadra(reg[0], reg[1], reg[2], 45); cam.inquadra(reg[3], reg[4], reg[5], 45, Vector3.ZERO, 8.0)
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
	omino = Nave.crea("eva", naz); add_child(omino); omino.gesto = "galleggia"; contesto._segui = "omino"; perno.rotation = Vector3(0.1, 0.5, 0.2)
	cavo = MeshInstance3D.new(); cavo.material_override = Utile.mat(Color(0.8, 0.66, 0.3), 0.6); add_child(cavo)
	po = Vector3(1.5, 1.4, 2.4); vo = Vector3(0.28, 0.30, 0.42); omino.position = po
	var reg: Array = [[0.2, 0.05, 11.0, 0.75, 0.18, 8.0], [-0.9, 0.3, 14.0, -0.4, 0.02, 7.0], [0.9, -0.2, 9.0, 0.35, 0.25, 12.0]][caso % 3]
	cam.inquadra(reg[0], reg[1], reg[2], 45); cam.inquadra(reg[3], reg[4], reg[5], 45, Vector3.ZERO, 8.0)
	di("Portello aperto. Primo passo nel vuoto."); suona("vapore", -26)
	_a(3.0, func(): vo *= 0.3; di(["La Terra, là sotto... è un incanto.", "Non ho mai visto niente di così grande.", "Potrei restare qui per sempre."][caso % 3]))
	if caso % 3 == 2: giro_o = Vector3(0.25, 0.0, 0.15)
	if s in ["perso_uno", "perso"]:
		_a(4.6, func(): allarme.emit(true); suona("allarme", -10); di("Ho un problema alla tuta!"); cavo.visible = false; vo = Vector3(1.0, 0.7, 1.6); giro_o = Vector3(0.7, 0.4, 0.9); cam.inquadra(1.2, 0.2, 14, 45, Vector3.ZERO, 5.0))
		_a(7.4, func(): di("Risponda! Risponda!")); _a(9.6, func(): di("...")); fine(11.4); return
	if s in ["problema", "annullato", "bloccato"] or not u.ok:
		_a(4.6, func(): allarme.emit(true); suona("allarme", -13); di("Fatica a rientrare, la tuta si è gonfiata."); giro_o = Vector3(0.3, 0.2, 0.3))
		_a(7.4, func(): vo = (Vector3(1.2, 1.2, 2.0) - po) * 0.5; giro_o = Vector3.ZERO; allarme.emit(false); di({"annullato": "Di nuovo a bordo. Passeggiata annullata.", "bloccato": "Il portello non si chiude!"}.get(s, "Ce l'ha fatta, passeggiata completata!"))); fine(9.8); return
	_a(6.0, func(): vo = (Vector3(1.2, 1.2, 2.0) - po) * 0.4; di("Passeggiata completata, si rientra.")); fine(8.8)
var giro_o := Vector3.ZERO

# ------------------------------------------------------------------ i guasti, uno per uno
var compagno: Nave; var pc := Vector3.ZERO; var vc := Vector3.ZERO; var giro_c := Vector3.ZERO; var guasto_dt := Callable()

func _getto(p: Node3D, pos: Vector3, dir: Vector3, n := 60, vel := 6.0, dim := 0.25) -> CPUParticles3D:
	var e: CPUParticles3D = fx.em.vapore.duplicate(); p.add_child(e); e.position = pos; e.amount = n; e.lifetime = 1.6; e.local_coords = false; e.gravity = Vector3.ZERO; e.direction = dir; e.spread = 12; e.initial_velocity_min = vel * 0.7; e.initial_velocity_max = vel; e.scale_amount_min = dim * 0.5; e.scale_amount_max = dim; e.emission_box_extents = Vector3.ONE * 0.05; e.emitting = false; return e
func _pezzi(p: Vector3, n: int, forza: float, dim := 0.4) -> void:
	var r := RandomNumberGenerator.new(); r.seed = caso + n
	for k in n:
		var b := Utile.scatola(self, Vector3(r.randf_range(0.2, 1.0), r.randf_range(0.03, 0.1), r.randf_range(0.2, 0.8)) * dim * 2.0, p, Utile.mat([Nave.PELLE[naz], Color(0.7, 0.5, 0.18), Color(0.2, 0.2, 0.21)][k % 3], 0.5, 0.3))
		schegge.append({"n": b, "v": vel + Vector3(r.randf_range(-1, 1), r.randf_range(0.1, 1.4), r.randf_range(-0.2, 1.3)).normalized() * forza * r.randf_range(0.4, 1.0), "w": Vector3(r.randf_range(-4, 4), r.randf_range(-4, 4), r.randf_range(-4, 4))})
func _lampo(p: Vector3, c := Color(0.8, 0.88, 1.0), e := 3.0) -> void:
	fx.luce.light_color = c; fx.luce.global_position = p; fx.luce.omni_range = 16; fx.luce.light_energy = e
func _faville(p: Vector3, n := 50) -> void:
	var e: CPUParticles3D = fx.em.faville; e.global_position = p; e.amount = n; e.emission_box_extents = Vector3.ONE * 0.1; e.scale_amount_min = 0.03; e.scale_amount_max = 0.09; e.lifetime = 1.4; e.direction = Vector3(0, 1, 0.6); e.spread = 60; e.initial_velocity_min = 1.5; e.initial_velocity_max = 5.0; e.gravity = Vector3.ZERO; e.restart(); e.emitting = true; _lampo(p + Vector3(0, 0.5, 0.5)); suona("strappo", -14)
func _all(si := true) -> void:
	allarme.emit(si)
	if si: suona("allarme", -13)
func _accendi(q := 1.0) -> void: nave.accendi(true); suona("motori", -10); vel = perno.global_basis.x * 0.9 * q; cam.scossa = 0.25

func _speciale(q: String) -> bool:
	if not q in SUOI: return false
	var va: String = g.a; var vb: String = g.b; var L := nave.alto - nave.basso; var r := nave.raggio; var d := 9.0 + L * 1.5; var y0 := 0.5 * lato
	if passo in ["orbluna", "orbterra", "deorb", "orbpian"]: perno.rotation.y += PI
	cam.inquadra(y0 + 0.5 * lato, 0.22, d * 1.25, 45); cam.inquadra(y0, 0.10, d * 0.9, 45, Vector3.ZERO, 6.0)
	var muso := Vector3(0, nave.alto * 0.5, 0); var fianco := Vector3(0, -minf(1.2, absf(nave.basso) * 0.4), r)
	match q:
		"tosse":
			di(va); _a(1.6, func(): _accendi(0.6))
			for k in 4: _a(2.2 + k * 0.7, func(): nave.accendi(false); suoni.motori.stop(); if k == 0: _all()); _a(2.55 + k * 0.7, func(): nave.accendi(true); suona("motori", -12); cam.scossa = 0.5)
			_a(5.4, func(): _all(false); di(vb); cam.inquadra(-0.6 * lato, 0.2, d, 46, Vector3.ZERO, 3.0)); _a(8.0, func(): _spegni()); fine(9.2)
		"muto":
			di("Accensione fra tre, due, uno..."); _a(2.2, func(): nave.accendi(true); suona("strappo", -14)); _a(2.5, func(): _spegni(); di(va)); _a(4.2, func(): _all(); giro = Vector3(0.10, 0.06, 0.07); cam.inquadra(0.8 * lato, 0.25, d * 2.4, 42, Vector3.ZERO, 6.0)); _a(6.8, func(): allarme.emit(false); di(vb)); fine(10.2)
		"fiacca", "fiacca_ok":
			_a(1.0, func(): _accendi(0.7)); _a(2.6, func(): di(va); debole = 0.25; _all())
			_a(5.4, func(): if q == "fiacca": _spegni(); giro = Vector3(0, 0.32, 0))
			_a(6.4, func(): allarme.emit(false); di(vb); cam.inquadra(1.0 * lato, 0.32, d * 1.1, 45, Vector3.ZERO, 3.0)); fine(9.6)
		"avvita":
			_a(0.8, func(): _accendi()); _a(2.4, func(): di(va); _all(); guasto_dt = func(dt): giro += Vector3(0.75, 0.22, 0.5) * dt * (1.0 if t < 7.0 else 0.2)); _a(6.2, func(): _spegni()); _a(6.8, func(): di(vb); allontana = -0.5); fine(10.0)
		"sterza":
			_a(0.8, func(): _accendi()); _a(2.2, func(): di(va); _all(); giro = Vector3(0, 0, -0.42 * lato); for f in nave.fiamme: f.rotation.z = 0.35 * lato); _a(4.8, func(): _spegni(); giro *= 0.5); _a(6.4, func(): di(vb)); fine(9.4)
		"ugello":
			_a(0.8, func(): _accendi()); _a(2.2, func(): di(va); _all(); guasto_dt = func(_dt): if not esplosa: for f in nave.fiamme: f.rotation = Vector3(sin(t * 19.0), 0, cos(t * 16.0)) * 0.55; cam.scossa = 1.0)
			_a(4.4, func(): _faville(perno.position - perno.global_basis.x * L * 0.4, 90); _pezzi(perno.position - perno.global_basis.x * L * 0.3, 12, 6.0); giro = Vector3(1.2, 0.8, 1.6)); _a(5.6, func(): _esplodi()); _a(7.4, func(): di(vb)); fine(10.6)
		"caduta":
			di("Retrorazzi accesi."); _a(1.0, func(): _accendi(0.4)); _a(2.0, func(): _spegni(); di(va); _all(); guasto_dt = func(dt): astro.position.y += 7.5 * dt; giro = Vector3(0.25, 0.1, 0.2); rosso += dt * 0.35; bagliore.light_color = Color(1, 0.4, 0.15); bagliore.position = perno.position + Vector3(1, -3, 2); bagliore.light_energy = rosso * 1.6); _a(6.4, func(): di(vb)); fine(9.6)
		"razzetti", "razzetti_persi":
			var ge: Array = []
			for k in 4: ge.append(_getto(nave, Vector3(cos(k * PI / 2) * r, -0.5 if k % 2 else nave.alto * 0.3, sin(k * PI / 2) * r), Vector3(cos(k * PI / 2), 0, sin(k * PI / 2)), 40, 5.0, 0.3))
			_a(1.2, func(): di(va); _all()); var fi := 5.0 if q == "razzetti" else 6.2
			for k in 12: var tk := 1.2 + k * 0.36; if tk < fi: _a(tk, func(): for z in 4: ge[z].emitting = (z * 5 + k * 3) % 4 < 2; giro = Vector3([0.5, -0.4, 0.3][k % 3], [0.2, 0.4, -0.5][k % 3], [-0.3, 0.35, 0.45][k % 3]); suona("vapore", -20))
			_a(fi, func(): for z in ge: z.emitting = false; suoni.vapore.stop(); if q == "razzetti": giro = Vector3(0.03, 0, 0); _all(false)); _a(fi + 0.5, func(): di(vb)); fine(fi + 3.6)
		"fuori", "fuori_ko":
			_omino_fuori(Vector3(1.0, 1.4, 3.6), Vector3(-0.15, -0.16, -0.52)); cam.inquadra(0.55 * lato, 0.12, 9.5, 45); cam.inquadra(0.25 * lato, 0.2, 7.0, 45, Vector3.ZERO, 7.0); di(va)
			_a(3.6, func(): vo = Vector3.ZERO); for k in 3: _a(3.8 + k * 0.8, func(): _faville(po + Vector3(-0.2, 1.0, -0.5), 16))
			_a(6.6, func(): di(vb); vo = Vector3(0.1, 0.15, 0.35); if q == "fuori_ko": suona("bip", -10)); fine(9.4)
		"cella", "cella_ko":
			_a(1.4, func(): di(va); _all(); _faville(perno.position + perno.global_basis * Vector3(0, r, 0.6))); _a(2.6, func(): _faville(perno.position + perno.global_basis * Vector3(-0.6, r, 0.4)))
			if q == "cella_ko": _a(3.8, func(): _faville(perno.position + perno.global_basis * Vector3(0, r, 0.6), 90); _pezzi(perno.position + perno.global_basis * Vector3(0, r, 0.5), 7, 2.6, 0.25); _getto(perno, Vector3(0, r, 0.6), Vector3(0, 1, 0.4), 30, 3.0, 0.3).emitting = true; giro = Vector3(0.16, 0.05, 0))
			_a(6.0, func(): di(vb); allarme.emit(false)); fine(8.8)
		"propellente":
			var j := _getto(nave, fianco, Vector3(0.1, -0.2, 1), 140, 7.0, 0.5); j.lifetime = 3.0
			_a(1.2, func(): di(va); j.emitting = true; suona("vapore", -14); cam.inquadra(0.1 * lato, 0.3, d * 1.6, 45, Vector3.ZERO, 5.0); guasto_dt = func(dt): giro += Vector3(0.05, 0.03, 0.0) * dt); _a(6.0, func(): di(vb); _all()); fine(9.2)
		"rovente":
			var s := SphereMesh.new(); s.radius = 0.55; s.height = 1.1; var m := Utile.mat(Color(0.5, 0.45, 0.4), 0.5, 0.3); m.emission_enabled = true; m.emission = Color(1.0, 0.25, 0.06); m.emission_energy_multiplier = 0.0; Utile.pezzo(nave, s, m, fianco)
			cam.inquadra(0.1 * lato, 0.15, d * 0.7, 42); _a(1.0, func(): di(va)); _a(2.0, func(): _all()); guasto_dt = func(_dt): m.emission_energy_multiplier = 1.6 * smoothstep(0.8, 4.5, t) * (1.0 - 0.8 * smoothstep(5.5, 8.5, t)); _lampo(perno.position + perno.global_basis * Vector3(fianco.y, 0, r + 1.0), Color(1, 0.35, 0.12), m.emission_energy_multiplier); _a(6.0, func(): di(vb); allarme.emit(false); giro = Vector3(0.15, 0, 0)); fine(9.4)
		"serbatoio", "serbatoio_fuoco":
			_a(1.8, func(): var p := perno.position + perno.global_basis * Vector3(-1.0, 0, r); _pezzi(p, 16, 5.0); fx.vuoto(); fx.em.palla.amount = 14; for n in ["palla", "bagliore"]: fx.em[n].scale_amount_min = 0.4; fx.em[n].scale_amount_max = 1.1; fx.scoppio(p, Vector3.ONE * 0.4, 4.0, Vector3.ZERO); _lampo(p, Color(1, 0.7, 0.4), 4.0); suona("esplosione", -10); cam.scossa = 2.2; _all(); giro = Vector3(0.5, 0.18, 0.3); var j := _getto(nave, fianco, Vector3(0.1, 0.1, 1), 150, 8.0, 0.55); j.lifetime = 3.2; j.emitting = true; suona("vapore", -16); Utile.scatola(nave, Vector3(r * 1.0, 1.8, 0.1), fianco, Utile.mat(Color(0.05, 0.045, 0.04), 1.0)))
			_a(3.0, func(): di(va))
			if q == "serbatoio": _a(5.0, func(): cam.inquadra(0.9 * lato, 0.3, d * 2.2, 42, Vector3.ZERO, 6.0)); _a(6.6, func(): allarme.emit(false); di(vb)); fine(10.6)
			else: _a(4.0, func(): bagliore.light_color = Color(1, 0.4, 0.1); guasto_dt = func(_dt): if not esplosa: bagliore.light_energy = 1.6 + sin(t * 21.0)); _a(5.6, func(): _esplodi()); _a(7.6, func(): di(vb)); fine(10.6)
		"motori_bum":
			_a(1.4, func(): di(va); _all(); _accendi(0.3); cam.scossa = 1.2); _a(3.2, func(): _esplodi(); cam.inquadra(-0.5 * lato, 0.1, 60, 46, Vector3.ZERO, 5.0)); _a(5.6, func(): di(vb)); fine(8.8)
		"manca", "manca_duro":
			_aggancia_altro(); di("Avvicinamento. Sedici metri."); va2 = Vector3(-2.8, -0.28, -0.14)
			if q == "manca": _a(4.2, func(): di(va); _all(); va2 = Vector3(-0.8, 1.6, 1.2); giro = Vector3(0.1, 0, 0.12)); _a(7.4, func(): di(vb))
			else: _a(3.6, func(): di(va); va2 *= 1.7); _a(4.6, func(): va2 = Vector3(1.6, 0.5, -0.4); giro = Vector3(0.1, 0.15, -0.25); cam.scossa = 1.6; suona("strappo", -4); _all(); _faville((perno.position + altro.position) * 0.5, 60); _pezzi((perno.position + altro.position) * 0.5, 6, 2.0, 0.2)); _a(7.4, func(): di(vb))
			fine(10.4)
		"ripreso":
			_aggancia_altro(); di("Avvicinamento. Sedici metri."); va2 = Vector3(-3.0, -0.30, -0.15); _a(3.4, func(): di("Disallineati! Indietro!"); _all(); va2 = Vector3(1.4, 0.9, 0.7); giro = Vector3(0.08, 0, 0.06))
			_a(5.4, func(): _all(false); di("Si riprova, più piano."); giro = Vector3.ZERO; va2 = Vector3.ZERO; cam.inquadra(0.5 * lato, 0.2, 18, 43, Vector3.ZERO, 3.0); guasto_dt = func(dt): var m_ := Vector3(nave.alto + altro.alto, 0, 0); perno.rotation = perno.rotation.lerp(Vector3.ZERO, dt * 2.0); altro.position = altro.position.lerp(m_, dt * 0.9); if altro.position.distance_to(m_) < 0.25 and not agg: agg = true; altro.position = m_; suona("strappo", -12); cam.scossa = 0.6; di("Contatto... agganciati!"); fine(t + 2.6))
			fine(16.0)
		"modulo_tardi":
			_aggancia_altro(); altro.position = Vector3(9, 0.8, 0.5); altro.rotation.z += 0.4; di("Segnale al modulo... nessuna risposta."); for k in 4: _a(1.0 + k * 0.9, func(): suona("bip", -12))
			_a(4.6, func(): di("Eccolo! Si è svegliato."); altro.accendi(true); bagliore.position = altro.position; bagliore.light_energy = 1.4; guasto_dt = func(dt): altro.rotation.z = lerpf(altro.rotation.z, PI / 2, dt)); fine(7.6)
		"modulo_muto":
			_aggancia_altro(); altro.position = Vector3(8, 0.8, 0.5); altro.rotation.z += 0.4; di(va); guasto_dt = func(dt): altro.rotation += Vector3(0.12, 0.07, 0.15) * dt; for k in 3: _a(1.0 + k * 1.3, func(): suona("bip", -10)); _a(5.2, func(): _all(); di(vb)); fine(8.0)
		"salto", "salto_ko":
			_aggancia_altro(); altro.position = Vector3(nave.alto + altro.alto + 5.0, 0.4, 0); di("Avvicinamento."); _a(1.6, func(): suona("strappo", -8); cam.scossa = 0.8; di(va)); contesto._segui = "omino"
			_omino_fuori(altro.position + Vector3(-1.0, 1.2, 1.6), Vector3.ZERO); cavo.visible = false; cam.inquadra(0.5 * lato, 0.2, 14, 45); cam.inquadra(0.15 * lato, 0.12, 12, 45, Vector3.ZERO, 8.0)
			_a(2.6, func(): vo = (Vector3(0.8, 0.8, 1.6) - po) / (4.4 if q == "salto" else 9.0) + (Vector3.ZERO if q == "salto" else Vector3(0, 0.45, 0.35)); giro_o = Vector3.ZERO if q == "salto" else Vector3(0.4, 0.2, 0.5))
			_a(7.0, func(): di(vb); vo *= 0.0 if q == "salto" else 1.0; if q != "salto": _all()); fine(10.2)
	return true
var agg := false; var debole := 1.0; var va2 := Vector3.ZERO

func _aggancia_altro() -> void:
	var t2: String = "att"
	if passo in ["attracco", "attracco2"] and x.tipo == "all": t2 = x.mod
	if passo == "aggancio": t2 = contesto.get("caps", "c")
	altro = Nave.crea(t2, contesto.get("naz2", naz) if passo == "aggancio" else naz); add_child(altro)
	if passo == "attracco2" and altro.discesa: altro.discesa.visible = false
	perno.rotation = Vector3.ZERO; altro.rotation = Vector3(0, 0, PI / 2); altro.position = Vector3(nave.alto + altro.alto + 16.0, 1.6, 0.8); cam.inquadra(0.4 * lato, 0.2, 32, 45); cam.inquadra(0.2 * lato, 0.1, 20, 45, Vector3.ZERO, 6.0)

func _omino_fuori(p: Vector3, v: Vector3) -> void:
	omino = Nave.crea("eva", naz); add_child(omino); omino.gesto = "galleggia"; contesto._segui = "omino"; po = p; vo = v; omino.position = p; cavo = MeshInstance3D.new(); cavo.material_override = Utile.mat(Color(0.8, 0.66, 0.3), 0.6); add_child(cavo)

## tutte le disavventure fuori dalla nave: perdita d'aria, svenimento, compagno che soccorre, portello
const TUTE := {"riparata": [1, 0, 0, 1], "annullata": [0, 0, 0, 1], "vapore": [2, 0, 0, 1], "fatica": [0, 0, 0, 1], "compagno": [0, 1, 1, 1], "compagno_ko": [0, 1, 2, 0], "sviene": [0, 1, 0, 0], "perdita": [1, 0, 0, 1], "perdita_forte": [3, 0, 0, 1], "compagno_perdita": [3, 1, 1, 1], "senza_aria": [3, 1, 0, 0], "portello": [0, 0, 0, 2], "strappo": [3, 1, 0, 3], "chiusa": [0, 0, 0, 4], "stagna": [0, 0, 0, 2], "fuori": [0, 1, 0, 5], "spallate": [0, 0, 0, 2], "aperto": [0, 0, 0, 5]}
func _tuta(q: String) -> void:
	var T: Array = TUTE.get(q, TUTE.annullata); var porta := Vector3(1.0, 1.1, 1.8); perno.rotation = Vector3(0.1, 0.5 * lato, 0.2); var sul_portello: bool = T[3] in [2, 3, 5]
	_omino_fuori(Vector3(1.5, 1.4, 2.4), Vector3(0.28, 0.30, 0.42)); cam.inquadra(0.3 * lato, 0.05, 11, 45); cam.inquadra(0.75 * lato, 0.18, 8, 45, Vector3.ZERO, 7.0)
	if T[3] == 4: omino.visible = false; cavo.visible = false; contesto._segui = ""; cam.inquadra(0.6 * lato, 0.2, 13, 45); cam.inquadra(0.3 * lato, 0.15, 8.5, 45, Vector3.ZERO, 7.0); for k in 4: _a(1.6 + k * 1.1, func(): suona("strappo", -18); cam.scossa = 0.25)
	else: di("Portello aperto. Primo passo nel vuoto.")
	if sul_portello: _a(1.6, func(): vo = (porta - po) * 0.8); _a(2.8, func(): vo = Vector3.ZERO; guasto_dt = func(_dt): if t < 5.8: omino.position = po + Vector3(sin(t * 11.0) * 0.05, 0, 0); omino.rotation.z = 0.15 * sin(t * 7.0))
	_a(3.0, func(): di(g.a); _all(); if not sul_portello: vo *= 0.25; giro_o = Vector3(0.25, 0.15, 0.25))
	if T[0] > 0: var j := _getto(omino, Vector3(0.3, 1.2, 0.1), Vector3(1, 0.3, 0.3), 24 if T[0] < 3 else 80, 1.6 if T[0] < 3 else 3.4, 0.10 if T[0] < 3 else 0.2); _a(3.0 if T[3] != 3 else 4.6, func(): j.emitting = true; suona("vapore", -20); if T[0] == 3: giro_o = Vector3(0.6, 0.5, 0.8)); if T[3] > 0: _a(5.6, func(): j.emitting = false; suoni.vapore.stop())
	if T[1]: _a(4.2, func(): guasto_dt = Callable(); omino.gesto = "molle"; giro_o = Vector3(0.3, 0.12, 0.35); if T[2] != 1: vo = Vector3(0.35, 0.28, 0.55); if T[3] == 0 or T[3] == 5: cavo.visible = T[3] == 5)
	if T[2] > 0: _a(4.4, func(): compagno = Nave.crea("eva", naz); add_child(compagno); compagno.gesto = "galleggia"; pc = porta; vc = (po - pc) * (0.62 if T[2] == 1 else 0.32)); _a(6.0, _compagno_fa.bind(T[2] == 1, porta))
	if T[3] == 1 and T[2] == 0: _a(5.8, func(): giro_o = Vector3.ZERO; vo = (porta - po) * 0.42)
	if T[3] == 2: _a(5.8, func(): vo = Vector3(-0.5, -0.5, -0.9); suona("strappo", -10))
	var buono: bool = int(u.get("grav", 0)) < 3
	_a(6.8, func():
		di(g.b)
		if buono: _all(false)
		else: cam.inquadra(1.1 * lato, 0.25, 17, 45, Vector3.ZERO, 4.0))
	fine(10.2)
func _compagno_fa(preso: bool, porta: Vector3) -> void:
	if preso: giro_o = Vector3.ZERO; vo = (porta - po) * 0.42; vc = (porta + Vector3(0.6, 0, 0) - pc) * 0.42
	else: vc = Vector3.ZERO; giro_c = Vector3(0, 0.3, 0)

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
		nave.anima(dt, (0.4 + 0.8 * spinta) * (1.0 if debole >= 1.0 else debole + 0.12 * sin(t * 23.0)))
		if not esplosa and passo != "acceso":
			bagliore.position = perno.position - perno.global_basis.x * 5.0; bagliore.light_energy = spinta * 1.6
	if esplosa: bagliore.light_energy = maxf(0.0, bagliore.light_energy - dt * 3.0)
	muovi_schegge(dt)
	if fx.luce.light_energy > 0.0: fx.luce.light_energy = maxf(0.0, fx.luce.light_energy - dt * 4.0)
	if altro and va2 != Vector3.ZERO: altro.position += va2 * dt; altro.rotation += giro * dt
	if altro and va != Vector3.ZERO:
		var contatto := nave.alto + altro.alto; var buono: bool = (u.ok or contesto.get("salvati", false)) and passo != "acceso"
		if buono:
			var d := altro.position.x - contatto; var v := clampf(d * 0.42, 0.35, 4.0)
			altro.position.x = maxf(contatto, altro.position.x - v * dt); altro.position.y = 1.6 * clampf(d / 16.0, 0, 1); altro.position.z = 0.8 * clampf(d / 16.0, 0, 1)
			if d <= 0.02:
				va = Vector3.ZERO; suona("strappo", -8); cam.scossa = 0.4; di("Contatto! Agganciati!" if passo != "attracco2" else "Agganciati! Tutti di nuovo insieme."); fine(t + 2.8)
		else: altro.position += va * dt; altro.rotation += giro * dt
	if compagno: pc += vc * dt; compagno.position = pc; compagno.rotation += giro_c * dt
	if guasto_dt.is_valid(): guasto_dt.call(dt)
	if omino:
		po += vo * dt; omino.position = po; omino.rotation += giro_o * dt; omino.rotation.y += dt * 0.12
		if cavo.visible:
			var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var a := Vector3(0.6, 0.9, 0.9); var b := po + Vector3(0, 1.1, 0.2); var prec := a
			for k in range(1, 13):
				var f := k / 12.0; var q := a.lerp(b, f) + Vector3(sin(f * 9.0 + t) * 0.12, sin(f * PI) * (0.5 + 0.1 * sin(t)), cos(f * 7.0) * 0.12) * sin(f * PI); Utile.trave(st, prec, q, 0.05); prec = q
			cavo.mesh = st.commit()
