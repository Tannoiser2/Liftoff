extends Node
## Liftoff!: menu, preparazione, giro dell'anno, voli, riepilogo, rete.

const VOLI := [["tutti", "Tutte, anche quelle dei rivali"], ["mie", "Tutte le mie, dei rivali solo i momenti chiave"], ["chiave", "Solo i momenti chiave"], ["nessuno", "Nessuna scena"]]
const RITMI := [["calmo", "Calmo"], ["svelto", "Svelto"], ["mano", "Avanti a mano"]]
var m: Motore; var rete: Rete
var mondo: Node3D; var mappa: Mappa; var scena: Scena; var porto: Spazioporto
var strato: CanvasLayer; var radice: Control; var testa: Control; var corpo: Control; var sopra: Control; var avvisi: VBoxContainer
var mie: Array = []                 # nazioni comandate da questo schermo
var online := ""; var ospite := false; var codice := ""; var url := ""; var posti := {}
var prep := {"reborn": false, "naz": [["usa", "uomo", ""], ["urss", "ia", "audace"], ["europa", "chiuso", ""], ["asia", "chiuso", ""]], "opz": {"avanzate": true, "soccorsi": true, "rifiuto": true, "semestri": false, "attracco_vero": false}}
var scene_voli := "tutti"; var ritmo := "calmo"; var salta_volo := false; var coda_stati: Array = []; var respiro_ospite := 0.0; var muto := false; var mappa_volo := true
var bozza: Array = []; var dich := 0; var dadi_scelti := 1; var progetta := false; var piano_di := -1
var attesa_ia := 0.0; var firma := ""; var pausa := 0.0; var in_scena := false; var letto := 0; var dopo_scena := Callable()
var durata_scena := 0.0; var hud := {}; var passata := ""      # nazione a cui e' passato lo schermo (piu' umani sullo stesso tavolo)
var prm := {}

func _ready() -> void:
	mondo = Node3D.new(); add_child(mondo)
	rete = Rete.new(); add_child(rete); rete.evento.connect(_dalla_rete)
	strato = CanvasLayer.new(); add_child(strato); radice = Control.new(); radice.set_anchors_preset(Control.PRESET_FULL_RECT); radice.mouse_filter = Control.MOUSE_FILTER_IGNORE; strato.add_child(radice)
	corpo = _pieno(radice); testa = _pieno(radice); sopra = _pieno(radice)
	avvisi = Stile.v(6); avvisi.position = Vector2(14, 142); avvisi.mouse_filter = Control.MOUSE_FILTER_IGNORE; radice.add_child(avvisi)
	var o = JSON.parse_string(rete.carica("liftoff_opzioni")) if rete.carica("liftoff_opzioni") != "" else null
	if o is Dictionary: scene_voli = o.get("voli", "tutti"); ritmo = o.get("ritmo", "calmo"); mappa_volo = o.get("mappa", true); _muto(o.get("muto", false))
	prm = rete.parametri(); _mappa(); menu()
	if prm.has("scena"): for f in FILM: if f[1] + "_" + f[2] == prm.scena: proietta(f)
	if prm.has("s") and rete.c_e(): _entra(str(prm.s).to_upper())

func _pieno(p: Control) -> Control:
	var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(c); return c
func _vuota(c: Control) -> void:
	for k in c.get_children(): c.remove_child(k); k.queue_free()
func _salva_opz() -> void: rete.salva("liftoff_opzioni", JSON.stringify({"voli": scene_voli, "ritmo": ritmo, "mappa": mappa_volo, "muto": muto}))
func _muto(si: bool) -> void: muto = si; AudioServer.set_bus_mute(0, si)

func _mappa() -> void:
	if scena: scena.queue_free(); scena = null
	if porto: porto.queue_free(); porto = null
	in_scena = false
	if mappa == null: mappa = Mappa.new(); mondo.add_child(mappa)
	mappa.aggiorna_mappa(m)

func _centro(c: Control = null) -> Control:
	var q := CenterContainer.new(); q.set_anchors_preset(Control.PRESET_FULL_RECT); q.mouse_filter = Control.MOUSE_FILTER_IGNORE; (c if c else corpo).add_child(q); return q

func avviso(t: String, buono := true) -> void:
	if avvisi.get_child_count() > 3: var v := avvisi.get_child(0); avvisi.remove_child(v); v.queue_free()
	var p := Stile.pan(Color(Stile.NERO, 0.92), Stile.AMBRA if buono else Stile.ROSSO, 2, 16, 8); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; p.add_child(Stile.lab(t, 16, Stile.CREMA)); avvisi.add_child(p)
	var tw := p.create_tween(); tw.tween_interval(3.4); tw.tween_property(p, "modulate:a", 0.0, 0.5); tw.tween_callback(p.queue_free)

func finestra(titolo: String, largo := 620) -> VBoxContainer:
	_vuota(sopra); var v := ColorRect.new(); v.color = Color(0, 0, 0, 0.6); v.set_anchors_preset(Control.PRESET_FULL_RECT); sopra.add_child(v)
	var p := Stile.pan(Stile.SMALTO, Stile.SMALTO_S, 5, 24, 20); _centro(sopra).add_child(p); var b := Stile.v(12); b.custom_minimum_size.x = largo; p.add_child(b)
	if titolo != "": var t := Stile.quadrante(titolo, 20); b.add_child(t)
	return b
func chiudi_finestra() -> void: _vuota(sopra)

# ------------------------------------------------------------------ menu e preparazione
func menu() -> void:
	coda_stati = []; salta_volo = false; m = null; online = ""; mie = []; _vuota(corpo); _vuota(testa); _vuota(sopra); _mappa(); firma = ""
	var v := Stile.v(14); v.set_anchors_preset(Control.PRESET_LEFT_WIDE); v.offset_left = 56; v.offset_top = 40; v.offset_bottom = -40; v.alignment = BoxContainer.ALIGNMENT_CENTER; corpo.add_child(v)
	var t := Stile.lab("LIFTOFF!", 84, Stile.CREMA, Stile.titoli); t.add_theme_constant_override("outline_size", 14); t.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6)); v.add_child(t)
	v.add_child(Stile.lab("La corsa alla Luna, dal 1956 al 1975", 22, Stile.AMBRA))
	var q := Stile.v(10); q.custom_minimum_size.x = 380; q.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; v.add_child(q)
	if rete.carica("liftoff_partita") != "": q.add_child(Stile.tasto("Riprendi la partita", riprendi, true, 20, 58))
	q.add_child(Stile.rosso(Stile.tasto("Nuova partita", preparazione, false, 20, 58)))
	var e := Stile.tasto("Entra in una stanza online", entra_stanza, false, 18, 52); e.disabled = not rete.c_e(); q.add_child(e)
	q.add_child(Stile.tasto("Come si gioca", regole, false, 18, 52)); q.add_child(Stile.tasto("Sala proiezioni", proiezioni, false, 18, 52)); q.add_child(Stile.tasto("Opzioni", opzioni, false, 18, 52))
	v.add_child(Stile.lab("Da Liftoff! di Fritz Bronner, Task Force Games 1989. Versione digitale privata.", 14, Stile.GRIGIO))

func preparazione() -> void:
	_vuota(corpo); _vuota(testa)
	var p := Stile.pan(); _centro().add_child(p); var v := Stile.v(12); v.custom_minimum_size.x = 1080; p.add_child(v); v.add_child(Stile.quadrante("Nuova partita", 22))
	var h := Stile.h(12); v.add_child(h)
	for q in [[false, "Classica", "Il regolamento del 1989: venti passi, tabelle spietate, dadi da 1 a 6. Dal 1956. Partite lunghe."], [true, "Reborn", "Ogni guasto è una crisi da decidere, la ricerca è più regolare, i disastri insegnano, gli astronauti hanno un mestiere. Dal 1957. Circa dieci anni di gara."]]:
		var b := Stile.tasto("", func(): prep.reborn = q[0]; preparazione(), prep.reborn == q[0], 18, 108); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.size_flags_stretch_ratio = 1; h.add_child(b)
		var vv := Stile.v(4); vv.set_anchors_preset(Control.PRESET_FULL_RECT); vv.offset_left = 16; vv.offset_right = -16; vv.alignment = BoxContainer.ALIGNMENT_CENTER; vv.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(vv); vv.add_child(Stile.lab(q[1], 20, Stile.INK, Stile.titoli)); vv.add_child(Stile.para(q[2], 460, 15))
	var g := Stile.h(12); v.add_child(g)
	for k in 4:
		var d: Array = prep.naz[k]; var c := Stile.pan(Stile.naz(d[0]).lerp(Stile.SMALTO_S, 0.25) if d[1] != "chiuso" else Stile.SMALTO_S, Stile.NERO, 2, 12, 10); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; g.add_child(c); var w := Stile.v(7); c.add_child(w)
		var r := Stile.h(8); w.add_child(r); r.add_child(Stile.foto("res://mini/%s_B.webp" % d[0], 70, 84)); var nl := Stile.para(Dati.NAZ[d[0]].nome, 130, 17, Stile.CREMA, Stile.titoli); nl.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(nl)
		for z in [["uomo", "Giocatore"], ["ia", "Computer"], ["chiuso", "Non gareggia"]]:
			w.add_child(Stile.tasto(z[1], func():
				d[1] = z[0]
				if z[0] == "ia" and d[2] == "": d[2] = IA.STRADE.keys()[k]
				preparazione(), d[1] == z[0], 15, 40))
		if d[1] == "ia":
			w.add_child(Stile.tasto("Direttore: %s" % IA.STRADE[d[2]].n, func(): var ks: Array = IA.STRADE.keys(); d[2] = ks[(ks.find(d[2]) + 1) % 4]; preparazione(), false, 14, 40)); w.add_child(Stile.para(IA.STRADE[d[2]].d, 200, 13, Stile.CREMA))
	var o := HFlowContainer.new(); o.add_theme_constant_override("h_separation", 8); o.add_theme_constant_override("v_separation", 8); v.add_child(o)
	for z in [["avanzate", "Tabelle dei guasti avanzate"], ["soccorsi", "Soccorsi"], ["rifiuto", "Ordini del governo rifiutabili"], ["semestri", "Turni di sei mesi"], ["attracco_vero", "Modulo a un posto con attracco a parte"]]:
		o.add_child(Stile.tasto(z[1] + (": sì" if prep.opz[z[0]] else ": no"), func(): prep.opz[z[0]] = not prep.opz[z[0]]; preparazione(), prep.opz[z[0]], 14, 40))
	var f := Stile.h(10); v.add_child(f); f.add_child(Stile.tasto("Indietro", menu)); f.add_child(Stile.molla())
	var on := Stile.tasto("Apri una stanza online", func(): _apri_stanza()); on.disabled = not rete.c_e(); f.add_child(on); f.add_child(Stile.rosso(Stile.tasto("Comincia", func(): comincia(), false, 20, 54)))

# ------------------------------------------------------------------ sala proiezioni: ogni scena a richiesta
## nome, passo, esito ("navetta" = con la navetta), motivo del guasto (vedi Guasti)
const FILM := [["Decollo", "decollo", "ok"], ["Perdita in rampa", "decollo", "annullato", "l:perdita"], ["Incendio in rampa", "decollo", "incendio"], ["Esplosione tardiva", "decollo", "esplosione", "l:tardivo"], ["Capsula espulsa", "decollo", "espulsione"],
	["Scoppio in volo", "decollo", "salita"], ["Razzo impazzito", "decollo", "salita", "l:devia"], ["Navetta che plana", "decollo", "navetta", "l:plana"], ["Accensione orbitale", "orbita", "ok"], ["Motore che tossisce", "orbita", "problema", "s:tosse"],
	["Fuori controllo", "orbita", "bloccato", "s:avvita"], ["Vita a bordo", "attivita", "ok", "c:vita"], ["Strumenti impazziti", "attivita", "problema", "c:strumenti"], ["Al buio", "attivita", "bloccato", "c:buio"], ["Fuoco a bordo", "viaggio", "perso", "c:incendio"],
	["Filtro improvvisato", "viaggio", "problema", "c:filtro"], ["Razzetti impazziti", "attivita", "problema", "s:razzetti"], ["Attracco", "attracco", "ok"], ["Attracco violento", "attracco", "annullato", "s:manca_duro"], ["Passeggiata spaziale", "eva", "ok"],
	["Salvato dal compagno", "eva", "problema", "t:compagno"], ["Astronauta perduto", "eva", "perso_uno", "t:fuori"], ["Rotta per la Luna", "rotta", "ok"], ["Serbatoio esploso", "viaggio", "bloccato", "s:serbatoio"], ["Frenata lunare", "orbluna", "ok"],
	["Discesa", "discesa", "ok"], ["Allunaggio", "allunaggio", "ok"], ["Radura fra i massi", "allunaggio", "problema", "m:radura"], ["Zampa spezzata", "allunaggio", "problema", "m:zampa"], ["Ribaltato", "allunaggio", "schianto", "m:ribalta"],
	["Passeggiata lunare", "passeggiata", "ok"], ["Tuta bucata", "passeggiata", "perso_uno", "t:senza_aria"], ["Ripartenza", "decluna", "ok"], ["Bloccati sulla Luna", "decluna", "bloccato", "m:bloccati"], ["Verso Marte", "orbpian", "ok"],
	["Rientro", "rientro", "ok"], ["Rientro dalla cabina", "rientro", "ok", "c:rientro"], ["Scudo a pezzi", "rientro", "problema", "r:scudo_lento"], ["Scudo ceduto", "rientro", "brucia"], ["Ritorno a terra", "recupero", "ok"],
	["Mare grosso", "recupero", "problema", "r:mosso"], ["Portello bloccato", "recupero", "problema", "r:ossidrica"], ["Capsula che affonda", "recupero", "affonda", "r:affonda"], ["Dispersi nella nebbia", "recupero", "perso", "r:disperso"], ["Navetta in pista", "recupero", "navetta"],
	["Navetta senza carrello", "recupero", "navetta", "r:pancia"], ["Navetta in fiamme", "recupero", "navetta", "r:rogo"], ["Camion in pista", "recupero", "navetta", "r:mezzi"]]
var film_naz := 0; var film_caso := -1
func proiezioni() -> void:
	var b := finestra("Sala proiezioni", 1010); var r := Stile.h(8); b.add_child(r)
	for k in 4: var t := Stile.tasto(Dati.NAZ[Dati.ORD_NAZ[k]].nome, func(): film_naz = k; proiezioni(), film_naz == k); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(t)
	var g := Stile.griglia(5, 7); b.add_child(g)
	for f in FILM: var t := Stile.tasto(f[0], func(): proietta(f), false, 14, 42); t.custom_minimum_size.x = 196; g.add_child(t)
	b.add_child(Stile.rosso(Stile.tasto("Chiudi", func(): chiudi_finestra(); menu())))
func _via_sfondi() -> void:
	if mappa: mappa.queue_free(); mappa = null
	if porto: porto.queue_free(); porto = null
func proietta(f: Array) -> void:
	chiudi_finestra(); _vuota(corpo); _vuota(testa); var nav: bool = f[2] == "navetta"
	var u := {"passo": f[1], "scena": "ok" if nav else f[2], "ok": f[2] in ["ok", "navetta"], "grav": 0 if f[2] in ["ok", "navetta"] else (1 if f[2] == "problema" else 3)}
	if f.size() > 3: u.motivo = f[3]; u.ok = u.ok or f[2] == "problema"; var gr: Array = Guasti.LISTA.filter(func(z): return z[2] == f[3]); u.voce_a = gr[0][3] if gr.size() else ""; u.voce_b = gr[0][4] if gr.size() else ""
	film_caso += 1
	var x := {"tipo": "marte" if f[1] == "orbpian" else ("all" if f[1] in ["orbluna", "discesa", "allunaggio", "passeggiata", "decluna", "rotta", "viaggio", "attracco"] else "orb"), "razzo": "C", "mod": "d", "umana": true, "caps": "f" if nav else "c"}
	if f[1] == "orbpian": x.erase("caps")
	_via_sfondi()
	if scena: scena.queue_free()
	scena = Scena.per(u, x, Dati.ORD_NAZ[film_naz], {"lem": 2, "eq": 3, "caso": film_caso}); mondo.add_child(scena); var s := scena
	var vb := Stile.h(0, BoxContainer.ALIGNMENT_CENTER); vb.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); vb.offset_top = -40; vb.offset_bottom = -40; vb.grow_vertical = Control.GROW_DIRECTION_BEGIN; vb.mouse_filter = Control.MOUSE_FILTER_IGNORE; corpo.add_child(vb); var vp := Stile.pan(Color(Stile.NERO, 0.82), Color.TRANSPARENT, 0, 22, 10); vp.visible = false; vp.mouse_filter = Control.MOUSE_FILTER_IGNORE; vb.add_child(vp); var l := Stile.lab("", 21, Stile.CREMA); vp.add_child(l)
	s.voce.connect(func(t): if is_instance_valid(l): l.text = t; vp.visible = t != "")
	var h := Stile.h(8); h.position = Vector2(16, 14); corpo.add_child(h); h.add_child(Stile.quadrante(f[0], 18)); h.add_child(Stile.tasto("Ancora, in un altro modo", func(): proietta(f))); h.add_child(Stile.rosso(Stile.tasto("Altre scene", proiezioni)))

func comincia() -> void:
	var gg: Array = []; mie = []
	for d in prep.naz:
		if d[1] == "chiuso": continue
		var n: String = Dati.NAZ[d[0]].nome
		if d[1] == "uomo" and not posti.has(Dati.ORD_NAZ.find(d[0])): mie.append(gg.size())
		gg.append({"nome": n, "naz": d[0], "tipo": d[1], "car": d[2]})
	if gg.is_empty(): avviso("Serve almeno una nazione in gara.", false); return
	m = Motore.new(); var o: Dictionary = prep.opz.duplicate(); o.reborn = prep.reborn; m.nuova(gg, o, int(prm.get("seme", "0")))
	_comincia_vista()

func _comincia_vista() -> void:
	bozza = []; dich = 0; piano_di = -1; firma = _firma(); letto = m.s.diario.size(); passata = ""; pubblica(); mostra()

func riprendi() -> void:
	var j = JSON.parse_string(rete.carica("liftoff_partita"))
	if not j is Dictionary: avviso("Nessuna partita salvata.", false); return
	m = Motore.new(); m.carica(j); mie = []
	for i in m.s.gioc.size(): if m.g(i).tipo == "uomo": mie.append(i)
	_comincia_vista()

func opzioni() -> void:
	var b := finestra("Opzioni", 560); b.add_child(Stile.lab("Scene dei voli", 16, Stile.INK, Stile.grasso))
	for z in VOLI: b.add_child(Stile.tasto(z[1], func(): scene_voli = z[0]; _salva_opz(); opzioni(), scene_voli == z[0]))
	b.add_child(Stile.para("I momenti chiave: guasti seri, disastri, allunaggi. Il resto si legge.", 500, 14))
	b.add_child(Stile.lab("Ritmo dei rivali e pause fra le scene", 16, Stile.INK, Stile.grasso)); var rr := Stile.h(8); b.add_child(rr)
	for z in RITMI: var tr := Stile.tasto(z[1], func(): ritmo = z[0]; _salva_opz(); opzioni(), ritmo == z[0]); tr.size_flags_horizontal = Control.SIZE_EXPAND_FILL; rr.add_child(tr)
	b.add_child(Stile.tasto("Volo sulla mappa prima delle scene: " + ("sì" if mappa_volo else "no"), func(): mappa_volo = not mappa_volo; _salva_opz(); opzioni(), mappa_volo)); b.add_child(Stile.tasto("Suono spento" if muto else "Suono acceso", func(): _muto(not muto); _salva_opz(); opzioni(), not muto)); b.add_child(Stile.tasto("Schermo intero", rete.schermo_intero))
	if m and rete.c_e() and online != "ospite": b.add_child(Stile.tasto("Mostra il codice della stanza" if online == "host" else "Invita altri online", func(): chiudi_finestra(); _mostra_stanza() if online == "host" else _invita()))
	if m: b.add_child(Stile.tasto("Torna al menu principale", func(): chiudi_finestra(); rete.esci(); posti = {}; menu()))
	b.add_child(Stile.rosso(Stile.tasto("Chiudi", chiudi_finestra)))

var pag := 0
func regole() -> void:
	var p: Array = Testi.REGOLE; pag = clampi(pag, 0, p.size() - 1); var b := finestra(p[pag][0], 860)
	for r in p[pag][1]: b.add_child(Stile.para(r, 820, 16))
	var h := Stile.h(8); b.add_child(h); var a := Stile.tasto("Precedente", func(): pag -= 1; regole()); a.disabled = pag == 0; h.add_child(a); h.add_child(Stile.lab("%d di %d" % [pag + 1, p.size()], 15)); var s := Stile.tasto("Successiva", func(): pag += 1; regole(), true); s.disabled = pag == p.size() - 1; h.add_child(s); h.add_child(Stile.molla()); h.add_child(Stile.rosso(Stile.tasto("Chiudi", chiudi_finestra)))

# ------------------------------------------------------------------ rete
func _apri_stanza() -> void:
	online = "host"; posti = {}; codice = ""; var mio := -1
	for k in 4: if prep.naz[k][1] == "uomo" and mio < 0: mio = k
	rete.apri([mio] if mio >= 0 else []); _sala()
## stanza aperta a partita gia' cominciata (o ripresa)
func _invita() -> void:
	online = "host"; posti = {}; rete.apri([Dati.ORD_NAZ.find(m.g(mie[0]).naz)] if mie.size() else []); avviso("Apro la stanza...")
func _mostra_stanza() -> void:
	var b := finestra("Stanza %s" % codice, 520); var h := Stile.h(0, BoxContainer.ALIGNMENT_CENTER); b.add_child(h); var q := rete.qr(url); if q != "": h.add_child(_qr(q))
	b.add_child(Stile.para("Chi entra prende il comando della nazione che sceglie, anche di una del computer.", 480, 16)); b.add_child(Stile.rosso(Stile.tasto("Chiudi", chiudi_finestra)))
func _sala() -> void:
	_vuota(corpo); var p := Stile.pan(); _centro().add_child(p); var v := Stile.v(12); v.custom_minimum_size.x = 760; p.add_child(v); v.add_child(Stile.quadrante("Stanza %s" % codice if codice != "" else "Apro la stanza...", 30))
	var h := Stile.h(20); v.add_child(h)
	if url != "": var q := rete.qr(url); if q != "": h.add_child(_qr(q))
	var d := Stile.v(8); d.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(d); d.add_child(Stile.para("Gli altri aprono il gioco sul loro tablet o computer, toccano «Entra in una stanza online» e scrivono il codice, oppure inquadrano il QR. Ognuno sceglie la sua nazione.", 420, 16))
	for k in 4:
		var n: Array = prep.naz[k]
		if n[1] == "chiuso": continue
		var r := Stile.h(8); d.add_child(r); var s := Panel.new(); s.custom_minimum_size = Vector2(18, 18); s.size_flags_vertical = Control.SIZE_SHRINK_CENTER; s.add_theme_stylebox_override("panel", Stile.box(Stile.naz(n[0]), 3, Stile.NERO, 1)); r.add_child(s)
		r.add_child(Stile.lab("%s: %s" % [Dati.NAZ[n[0]].nome, "computer" if n[1] == "ia" else ("collegato" if posti.has(k) else "questo schermo")], 17))
	var f := Stile.h(10); v.add_child(f); f.add_child(Stile.tasto("Annulla", func(): rete.esci(); posti = {}; menu())); f.add_child(Stile.molla()); var c := Stile.rosso(Stile.tasto("Comincia", comincia, false, 20, 54)); c.disabled = codice == ""; f.add_child(c)

func _qr(s: String) -> TextureRect:
	var n := int(sqrt(s.length())); var im := Image.create(n + 4, n + 4, false, Image.FORMAT_RGB8); im.fill(Color.WHITE)
	for k in s.length(): if s[k] == "1": im.set_pixel(k % n + 2, k / n + 2, Color.BLACK)
	var t := TextureRect.new(); t.texture = ImageTexture.create_from_image(im); t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.custom_minimum_size = Vector2(240, 240); return t

var lettere := ""
func entra_stanza() -> void:
	var b := finestra("Codice della stanza", 640); b.add_child(Stile.quadrante(lettere if lettere != "" else "....", 34)); var g := Stile.griglia(8, 6); b.add_child(g)
	for c in "ABCDEFGHJKLMNPQRSTUVWXYZ": var t := Stile.tasto(c, func(): lettere = (lettere + c).left(4); entra_stanza(), false, 20, 52); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; g.add_child(t)
	var h := Stile.h(8); b.add_child(h); h.add_child(Stile.tasto("Annulla", func(): lettere = ""; chiudi_finestra())); h.add_child(Stile.tasto("Cancella", func(): lettere = lettere.left(-1); entra_stanza())); h.add_child(Stile.molla()); var e := Stile.rosso(Stile.tasto("Entra", func(): _entra(lettere))); e.disabled = lettere.length() < 4; h.add_child(e)
func _entra(c: String) -> void:
	online = "ospite"; codice = c; lettere = ""; rete.entra(c); var b := finestra("Stanza %s" % c, 520); b.add_child(Stile.para("Collegamento in corso...", 480, 17)); b.add_child(Stile.tasto("Annulla", func(): rete.esci(); menu()))
func _scegli_posto(occ: Dictionary, nazioni: Array) -> void:
	var b := finestra("Scegli la tua nazione", 560)
	for k in 4:
		if not nazioni.has(k): continue
		var t := Stile.tasto(Dati.NAZ[Dati.ORD_NAZ[k]].nome + (" (occupata)" if occ.has(str(k)) else ""), func(): rete.entra(codice, k); _attendi(), false, 18, 52); t.disabled = occ.has(str(k)); b.add_child(t)
	b.add_child(Stile.tasto("Guarda soltanto", func(): rete.entra(codice, 99); _attendi())); b.add_child(Stile.tasto("Annulla", func(): rete.esci(); menu()))
func _attendi() -> void: var b := finestra("Stanza %s" % codice, 520); b.add_child(Stile.para("Sei dentro. La partita comincia quando chi ha aperto la stanza preme «Comincia».", 480, 17)); b.add_child(Stile.tasto("Esci", func(): rete.esci(); menu()))

func _dalla_rete(e: Dictionary) -> void:
	match str(e.e):
		"stanza":
			codice = e.codice; url = e.url
			if m == null: _sala()
			else: pubblica(); _mostra_stanza()
		"posto":
			var k := int(e.i); posti[k] = true
			if m == null: prep.naz[k][1] = "uomo"; _sala()
			else:
				var i := _da_posto(k)
				if i >= 0: m.g(i).tipo = "uomo"; avviso("%s: è arrivato un direttore." % m.nome(i))
				pubblica(); _ricalcola_mie()
		"via":
			posti.erase(int(e.i))
			if m == null: _sala()
			else: _ricalcola_mie(); avviso("Una nazione si è scollegata: la comanda questo schermo.", false)
		"azione":
			if online != "host" or m == null: return
			var i := _da_posto(int(e.s)); var d = JSON.parse_string(str(e.v))
			if i < 0 or (e.k == "spia" and false): return
			var t := m.di_turno()
			if t == i or t < 0: _esegui(i, str(e.k), Motore.interi(d if d is Dictionary else {}))
		"posti": _scegli_posto(e.occupati, e.nazioni.map(func(x): return int(x)))
		"stato":
			var j = JSON.parse_string(str(e.j))
			if j is Dictionary and j.has("gioc"): _ricevi(j, int(e.get("posto", -1)))
		"errore": avviso("Rete: " + str(e.msg), false)

func _da_posto(k: int) -> int:
	for i in m.s.gioc.size(): if k < 4 and k >= 0 and m.g(i).naz == Dati.ORD_NAZ[k]: return i
	return -1
func _ricalcola_mie() -> void:
	mie = []
	for i in m.s.gioc.size(): if m.g(i).tipo == "uomo" and not posti.has(Dati.ORD_NAZ.find(m.g(i).naz)): mie.append(i)
	if not in_scena: mostra()
func _ricevi(j: Dictionary, posto: int) -> void:
	if m == null: m = Motore.new(); chiudi_finestra(); letto = j.diario.size()
	coda_stati.append([Motore.interi(j), posto])
func _prossimo_stato() -> void:
	var q: Array = coda_stati.pop_front(); m.s = q[0]; var i := _da_posto(int(q[1])); mie = [i] if i >= 0 else []; _dopo()
func pubblica() -> void:
	if online == "host": rete.stato(m.s)

# ------------------------------------------------------------------ il giro del gioco
func fai(i: int, cmd: String, d: Dictionary) -> void:
	if online == "ospite": rete.manda(Dati.ORD_NAZ.find(m.g(i).naz), cmd, d); return
	_esegui(i, cmd, d)

func _esegui(i: int, cmd: String, d: Dictionary) -> void:
	var e := m.azione(i, cmd, d)
	if e != "": if i in mie: avviso(e, false); return
	if m.g(i).tipo == "uomo" or cmd == "fine_volo" or m.s.fase == "riepilogo": salva()
	pubblica(); _dopo()

func salva() -> void:
	if online != "ospite": rete.salva("liftoff_partita", "" if m.s.fase == "fine" else JSON.stringify(m.s))

func _firma() -> String:
	if m == null or m.s.volo.is_empty() or m.s.volo.ult.is_empty(): return ""
	var v: Dictionary = m.s.volo; return "%d|%d|%d|%s|%d|%s" % [m.s.turno, v.i, v.k, v.ult.passo, v.ult.righe.size(), v.ult.scena]

func _dopo() -> void:
	var f := _firma(); attesa_ia = 0.0
	if f != "" and f != firma:
		firma = f; _volo_visto(m.s.volo); return
	firma = f
	if not in_scena: mostra()

func io(i: int) -> bool: return i in mie

func mostra() -> void:
	if m == null: return
	_novita(); _vuota(corpo); hud = {}
	if m.s.fase == "fine": _testata(); _fine(); return
	_testata()
	match str(m.s.fase):
		"evento": _mappa_su(); _evento()
		"piano": _piano()
		"lanci": _lanci()
		"riepilogo": _mappa_su(); _riepilogo()

func _mappa_su() -> void:
	if scena or porto or mappa == null: _mappa()
	else: mappa.aggiorna_mappa(m)

## lo spazioporto di chi sta facendo il piano
func _porto_su(i: int) -> void:
	if scena: scena.queue_free(); scena = null
	if mappa: mappa.queue_free(); mappa = null
	in_scena = false
	if porto and porto.naz != m.g(i).naz: porto.queue_free(); porto = null
	if porto == null: porto = Spazioporto.new(); porto.naz = m.g(i).naz; porto.caso = int(m.s.turno); mondo.add_child(porto); porto.aggiorna(m, i, bozza); zona_p = ""; porto.vai("", 0.0)
	else: porto.aggiorna(m, i, bozza, porto.missione_k)
var zona_p := ""

func _novita() -> void:
	# le righe del diario che parlano di budget e primati compaiono come avvisi
	var d: Array = m.s.diario; letto = mini(letto, d.size())
	for k in range(letto, d.size()):
		var t: String = d[k].t
		if m.s.fase in ["lanci", "riepilogo"] and ("budget" in t or "LUNA" in t or "lutto" in t): avviso(t, not "budget -" in t and not "lutto" in t)
	letto = d.size()

func _testata() -> void:
	_vuota(testa); var p := Stile.pan(Stile.SMALTO, Stile.SMALTO_S, 4, 12, 7); p.set_anchors_preset(Control.PRESET_TOP_WIDE); p.offset_left = 12; p.offset_right = -12; p.offset_top = 10; testa.add_child(p); var h := Stile.h(8); p.add_child(h)
	h.add_child(Stile.quadrante(m.data_testo() if not m.s.opz.semestri else "%d %s" % [m.s.anno, ["I", "II"][m.s.sem]], 24))
	var t := m.di_turno()
	for i in m.s.gioc.size():
		var g := m.g(i); var c := Stile.pan(Stile.naz(g.naz).darkened(0.12), Stile.AMBRA if i == t else Stile.NERO, 3 if i == t else 2, 10, 3, 3); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(c); var v := Stile.v(0); c.add_child(v)
		v.add_child(Stile.lab(g.nome + ("" if io(i) else ("" if g.tipo == "uomo" else ", computer")), 14, Color("fff4e0"), Stile.grasso)); v.add_child(Stile.lab("Budget %d   Cassa %d MB" % [g.budget, g.cassa], 13, Color("fff4e0")))
	h.add_child(Stile.tasto("Primati", primati, false, 14)); h.add_child(Stile.tasto("Diario", diario, false, 14)); h.add_child(Stile.tasto("Regole", regole, false, 14)); h.add_child(Stile.tasto("Opzioni", opzioni, false, 14))

func _area(top := 88) -> Control:
	var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.offset_left = 12; c.offset_right = -12; c.offset_top = top; c.offset_bottom = -12; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; corpo.add_child(c); return c

# --- passaggio dello schermo fra piu' giocatori dello stesso tavolo
func _attendi_turno(t: String) -> void:
	var p := Stile.pan(Color(Stile.NERO, 0.85), Stile.SMALTO_S, 3, 26, 16); var c := _centro(_area()); p.size_flags_vertical = Control.SIZE_SHRINK_END; c.add_child(p); p.add_child(Stile.lab(t, 20, Stile.CREMA))

# ------------------------------------------------------------------ evento
func _evento() -> void:
	var c: Dictionary = m.s.carta; var i: int = c.i; var mio := io(i); var a := _area(); var h := Stile.h(22, BoxContainer.ALIGNMENT_CENTER); h.set_anchors_preset(Control.PRESET_FULL_RECT); a.add_child(h)
	var alto := minf(radice.size.y - 150, 720.0); var b := TextureButton.new(); b.texture_normal = load("res://carte/%02d.jpg" % int(c.id)); b.ignore_texture_size = true; b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED; b.custom_minimum_size = Vector2(alto * 567.0 / 792.0, alto); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(b)
	b.modulate.a = 0.0; b.create_tween().tween_property(b, "modulate:a", 1.0, 0.25)
	var p := Stile.pan(); p.custom_minimum_size.x = 470; p.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(p); var v := Stile.v(10); p.add_child(v)
	v.add_child(Stile.quadrante("Evento: " + m.nome(i), 17))
	if c.fatta:
		for r in c.esito: v.add_child(Stile.para(r, 430, 17))
		if c.dadi.size(): var d := Stile.h(6); v.add_child(d); for k in c.dadi: d.add_child(Stile.Dado.new(int(k), 34) if int(k) <= 6 and not int(c.id) in [36, 37, 38, 39] else Stile.quadrante(str(k), 18))
		if mio: b.pressed.connect(func(): fai(i, "avanti", {})); v.add_child(Stile.rosso(Stile.tasto("Avanti", func(): fai(i, "avanti", {}), false, 19, 54)))
	elif not mio: v.add_child(Stile.para("Sta leggendo la carta...", 430, 17))
	elif c.scelte.size() == 0: v.add_child(Stile.para("Tocca la carta per applicarla.", 430, 17)); b.pressed.connect(func(): fai(i, "carta", {"k": 0}))
	else:
		v.add_child(Stile.para("Scegli:", 430, 16, Stile.INK, Stile.grasso)); var g := Stile.griglia(1 if c.scelte.size() < 8 else 2, 7); v.add_child(g)
		for k in c.scelte.size(): var t := Stile.tasto(c.scelte[k].t, func(): fai(i, "carta", {"k": k}), false, 15 if c.scelte.size() < 8 else 12, 44); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.custom_minimum_size.x = 430 if g.columns == 1 else 211; g.add_child(t)
	if not mio and online != "ospite" and m.g(i).tipo == "ia": v.add_child(Stile.tasto("Avanti", func(): attesa_ia = 1e10, false, 17, 48))
	# la fila dei giocatori che devono ancora pescare
	v.add_child(Stile.lab("Carta %d di %d" % [m.s.idx + 1, m.s.ordine.size()], 13))

# ------------------------------------------------------------------ piano
func _piano() -> void:
	var i := m.di_turno()
	if not io(i):
		if mie.size() and m.g(i).tipo == "uomo": bozza = []; _porto_su(mie[0])
		else: _mappa_su()
		_attendi_turno("%s: piano in preparazione..." % m.nome(i)); return
	if piano_di != i * 1000 + m.s.turno:
		piano_di = i * 1000 + m.s.turno; bozza = []; progetta = false; dich = mini(1, m.g(i).rampe.size())
		if mie.size() > 1: var b := finestra("Tocca a %s" % m.nome(i), 520); b.add_child(Stile.para("Passa lo schermo: gli altri non guardino il piano.", 480, 17)); b.add_child(Stile.rosso(Stile.tasto("Sono pronto", chiudi_finestra, false, 18, 54)))
	_porto_su(i)
	var p := Piano.new(self, i); p.set_anchors_preset(Control.PRESET_FULL_RECT); _area(84).add_child(p); p.monta()

func conferma_piano(i: int) -> void:
	var b: Array = bozza.duplicate(true)
	for x in b: for k in x.keys(): if x[k] is bool and not x[k] and not k in ["umana"]: x.erase(k)
	fai(i, "piano", {"missioni": b, "dich": dich})

func ordine(i: int) -> void:
	var o: Dictionary = m.g(i).ordine; var b := finestra("Ordine del governo", 600); b.add_child(Stile.para("Vale " + o.testo.trim_suffix(".") + ".", 560, 18)); b.add_child(Stile.para("Se disobbedisci il budget cala subito del 20%. Se obbedisci e il volo fallisce, il governo lo dimezza.", 560, 16))
	var h := Stile.h(8); b.add_child(h); h.add_child(Stile.tasto("Disobbedisci", func(): chiudi_finestra(); fai(i, "disobbedisci", {}))); h.add_child(Stile.molla()); h.add_child(Stile.rosso(Stile.tasto("Chiudi", chiudi_finestra)))

func spionaggio(i: int) -> void:
	var b := finestra("Servizi segreti", 760); b.add_child(Stile.para("Una volta l'anno, per 8 MB, una spia prova a copiare un programma in cui un rivale è più avanti: 70% di riuscire e guadagnare da 9 a 14 punti, altrimenti lo scandalo costa 5 MB di budget. Dopo, gli acquisti già fatti non si annullano più.", 720, 15))
	if m.g(i).has("rapporto"): b.add_child(Stile.para("Ultimo rapporto. " + m.g(i).rapporto, 720, 15, Stile.INK, Stile.grasso))
	var l: Array = []
	for j in m.s.gioc.size(): for p in Dati.ORDINE: if m.perche_no_spia(i, j, p) == "": l.append([m.sic(j, p) - m.sic(i, p), j, p])
	l.sort(); l.reverse(); var g := Stile.griglia(2, 8); b.add_child(g)
	for q in l.slice(0, 10): var t := Stile.tasto("%s di %s: %d%% contro %d%%" % [Dati.PROG[q[2]].s, m.nome(q[1]), m.sic(q[1], q[2]), m.sic(i, q[2])], func(): chiudi_finestra(); fai(i, "spia", {"j": q[1], "id": q[2]}); if m.g(i).has("rapporto") and online != "ospite": avviso(m.g(i).rapporto), false, 14); t.custom_minimum_size.x = 372; g.add_child(t)
	if l.is_empty(): b.add_child(Stile.para("Niente da copiare, o i servizi hanno già agito, o mancano 8 MB.", 720, 16))
	b.add_child(Stile.rosso(Stile.tasto("Chiudi", chiudi_finestra)))

# ------------------------------------------------------------------ lanci
func _contesto(v: Dictionary) -> Dictionary:
	var c := {"lem": v.lem.size(), "salvati": v.get("salvati", false), "dove": v.m.get("dove", ""), "eq": maxi(1, Volo.bordo(v).size()) if v.umana else 1, "caso": absi(hash([int(m.s.turno), int(v.i), str(v.m.tipo), int(v.k), str(v.ult.get("passo", ""))]) % 100000)}
	if v.m.tipo == "socc": var s: Dictionary = m.s.sosp; if not s.is_empty(): c.caps = s.m.get("caps", "c"); c.naz2 = m.g(s.i).naz
	return c

## quanto resta sullo schermo cio' che fanno gli altri: calmo si legge con comodo, a mano aspetta il tasto Avanti
func _pausa(calmo: float, svelto: float) -> float:
	if salta_volo and m.s.fase == "lanci": return 0.35
	return {"calmo": calmo, "svelto": svelto, "mano": 1e9}[ritmo]

func _interessa(v: Dictionary) -> bool:
	if scene_voli == "nessuno" or salta_volo: return false
	var u: Dictionary = v.ult
	if scene_voli == "tutti" or (scene_voli == "mie" and io(v.i)): return true
	if u.passo in ["allunaggio", "passeggiata"] and v.umana: return true
	return int(u.grav) >= 2 or (u.passo == "decollo" and scene_voli == "mie" and v.m.tipo in ["pass", "orbl", "all"])

func _volo_visto(v: Dictionary) -> void:
	_novita(); _vuota(corpo); _testata()
	if v.has("attesa") and v.attesa.tipo == "crisi":      # prima si decide, poi si vede come va a finire
		in_scena = false; pausa = _pausa(4.5, 1.8)
		if scene_voli != "nessuno" and (io(v.i) or _interessa(v)): _metti_scena({"passo": v.ult.passo, "scena": "ok", "ok": true}, v, _contesto(v).merged({"attesa": true})); scena.suona("allarme", -10)
		_lanci()
	elif _interessa(v): _gira(v)
	else: in_scena = false; pausa = _pausa(3.0, 1.0); _lanci()

func _metti_scena(u: Dictionary, v: Dictionary, c: Dictionary) -> void:
	_via_sfondi()
	if scena: scena.queue_free()
	scena = Scena.per(u, v.m if v.m.tipo != "socc" else v.m.merged({"tipo": "orb"}), m.g(v.i).naz, c); mondo.add_child(scena)

## prima il tratto sulla mappa (quando ci si sposta davvero), poi la scena
func _gira(v: Dictionary) -> void:
	var kk: int = int(v.k) - 1
	if mappa_volo and v.ult.passo in Traiettoria.SPOSTA and v.ult.scena != "soccorso" and kk >= 0 and kk < v.passi.size() and v.passi[kk] == v.ult.passo and v.m.tipo != "socc":
		in_scena = true; durata_scena = 0.0; _metti_traiettoria(v, kk, false); _hud(v, true); hud.tratto = true; _collega(); var s := scena; scena.finita.connect(func(): if s == scena and in_scena: _scena_vera(v))
	else: _scena_vera(v)

func _metti_traiettoria(v: Dictionary, kk: int, fermo: bool) -> void:
	_via_sfondi()
	if scena: scena.queue_free()
	var tr := Traiettoria.new(); tr.passi = v.passi; tr.k = clampi(kk, 0, v.passi.size()); tr.fermo = fermo; tr.durata = 1.9 if ritmo == "svelto" else 3.4; tr.x = v.m; tr.u = v.ult; tr.naz = m.g(v.i).naz; scena = tr; mondo.add_child(tr)

func _scena_vera(v: Dictionary) -> void:
	_vuota(corpo); in_scena = true; durata_scena = 0.0; _metti_scena(v.ult, v, _contesto(v)); _hud(v, true); _collega()
	var s := scena; scena.finita.connect(func(): if s == scena: _finita())
	if v.ult.passo == "decollo": hud.ora.text = "T -00:09"; hud.ora_p.visible = true

func _collega() -> void:
	scena.voce.connect(func(t): if in_scena and hud.has("voce") and is_instance_valid(hud.voce): hud.voce.text = t; hud.voce_p.visible = t != "")
	scena.allarme.connect(func(s): hud.allarme = s)
	scena.ora.connect(func(t): if in_scena and hud.has("ora") and is_instance_valid(hud.ora): hud.ora.text = "T %s00:%02d" % ["-" if t < 0 else "+", int(ceil(absf(t)))]; hud.ora_p.visible = true)
	scena.cam.presa_in_mano.connect(func(): if hud.has("regia") and is_instance_valid(hud.regia): hud.regia.visible = true)

## Reborn: i passi di una stessa fase scorrono da soli finche' tutto va bene
const FASI := [["decollo", "orbita"], ["attivita", "acceso", "attracco", "eva"], ["rotta", "rottap", "viaggio", "attracco"], ["orbluna", "discesa", "foto", "allunaggio"], ["orbluna", "attluna"], ["passeggiata", "decluna", "attluna", "attracco2"], ["rottaterra", "viaggio2", "orbterra", "attterra"], ["deorb", "rientro", "recupero"], ["orbpian", "attpian"]]
func _scorre(v: Dictionary) -> bool:
	if not m.s.opz.reborn or ritmo == "mano" or v.fin or v.has("attesa") or v.ult.is_empty() or int(v.ult.grav) > 0 or not io(v.i): return false
	var a: String = v.ult.passo; var b := Volo.prossimo(v); return FASI.any(func(f): return a in f and b in f)

func _finita() -> void:
	if not in_scena: return
	in_scena = false; pausa = _pausa(4.5, 1.8); respiro_ospite = 2.5; _vuota(corpo); _testata(); _lanci()

func _lanci() -> void:
	var v: Dictionary = m.s.volo
	if v.is_empty(): return
	if v.ult.is_empty(): salta_volo = false; pausa = _pausa(3.0, 1.0)      # comincia un volo nuovo
	if scena == null: 
		if scene_voli == "nessuno": _mappa_su()
		else: var p := Volo.prossimo(v); _metti_scena({"passo": "decollo" if p == "" else p, "scena": "ok", "ok": true}, v, {"attesa": true})
	elif v.k == 0 and v.ult.is_empty() and v.passi.size() and v.passi[0] == "decollo": _metti_scena({"passo": "decollo", "scena": "ok", "ok": true}, v, {"attesa": true})
	_hud(v, false)
	if _scorre(v):
		var f := firma; get_tree().create_timer(3.0 if ritmo != "svelto" else 1.2).timeout.connect(func(): if m and f == firma and not in_scena and m.s.fase == "lanci" and not m.s.volo.is_empty() and sopra.get_child_count() == 0 and _scorre(m.s.volo): fai(m.s.volo.i, "passo", {}))

func _hud(v: Dictionary, gira: bool) -> void:
	var i: int = v.i; var g := m.g(i); var a := _area(); hud = {"allarme": false}
	# piede: rotta e comando
	var p := Stile.pan(Color(Stile.SMALTO, 0.96), Stile.SMALTO_S, 4, 16, 10); p.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); p.grow_vertical = Control.GROW_DIRECTION_BEGIN; a.add_child(p); var h := Stile.h(16); p.add_child(h)
	var c := Stile.pan(Stile.naz(g.naz).darkened(0.12), Stile.NERO, 2, 12, 6, 3); h.add_child(c); var cv := Stile.v(1); c.add_child(cv); var mn: String = Dati.MISS[v.m.tipo].n if Dati.MISS.has(v.m.tipo) else "Soccorso"
	cv.add_child(Stile.lab(g.nome, 15, Color("fff4e0"), Stile.grasso)); cv.add_child(Stile.lab(mn, 15, Color("fff4e0")))
	if v.umana: cv.add_child(Stile.lab(", ".join(v.eq.map(func(q): return m.astro(i, int(q)).get("nome", "")) ) if v.eq.size() else "Nessuno a bordo", 13, Color("fff4e0")))
	var r := Stile.v(4); r.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(r); var ro := Stile.Rotta.new(); ro.passi = v.passi; ro.storia = v.storia; ro.k = v.k - (1 if gira else 0); ro.colore = Stile.naz(g.naz); ro.pos = maxf(0.0, v.k - (1 if gira else 0)); ro.meta = ro.pos; hud.rotta = ro; hud.max_t = 0.0; ro.custom_minimum_size = Vector2(300, 34); r.add_child(ro)
	if not gira and (v.get("cata", false) or (not v.ult.is_empty() and int(v.ult.get("grav", 0)) >= 3 and v.ult.get("scena", "") in ["esplosione", "salita", "perso", "brucia", "schianto"])): ro.scoppio = 0.0
	var ps := Volo.prossimo(v) if not gira else str(v.ult.passo); var sg := Volo.soglia(m, v, ps) if ps != "" and not gira and not v.fin else int(v.ult.get("soglia", 0)); var nm: String = Dati.PASSI[ps][0] if ps != "" else "Fine del volo"
	if v.fin and not gira: nm = "Volo concluso"
	var rl := Stile.h(10); r.add_child(rl); rl.add_child(Stile.lab(nm, 18, Stile.INK, Stile.titoli))
	if ps != "" and not v.fin: var pg := Volo.prog(v, ps); rl.add_child(Stile.lab("%s, sicurezza %d%%" % [Dati.PROG[pg].n, sg], 15)); var ba := Stile.Barra.new(sg, 0, 120, 12); ba.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; ba.size_flags_vertical = Control.SIZE_SHRINK_CENTER; rl.add_child(ba)
	if gira:
		h.add_child(Stile.tasto("Salta la scena", func(): if hud.has("tratto"): _scena_vera(v) else: _finita(), false, 16, 54))
		if not io(i): h.add_child(Stile.tasto("Salta questo volo", func(): salta_volo = true; _finita(), false, 16, 54))
	elif v.has("attesa"):
		if scene_voli != "nessuno" and v.m.tipo != "socc" and not v.fin: h.add_child(_tasto_mappa(v))
		if io(int(v.attesa.i)): _decidi(v, a)
		else:
			h.add_child(Stile.lab("La decisione spetta a: %s" % m.nome(int(v.attesa.i)), 17, Stile.INK, Stile.grasso))
			if online != "ospite" and m.g(int(v.attesa.i)).tipo == "ia": h.add_child(Stile.tasto("Avanti", func(): attesa_ia = 1e10, false, 18, 54))
	elif io(i):
		if scene_voli != "nessuno" and v.m.tipo != "socc" and not v.fin and v.k > 0: h.add_child(_tasto_mappa(v))
		h.add_child(Stile.rosso(Stile.tasto("Chiudi il volo" if v.fin else ("Lancia!" if ps == "decollo" else "Procedi"), func(): fai(i, "fine_volo" if v.fin else "passo", {}), false, 22, 58)))
	elif online != "ospite" and g.tipo == "ia": h.add_child(Stile.tasto("Avanti", func(): attesa_ia = 1e10, false, 18, 54))
	# voce e orologio
	var vb := Stile.h(0, BoxContainer.ALIGNMENT_CENTER); vb.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); vb.offset_bottom = -110; vb.offset_top = -110; vb.grow_vertical = Control.GROW_DIRECTION_BEGIN; vb.mouse_filter = Control.MOUSE_FILTER_IGNORE; a.add_child(vb)
	hud.voce_p = Stile.pan(Color(Stile.NERO, 0.82), Color.TRANSPARENT, 0, 22, 10); hud.voce_p.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.voce_p.visible = false; vb.add_child(hud.voce_p); hud.voce = Stile.lab("", 21, Stile.CREMA); hud.voce_p.add_child(hud.voce)
	var oh := Stile.h(10); a.add_child(oh); hud.ora_p = Stile.quadrante("", 24, Stile.AMBRA, 170); hud.ora_p.visible = false; oh.add_child(hud.ora_p); hud.ora = hud.ora_p.get_node("L")
	hud.spia = Panel.new(); hud.spia.custom_minimum_size = Vector2(26, 26); hud.spia.size_flags_vertical = Control.SIZE_SHRINK_CENTER; hud.spia.visible = gira; oh.add_child(hud.spia)
	hud.regia = Stile.tasto("Regia automatica", func(): if scena: scena.cam.automatica = true; scena.cam.inquadra(scena.cam.yaw, 0.12, clampf(scena.cam.dist, 14, 60), 45, Vector3.ZERO, 1.0); hud.regia.visible = false, true, 14, 40); hud.regia.visible = false; oh.add_child(hud.regia)
	if not gira and not v.ult.is_empty(): _esito(v, a)

## mentre si decide: dov'e' adesso la missione?
func _tasto_mappa(v: Dictionary) -> Button:
	var su: bool = scena is Traiettoria
	return Stile.tasto("Torna alla nave" if su else "Mappa", func():
		if scena is Traiettoria: _metti_scena({"passo": v.ult.passo if not v.ult.is_empty() else "decollo", "scena": "ok", "ok": true}, v, _contesto(v).merged({"attesa": true}))
		else: _metti_traiettoria(v, v.k, true)
		_vuota(corpo); _hud(v, false), su, 16, 54)

## il missile sulla barra va avanti con la scena
func _muovi_missile(dt: float) -> void:
	var ro = hud.get("rotta")
	if ro == null or not is_instance_valid(ro) or not in_scena or scena == null or m.s.volo.is_empty(): return
	var da: float = maxf(0.0, float(m.s.volo.k) - 1.0); var p := 0.0
	for e in scena.eventi: hud.max_t = maxf(hud.max_t, e[0])
	if hud.has("tratto"): p = 0.0
	elif scena.eventi.size() and hud.max_t > 0.5: p = clampf(scena.t / hud.max_t, 0.0, 1.0)
	else: p = minf(0.92, (ro.pos - da) + (1.0 - (ro.pos - da)) * dt * 0.3)
	ro.corre = p > 0.0 and not scena.get("esplosa") == true; ro.pos = maxf(ro.pos, da + p) if ro.scoppio < 0.0 else ro.pos
	if scena.get("esplosa") == true and ro.scoppio < 0.0: ro.scoppio = 0.0

func _esito(v: Dictionary, a: Control) -> void:
	var u: Dictionary = v.ult; var gr := clampi(int(u.grav), 0, 3); var p := Stile.pan(Stile.SMALTO, [Color("5c9a4c"), Stile.AMBRA, Color("d0702c"), Stile.ROSSO][gr], 4, 18, 12); p.set_anchors_preset(Control.PRESET_TOP_RIGHT); p.grow_horizontal = Control.GROW_DIRECTION_BEGIN; a.add_child(p); var b := Stile.v(7); p.add_child(b); hud.esito = p
	var tit: String = Dati.PASSI[u.passo][0] + [": tutto bene", ": problema superato" if u.ok else ": guasto", ": missione fallita", ": disastro"][gr]
	if u.scena == "soccorso": tit = "Equipaggio in salvo" if not v.cata else "Soccorso fallito"
	b.add_child(Stile.para(tit, 400, 16, Stile.INK, Stile.titoli))
	for q in u.righe: b.add_child(Stile.para(q, 400, 15))
	if v.malus > 0 and v.k <= 1: b.add_child(Stile.para("Penalità di partenza: %d punti." % v.malus, 400, 14))

func _decidi(v: Dictionary, a: Control) -> void:
	var t: Dictionary = v.attesa; var i: int = t.i; var p := Stile.pan(Stile.SMALTO, Stile.AMBRA, 5, 20, 16); p.set_anchors_preset(Control.PRESET_CENTER_LEFT); p.grow_vertical = Control.GROW_DIRECTION_BOTH; a.add_child(p); var b := Stile.v(10); p.add_child(b)
	b.add_child(Stile.quadrante({"crisi": "Crisi a bordo", "soccorso": "Richiesta di soccorso", "foto": "Dove posarsi?"}[t.tipo], 20))
	if t.tipo == "soccorso":
		var x := Volo.soccorso(m, i, v.dove, v.persi.size()); b.add_child(Stile.para("%s in pericolo, nazione: %s. Da %s può partire subito %s e %s%s." % ["Un astronauta è" if v.persi.size() == 1 else "%d astronauti sono" % v.persi.size(), m.nome(v.i), m.nome(i), Dati.PROG[x.razzo].n.to_lower(), Dati.PROG[x.caps].n.to_lower(), "" if x.has("lancio") else ", ma il montaggio d'emergenza riesce solo una volta su due"], 460, 16))
		b.add_child(Stile.para("Salvarli vale 12 MB di budget, tentare invano 8. Riuscita stimata %d%%." % int(IA.stima_soccorso(m, i, x) * 100), 460, 15))
	for k in t.scelte.size():
		var q = t.scelte[k]; var s: String = q if q is String else ("%s, %d%%" % [q.t, q.p] if int(q.p) < 100 else q.t); var bt := Stile.tasto(s, func(): fai(i, "scelta", {"k": k}), k == 0, 18, 50); b.add_child(bt)
		if q is Dictionary: b.add_child(Stile.para(q.d, 460, 14))

# ------------------------------------------------------------------ riepilogo, primati, diario, fine
func _riepilogo() -> void:
	var h := Stile.h(0, BoxContainer.ALIGNMENT_CENTER); h.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); h.grow_vertical = Control.GROW_DIRECTION_BEGIN; _area().add_child(h)
	var p := Stile.pan(); h.add_child(p); var v := Stile.v(10); p.add_child(v); v.add_child(Stile.quadrante("Fine del %s" % m.data_testo().to_lower(), 20)); var g := Stile.h(10); v.add_child(g)
	for i in m.s.gioc.size():
		var x := m.g(i); var c := Stile.pan(Stile.naz(x.naz).darkened(0.12), Stile.NERO, 2, 12, 8, 3); c.custom_minimum_size.x = 262; g.add_child(c); var w := Stile.v(4); c.add_child(w); w.add_child(Stile.lab(x.nome, 16, Color("fff4e0"), Stile.grasso)); w.add_child(Stile.lab("Budget del prossimo turno %d MB" % x.budget, 13, Color("fff4e0")))
		var f: Array = x.storia.filter(func(z): return int(z.a) == m.s.anno)
		for z in f: w.add_child(Stile.para("%s: %s" % [Dati.MISS[z.t].n if Dati.MISS.has(z.t) else "Soccorso", ["fallita", "riuscita", "in viaggio", "disastro"][int(z.ok)]], 230, 14, Color("fff4e0")))
		if f.is_empty(): w.add_child(Stile.lab("Nessun volo", 14, Color("fff4e0")))
		w.add_child(Stile.lab("Lanci dichiarati: %d" % x.dich2, 13, Color("fff4e0")))
	var puo := mie.size() > 0 or online != "ospite"
	if puo: v.add_child(Stile.rosso(Stile.tasto("Avanti", func(): fai(mie[0] if mie.size() else 0, "avanti", {}), false, 19, 54)))

func primati() -> void:
	var b := finestra("Primati e budget", 980); var g := Stile.griglia(3 + m.s.gioc.size(), 10); g.add_theme_constant_override("v_separation", 3); b.add_child(g)
	for t in ["Impresa", "Premi", "Fallire"] + m.s.gioc.map(func(x): return x.nome): g.add_child(Stile.lab(t, 14, Stile.INK, Stile.grasso))
	for c in Dati.BONUS:
		if c in ["all", "socc"]: continue
		var q: Array = Dati.BONUS[c]; g.add_child(Stile.lab(q[0], 14)); g.add_child(Stile.lab("%d, %d, %d, poi %d" % [q[1], q[2], q[3], q[4]], 14)); g.add_child(Stile.lab(str(q[5]), 14)); var l: Array = m.s.primati.get(c, [])
		for i in m.s.gioc.size(): var k := l.find(i); g.add_child(Stile.lab("" if k < 0 else ["primo", "secondo", "terzo", "quarto"][k], 14, Color("8c2d18") if k == 0 else Stile.INK, Stile.grasso if k == 0 else null))
	b.add_child(Stile.rosso(Stile.tasto("Chiudi", chiudi_finestra)))

var pag_d := 0
func diario() -> void: pag_d = 0; _diario()
func _diario() -> void:
	var b := finestra("Diario della corsa", 980); var d: Array = m.s.diario.duplicate(); d.reverse(); var n := 15; var pn := maxi(1, ceili(d.size() / float(n)))
	for r in d.slice(pag_d * n, pag_d * n + n): b.add_child(Stile.lab("%d  %s" % [r.a, r.t if r.t.length() < 112 else r.t.left(109) + "..."], 14, Stile.INK if int(r.i) < 0 else Stile.naz(m.g(r.i).naz).darkened(0.45), Stile.grasso if int(r.i) < 0 else null))
	var h := Stile.h(8); b.add_child(h); var a := Stile.tasto("Più recenti", func(): pag_d -= 1; _diario()); a.disabled = pag_d == 0; h.add_child(a); var s := Stile.tasto("Più vecchie", func(): pag_d += 1; _diario()); s.disabled = pag_d >= pn - 1; h.add_child(s); h.add_child(Stile.molla()); h.add_child(Stile.rosso(Stile.tasto("Chiudi", chiudi_finestra)))

func _fine() -> void:
	var w: int = m.s.vince[0]; var luna: bool = not m.s.get("senza_luna", false)
	if scena == null or not luna or not scena.has_meta("festa"):
		if luna: _metti_scena({"passo": "passeggiata", "scena": "ok", "ok": true, "grav": 0}, {"i": w, "m": {"tipo": "all", "razzo": "C", "caps": "c", "mod": "d", "umana": true}}, {"lem": 2}); scena.set_meta("festa", 1)
		else: _mappa_su()
	var h := Stile.h(0, BoxContainer.ALIGNMENT_CENTER); h.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); h.grow_vertical = Control.GROW_DIRECTION_BEGIN; _area().add_child(h)
	var p := Stile.pan(Stile.SMALTO, Stile.naz(m.g(w).naz), 6, 22, 14); h.add_child(p); var v := Stile.v(10); p.add_child(v)
	v.add_child(Stile.quadrante("%s: %s" % [" e ".join(m.s.vince.map(func(z): return m.nome(z))), "sulla Luna, %d!" % m.s.anno if luna else "programma più glorioso"], 24))
	if not luna: v.add_child(Stile.para("Nessuno ha raggiunto la Luna entro il 1975.", 600, 16))
	var l: Array = range(m.s.gioc.size()); l.sort_custom(func(a, b): return m.punti(a) > m.punti(b)); var g := Stile.griglia(5, 18); v.add_child(g)
	for t in ["Nazione", "Gloria", "Voli riusciti", "Disastri", "Astronauti perduti"]: g.add_child(Stile.lab(t, 14, Stile.INK, Stile.grasso))
	for i in l: var x := m.g(i); for t in [x.nome, str(m.punti(i) / 1000), str(x.storia.filter(func(z): return int(z.ok) == 1).size()), str(x.storia.filter(func(z): return int(z.ok) == 3).size()), str(x.morti.size())]: g.add_child(Stile.lab(t, 16))
	var f := Stile.h(8); v.add_child(f); f.add_child(Stile.tasto("Diario", diario)); f.add_child(Stile.tasto("Primati", primati)); f.add_child(Stile.molla()); f.add_child(Stile.rosso(Stile.tasto("Torna al menu", func(): rete.esci(); posti = {}; menu())))

# ------------------------------------------------------------------ tempo: computer avversari, qualita', spia
var _lento := 0.0; var _orat := 0.0
func _process(dt: float) -> void:
	_orat += dt; _muovi_missile(dt)
	if hud.has("spia") and is_instance_valid(hud.spia) and hud.spia.visible:
		var si: bool = hud.get("allarme", false); hud.spia.add_theme_stylebox_override("panel", Stile.box((Color("ff5a3c") if fmod(_orat, 0.6) < 0.3 else Color("4a1a12")) if si else Color("5fae5a"), 13, Stile.NERO, 3))
	if not prm.has("foto"):
		_lento = _lento + dt if dt > 0.036 else maxf(0.0, _lento - dt * 1.5)
		if _lento > 1.5 and get_viewport().scaling_3d_scale > 0.5: get_viewport().scaling_3d_scale -= 0.15; _lento = 0.0
	if in_scena and scena:
		durata_scena += dt
		if durata_scena > 75.0: _finita()
	if online == "ospite" and m and not in_scena:
		respiro_ospite -= dt
		if coda_stati.size() and respiro_ospite <= 0.0: _prossimo_stato()
	if m == null or online == "ospite" or in_scena or m.s.fase == "fine" or sopra.get_child_count() > 0: return
	var t := m.di_turno()
	if t < 0:
		if m.s.fase == "riepilogo" and mie.is_empty(): attesa_ia += dt; if attesa_ia > 2.5: attesa_ia = 0.0; fai(0, "avanti", {})
		return
	if io(t) or m.g(t).tipo != "ia": return
	attesa_ia += dt
	var q: float = {"evento": _pausa(4.5 if not m.s.carta.get("fatta", false) else 3.5, 1.5), "piano": 0.25, "lanci": maxf(0.7, pausa)}.get(m.s.fase, 0.5)
	if attesa_ia < q: return
	attesa_ia = 0.0; pausa = 0.0
	if m.s.fase == "piano":       # tutto il piano in una volta
		var n := 0
		while m.s.fase == "piano" and m.di_turno() == t and n < 120:
			n += 1; var c := IA.decidi(m, t); var e := m.azione(t, c[0], c[1])
			if e != "": m.g(t).ordine = {}; m.azione(t, "piano", {"missioni": [], "dich": 1})
		pubblica(); _dopo()
	else: var c := IA.decidi(m, t); _esegui(t, c[0], c[1])
