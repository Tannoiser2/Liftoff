class_name Piano
extends VBoxContainer
## Il piano dell'anno: la lavagna dei programmi (acquisti e ricerca) e il tavolo di progetto delle missioni.
## La tessera di un programma e' il comando: toccandola si compra o si fa ricerca.

const COL := {"R": Color("a8452f"), "S": Color("4f7f8f"), "V": Color("6b7d3a"), "E": Color("8a6a2c")}
const ORD := ["sat", "int", "son", "att", "eva", "A", "B", "C", "G", "D", "a", "b", "c", "f", "h", "e", "d", "F", "ast", "rampa"]
const DESCR := {
	"sat": "Il primo traguardo: un satellite in orbita. Serve anche per accendere il modulo d'attracco.", "int": "Viaggia attorno alla Luna, verso Marte e verso Venere.", "son": "Si posa sulla Luna e migliora molto la ricognizione.",
	"att": "Migliora solo provandolo in volo: +15 se l'attracco riesce, +5 se fallisce.", "eva": "Per le passeggiate. Sulla Luna sono obbligatorie.", "A": "Porta 500. Solo orbita terrestre.", "B": "Porta 1500.", "C": "Porta 3200: il razzo classico per la Luna.", "G": "Porta 4800: l'unico che solleva la capsula a quattro posti.",
	"D": "Aggiungono 1000 alla portata di ogni razzo; la sicurezza del decollo diventa la media dei due.", "a": "Peso 500. Non arriva alla Luna.", "b": "Peso 700. Con il motore di spinta arriva alla Luna.", "c": "Peso 1300. La capsula classica per la Luna.", "f": "Peso 1000. Torna a terra e si riusa; per la Luna vuole il motore di spinta.",
	"h": "Peso 4300. Va sulla Luna e torna senza moduli né attracchi.", "e": "Peso 700. Per capsule a due o tre posti.", "d": "Peso 1500. Solo con la capsula a tre posti.", "F": "Peso 300. Fa lui tutte le accensioni al posto della capsula.", "ast": "Ogni capsula vuole l'equipaggio al completo. Ogni volo aggiunge un 10% ai tiri salvezza.", "rampa": "Una rampa, un lancio all'anno. Al massimo tre."}
const CORTI := {"orbita": "Accensione", "viaggio2": "Ritorno", "orbluna": "Frenata lunare", "attluna": "Orbita lunare", "acceso": "Modulo acceso", "rottaterra": "Rotta di casa", "orbterra": "Frenata terrestre", "attterra": "Orbita terrestre", "passeggiata": "Passeggiata", "discesa": "Discesa", "decluna": "Decollo lunare", "deorb": "Uscita orbita", "rotta": "Rotta lunare", "eva": "Passeggiata", "rottap": "Rotta pianeta"}
var gg: Node; var m: Motore; var i := 0; var dadi := 1; var progetta := false; var scelto := 0; var sopra := ""
var avviso_l: Label

func _init(gioco: Node, ii: int) -> void:
	gg = gioco; m = gioco.m; i = ii; add_theme_constant_override("separation", 10); size_flags_vertical = Control.SIZE_EXPAND_FILL; size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dadi = gg.dadi_scelti; progetta = gg.progetta or m.g(i).passo == "missioni"

func monta() -> void:
	for c in get_children(): remove_child(c); c.queue_free()
	var x := m.g(i); cartelli = []; mouse_filter = Control.MOUSE_FILTER_IGNORE
	if gg.porto and progetta:
		var nuova: bool = gg.porto.zona != "missione" or gg.porto.missione_k != scelto; gg.porto.aggiorna(m, i, gg.bozza, scelto)
		if nuova: gg.porto.vai("missione")
	elif gg.porto and not progetta and gg.porto.zona == "missione": gg.porto.vai("" if gg.zona_p == "elenco" else gg.zona_p)
	if progetta: _progetto(x)
	else: _lavagna(x)

func _su(id: String) -> void: sopra = id; if avviso_l: avviso_l.text = _frase(id)
func _frase(id: String) -> String:
	if id == "": return {"acquisti": "Tocca una tessera per avviare il programma o comprare un'unità.", "ricerca": "Tocca una tessera per fare ricerca: ogni dado aggiunge da 1 a 6 punti." if not m.s.opz.reborn else "Tocca una tessera per fare ricerca: ogni dado aggiunge da 2 a 4 punti."}.get(m.g(i).passo, "")
	return Dati.PROG[id].n + ". " + DESCR[id]

# ------------------------------------------------------------------ lavagna
## Lo spazioporto: in alto le zone, in mezzo la vista 3D, sotto le schede di cio' che si vede. "Elenco" mostra tutto in una pagina.
func _lavagna(x: Dictionary) -> void:
	var zn := Stile.h(7); zn.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(zn)
	for z in [""] + Spazioporto.ORD + ["elenco"]:
		var t := Stile.tasto({"": "Panoramica", "elenco": "Elenco", "razzi": "Razzi", "capsule": "Capsule", "moduli": "Moduli", "satelliti": "Satelliti", "uomini": "Astronauti", "rampe": "Rampe"}[z], func(): _zona(z), gg.zona_p == z, 15, 44); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; zn.add_child(t)
	if gg.zona_p == "elenco":
		var g := Stile.griglia(5, 8); g.size_flags_vertical = Control.SIZE_EXPAND_FILL; g.size_flags_horizontal = Control.SIZE_EXPAND_FILL; add_child(g)
		for id in ORD: g.add_child(_tessera(x, id))
	elif gg.zona_p == "": _panoramica(x)
	else:
		var ids: Array = Spazioporto.ZONE[gg.zona_p].ids; add_child(Stile.molla()); var f := Stile.h(8); f.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(f)
		var fr: float = gg.porto.frazione(gg.zona_p) if gg.porto else 1.0
		if fr < 0.98: f.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; f.custom_minimum_size.x = maxf(ids.size() * 238.0, (gg.radice.size.x - 24) * fr)
		if ids.size() == 1: f.add_child(Stile.molla())
		for id in ids: var te := _tessera(x, id); te.custom_minimum_size.y = 142; te.size_flags_vertical = Control.SIZE_SHRINK_END; te.size_flags_stretch_ratio = 1.0; f.add_child(te)
		if ids.size() == 1: f.add_child(Stile.molla())
	var p := Stile.pan(Stile.SMALTO, Stile.SMALTO_S, 4, 16, 10); add_child(p); var r := Stile.h(12); p.add_child(r)
	_passi(r, x)
	var ce := Stile.v(2); ce.size_flags_horizontal = Control.SIZE_EXPAND_FILL; ce.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(ce)
	avviso_l = Stile.para(_frase(sopra), 260, 15); avviso_l.max_lines_visible = 3; ce.add_child(avviso_l)
	if x.passo == "acquisti":
		if x.rampe.any(func(q): return int(q) > 0):
			for q in x.rampe: if int(q) > 0: r.add_child(Stile.tasto("Ripara la rampa, %d MB" % int(q), func(): gg.fai(i, "ripara", {}))); break
		if not x.ordine.is_empty(): r.add_child(Stile.tasto("Ordine del governo", func(): gg.ordine(i)))
		if m.s.opz.reborn: r.add_child(Stile.tasto("Servizi segreti", func(): gg.spionaggio(i)))
		r.add_child(Stile.tasto("Annulla acquisti", func(): gg.fai(i, "azzera", {})))
		r.add_child(Stile.tasto("Progetta i voli", func(): _apri(true)))
		r.add_child(Stile.rosso(Stile.tasto("Alla ricerca", func(): gg.fai(i, "prosegui", {}), false, 18, 54)))
	else:
		r.add_child(Stile.lab("Dadi per tocco", 15))
		for k in [1, 3, m.max_dadi()]: r.add_child(Stile.tasto(str(k), func(): dadi = k; gg.dadi_scelti = k; monta(), dadi == k))
		r.add_child(Stile.tasto("Guarda i voli", func(): _apri(true)))
		r.add_child(Stile.rosso(Stile.tasto("Alle missioni", func(): gg.progetta = true; gg.fai(i, "prosegui", {}), false, 18, 54)))

func _zona(z: String) -> void:
	gg.zona_p = z
	if gg.porto and z != "elenco": gg.porto.vai(z)
	monta()

## i cartelli sopra gli edifici: si toccano per entrarci
func _panoramica(x: Dictionary) -> void:
	var a := Control.new(); a.size_flags_vertical = Control.SIZE_EXPAND_FILL; a.size_flags_horizontal = Control.SIZE_EXPAND_FILL; a.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(a); cartelli = []
	for z in Spazioporto.ORD:
		var q: Dictionary = Spazioporto.ZONE[z]; var av := 0; var sc := 0
		for id in q.ids:
			if m.ha(i, id): av += 1
			if m.ha(i, id) and int(Dati.PROG[id].uni) > 0 and id != "ast": sc += m.scorta(i, id)
		var s2 := "%d di %d avviati%s" % [av, q.ids.size(), ", %d in magazzino" % sc if sc else ""]
		if z == "rampe": s2 = "%d, pronte %d" % [x.rampe.size(), m.rampe_ok(i)]
		if z == "uomini": s2 = "%d in servizio" % x.astro.size() if m.ha(i, "ast") else "programma da avviare"
		var b := Stile.tasto("", func(): _zona(z), false, 14, 54); b.custom_minimum_size = Vector2(206, 54); a.add_child(b); var v := Stile.v(0); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(v)
		for l in [Stile.lab(q.n, 15, Stile.INK, Stile.grasso), Stile.lab(s2, 12)]: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
		cartelli.append([b, q.p + Vector3(0, q.h + 4.0, 0), a])
var cartelli: Array = []
func _process(_dt: float) -> void:
	if cartelli.is_empty() or gg.porto == null or not is_instance_valid(gg.porto) or not is_instance_valid(cartelli[0][0]): return
	var cam: Camera3D = gg.porto.cam; var presi: Array = []; var ord := cartelli.duplicate(); ord.sort_custom(func(a, b): return a[1].z > b[1].z)
	for c in ord:
		var b: Button = c[0]; var a: Control = c[2]; b.visible = not cam.is_position_behind(c[1]); var p: Vector2 = cam.unproject_position(c[1]) - a.global_position - Vector2(b.size.x / 2, b.size.y)
		p = Vector2(clampf(p.x, 0, maxf(0, a.size.x - b.size.x)), clampf(p.y, 0, maxf(0, a.size.y - b.size.y))); var re := Rect2(p, b.size)
		for g_ in 6:
			for z in presi: if z.grow(4).intersects(re): re.position.y = z.position.y - re.size.y - 6
		if re.position.y < 0:
			re.position.y = 0
			for g_ in 4: for z in presi: if z.grow(4).intersects(re): re.position.x = z.end.x + 6
		presi.append(re); b.position = re.position

func _apri(si: bool) -> void:
	progetta = si; gg.progetta = si
	if gg.porto: gg.porto.missione_k = scelto; gg.porto.vai("missione" if si else ("" if gg.zona_p == "elenco" else gg.zona_p))
	monta()

func _passi(r: Container, x: Dictionary) -> void:
	var v := Stile.v(4); r.add_child(v)
	for q in [["acquisti", "1 Acquisti"], ["ricerca", "2 Ricerca"], ["missioni", "3 Missioni"]]:
		var h := Stile.h(6); v.add_child(h); var s := Panel.new(); s.custom_minimum_size = Vector2(12, 12); s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		s.add_theme_stylebox_override("panel", Stile.box(Stile.AMBRA if x.passo == q[0] else Stile.SMALTO_S, 6, Stile.NERO, 1)); h.add_child(s); h.add_child(Stile.lab(q[1], 14, Stile.INK if x.passo == q[0] else Color(Stile.INK, 0.6), Stile.grasso))

func _tessera(x: Dictionary, id: String) -> Control:
	var p: Dictionary = Dati.PROG[id]; var ha := m.ha(i, id) or id == "rampa"; var ric: bool = x.passo == "ricerca"
	var perche := m.perche_no(i, id) if not ric else ""
	var puo: bool = perche == "" if not ric else (m.ha(i, id) and p.dado > 0 and m.sic(i, id) < m.maxr(i, id) and m.dadi_liberi(i, id) > 0 and x.cassa >= p.dado)
	var b := Button.new(); b.focus_mode = Control.FOCUS_NONE; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.size_flags_vertical = Control.SIZE_EXPAND_FILL; b.custom_minimum_size = Vector2(230, 118); b.clip_contents = true
	var base := Stile.CREMA if ha else Stile.SMALTO_C.darkened(0.04)
	if not puo: base = base.lerp(Stile.SMALTO, 0.55)
	for k in ["normal", "hover", "pressed"]:
		var s := Stile.box(base.lightened(0.08) if k == "hover" else (base.darkened(0.12) if k == "pressed" else base), 4, Stile.NERO, 2, 0, 0); s.border_width_left = 9; s.border_color = COL[p.g]; b.add_theme_stylebox_override(k, s)
	b.mouse_entered.connect(func(): _su(id))
	b.pressed.connect(func(): _tocca(id, puo, perche))
	var h := Stile.h(6); h.set_anchors_preset(Control.PRESET_FULL_RECT); h.offset_left = 12; h.offset_right = -8; h.offset_top = 5; h.offset_bottom = -5; h.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(h)
	var f := Stile.foto("res://mini/%s_%s.webp" % [x.naz, id], 76, 76); f.size_flags_vertical = Control.SIZE_EXPAND_FILL; h.add_child(f)
	if not ha: f.modulate = Color(1, 1, 1, 0.5)
	var v := Stile.v(2); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(v)
	v.add_child(Stile.para(p.n, 118, 14, Stile.INK, Stile.grasso))
	if m.ha(i, id) and not id in ["ast"]:
		var q := Stile.h(6); q.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(q)
		q.add_child(Stile.lab("%d%%" % m.sic(i, id), 20, Stile.INK, Stile.titoli))
		var rr: Dictionary = x.get("ricerche", {}).get(id, {})
		if ric and not rr.is_empty(): q.add_child(Stile.lab("+%d" % rr.tot, 12, Color("7a3a16"), Stile.grasso))
		elif p.dado == 0: q.add_child(Stile.lab("migliora in volo", 12))
		v.add_child(Stile.Barra.new(m.sic(i, id), m.maxr(i, id)))
	var st := ""
	if id == "ast": st = "In servizio %d, pronti %d" % [x.astro.size(), m.astro_pronti(i).size()] if m.ha(i, id) else "Programma"
	elif id == "rampa": st = "Rampe %d, pronte %d" % [x.rampe.size(), m.rampe_ok(i)]
	elif m.ha(i, id): st = "In magazzino %d" % m.scorta(i, id) if p.uni > 0 else "Programma attivo"
	else: st = "Parte da %d%%" % m.iniziale(i, id)
	var az := ""
	if ric: az = "%d MB a dado" % p.dado if m.ha(i, id) and p.dado > 0 else ""
	elif id == "rampa": az = "30 MB"
	elif not m.ha(i, id): az = "Avvia %d MB" % p.ini
	elif p.uni > 0: az = "%d MB" % m.costo_uni(i, id)
	if ric and m.ha(i, id) and p.dado > 0 and m.sic(i, id) >= m.maxr(i, id): az = "al massimo"
	elif ric and m.ha(i, id) and p.dado > 0 and m.dadi_liberi(i, id) == 0: az = "dadi finiti"
	v.add_child(Stile.lab(st, 13)); if az != "": v.add_child(Stile.lab(az, 14, Color("8c2d18") if puo else Color(Stile.INK, 0.6), Stile.grasso))
	return b

func _tocca(id: String, puo: bool, perche: String) -> void:
	sopra = id
	if not puo:
		gg.avviso(perche if perche != "" else ("Prima avvia il programma." if not m.ha(i, id) else "Qui la ricerca non può più aiutare."), false); _su(id); return
	if m.g(i).passo == "acquisti": gg.fai(i, "compra", {"id": id})
	else:
		if gg.porto: gg.porto.lavora(id)
		gg.fai(i, "ricerca", {"id": id, "n": mini(dadi, mini(m.dadi_liberi(i, id), int(m.g(i).cassa / Dati.PROG[id].dado)))})

# ------------------------------------------------------------------ tavolo di progetto
func _tipi() -> Array: return ["sat", "sub", "orb", "mod", "flyby", "sonda", "marte", "venere", "pass", "orbl", "all"]
const ICO := {"sat": "sat", "sub": "a", "orb": "b", "mod": "att", "flyby": "int", "sonda": "son", "marte": "int", "venere": "int", "pass": "c", "orbl": "c", "all": "d"}

func nuova_missione(t: String) -> Dictionary:
	var r := "A"
	for p in Dati.RAZZI: if m.ha(i, p): r = p
	var x := {"tipo": t, "razzo": r, "aus": false, "antic": 0}
	if t in Dati.UMANE:
		x.merge({"umana": true, "caps": "a", "kick": false, "mod": "", "attr": false, "sep": false, "eva": false, "eq": []})
		var best := -1
		for c in Dati.CAPSULE:
			if m.ha(i, c) and not (t in Dati.LUNARI and c == "a") and not (c == "h" and not m.ha(i, "G")) and m.sic(i, c) + (2 if c == "c" else 0) > best: best = m.sic(i, c) + (2 if c == "c" else 0); x.caps = c
		if t == "all" and x.caps != "h": x.mod = "d" if m.ha(i, "d") and x.caps != "b" else "e"
		if t in Dati.LUNARI and x.caps in ["b", "f"]: x.kick = true
		_equipaggia(x)
	for p in Dati.RAZZI:         # il razzo piu' piccolo che porta il carico
		if m.ha(i, p) and int(Dati.PROG[p].port) >= m.peso(x) and not (p == "A" and not t in ["sat", "sub", "orb", "mod"]): x.razzo = p; break
	return x

func _equipaggia(x: Dictionary) -> void:
	var occ: Array = []
	for q in gg.bozza: if q != x: occ.append_array(q.get("eq", []))
	var n: int = Dati.PROG[x.caps].posti; var l: Array = m.astro_pronti(i).filter(func(a): return not a.id in occ)
	l.sort_custom(func(a, b): return a.voli > b.voli); x.eq = l.slice(0, n).map(func(a): return a.id)

func _progetto(x: Dictionary) -> void:
	var fin: bool = x.passo == "missioni"; var b: Array = gg.bozza
	while b.size() > maxi(1, x.dich): b.pop_back()
	scelto = clampi(scelto, 0, maxi(0, x.dich - 1))
	var h := Stile.h(10); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; add_child(h)
	# --- lanci
	var sx := Stile.pan(); sx.custom_minimum_size.x = 200; h.add_child(sx); var v := Stile.v(8); sx.add_child(v)
	v.add_child(Stile.para("Lanci di quest'anno", 160, 15, Stile.INK, Stile.titoli))
	if x.dich == 0: v.add_child(Stile.para("L'anno scorso non hai dichiarato lanci: quest'anno si resta a terra.", 160, 15))
	for k in int(x.dich):
		var t := "Lancio %d\n%s" % [k + 1, Dati.MISS[b[k].tipo].n if k < b.size() else "da progettare"]
		var bt := Stile.tasto(t, func(): scelto = k; cambia = false; monta(), scelto == k, 14, 62); bt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; bt.custom_minimum_size.x = 160; v.add_child(bt)
	if scelto < b.size(): v.add_child(Stile.tasto("Togli questo lancio", func(): b.remove_at(scelto); monta(), false, 14, 44))
	v.add_child(Stile.molla())
	v.add_child(Stile.para("Lanci da dichiarare per il prossimo anno", 160, 14, Stile.INK, Stile.grasso))
	var rr := Stile.h(5); v.add_child(rr)
	for k in x.rampe.size() + 1: var q := Stile.tasto(str(k), func(): gg.dich = k; monta(), gg.dich == k, 18); q.size_flags_horizontal = Control.SIZE_EXPAND_FILL; rr.add_child(q)
	v.add_child(Stile.para("Un lancio dichiarato e non fatto costa 3 MB di budget.", 160, 13))
	# --- scelte
	var cc := Stile.v(0); cc.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cc.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(cc); cc.add_child(Stile.molla())      # sopra si vede il razzo sulla rampa
	var ce := Stile.pan(Color(Stile.SMALTO, 0.95)); cc.add_child(ce); var c := Stile.v(6); ce.add_child(c)
	if x.dich > 0:
		if scelto < b.size() and not cambia:
			var tt := Stile.h(8); c.add_child(tt); tt.add_child(Stile.foto("res://mini/%s_%s.webp" % [x.naz, ICO[b[scelto].tipo]], 40, 40)); var nt := Stile.para(Dati.MISS[b[scelto].tipo].n, 260, 17, Stile.INK, Stile.titoli); nt.size_flags_vertical = Control.SIZE_SHRINK_CENTER; tt.add_child(nt); tt.add_child(Stile.tasto("Cambia missione", func(): cambia = true; monta(), false, 14, 40)); _opzioni(c, x, b[scelto]); _resto(x, h, v, b, fin); return
		var g := Stile.griglia(6, 6); c.add_child(g)
		for t in _tipi():
			var att: bool = scelto < b.size() and b[scelto].tipo == t; var bb := Stile.tasto("", func(): _metti(nuova_missione(t)), att, 12, 100); bb.custom_minimum_size.x = 104; bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL; g.add_child(bb)
			var vv := Stile.v(0); vv.set_anchors_preset(Control.PRESET_FULL_RECT); vv.offset_top = 4; vv.offset_bottom = -4; vv.offset_left = 4; vv.offset_right = -4; vv.mouse_filter = Control.MOUSE_FILTER_IGNORE; bb.add_child(vv)
			vv.add_child(Stile.foto("res://mini/%s_%s.webp" % [x.naz, ICO[t]], 52, 52)); var ll := Stile.para(Dati.MISS[t].n, 90, 12, Stile.INK, Stile.grasso); ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; ll.size_flags_vertical = Control.SIZE_EXPAND_FILL; ll.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; vv.add_child(ll)
		if scelto < b.size(): c.add_child(Stile.tasto("Tieni la missione di prima", func(): cambia = false; monta(), false, 14, 40))
		else: c.add_child(Stile.para("Scegli una missione: razzo ed equipaggio vengono proposti, poi li cambi come vuoi.", 400, 17))
	_resto(x, h, v, b, fin)
var cambia := false
func _resto(x: Dictionary, h: Container, _v: Container, b: Array, fin: bool) -> void:
	# --- controllo
	var dx := Stile.pan(Stile.NERO, Stile.SMALTO_S, 4, 14, 12); dx.custom_minimum_size.x = 316; h.add_child(dx); var d := Stile.v(5); dx.add_child(d)
	if scelto < b.size(): _controllo(d, x, b[scelto])
	else: d.add_child(Stile.para("Nessuna missione", 260, 17, Stile.AMBRA, Stile.titoli))
	# --- piede
	var p := Stile.pan(Stile.SMALTO, Stile.SMALTO_S, 4, 16, 10); add_child(p); var r := Stile.h(12); p.add_child(r); _passi(r, x)
	var err := m.controlla_piano(i, b, gg.dich) if fin else ""
	var a := Stile.para(err if err != "" else ("Il piano è in regola." if fin else "Qui provi le missioni prima di comprare. Si confermano alla fine, dopo la ricerca."), 260, 16, Color("8c2d18") if err != "" else Stile.INK, Stile.grasso if err != "" else null); a.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(a)
	if fin:
		if not x.ordine.is_empty(): r.add_child(Stile.tasto("Ordine del governo", func(): gg.ordine(i)))
		var ok := Stile.rosso(Stile.tasto("Conferma il piano", func(): gg.conferma_piano(i), false, 18, 54)); ok.disabled = err != ""; r.add_child(ok)
	else: r.add_child(Stile.rosso(Stile.tasto("Torna ai programmi", func(): _apri(false), false, 18, 54)))

func _metti(x: Dictionary) -> void:
	cambia = false
	if scelto < gg.bozza.size(): gg.bozza[scelto] = x
	else: gg.bozza.append(x); scelto = gg.bozza.size() - 1
	monta()

func _riga(c: Container, t: String) -> HBoxContainer:
	var r := Stile.h(5); c.add_child(r); var l := Stile.lab(t, 13, Stile.INK, Stile.grasso); l.custom_minimum_size.x = 82; r.add_child(l); return r

func _opzioni(c: Container, x: Dictionary, q: Dictionary) -> void:
	var r := _riga(c, "Razzo")
	for p in Dati.RAZZI: var b := Stile.tasto(Dati.PROG[p].s, func(): q.razzo = p; monta(), q.razzo == p, 14, 44); b.disabled = not m.ha(i, p); r.add_child(b)
	var ba := Stile.tasto("Ausiliari", func(): q.aus = not q.aus; monta(), q.aus, 14, 44); ba.disabled = not m.ha(i, "D"); r.add_child(ba)
	if q.tipo in Dati.UMANE:
		r = _riga(c, "Capsula")
		for p in Dati.CAPSULE:
			var b := Stile.tasto(Dati.PROG[p].s, func(): q.caps = p; q.kick = q.tipo in Dati.LUNARI and p in ["b", "f"]; _equipaggia(q); monta(), q.caps == p, 14, 44); b.disabled = not m.ha(i, p) or (p == "a" and q.tipo in Dati.LUNARI); r.add_child(b)
		if q.tipo == "all" and q.caps != "h":
			r = _riga(c, "Modulo")
			for p in Dati.MODULI: var b := Stile.tasto(Dati.PROG[p].s, func(): q.mod = p; monta(), q.mod == p, 14, 44); b.disabled = not m.ha(i, p); r.add_child(b)
		r = _riga(c, "Extra")
		if q.tipo != "sub" or q.caps in ["b", "c", "f"]: var k := Stile.tasto("Motore di spinta", func(): q.kick = not q.kick; monta(), q.kick, 14, 44); k.disabled = not m.ha(i, "F") or not q.caps in ["b", "c", "f"]; r.add_child(k)
		if q.tipo == "orb":
			var k := Stile.tasto("Attracco", func(): q.attr = not q.attr; q.sep = false; monta(), q.attr, 14, 44); k.disabled = not m.ha(i, "att"); r.add_child(k)
			if q.attr: r.add_child(Stile.tasto("Modulo a parte", func(): q.sep = not q.sep; monta(), q.sep, 14, 44))
			k = Stile.tasto("Passeggiata", func(): q.eva = not q.eva; monta(), q.eva, 14, 44); k.disabled = not m.ha(i, "eva") or not q.umana; r.add_child(k)
		r.add_child(Stile.tasto("Con equipaggio" if q.umana else "Senza equipaggio", func(): q.umana = not q.umana; q.eva = q.eva and q.umana; monta(), q.umana, 14, 44))
		if q.umana:
			r = _riga(c, "Equipaggio"); var g := HFlowContainer.new(); g.add_theme_constant_override("h_separation", 5); g.add_theme_constant_override("v_separation", 5); g.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(g)
			var l: Array = x.astro.duplicate(); l.sort_custom(func(a, b): return a.voli > b.voli)
			for a in l.slice(0, 12):
				var sp: String = a.get("spec", ""); var b := Stile.tasto("%s %d%s" % [a.nome, a.voli, "" if sp == "" else " " + {"pilota": "pil.", "tecnico": "tec.", "esploratore": "esp."}[sp]], func(): _persona(q, int(a.id)), a.id in q.eq, 13, 36); b.disabled = int(a.fermo) >= m.s.turno; g.add_child(b)
			if l.is_empty(): g.add_child(Stile.lab("Nessun astronauta nel programma.", 14))
	r = _riga(c, "Anticipo")
	r.add_child(Stile.tasto("Meno", func(): q.antic = maxi(0, q.antic - 1); monta(), false, 14, 44)); r.add_child(Stile.quadrante("%d" % q.antic, 18, Stile.AMBRA, 44)); r.add_child(Stile.tasto("Più", func(): q.antic = mini(m.max_anticipo(), q.antic + 1); monta(), false, 14, 44))
	r.add_child(Stile.para("Ogni mese costa 1 MB e 1 punto di sicurezza al decollo e nei passi, ma si parte prima.", 220, 13))
	if m.s.opz.reborn and m.s.gioc.size() > 1 and not q.tipo in ["all", "mod"]:
		r = _riga(c, "Alleato"); r.add_child(Stile.tasto("Nessuno", func(): q.erase("con"); monta(), not q.has("con"), 14, 44))
		for j in m.s.gioc.size(): if j != i: r.add_child(Stile.tasto(m.nome(j), func(): q.con = j; monta(), q.get("con", -1) == j, 14, 44))

func _persona(q: Dictionary, id: int) -> void:
	if id in q.eq: q.eq.erase(id)
	else:
		while q.eq.size() >= int(Dati.PROG[q.caps].posti): q.eq.pop_front()
		q.eq.append(id)
	monta()

func _controllo(d: Container, x: Dictionary, q: Dictionary) -> void:
	d.add_child(Stile.para(Dati.MISS[q.tipo].n, 264, 16, Stile.AMBRA, Stile.titoli)); d.add_child(Stile.para(Dati.MISS[q.tipo].d, 264, 13, Stile.GRIGIO))
	var pe := m.peso(q); var po := m.portata(q); d.add_child(Stile.lab("Peso %d su %d" % [pe, po], 15, Stile.VERDE if pe <= po else Color("f0694f"), Stile.grasso))
	var v := {"i": i, "m": q, "malus": 0, "fl": {}}; var sal := 0
	if q.tipo in Dati.TAPPE and not x.fatti.has("t_" + q.tipo):
		var n := Dati.TAPPE.find(q.tipo)
		var oltre := false
		for t in range(n + 1, 8): if x.fatti.has("t_" + Dati.TAPPE[t]): oltre = true
		if not oltre: for t in n: if not x.fatti.has("t_" + Dati.TAPPE[t]) and not Dati.TAPPE[t] in x.graziate: sal += 3
	v.malus = sal
	var g := Stile.griglia(4, 4); g.add_theme_constant_override("v_separation", 3); d.add_child(g)
	for s in Volo.passi(m, q):
		var f := Volo.soglia(m, v, s); var l := Stile.lab(CORTI.get(s, Dati.PASSI[s][0]), 12, Stile.CREMA); l.custom_minimum_size.x = 104; l.clip_text = true; g.add_child(l); g.add_child(Stile.lab("%d%%" % f, 13, Stile.sicurezza(f), Stile.grasso))
	if sal: d.add_child(Stile.para("Tappe saltate: %d punti in meno." % sal, 264, 13, Stile.AMBRA))
	var e: Array = IA.stima(m, i, _con_malus(q, sal)); d.add_child(Stile.molla())
	var r := Stile.h(8); d.add_child(r); r.add_child(Stile.lab("Riuscita stimata", 14, Stile.CREMA)); r.add_child(Stile.lab("%d%%" % int(e[0] * 100), 22, Stile.sicurezza(int(e[0] * 100)), Stile.titoli))
	if q.get("umana", false): d.add_child(Stile.lab("Rischio di perdere l'equipaggio %d%%" % int(e[1] * 100), 13, Stile.CREMA))
	var pr: Array = []
	for c in Volo.categorie(m, {"i": i, "m": q, "umana": q.tipo in Dati.UMANE and q.get("umana", true)}): var z := m.primato(i, c); if z > 0: pr.append("%s +%d" % [Dati.BONUS[c][0], z])
	if pr.size(): d.add_child(Stile.para("Se riesce: " + ", ".join(pr) + ".", 264, 13, Stile.VERDE))
	if q.tipo == "all": d.add_child(Stile.para("Se riesce, vinci la corsa.", 264, 14, Stile.VERDE, Stile.grasso))
	# hardware mancante, con l'acquisto diretto
	var uso := {}
	for b in gg.bozza: for p in m.pezzi(b): uso[p] = int(uso.get(p, 0)) + 1
	for p in m.pezzi(q):
		if m.scorta(i, p) >= int(uso.get(p, 0)): continue
		if x.passo == "acquisti": var b := Stile.tasto("Compra %s, %d MB" % [Dati.PROG[p].s.to_lower(), m.costo_uni(i, p) if m.ha(i, p) else Dati.PROG[p].ini], func(): gg.fai(i, "compra", {"id": p}), false, 13, 34); b.disabled = m.perche_no(i, p) != ""; d.add_child(b)
		else: d.add_child(Stile.para("Manca: %s" % Dati.PROG[p].n.to_lower(), 264, 13, Color("f0694f"), Stile.grasso))

func _con_malus(q: Dictionary, sal: int) -> Dictionary: var y := q.duplicate(); y.malus = sal; return y
