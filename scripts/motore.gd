class_name Motore
extends RefCounted
## Regole di Liftoff! (1989). Lo stato `s` e' un dizionario semplice: si salva e viaggia in rete come JSON.
## Ogni decisione passa da `azione(giocatore, comando, dati)`, che restituisce "" oppure il motivo del rifiuto.
##
## Fasi dell'anno: "evento" (carta per ognuno, in ordine di budget), "piano" (acquisti, ricerca, missioni),
## "lanci" (ogni missione passo per passo), "riepilogo". Poi si passa all'anno seguente.

var s: Dictionary = {}
var rng := RandomNumberGenerator.new()
var dadi_fissi: Array = []     # solo per le prove

# ------------------------------------------------------------------ preparazione
func nuova(gioc: Array, opz := {}, seme := 0) -> void:
	if seme: rng.seed = seme
	else: rng.randomize()
	var o := {"avanzate": true, "soccorsi": true, "rifiuto": true, "semestri": false, "attracco_vero": false, "reborn": false}
	for k in opz: o[k] = opz[k]
	var gs: Array = []
	for g in gioc:
		var p := {"foto": {"f": 65}}
		gs.append({"nome": g.nome, "naz": g.naz, "tipo": g.tipo, "car": g.get("car", ""), "budget": 60, "cassa": 0,
			"prog": p, "scorte": {}, "astro": [], "morti": [], "rampe": [0], "dich": 0, "dich2": 0, "fatti": {}, "graziate": [],
			"eff": {}, "carte": [], "ordine": {}, "navette": 0, "missioni": [], "storia": [], "ia": {}, "nomi": 0, "sconto_ast": false,
			"passo": "", "perdite": 0})
	s = {"ver": 1, "anno": 1956, "sem": 0, "turno": 0, "fase": "", "opz": o, "gioc": gs, "mazzo": [], "scarti": [], "carta": {}, "ordine": [],
		"idx": 0, "lanci": [], "volo": {}, "sosp": {}, "orbita": {}, "primati": {}, "diario": [], "vince": [], "planetarie": [], "id": 1, "mossa": 0}
	var m: Array = []
	for e in Dati.eventi(): m.append(int(e.id))
	s.mazzo = _mescola(m)
	if o.reborn:              # si parte dallo Sputnik: un piccolo razzo e un satellite gia' avviati
		s.anno = 1957
		for x in gs: x.budget = 70; x.prog.sat = {"f": 45}; x.prog.A = {"f": 35}; x.scorte = {"sat": 1, "A": 1}; x.dich2 = 1
	_anno_nuovo()

static func interi(x):
	if x is float and is_equal_approx(x, roundf(x)): return int(x)
	if x is Dictionary:
		for k in x: x[k] = interi(x[k])
	elif x is Array:
		for k in x.size(): x[k] = interi(x[k])
	return x

func carica(d: Dictionary) -> void:
	s = interi(d); rng.randomize()

func _mescola(a: Array) -> Array:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i); var t = a[i]; a[i] = a[j]; a[j] = t
	return a

func d(n: int) -> int:
	return int(dadi_fissi.pop_front()) if dadi_fissi.size() else rng.randi_range(1, n)

func diario(t: String, i := -1) -> void:
	s.diario.append({"t": t, "i": i, "a": s.anno, "m": s.sem})
	if s.diario.size() > 260: s.diario = s.diario.slice(s.diario.size() - 260)

func g(i: int) -> Dictionary: return s.gioc[i]
func nome(i: int) -> String: return s.gioc[i].nome

func ordine_budget() -> Array:
	var v: Array = []
	for i in s.gioc.size(): v.append([-int(g(i).budget), rng.randi(), i])
	v.sort()
	return v.map(func(x): return x[2])

func data_testo() -> String:
	return ("%s semestre %d" % [["Primo", "Secondo"][s.sem], s.anno]) if s.opz.semestri else str(s.anno)

# ------------------------------------------------------------------ programmi
func ha(i: int, id: String) -> bool: return g(i).prog.has(id)
func sic(i: int, id: String) -> int: return int(g(i).prog[id].f) if ha(i, id) else 0
func scorta(i: int, id: String) -> int: return int(g(i).scorte.get(id, 0))
func maxr(i: int, id: String) -> int: return Dati.PROG[id].maxr + int(g(i).prog.get(id, {}).get("extra", 0))
func maxe(i: int, id: String) -> int: return mini(100, Dati.PROG[id].maxe + int(g(i).prog.get(id, {}).get("extra", 0)))
func iniziale(i: int, id: String) -> int:
	return Dati.iniziale(id, func(x): return x != id and sic(i, x) >= 75)
func cambia(i: int, id: String, quanto: int, tetto := 100) -> void:
	if ha(i, id):
		var f := sic(i, id)
		g(i).prog[id].f = clampi(f + quanto, 0, maxi(f, tetto) if quanto > 0 else 100)
func avanzato(i: int, lista: Array) -> String:
	var r := ""
	for id in lista: if ha(i, id): r = id
	return r
func costo_ini(i: int, id: String) -> int: return Dati.PROG[id].ini
func costo_uni(i: int, id: String) -> int:
	var c: int = Dati.PROG[id].uni
	if id == "ast": return 1 if g(i).sconto_ast else c
	if g(i).eff.get("meta", false) and id != "rampa": c = int(ceil(c / 2.0))
	return c
func max_dadi() -> int: return 5 if s.opz.semestri else 8
func max_anticipo() -> int: return 6 if s.opz.semestri else 12
func rampe_ok(i: int) -> int:
	return g(i).rampe.filter(func(x): return int(x) == 0).size()
func astro_pronti(i: int) -> Array:
	return g(i).astro.filter(func(a): return int(a.fermo) < s.turno)
func astro(i: int, id: int) -> Dictionary:
	for a in g(i).astro: if int(a.id) == id: return a
	return {}

func _recluta(i: int, voli := 0) -> void:
	var l: Array = Dati.NOMI[g(i).naz]; var n: int = g(i).nomi
	g(i).nomi = n + 1
	g(i).astro.append({"id": s.id, "nome": l[n % l.size()] + ("" if n < l.size() else " " + ["II", "III", "IV", "V"][mini(3, n / l.size() - 1)]), "voli": voli, "fermo": 0})
	if s.opz.reborn: g(i).astro.back().spec = ["pilota", "tecnico", "esploratore"][n % 3]
	s.id += 1

# ------------------------------------------------------------------ giro dell'anno
func _anno_nuovo() -> void:
	s.turno += 1; s.fase = "evento"; s.idx = 0; s.orbita = {}; s.carta = {}
	for i in s.gioc.size():
		var x := g(i)
		x.cassa += x.budget; x.dich = x.dich2; x.dich2 = 0; x.eff = {}; x.missioni = []; x.passo = ""
	s.ordine = ordine_budget()
	diario("Comincia il %s." % data_testo().to_lower() if s.opz.semestri else "Comincia il %d." % s.anno)
	_pesca()

func _pesca() -> void:
	if s.mazzo.is_empty():
		s.mazzo = _mescola(s.scarti); s.scarti = []
	var id: int = s.mazzo.pop_back(); s.scarti.append(id)
	Eventi.prepara(self, s.ordine[s.idx], id)

## chi deve decidere adesso (-1: tutti, basta uno)
func di_turno() -> int:
	match s.fase:
		"evento", "piano": return s.ordine[s.idx]
		"lanci":
			if s.volo.is_empty(): return -1
			var a: Dictionary = s.volo.get("attesa", {})
			return int(a.i) if a.has("i") else int(s.volo.i)
	return -1

func azione(i: int, cmd: String, a := {}) -> String:
	if s.fase == "fine": return "La partita è finita."
	var t := di_turno()
	if t >= 0 and i != t: return "Non tocca a te."
	var e := "Comando non valido in questa fase."
	match s.fase:
		"evento":
			if cmd == "carta" and not s.carta.fatta: e = Eventi.risolvi(self, i, a)
			elif cmd == "avanti" and s.carta.fatta: e = ""; _avanti_evento()
		"piano": e = _piano(i, cmd, a)
		"lanci": e = _lanci(i, cmd, a)
		"riepilogo": if cmd == "avanti": e = ""; _fine_anno()
	if e == "": s.mossa += 1
	return e

func _avanti_evento() -> void:
	s.idx += 1
	if s.idx < s.ordine.size(): _pesca(); return
	s.fase = "piano"; s.idx = 0; s.carta = {}
	s.ordine = ordine_budget(); _inizia_piano(s.ordine[0])

func _inizia_piano(i: int) -> void:
	g(i).passo = "acquisti"; g(i).ricerche = {}
	g(i).copia = JSON.stringify(_istantanea(i))

func _istantanea(i: int) -> Dictionary:
	var x := g(i); var r := {}
	for k in ["cassa", "prog", "scorte", "astro", "rampe", "nomi", "navette"]: r[k] = x[k]
	return r

# ------------------------------------------------------------------ piano dell'anno
func _piano(i: int, cmd: String, a: Dictionary) -> String:
	var x := g(i)
	match cmd:
		"compra":
			if x.passo != "acquisti": return "Gli acquisti sono chiusi."
			return compra(i, str(a.id))
		"ripara":
			if x.passo != "acquisti": return "Gli acquisti sono chiusi."
			for k in x.rampe.size():
				if int(x.rampe[k]) > 0:
					if x.cassa < x.rampe[k]: return "Servono %d MB." % x.rampe[k]
					x.cassa -= x.rampe[k]; x.rampe[k] = 0; return ""
			return "Nessuna rampa da riparare."
		"spia": return spia(i, int(a.get("j", -1)), str(a.get("id", "")))
		"disobbedisci": return disobbedisci(i)
		"azzera":
			if x.passo != "acquisti": return "Gli acquisti sono chiusi."
			var c: Dictionary = interi(JSON.parse_string(x.copia))
			for k in c: x[k] = c[k]
			return ""
		"ricerca":
			if x.passo == "acquisti": _chiudi_acquisti(i)
			if x.passo != "ricerca": return "La ricerca è chiusa."
			return ricerca(i, str(a.id), int(a.n))
		"prosegui":
			if x.passo == "acquisti": _chiudi_acquisti(i)
			elif x.passo == "ricerca": x.passo = "missioni"
			return ""
		"piano":
			var e := controlla_piano(i, a.get("missioni", []), int(a.get("dich", 0)))
			if e != "": return e
			_registra_piano(i, a.get("missioni", []), int(a.get("dich", 0)))
			s.idx += 1
			if s.idx < s.ordine.size(): _inizia_piano(s.ordine[s.idx])
			else: _ordina_lanci()
			return ""
	return "Comando sconosciuto."

func _chiudi_acquisti(i: int) -> void:
	var x := g(i); x.passo = "ricerca"
	var c: Dictionary = interi(JSON.parse_string(x.copia)); x.erase("copia")
	var nuovi: Array = []
	for id in x.prog: if not c.prog.has(id): nuovi.append(Dati.PROG[id].n.to_lower())
	if nuovi.size(): diario("%s, nuovi programmi: %s." % [x.nome, ", ".join(nuovi)], i)
	if x.rampe.size() > c.rampe.size(): diario("%s: nuova rampa di lancio." % x.nome, i)

func perche_no(i: int, id: String) -> String:
	var x := g(i); var ini := not ha(i, id)
	if id == "rampa":
		if x.rampe.size() >= 3: return "Hai già tre rampe."
		return "" if x.cassa >= 30 else "Servono 30 MB."
	if x.eff.get("no_ast", false) and id == "ast": return "Quest'anno nessuno vuole arruolarsi."
	if x.eff.get("no_caps", false) and id in ["a", "b", "c", "h"]: return "Il fornitore delle capsule è in ritardo."
	if x.eff.get("no_razzi", false) and id in Dati.RAZZI: return "Il fornitore dei razzi è in ritardo."
	if not ini and Dati.PROG[id].uni == 0: return "Programma già avviato."
	var c := costo_ini(i, id) if ini else costo_uni(i, id)
	return "" if x.cassa >= c else "Servono %d MB." % c

func compra(i: int, id: String) -> String:
	var e := perche_no(i, id)
	if e != "": return e
	var x := g(i)
	if id == "rampa":
		x.cassa -= 30; x.rampe.append(0); return ""
	if not ha(i, id):
		x.cassa -= costo_ini(i, id)
		x.prog[id] = {"f": iniziale(i, id)}
		if id == "ast": _recluta(i)
		elif Dati.PROG[id].uni > 0: x.scorte[id] = scorta(i, id) + 1
	else:
		x.cassa -= costo_uni(i, id)
		if id == "ast": _recluta(i)
		else: x.scorte[id] = scorta(i, id) + 1
	return ""

func dadi_liberi(i: int, id: String) -> int:
	return max_dadi() - int(g(i).get("ricerche", {}).get(id, {}).get("n", 0))

func ricerca(i: int, id: String, n: int) -> String:
	var x := g(i); var p: Dictionary = Dati.PROG[id]
	if not ha(i, id) or p.dado == 0: return "Questo programma non si migliora con la ricerca."
	if n < 1 or n > dadi_liberi(i, id): return "Al massimo %d dadi per programma." % max_dadi()
	if sic(i, id) >= maxr(i, id): return "La ricerca è già al massimo."
	if x.cassa < n * p.dado: return "Servono %d MB." % (n * p.dado)
	x.cassa -= n * p.dado
	var dd: Array = []; var tot := 0; var mod: int = x.eff.get("ric", 0)
	for k in n:
		var v := 1 + d(3) if s.opz.reborn else d(6); dd.append(v); tot += maxi(0, v + mod)
	var prima := sic(i, id); cambia(i, id, tot, maxr(i, id))
	var r: Dictionary = x.ricerche.get(id, {"n": 0, "dadi": [], "tot": 0})
	r.n += n; r.dadi.append_array(dd); r.tot += tot; r.prima = prima; r.ult = dd
	x.ricerche[id] = r
	diario("%s, ricerca su %s: da %d%% a %d%%." % [x.nome, p.n.to_lower(), prima, sic(i, id)], i)
	return ""

# ------------------------------------------------------------------ missioni: controllo dell'equipaggiamento
func lunare(m: Dictionary) -> bool: return m.tipo in Dati.LUNARI
func pezzi(m: Dictionary) -> Array:
	var p: Array = [m.razzo]
	if m.get("aus", false): p.append("D")
	match m.tipo:
		"sat": p.append("sat")
		"flyby", "marte", "venere": p.append("int")
		"sonda": p.append("son")
		"mod": p.append("att")
		_:
			p.append(m.caps)
			if m.get("kick", false): p.append("F")
			if m.tipo == "all" and m.get("mod", "") != "": p.append(m.mod)
			if m.get("attr", false) and not m.get("sep", false): p.append("att")
			if m.tipo == "all" and s.opz.attracco_vero and m.get("mod", "") == "e": p.append("att")
	return p
func peso(m: Dictionary) -> int:
	var t := 0
	for id in pezzi(m): t += int(Dati.PROG[id].get("peso", 0))
	return t
func portata(m: Dictionary) -> int:
	return int(Dati.PROG[m.razzo].port) + (1000 if m.get("aus", false) else 0)

func controlla_missione(i: int, m: Dictionary) -> String:
	var t: String = m.tipo; var x := g(i)
	if not m.razzo in Dati.RAZZI or not ha(i, m.razzo): return "Scegli un razzo che possiedi."
	if m.get("aus", false) and not ha(i, "D"): return "Non hai i razzi ausiliari."
	if m.razzo == "A" and not t in ["sat", "sub", "orb", "mod"]: return "Il razzo a uno stadio non lascia l'orbita terrestre."
	if t in Dati.UMANE:
		var c: String = m.get("caps", "")
		if not c in Dati.CAPSULE or not ha(i, c): return "Scegli una capsula che possiedi."
		if c == "h" and m.razzo != "G": return "La capsula a quattro posti vola solo sul razzo gigante."
		if m.get("kick", false) and (not c in ["b", "c", "f"] or not ha(i, "F")): return "Il motore di spinta non si può montare."
		if lunare(m):
			if c == "a": return "La capsula a un posto non arriva alla Luna."
			if c in ["b", "f"] and not m.get("kick", false): return "Per la Luna questa capsula vuole il motore di spinta."
		if t == "all":
			if c != "h":
				var l: String = m.get("mod", "")
				if not l in Dati.MODULI or not ha(i, l): return "Serve un modulo lunare."
				if l == "d" and c == "b": return "Il modulo a due posti vuole una capsula a tre posti."
				if not ha(i, "att"): return "Serve il programma di attracco."
			if not ha(i, "eva"): return "Servono le tute spaziali."
		if m.get("attr", false):
			if t != "orb": return "L'attracco di prova si fa in orbita terrestre."
			if not ha(i, "att"): return "Serve il programma di attracco."
			if not ha(i, "sat"): return "L'accensione del modulo usa la tecnologia del satellite orbitale."
		if m.get("eva", false):
			if t != "orb": return "La passeggiata si fa in orbita terrestre."
			if not ha(i, "eva"): return "Servono le tute spaziali."
			if not m.get("umana", true): return "Senza equipaggio non si passeggia."
		if m.get("umana", true):
			if x.eff.get("no_uomo", false): return "Quest'anno niente missioni con equipaggio."
			if m.eq.size() != int(Dati.PROG[c].posti): return "La capsula vuole %d astronauti." % Dati.PROG[c].posti
			for a in m.eq:
				var q := astro(i, int(a))
				if q.is_empty() or int(q.fermo) >= s.turno: return "Un astronauta scelto non è disponibile."
	else:
		var serve: String = {"sat": "sat", "flyby": "int", "marte": "int", "venere": "int", "sonda": "son", "mod": "att"}[t]
		if not ha(i, serve): return "Serve: %s." % Dati.PROG[serve].n.to_lower()
		if t == "mod" and not ha(i, "sat"): return "Serve la tecnologia del satellite orbitale."
	if m.has("con") and not x.eff.has("congiunta"):
		var j := int(m.con)
		if not s.opz.reborn or j < 0 or j >= s.gioc.size() or j == i: return "Alleato non valido."
		if t in ["all", "mod"]: return "Nessuno divide l'allunaggio con un rivale."
	if peso(m) > portata(m): return "Troppo peso: %d su una portata di %d." % [peso(m), portata(m)]
	var an := int(m.get("antic", 0))
	if an < 0 or an > max_anticipo(): return "Anticipo non valido."
	return ""

func controlla_piano(i: int, ms: Array, dich: int) -> String:
	var x := g(i); var uso := {}; var eq: Array = []; var costo := 0
	if ms.size() > x.dich: return "Hai dichiarato %d lanci." % x.dich
	if ms.size() > rampe_ok(i): return "Rampe disponibili: %d." % rampe_ok(i)
	if x.eff.get("un_lancio", false) and ms.size() > 1: return "Quest'anno hai propellente per un solo lancio."
	var mod_mesi: Array = []
	for m in ms: if m.tipo == "mod": mod_mesi.append(int(m.get("antic", 0)))
	for m in ms:
		var e := controlla_missione(i, m)
		if e != "": return Dati.MISS[m.tipo].n + ": " + e
		for p in pezzi(m): uso[p] = uso.get(p, 0) + 1
		if m.get("sep", false):
			if not mod_mesi.any(func(z): return z >= int(m.get("antic", 0))): return "Il modulo separato va lanciato prima della capsula, o nello stesso mese."
		if m.tipo in Dati.UMANE and m.get("umana", true):
			for a in m.eq:
				if a in eq: return "Un astronauta non può volare due volte nello stesso turno."
				eq.append(a)
			if m.caps == "f" and x.navette > 0: costo += 2
		costo += int(m.get("antic", 0))
	for p in uso:
		if uso[p] > scorta(i, p): return "Ti manca hardware: %s (servono %d, ne hai %d)." % [Dati.PROG[p].n.to_lower(), uso[p], scorta(i, p)]
	if costo > x.cassa: return "Anticipi e manutenzione costano %d MB, ne hai %d." % [costo, x.cassa]
	if dich < 0 or dich > x.rampe.size(): return "Puoi dichiarare al massimo %d lanci." % x.rampe.size()
	if x.eff.get("influenza", false):
		for m in ms:
			if m.tipo in Dati.UMANE and m.get("umana", true):
				if astro_pronti(i).size() < eq.size() + m.eq.size(): return "Influenza: al primo lancio con equipaggio serve una riserva completa di %d astronauti sani." % m.eq.size()
				break
	var o: Dictionary = x.ordine
	if ms.size() and not o.is_empty() and o.tipo != "luna" and not _obbedisce(o.tipo, ms[0], i):
		return "Ordine del governo: %s Puoi disobbedire dal pannello dell'ordine." % o.testo
	return ""

func _obbedisce(tipo: String, m: Dictionary, i: int) -> bool:
	match tipo:
		"sat": return m.tipo == "sat"
		"uomo": return m.tipo in Dati.UMANE and m.get("umana", true)
		"civile": return m.tipo in Dati.UMANE and m.get("umana", true) and m.eq.size() > 1 and m.eq.any(func(a): return int(astro(i, int(a)).get("voli", 1)) == 0)
	return true

func _registra_piano(i: int, ms: Array, dich: int) -> void:
	var x := g(i); x.missioni = ms.duplicate(true); x.dich2 = dich; x.passo = ""
	if x.eff.get("influenza", false):
		for m in x.missioni:
			if m.tipo in Dati.UMANE and m.get("umana", true):
				var usati: Array = []
				for q in x.missioni: usati.append_array(q.get("eq", []))
				var ris: Array = astro_pronti(i).filter(func(a): return not a.id in usati)
				ris.sort_custom(func(a, b): return a.voli > b.voli)
				for k in m.eq.size():
					astro(i, int(m.eq[k])).fermo = s.turno; m.eq[k] = ris[k].id
				diario("%s: l'equipaggio titolare ha l'influenza, parte la riserva." % x.nome, i)
				break
	for m in x.missioni:
		if x.eff.has("congiunta") and m.tipo != "mod": m.con = x.eff.congiunta; x.eff.erase("congiunta")
	diario("%s: %s per il prossimo turno." % [x.nome, "un lancio" if dich == 1 else ("nessun lancio" if dich == 0 else "%d lanci" % dich)], i)

## Reborn: una volta l'anno i servizi segreti provano a copiare un programma altrui
func perche_no_spia(i: int, j: int, id: String) -> String:
	if not s.opz.reborn: return "Solo nella versione Reborn."
	if g(i).passo != "acquisti": return "Si spia prima di chiudere gli acquisti."
	if g(i).eff.get("spia", false): return "I servizi segreti hanno già agito quest'anno."
	if g(i).cassa < 8: return "Servono 8 MB."
	if j < 0 or j >= s.gioc.size() or j == i or not ha(i, id) or sic(j, id) <= sic(i, id): return "Niente da copiare."
	return ""
func spia(i: int, j: int, id: String) -> String:
	var e := perche_no_spia(i, j, id)
	if e != "": return e
	var x := g(i); x.cassa -= 8; x.eff.spia = true; var t := d(100)
	if t <= 70:
		var prima := sic(i, id); cambia(i, id, 8 + d(6), maxi(prima, sic(j, id)))
		x.rapporto = "Piani copiati da %s: %s da %d%% a %d%%." % [nome(j), Dati.PROG[id].n.to_lower(), prima, sic(i, id)]
	else: x.rapporto = "Agente scoperto! Scandalo sui giornali di %s." % nome(j); _budget(i, -5, "spia scoperta")
	diario("%s, servizi segreti. %s" % [x.nome, x.rapporto], i)
	x.copia = JSON.stringify(_istantanea(i))      # da qui non si torna indietro
	return ""

func disobbedisci(i: int) -> String:
	if g(i).ordine.is_empty(): return "Nessun ordine."
	_budget(i, -int(g(i).budget * 0.2), "ordine del governo ignorato"); g(i).ordine = {}; return ""

func _budget(i: int, q: int, perche: String) -> void:
	g(i).budget = maxi(0, int(g(i).budget) + q)
	diario("%s: budget %s%d (%s), ora %d MB." % [nome(i), "+" if q >= 0 else "-", absi(q), perche, g(i).budget], i)

# ------------------------------------------------------------------ lanci
func _ordina_lanci() -> void:
	s.fase = "lanci"; var v: Array = []
	for i in s.gioc.size():
		var x := g(i)
		for m in x.missioni: v.append([-int(m.get("antic", 0)), int(x.budget), 0 if m.tipo == "mod" else 1, rng.randi(), i, m])
		for k in maxi(0, (mini(1, int(x.dich)) if x.eff.get("un_lancio", false) else int(x.dich)) - x.missioni.size()):
			diario("%s: un lancio dichiarato non parte, conta come fallimento." % x.nome, i); _budget(i, -3, "lancio mancato")
	v.sort_custom(func(a, b):
		for k in 4: if a[k] != b[k]: return a[k] < b[k]
		return false)
	s.lanci = []
	for p in s.planetarie.duplicate():       # i satelliti partiti l'anno scorso arrivano al pianeta
		if int(p.arrivo) <= s.turno: s.lanci.append({"i": p.i, "m": p.m, "arrivo": true}); s.planetarie.erase(p)
	for r in v: s.lanci.append({"i": r[4], "m": r[5]})
	for x in s.gioc: for m in x.missioni: x.cassa -= int(m.get("antic", 0))
	_prossimo_lancio()

func _prossimo_lancio() -> void:
	s.volo = {}
	if s.vince.size(): _chiudi_partita(); return
	if s.lanci.is_empty():
		s.fase = "riepilogo"; return
	var l: Dictionary = s.lanci.pop_front()
	s.volo = Volo.crea(self, l)

func _lanci(i: int, cmd: String, a: Dictionary) -> String:
	var v: Dictionary = s.volo
	match cmd:
		"passo":
			if v.has("attesa") or v.fin: return "Prima rispondi."
			Volo.esegui(self, v); return ""
		"scelta":
			if not v.has("attesa"): return "Nessuna scelta da fare."
			return Volo.scelta(self, v, int(a.k))
		"fine_volo":
			if not v.fin: return "Il volo non è finito."
			if not s.sosp.is_empty():
				var o: Dictionary = s.sosp; s.sosp = {}
				Volo.chiudi(self, v); Volo.dopo_soccorso(self, o, v); s.volo = o
				return ""
			Volo.chiudi(self, v)
			if v.get("rinviato", false):
				v.m.malus = int(v.m.get("malus", 0)) + (8 if s.opz.avanzate else 0); v.m.rinviata = true
				s.lanci.append({"i": v.i, "m": v.m, "gia": true})
			_prossimo_lancio(); return ""
	return "Comando sconosciuto."

func primato(i: int, cat: String) -> int:
	var l: Array = s.primati.get(cat, [])
	var b: Array = Dati.BONUS[cat]
	if i in l: return b[4]
	var r := l.size()
	var alto: Callable = func(c): return s.primati.get(c, []).size() > 0
	if r == 0 and ((cat == "due" and (alto.call("tre") or alto.call("quattro"))) or (cat == "tre" and alto.call("quattro")) or (cat == "pass" and alto.call("orbl"))): r = 1
	return b[1 + r] if r < 3 else b[4]

func assegna(i: int, cat: String) -> int:
	var q := primato(i, cat)
	if not s.primati.has(cat): s.primati[cat] = []
	if not i in s.primati[cat]: s.primati[cat].append(i)
	g(i).fatti[cat] = int(g(i).fatti.get(cat, 0)) + 1
	return q

func _fine_anno() -> void:
	for i in s.gioc.size():
		var o: Dictionary = g(i).ordine
		if o.get("tipo", "") == "luna" and int(o.scade) <= s.turno:
			if s.opz.rifiuto: _budget(i, -int(ceil(g(i).budget / 2.0)), "Luna promessa e non raggiunta")
			g(i).ordine = {}
	if s.opz.semestri and s.sem == 0: s.sem = 1
	else: s.sem = 0; s.anno += 1
	if s.anno > 1975: _chiudi_partita()
	else: _anno_nuovo()

func punti(i: int) -> int:
	var t := 0
	for c in g(i).fatti: if not str(c).begins_with("t_"): t += int(Dati.BONUS[c][1]) if c != "all" else 200
	return t * 1000 + int(g(i).budget)

func _chiudi_partita() -> void:
	s.fase = "fine"; s.volo = {}
	if s.vince.is_empty():
		var best := 0
		for i in s.gioc.size(): if punti(i) > punti(best): best = i
		s.vince = [best]; s.senza_luna = true
		diario("Nessuno ha raggiunto la Luna entro il 1975. Il programma più glorioso: %s." % nome(best))
