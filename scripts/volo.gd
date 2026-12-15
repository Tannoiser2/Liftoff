class_name Volo
## Una missione, passo per passo: controllo di sicurezza, tiro salvezza dell'equipaggio,
## Tabelle dei Guasti avanzate (Appendice E) o semplice (Appendice D), soccorsi.
## v = stato del volo. v.ult = cosa e' successo nell'ultimo passo, per scena e testo.

const CASA := ["deorb", "rientro", "recupero"]
const RITORNO := ["rottaterra", "viaggio2", "orbterra", "attterra", "deorb", "rientro", "recupero"]
## nella Tabella semplice: lettera -> [tiro salvezza, catastrofe %]
const SEMPLICE := {"A": [false, 35], "C": [false, 85], "D": [false, 40], "E": [false, 50], "F": [true, 50], "G": [true, 10], "H": [true, 5],
	"I": [true, 50], "J": [true, 50], "K": [true, 50], "L": [false, 5], "M": [true, 30], "N": [true, 25], "O": [true, 0], "P": [true, 50]}

static func passi(m: Motore, x: Dictionary) -> Array:
	match str(x.tipo):
		"sat": return ["decollo", "orbita", "attivita"]
		"mod": return ["decollo", "orbita", "acceso"]
		"sub": return ["decollo", "rientro", "recupero"]
		"orb":
			var p := ["decollo", "orbita", "attivita"]
			if x.get("attr", false): p.append_array(["acceso", "attracco"])
			if x.get("eva", false): p.append("eva")
			return p + CASA
		"flyby": return ["decollo", "orbita", "rotta", "orbluna", "attluna"]
		"sonda": return ["decollo", "orbita", "rotta", "orbluna", "discesa", "foto", "allunaggio"]
		"marte", "venere": return ["decollo", "orbita", "rottap"]
		"pass": return ["decollo", "orbita", "rotta", "viaggio", "rottaterra", "viaggio2", "orbterra", "attterra"] + CASA
		"orbl": return ["decollo", "orbita", "rotta", "viaggio", "orbluna", "attluna"] + RITORNO
		"all":
			if x.caps == "h":     # capsula e modulo sono un pezzo solo: niente attracchi
				var p := ["decollo", "orbita", "rotta", "viaggio", "orbluna", "discesa", "foto", "allunaggio", "passeggiata", "decluna", "attluna"] + RITORNO
				if not x.get("umana", true): p.erase("passeggiata")
				return p
			var p := ["decollo", "orbita", "rotta", "viaggio", "attracco", "orbluna", "discesa", "foto", "allunaggio", "passeggiata", "decluna", "attluna", "attracco2"] + RITORNO
			if not x.get("umana", true): p.erase("passeggiata")
			return p
	return []

static func crea(m: Motore, l: Dictionary) -> Dictionary:
	var x: Dictionary = l.m; var i: int = l.i; var g := m.g(i)
	var v := {"i": i, "m": x, "passi": passi(m, x), "k": 0, "umana": x.tipo in Dati.UMANE and x.get("umana", true), "eq": [], "lem": [],
		"fallita": false, "cata": false, "salvi": true, "com": true, "elettr": 0, "fl": {}, "usati": {}, "colpa": "", "fin": false,
		"morti": [], "ult": {}, "malus": int(x.get("malus", 0)), "storia": [], "premi": [], "arrivo": l.get("arrivo", false)}
	if v.umana: v.eq = x.eq.duplicate()
	if v.arrivo:
		v.passi = ["orbpian", "attpian"]; return v
	if x.tipo == "all" and v.umana:
		v.lem = v.eq.duplicate() if x.caps == "h" else v.eq.slice(v.eq.size() - int(Dati.PROG[x.mod].posti))
	if not l.get("gia", false):
		for p in m.pezzi(x): g.scorte[p] = m.scorta(i, p) - 1
		if x.get("caps", "") == "f" and int(g.navette) > 0: g.navette -= 1; g.cassa = maxi(0, g.cassa - 2)
		# tappe saltate: 3% per ognuna, solo al primo lancio che le salta
		if x.tipo in Dati.TAPPE:
			var n := Dati.TAPPE.find(x.tipo)
			var oltre := false
			for t in range(n + 1, 8): if g.fatti.has("t_" + Dati.TAPPE[t]): oltre = true
			if not oltre and not g.fatti.has("t_" + x.tipo):
				for t in n:
					if not g.fatti.has("t_" + Dati.TAPPE[t]) and not Dati.TAPPE[t] in g.graziate: v.malus += 3; g.graziate.append(Dati.TAPPE[t])
		x.malus = v.malus
	m.diario("%s, lancio: %s." % [g.nome, Dati.MISS[x.tipo].n.to_lower() if Dati.MISS.has(x.tipo) else "soccorso"], i)
	return v

static func prog(v: Dictionary, passo: String) -> String:
	var x: Dictionary = v.m
	if passo == "decollo": return x.razzo
	match str(x.tipo):
		"sat": return "sat"
		"mod": return "sat"
		"flyby", "marte", "venere": return "int"
		"sonda": return "foto" if passo == "foto" else "son"
	match passo:
		"orbita", "rotta", "orbluna", "rottaterra", "orbterra": return "F" if x.get("kick", false) else x.caps
		"acceso": return "sat"
		"attracco", "attracco2", "aggancio": return "att"
		"eva", "passeggiata": return "eva"
		"foto": return "foto"
		"discesa", "allunaggio", "decluna": return "h" if x.caps == "h" else x.mod
	return x.caps

## sicurezza effettiva di un passo: esperienza, anticipo, tappe saltate, problemi temporanei
static func soglia(m: Motore, v: Dictionary, passo: String) -> int:
	var i: int = v.i; var p := prog(v, passo); var x: Dictionary = v.m
	var f := _sic(m, v, p)
	if passo == "decollo" and x.get("aus", false): f = int((f + _sic(m, v, "D")) / 2.0)
	f -= int(x.get("antic", 0)) + int(v.malus)
	if passo == "recupero": f -= int(v.fl.get("rec", 0))
	if v.get("arrivo", false): f = _sic(m, v, p)
	return clampi(f, 0, 100)

static func _sic(m: Motore, v: Dictionary, p: String) -> int:
	var f := m.sic(v.i, p)
	if v.m.has("con"): f = maxi(f, m.sic(v.m.con, p))     # missione congiunta: vale la tecnologia migliore
	return f + int(m.g(v.i).prog.get(p, {}).get("temp", 0))

static func lettera(v: Dictionary, passo: String) -> String:
	return "Q" if passo == "recupero" and v.m.get("caps", "") == "f" else Dati.PASSI[passo][1]

static func prossimo(v: Dictionary) -> String:
	return v.passi[v.k] if v.k < v.passi.size() else ""

static func _esperti(m: Motore, v: Dictionary) -> bool:
	return bordo(v).any(func(a): return int(m.astro(v.i, a).get("voli", 0)) > 0)

## chi e' a bordo del veicolo impegnato nel passo in corso
static func bordo(v: Dictionary) -> Array:
	if v.get("giu", false): return v.lem
	return v.eq

static func salvezza(m: Motore, v: Dictionary) -> int:
	var b := bordo(v); var t := 0
	for a in b: t += mini(70, int(m.astro(v.i, a).get("voli", 0)) * 10)
	return int(t / float(maxi(1, b.size())))

# ------------------------------------------------------------------ un passo
static func esegui(m: Motore, v: Dictionary) -> void:
	if v.fin: return
	var passo := prossimo(v); var p := prog(v, passo); var x: Dictionary = v.m; var g := m.g(v.i)
	v.k += 1
	var u := {"passo": passo, "prog": p, "soglia": soglia(m, v, passo), "tiro": 0, "ok": true, "righe": [], "grav": 0, "scena": "ok", "lett": lettera(v, passo)}
	v.ult = u
	if v.umana and x.get("caps", "") != "h": v.giu = passo in ["discesa", "foto", "allunaggio", "passeggiata", "decluna"]
	else: v.giu = false
	if passo == "decollo" and g.eff.get("errore", false):
		g.eff.erase("errore"); var t := m.d(100)
		u.righe.append("Errore di progetto: tiro %d, esplode con 50 o meno." % t)
		if t <= 50:
			u.ok = false; u.scena = "esplosione"; v.colpa = p; _rampa(m, v, 25); _catastrofe(m, v, "Il razzo esplode in rampa."); _dopo(m, v); return
	var auto: String = v.fl.get("auto_" + passo, "")
	var volte := 2 if v.fl.get("due_" + passo, false) else 1
	if passo == "deorb" and v.fl.get("retro", false):
		var t := m.d(10)
		u.righe.append("Razzetti di manovra fuori uso. Dado %d: %s." % [t, "assetto giusto, si prova" if t <= 6 else "assetto sbagliato"])
		if t > 6: auto = "P"
	if p == "D" or (passo == "decollo" and x.get("aus", false)): v.usati["D"] = true
	v.usati[p] = true
	for giro in volte:
		if v.fin or v.has("attesa") or (giro > 0 and (v.fallita or not u.ok)): break
		if auto != "":
			u.ok = false; u.righe.append("Nessun controllo: si va diretti alla tabella dei guasti."); _guasto(m, v, u, auto); continue
		var t := m.d(100); u.tiro = t
		if t <= int(u.soglia):
			u.righe.append("Tiro %d, sicurezza %d: superato." % [t, u.soglia]); continue
		u.righe.append("Tiro %d, sicurezza %d: guasto." % [t, u.soglia])
		var fam := "razzo" if p in Dati.RAZZI else ("caps" if p in Dati.CAPSULE else ("mod" if p in Dati.MODULI else ("sat" if p in ["sat", "int", "son"] else "")))
		if fam in g.carte:
			g.carte.erase(fam); u.righe.append("Incidente fortunato: il difetto era già noto, guasto annullato."); u.grav = 1; continue
		u.ok = false; u.grav = 1
		if not v.umana and x.tipo != "socc":
			if passo in ["attracco", "attracco2"]: v.fallita = true; u.grav = 2; u.scena = "annullato"; u.righe.append("Attracco mancato.")
			else:
				u.grav = 2; u.scena = ["esplosione", "salita"][m.d(2) - 1] if passo == "decollo" else "perso"
				v.fallita = true; v.fin = true; u.righe.append("Veicolo senza equipaggio perduto.")
			continue
		var l: String = u.lett; var sl: Array = SEMPLICE["D" if l == "Q" else l]
		if sl[0] and v.salvi:
			var ts := salvezza(m, v); var r := m.d(100)
			if ts > 0:
				u.righe.append("Tiro salvezza dell'equipaggio: %d su %d%s" % [r, ts, ", problema risolto!" if r <= ts else ", non basta."])
				if r <= ts: u.ok = true; u.scena = "problema"; continue
		if m.s.opz.reborn and x.tipo != "socc" and _crisi(m, v, u, l): continue
		_guasto(m, v, u, l)
	_effetti(m, v, u, passo)
	_dopo(m, v)

# ------------------------------------------------------------------ Reborn: la crisi si decide
const MESTIERE := {"decollo": "pilota", "orbita": "pilota", "rotta": "pilota", "orbluna": "pilota", "discesa": "pilota", "allunaggio": "pilota", "deorb": "pilota", "rientro": "pilota", "rottaterra": "pilota", "orbterra": "pilota",
	"attivita": "tecnico", "acceso": "tecnico", "viaggio": "tecnico", "viaggio2": "tecnico", "attluna": "tecnico", "attterra": "tecnico", "decluna": "tecnico", "recupero": "tecnico",
	"attracco": "esploratore", "attracco2": "esploratore", "eva": "esploratore", "foto": "esploratore", "passeggiata": "esploratore"}
const MESTIERI := {"pilota": "Pilota", "tecnico": "Tecnico di bordo", "esploratore": "Esploratore"}
static func riparazione(m: Motore, v: Dictionary, passo: String) -> int:
	var bravo := false; var voli := 0
	for a in bordo(v):
		var q := m.astro(v.i, a); voli = maxi(voli, int(q.get("voli", 0)))
		if q.get("spec", "") == MESTIERE.get(passo, ""): bravo = true
	return mini(90, 36 + 8 * mini(voli, 3) + (22 if bravo else 0) - 12 * int(v.get("toppe", 0)))
static func _crisi(m: Motore, v: Dictionary, u: Dictionary, l: String) -> bool:
	var ps: String = u.passo; var r := riparazione(m, v, ps)
	var sc := [{"k": "ripara", "t": "Ripara", "p": r, "d": "Se non riesce si tira sulla tabella dei guasti."}]
	if not ps in ["decollo", "rientro", "recupero", "attracco", "attracco2", "eva", "passeggiata", "acceso"]:
		sc.append({"k": "rischia", "t": "Prosegui così", "p": 75, "d": "Se regge si va avanti, ma ogni controllo che resta perde 8 punti."})
	if ps == "decollo": sc.append({"k": "ferma", "t": "Ferma il conto", "p": 100, "d": "Nessun danno: l'hardware torna in magazzino, il lancio conta come fallito."})
	elif not v.fl.get("ritorno", false) and not ps in RITORNO and not ps in ["passeggiata", "decluna", "attluna", "attracco2"]:
		sc.append({"k": "rientra", "t": "Annulla e torna", "p": 100, "d": "Missione fallita a metà prezzo, ma l'equipaggio prende la via di casa."})
	u.scena = "problema"; v.attesa = {"tipo": "crisi", "i": v.i, "lett": l, "scelte": sc}
	return true
static func _scelta_crisi(m: Motore, v: Dictionary, k: int) -> String:
	var a: Dictionary = v.attesa; var u: Dictionary = v.ult
	if k < 0 or k >= a.scelte.size(): return "Scelta non valida."
	var q: Dictionary = a.scelte[k]; v.erase("attesa")
	match str(q.k):
		"ripara", "rischia":
			var t := m.d(100); var ok: bool = t <= int(q.p)
			u.righe.append("%s: tiro %d su %d, %s." % ["Riparazione" if q.k == "ripara" else "Si prosegue", t, q.p, "funziona" if ok else "non basta"])
			if ok:
				u.ok = true; u.scena = "ok" if u.passo == "decollo" else "problema"; u.risolto = true
				if q.k == "rischia": v.malus = int(v.malus) + 8
				else: v.toppe = int(v.get("toppe", 0)) + 1
				if u.passo == "aggancio": v.salvati = true
			else: _guasto(m, v, u, a.lett)
		"ferma":
			v.fallita = true; v.fin = true; v.prudente = true; u.grav = 2; u.scena = "rinvio"; u.righe.append("Conto alla rovescia fermato: si smonta tutto.")
			for p in m.pezzi(v.m): m.g(v.i).scorte[p] = m.scorta(v.i, p) + 1
		"rientra": v.prudente = true; annulla(m, v, "Il direttore di volo richiama l'equipaggio.")
	var ps: String = u.passo
	if ps == "allunaggio" and not v.fallita and not v.cata and not v.get("toccato", false): m.cambia(v.i, "foto", 15); v.toccato = true
	if ps == "discesa" and not v.fallita: v.disceso = true
	v.storia.pop_back(); _dopo(m, v); return ""

static func _effetti(m: Motore, v: Dictionary, u: Dictionary, passo: String) -> void:
	var i: int = v.i
	if passo in ["attracco", "attracco2", "aggancio"] and m.ha(i, "att"):
		m.cambia(i, "att", 15 if u.ok else 5, 98)
		u.righe.append("Esperienza di attracco: ora %d%%." % m.sic(i, "att"))
	if v.fallita and v.fin: return
	if passo == "attluna" and (u.ok or not v.fallita): m.cambia(i, "foto", 5)
	if passo == "allunaggio" and not v.fallita and not v.cata: m.cambia(i, "foto", 15); v.toccato = true
	if passo == "discesa" and not v.fallita: v.disceso = true
	if v.m.tipo == "mod" and passo == "acceso" and u.ok: m.s.orbita[str(i)] = true

static func _dopo(m: Motore, v: Dictionary) -> void:
	v.storia.append({"p": v.ult.passo, "g": v.ult.grav, "ok": v.ult.ok})
	if v.umana and v.eq.is_empty() and not v.has("attesa") and v.m.tipo != "socc": v.fin = true
	if v.fin: return
	if v.has("attesa"): return
	if v.k >= v.passi.size(): v.fin = true; return
	# capsula verso un modulo lanciato a parte: serve che sia davvero in orbita
	if prossimo(v) == "acceso" and v.m.get("sep", false):
		v.k += 1
		if not m.s.orbita.get(str(v.i), false):
			v.ult.righe.append("Il modulo d'attracco non è in orbita: attracco impossibile."); v.fallita = true
			if prossimo(v) == "attracco": v.k += 1

# ------------------------------------------------------------------ conseguenze comuni
static func annulla(m: Motore, v: Dictionary, testo: String) -> void:
	var u: Dictionary = v.ult; var ps: String = u.passo
	v.fallita = true; u.grav = maxi(2, int(u.grav)); u.scena = "annullato" if u.scena in ["ok", "problema"] else u.scena
	if testo != "": u.righe.append(testo)
	if v.fl.get("ritorno", false): return       # gia' sulla via di casa
	v.fl.ritorno = true
	match ps:
		"decollo", "orbita": v.passi = v.passi.slice(0, v.k) + ["rientro", "recupero"]
		"attivita", "acceso", "attracco", "eva", "rotta": v.passi = v.passi.slice(0, v.k) + CASA
		"viaggio", "orbluna", "attluna": v.passi = v.passi.slice(0, v.k) + RITORNO
		"discesa", "foto", "allunaggio":
			v.passi = v.passi.slice(0, v.k) + ([] if v.m.caps == "h" else ["attracco2"]) + RITORNO
		"passeggiata": pass       # dal suolo si riparte comunque con il modulo

static func _catastrofe(m: Motore, v: Dictionary, testo: String) -> void:
	var u: Dictionary = v.ult
	u.righe.append(testo); u.grav = 3; v.cata = v.umana; v.fallita = true
	if v.colpa == "": v.colpa = u.prog
	if u.scena in ["ok", "problema", "annullato"]: u.scena = "perso"
	for a in bordo(v).duplicate(): _muore(m, v, a)
	v.lem = []
	if v.eq.is_empty() or not v.umana: v.fin = true
	elif v.get("giu", false):       # il modulo e' perduto, la capsula in orbita torna a casa
		v.giu = false; v.fl.ritorno = true
		v.passi = v.passi.slice(0, v.k) + RITORNO
		u.righe.append("Chi era rimasto in orbita deve tornare da solo.")

static func _muore(m: Motore, v: Dictionary, a: int) -> void:
	var q := m.astro(v.i, a)
	if q.is_empty(): return
	v.morti.append(q.nome); m.g(v.i).morti.append(q.nome); m.g(v.i).astro.erase(q)
	v.eq.erase(a); v.lem.erase(a); m.g(v.i).perdite += 1

static func _prova_tutti(m: Motore, v: Dictionary, muore: int, ferito: int) -> int:
	var u: Dictionary = v.ult; var md := 0
	for a in bordo(v).duplicate():
		var n: String = m.astro(v.i, a).get("nome", "")
		if muore > 0 and m.d(100) <= muore: _muore(m, v, a); md += 1; u.righe.append("%s non ce l'ha fatta." % n); continue
		if ferito > 0 and m.d(100) <= ferito:
			m.g(v.i).astro.erase(m.astro(v.i, a)); v.eq.erase(a); v.lem.erase(a); v.feriti = int(v.get("feriti", 0)) + 1
			u.righe.append("%s è ferito e lascia il programma." % n)
		elif muore > 0 or ferito > 0: u.righe.append("%s sta bene." % n)
	if md > 0:
		v.cata = true; v.fallita = true; u.grav = 3
		if v.colpa == "": v.colpa = u.prog
	return md

static func _rampa(m: Motore, v: Dictionary, costo: int) -> void:
	var r: Array = m.g(v.i).rampe
	for k in r.size():
		if int(r[k]) == 0: r[k] = costo; return

static func _bloccati(m: Motore, v: Dictionary, testo: String) -> void:
	var u: Dictionary = v.ult; var ps: String = u.passo
	u.righe.append(testo); u.grav = 3; u.scena = "bloccato"; v.fallita = true
	if v.colpa == "": v.colpa = u.prog
	var dove := "luna" if v.get("giu", false) or (v.m.get("caps", "") == "h" and ps == "decluna") else ("orbita" if ps in ["orbita", "attivita", "attterra", "deorb", "attracco", "eva"] else ("orbluna" if ps in ["orbluna", "attluna", "attracco2"] else "viaggio"))
	v.persi = bordo(v).duplicate(); v.dove = dove
	if m.s.opz.soccorsi and v.m.tipo != "socc":
		var c: Array = []
		for i in [v.i] + m.ordine_budget():
			if not i in c and not soccorso(m, i, dove, v.persi.size()).is_empty(): c.append(i)
		if c.size():
			v.attesa = {"tipo": "soccorso", "i": c[0], "coda": c, "scelte": ["Lancia il soccorso", "Non posso rischiare"]}; return
	_abbandonati(m, v)

static func _abbandonati(m: Motore, v: Dictionary) -> void:
	v.ult.righe.append("Nessun soccorso può raggiungerli."); v.cata = true
	for a in v.persi: _muore(m, v, a)
	v.persi = []
	if v.eq.is_empty(): v.fin = true
	else:
		v.giu = false; v.fl.ritorno = true; v.passi = v.passi.slice(0, v.k) + RITORNO

## equipaggiamento per un soccorso immediato, se il giocatore ce l'ha
static func soccorso(m: Motore, i: int, dove: String, n: int) -> Dictionary:
	var g := m.g(i); var fonti: Array = [{}]
	var riservati := {}; var occupati: Array = m.s.volo.get("eq", []).duplicate()
	for l in m.s.lanci:
		if l.i == i and not l.get("arrivo", false):
			fonti.push_front(l); occupati.append_array(l.m.get("eq", []))
			for p in m.pezzi(l.m): riservati[p] = riservati.get(p, 0) + 1
	for l in fonti:
		var disp := func(p: String) -> bool:
			return m.ha(i, p) and (m.scorta(i, p) > int(riservati.get(p, 0)) or (not l.is_empty() and p in m.pezzi(l.m)))
		for c in ["h", "c", "f", "b"]:
			if not disp.call(c) or int(Dati.PROG[c].posti) < n + 1: continue
			var x := {"tipo": "socc", "caps": c, "umana": true, "dove": dove, "n": n}
			var kick: bool = dove != "orbita" and c in ["b", "f"]
			if kick and not disp.call("F"): continue
			if kick: x.kick = true
			if dove == "luna" and c != "h":
				if n > 1 or not disp.call("d") or not m.ha(i, "att"): continue
				x.mod = "d"
			for r in Dati.RAZZI:
				if not disp.call(r) or (c == "h" and r != "G") or (r == "A" and dove != "orbita"): continue
				x.razzo = r; x.erase("aus")
				if m.peso(x) > m.portata(x):
					if not disp.call("D"): continue
					x.aus = true
					if m.peso(x) > m.portata(x): continue
				var pil: Array = m.astro_pronti(i).filter(func(a): return not a.id in occupati or (not l.is_empty() and a.id in l.m.get("eq", [])))
				if pil.is_empty(): continue
				pil.sort_custom(func(a, b): return a.voli > b.voli)
				x.eq = [pil[0].id]
				if not l.is_empty(): x.pronta = true; x.lancio = m.s.lanci.find(l)
				return x
	return {}

static func scelta(m: Motore, v: Dictionary, k: int) -> String:
	var a: Dictionary = v.attesa; var u: Dictionary = v.ult
	if a.tipo == "crisi": return _scelta_crisi(m, v, k)
	if a.tipo == "foto":
		v.erase("attesa")
		if k == 0: v.fl.auto_allunaggio = "M"; u.righe.append("Si tenta il sito principale, terreno difficile.")
		else: annulla(m, v, "Allunaggio annullato: si torna in orbita.")
		_dopo(m, v); v.storia.pop_back(); return ""
	var i: int = a.i
	if k == 0:
		var x := soccorso(m, i, v.dove, v.persi.size())
		v.erase("attesa"); m.s.sosp = v
		if x.has("lancio"): m.s.lanci.remove_at(int(x.lancio))
		else: x.malus = 5
		m.s.volo = {}
		var w := crea_soccorso(m, i, x, v); m.s.volo = w
		return ""
	a.coda.pop_front()
	if a.coda.size(): a.i = a.coda[0]; return ""
	v.erase("attesa"); _abbandonati(m, v)
	_dopo(m, v); v.storia.pop_back()
	return ""

static func crea_soccorso(m: Motore, i: int, x: Dictionary, vit: Dictionary) -> Dictionary:
	var pronta: bool = x.get("pronta", false)
	var w := crea(m, {"i": i, "m": x})
	w.malus = int(x.get("malus", 0)); w.vittime = vit.persi.size(); w.vit_i = vit.i
	match str(x.dove):
		"orbita": w.passi = ["decollo", "orbita", "aggancio"] + CASA
		"viaggio": w.passi = ["decollo", "orbita", "rotta", "aggancio", "rottaterra", "viaggio2", "orbterra", "attterra"] + CASA
		"orbluna": w.passi = ["decollo", "orbita", "rotta", "viaggio", "orbluna", "aggancio"] + RITORNO
		"luna":
			w.passi = ["decollo", "orbita", "rotta", "viaggio"] + ([] if x.caps == "h" else ["attracco"]) + ["orbluna", "discesa", "foto", "allunaggio", "decluna", "attluna"] + ([] if x.caps == "h" else ["attracco2"]) + RITORNO
			w.lem = w.eq.duplicate()
	if not pronta:
		var t := m.d(100)
		w.ult = {"passo": "decollo", "prog": x.razzo, "soglia": 50, "tiro": t, "ok": t <= 50, "grav": 0 if t <= 50 else 2, "scena": "ok" if t <= 50 else "rinvio", "lett": "A",
			"righe": ["Montaggio d'emergenza: tiro %d su 50, %s." % [t, "il razzo è pronto" if t <= 50 else "non si riesce a partire"]]}
		if t > 50: w.fallita = true; w.fin = true
	return w

static func dopo_soccorso(m: Motore, v: Dictionary, w: Dictionary) -> void:
	v.ult = {"passo": v.ult.passo, "prog": v.ult.prog, "soglia": 0, "tiro": 0, "ok": false, "grav": 2, "scena": "soccorso", "lett": "", "righe": []}
	if w.get("salvati", false) and not w.cata:
		v.ult.righe.append("L'equipaggio è stato riportato a casa da %s!" % m.nome(w.i))
		for a in v.persi: v.eq.erase(a); v.lem.erase(a); m.astro(v.i, a).voli += 1
		v.persi = []
		if v.eq.is_empty(): v.fin = true
		else: v.giu = false; v.fl.ritorno = true; v.passi = v.passi.slice(0, v.k) + RITORNO
	else: _abbandonati(m, v)

# ------------------------------------------------------------------ tabelle dei guasti
static func _guasto(m: Motore, v: Dictionary, u: Dictionary, l: String) -> void:
	u.grav = maxi(1, int(u.grav)); u.scena = "problema"
	if l == "O": _t_attracco(m, v, u); return
	if not m.s.opz.avanzate: _semplice(m, v, u, "D" if l == "Q" else l); return
	match l:
		"A": _t_a(m, v, u)
		"C": _t_c(m, v, u)
		"D": _t_d(m, v, u)
		"Q": _t_q(m, v, u)
		"E": _t_e(m, v, u)
		"F", "I": _t_fi(m, v, u)
		"J": _t_fi(m, v, u)
		"G": _t_g(m, v, u, false)
		"H": _t_h(m, v, u)
		"K": _t_k(m, v, u)
		"L": _t_l(m, v, u)
		"M": _t_m(m, v, u)
		"N": _t_n(m, v, u)
		"P": _t_p(m, v, u)

static func _t_attracco(m: Motore, v: Dictionary, u: Dictionary) -> void:
	match str(u.passo):
		"aggancio":
			var e := int(_sic(m, v, "eva") / 2.0) if m.ha(v.i, "eva") else 0; var t := m.d(100)
			u.righe.append("Passeggiata d'emergenza: %d su %d%s" % [t, e, ", sono a bordo!" if t <= e else ", fallita."])
			if t <= e: v.salvati = true; u.ok = true
			else: v.fallita = true; u.grav = 2
		"attracco2":
			var e := int(_sic(m, v, "eva") / 2.0) if m.ha(v.i, "eva") else 0; var t := m.d(100)
			u.righe.append("Attracco impossibile. Passeggiata d'emergenza: %d su %d%s" % [t, e, ", tutti nella capsula!" if t <= e else ", fallita."])
			if t > e:
				v.giu = true; v.ult.prog = "att"; _bloccati(m, v, "Chi è nel modulo resta in orbita lunare."); v.dove = "orbluna"
		_:
			if v.m.tipo == "all":
				v.fallita = true; v.fl.ritorno = true; u.grav = 2; u.scena = "annullato"
				u.righe.append("Senza modulo niente allunaggio: si prosegue come orbita lunare, missione fallita.")
				v.passi = v.passi.slice(0, v.k) + ["orbluna", "attluna"] + RITORNO
			elif u.passo == "acceso": annulla(m, v, "Il modulo non si accende: attracco annullato.")
			else: v.fallita = true; u.grav = 2; u.scena = "annullato"; u.righe.append("Attracco mancato, missione fallita.")

static func _semplice(m: Motore, v: Dictionary, u: Dictionary, l: String) -> void:
	var c: int = SEMPLICE[l][1]; var t := m.d(100)
	if t <= c:
		u.scena = "salita" if l == "A" else "perso"
		_catastrofe(m, v, "Catastrofe: %d su %d." % [t, c]); return
	u.righe.append("Catastrofe evitata: %d, serviva oltre %d." % [t, c])
	match l:
		"A":
			u.scena = "rinvio"
			if v.m.get("rinviata", false): v.fallita = true; v.fin = true; u.grav = 2; u.righe.append("Secondo rinvio: missione annullata.")
			else: v.rinviato = true; v.fin = true; u.righe.append("Mancata accensione: si riprova alla fine del turno.")
		"C", "D":
			for a in v.eq: m.astro(v.i, a).fermo = m.s.turno + 1
			u.righe.append("Equipaggio intossicato, a terra per un anno." if l == "C" else "Fuori bersaglio: equipaggio contuso, a terra per un anno.")
			if l == "D" and v.m.caps == "f": v.navetta_persa = true
		"E": annulla(m, v, "Niente orbita: si rientra subito.")
		"F": annulla(m, v, "Missione annullata: si torna a casa.")
		"G": v.salvi = false; v.com = false; u.righe.append("Comunicazioni interrotte: niente più tiri salvezza.")
		"H":
			var altri: int = bordo(v).size() - 1; var e := _sic(m, v, "eva"); var r := m.d(100)
			if altri > 0 and r <= e: u.righe.append("Un compagno esce ad aiutare: %d su %d, salvo." % [r, e])
			else: _uno_muore(m, v, "Nessuno riesce ad aiutarlo.")
		"I": v.fl.auto_deorb = "P"; u.righe.append("Motori compromessi: l'uscita dall'orbita fallirà.")
		"J": annulla(m, v, "Allunaggio annullato, si torna." if v.m.tipo == "all" else "Orbita lunare annullata, si torna.")
		"K", "M": annulla(m, v, "Discesa interrotta: si torna alla capsula.")
		"L": v.fl.due_allunaggio = true; u.righe.append("Terreno difficile: due controlli all'allunaggio.")
		"N": _bloccati(m, v, "Il motore non parte: bloccati sulla Luna.")
		"P": v.fl.due_rientro = true; u.righe.append("Accensione irregolare: due controlli al rientro.")

static func _uno_muore(m: Motore, v: Dictionary, testo: String) -> void:
	var b := bordo(v); var u: Dictionary = v.ult
	u.righe.append(testo); u.grav = 3; u.scena = "perso_uno"; v.cata = true; v.fallita = true
	if v.colpa == "": v.colpa = u.prog
	if b.size(): _muore(m, v, b[b.size() - 1])
	if v.get("giu", false) and v.lem.is_empty():
		v.giu = false; v.fl.ritorno = true
		if v.eq.size(): v.passi = v.passi.slice(0, v.k) + RITORNO
	elif v.eq.size(): annulla(m, v, "Missione annullata.")

static func _t_a(m: Motore, v: Dictionary, u: Dictionary) -> void:
	var nav: bool = v.m.get("caps", "") == "f"; var rz: String = v.m.razzo
	var a := m.d(100)
	while rz == "A" and a >= 76 and a <= 80: a = m.d(100)
	var pre := "Tabella A, %d: " % a
	var chiudi := func(sc: String, t: String):
		u.scena = sc; u.grav = 2; v.fallita = true; v.fin = true; u.righe.append(pre + t)
	if a <= 15: chiudi.call("rinvio", "grave problema ai motori, lancio annullato.")
	elif a <= 50:
		var d := m.d(10)
		if d <= 3:
			var t := m.d(100); u.righe.append(pre + "conto fermato. Dado %d: risolto in giornata." % d); u.ripresa = true
			u.righe.append("Nuovo controllo: %d su %d." % [t, u.soglia])
			if t <= int(u.soglia): u.ok = true; u.scena = "ok"; u.grav = 1
			else: _t_a(m, v, u)
		elif d <= 7:
			u.scena = "rinvio"; v.rinviato = true; v.fin = true; u.righe.append(pre + "conto fermato. Dado %d: si riprova a fine turno con sicurezza -8." % d)
		else: m.cambia(v.i, rz, -20); chiudi.call("rinvio", "conto fermato. Dado %d: seri danni ai motori, sicurezza -20." % d)
	elif a <= 60:
		var d := m.d(10)
		if d <= 7:
			var e := m.d(10)
			if e <= 8: u.accensione = true; chiudi.call("rinvio", "mancata accensione. Equipaggio fuori, razzo spento.")
			else: m.cambia(v.i, rz, -10); _rampa(m, v, 15); chiudi.call("esplosione", "mancata accensione, poi esplosione: colpita la squadra a terra. Sicurezza -10, rampa da riparare.")
		else: u.scena = "esplosione"; _rampa(m, v, 15); _catastrofe(m, v, pre + "mancata accensione. Dado %d: esplosione, equipaggio perduto." % d)
	elif a <= 70: chiudi.call("incendio", "piccolo incendio in rampa, spento. Equipaggio salvo.")
	elif a <= 75:
		var d := m.d(10)
		if d <= 7:
			chiudi.call("incendio" if nav else "espulsione", "grande incendio. Dado %d: %s." % [d, "navetta distrutta, equipaggio fuori" if nav else "capsula espulsa"])
			v.navetta_persa = true; _prova_tutti(m, v, 0, 40 if nav else 50)
		else: u.scena = "esplosione"; _catastrofe(m, v, pre + "grande incendio. Dado %d: esplode prima dell'espulsione." % d)
	elif a <= 80:
		if nav: _t_a_nav(m, v, u, pre); return
		var d := m.d(10)
		if d <= 6:
			chiudi.call("espulsione", "mancata separazione. Dado %d: la capsula si stacca e scende." % d)
			u.in_volo = true; v.fin = false; _t_d(m, v, u); u.scena = "espulsione" if u.grav < 3 else "salita"; v.fallita = true; v.fin = true
		else:
			var e := m.d(10); u.in_volo = true
			if e <= 9: u.scena = "salita"; _catastrofe(m, v, pre + "mancata separazione. La capsula cade con il razzo.")
			else: chiudi.call("salita", "mancata separazione. La capsula precipita."); _prova_tutti(m, v, 80, 70)
	elif a <= 90:
		var d := m.d(10)
		_rampa(m, v, 25)
		if d <= 8 or nav: u.scena = "esplosione"; _catastrofe(m, v, pre + "palla di fuoco in rampa. Impianto distrutto.")
		else:
			var e := m.d(10)
			if e <= 4: u.para = "bruciato"; chiudi.call("espulsione", "esplosione, capsula espulsa con i paracadute bruciati."); _prova_tutti(m, v, 80, 70)
			elif e <= 8: chiudi.call("espulsione", "esplosione, espulsione perfetta."); _prova_tutti(m, v, 0, 20)
			else: u.para = "chiuso"; u.scena = "espulsione"; _catastrofe(m, v, pre + "capsula espulsa, ma i paracadute non si aprono.")
	else: u.scena = "salita"; _catastrofe(m, v, pre + "esplosione durante la salita.")

static func _t_a_nav(m: Motore, v: Dictionary, u: Dictionary, pre: String) -> void:
	var t := m.d(100); u.in_volo = true
	if t >= 28 and t <= 43:
		if m.d(100) > 60:
			u.scena = "salita"; v.fallita = true; v.fin = true; u.grav = 2; v.navetta_persa = true
			u.righe.append(pre + "motori spenti, la navetta cade in mare."); _prova_tutti(m, v, 75, 0); return
		u.righe.append(pre + "motori spenti, si tenta una pista d'oltremare."); t = 20
	if t <= 11: u.scena = "salita"; _catastrofe(m, v, pre + "rotta verso una zona abitata: autodistruzione.")
	elif t <= 27:
		if m.d(100) <= 50: u.scena = "annullato"; u.grav = 2; v.fallita = true; v.fin = true; u.righe.append("Atterraggio d'emergenza riuscito.")
		else: u.scena = "salita"; _catastrofe(m, v, "Atterraggio d'emergenza fallito.")
	elif t <= 69:
		v.fallita = true; u.grav = 2; v.fl.ritorno = true; v.passi = v.passi.slice(0, v.k) + ["recupero"]
		u.scena = "ok"; u.righe.append(pre + "motori spenti: una sola orbita bassa, poi a terra.")
	else:
		u.scena = "ok"; u.righe.append(pre + "orbita troppo bassa per gli attracchi, ma si può proseguire.")
		if v.m.get("attr", false): v.fallita = true; u.grav = 2; v.passi = v.passi.filter(func(p): return not p in ["acceso", "attracco"])
		if v.m.tipo != "orb" and v.m.tipo != "sub": v.fallita = true; v.fl.ritorno = true; v.passi = ["decollo", "orbita", "attivita"] + CASA

static func _t_c(m: Motore, v: Dictionary, u: Dictionary) -> void:
	var t := m.d(100); var pre := "Tabella C, %d: " % t
	if t <= 12: v.fl.rec = 25; u.righe.append(pre + "scudo termico allentato: 25 in meno al recupero.")
	elif t <= 85: u.scena = "brucia"; v.navetta_persa = true; _catastrofe(m, v, pre + "lo scudo cede, il veicolo si disintegra.")
	else:
		u.righe.append(pre + "fumi tossici in cabina."); var male := false
		for a in bordo(v).duplicate():
			var d := m.d(10); var n: String = m.astro(v.i, a).nome
			if d <= 2: u.righe.append("%s sta bene." % n)
			elif d <= 7:
				male = true
				if m.d(100) <= 50: m.g(v.i).astro.erase(m.astro(v.i, a)); v.eq.erase(a); v.feriti = int(v.get("feriti", 0)) + 1; u.righe.append("%s è intossicato e lascia il programma." % n)
				else: u.righe.append("%s è intossicato, si riprenderà." % n)
			else: _muore(m, v, a); v.cata = true; u.righe.append("%s non ce l'ha fatta." % n); u.grav = 3; v.fallita = true; v.colpa = u.prog
		if male: v.fallita = true; u.grav = maxi(2, u.grav); m.g(v.i).prog[u.prog].f = int(m.sic(v.i, u.prog) / 2.0)
		if v.eq.is_empty(): v.fin = true

static func _t_d(m: Motore, v: Dictionary, u: Dictionary) -> void:
	var t := m.d(100); var pre := "Tabella D, %d: " % t
	if t <= 15: u.righe.append(pre + "portello duro e mal di mare, tutto bene.")
	elif t <= 30:
		u.righe.append(pre + "ammaraggio fuori vista."); u.scena = "fuori_rotta"
		if m.d(100) <= 80: u.righe.append("Una lunga attesa, poi il recupero.")
		else: u.scena = "affonda"; _catastrofe(m, v, "La capsula non viene mai ritrovata.")
	elif t <= 55:
		var d := m.d(10)
		if d <= 3: u.righe.append(pre + "portello bloccato: si apre con la fiamma ossidrica.")
		elif d <= 8:
			u.scena = "affonda"; u.grav = 2; v.fallita = true; u.righe.append(pre + "la capsula imbarca acqua e affonda."); _prova_tutti(m, v, 20, 0)
		else: u.scena = "affonda"; _catastrofe(m, v, pre + "il collare non si gonfia: la capsula affonda subito.")
	elif t <= 70:
		u.righe.append(pre + "paracadute attorcigliato, impatto duro."); u.scena = "impatto"
		var prima: int = v.get("feriti", 0); _prova_tutti(m, v, 0, 50)
		if int(v.get("feriti", 0)) > prima: v.fallita = true; u.grav = maxi(2, u.grav)
		if m.d(10) > 5:
			if m.d(10) <= 8: u.scena = "affonda"; _catastrofe(m, v, "La capsula squarciata affonda con chi è a bordo.")
			else:
				v.fallita = true; u.grav = 2; u.righe.append("Escono per un soffio, tutti gravemente feriti.")
				for a in v.eq.duplicate(): m.g(v.i).astro.erase(m.astro(v.i, a)); v.eq.erase(a)
				var c: String = v.m.caps; m.g(v.i).prog[c].f = int(m.sic(v.i, c) / 2.0); v.fin = true
	else: u.scena = "impatto"; _catastrofe(m, v, pre + "nessun paracadute si apre.")

static func _t_q(m: Motore, v: Dictionary, u: Dictionary) -> void:
	var t := m.d(100); var pre := "Tabella Q, %d: " % t; var c: String = v.m.caps
	var danno := func(x: int, f: int, dist: bool, mm: int):
		v.fallita = true; u.grav = maxi(2, u.grav); m.cambia(v.i, c, -x)
		if dist: v.navetta_persa = true; u.scena = "impatto"
		_prova_tutti(m, v, mm, f)
	if t <= 25: u.righe.append(pre + "scoppia una gomma, ma si atterra bene.")
	elif t <= 35:
		if m.d(10) <= 7: u.righe.append(pre + "carrello bloccato: si esce un po' di pista, nessun danno.")
		else: u.righe.append(pre + "urto contro i mezzi di pista."); danno.call(50, 0, false, 0)
	elif t <= 50:
		if m.d(100) <= 75:
			if m.d(10) <= 7: u.righe.append(pre + "piccolo incendio al motore, spento.")
			else: u.righe.append(pre + "incendio al motore."); danno.call(35, 50, false, 0)
		else: u.righe.append(pre + "grande incendio: navetta distrutta."); danno.call(0, 0, true, 50)
	elif t <= 64:
		var e := m.d(100)
		if e <= 60: u.righe.append(pre + "atterraggio duro, carrello danneggiato."); danno.call(35, 0, false, 0)
		elif e <= 75: u.righe.append(pre + "carrello distrutto, navetta da buttare."); danno.call(50, 80, true, 0)
		else: u.scena = "impatto"; v.navetta_persa = true; _catastrofe(m, v, pre + "la navetta si schianta ed esplode.")
	elif t <= 83:
		var e := m.d(100)
		if e <= 70: u.righe.append(pre + "freni da riparare, atterraggio buono.")
		else: u.righe.append(pre + "freni ceduti, gravi danni."); danno.call(50, 30, false, 0)
	elif t <= 95:
		var e := m.d(100); var alt := t <= 89
		if e <= 30: u.righe.append(pre + ("si atterra sulla pista di riserva." if alt else "turbolenza, si atterra bene."))
		elif e <= 55: u.righe.append(pre + "atterraggio con danni."); danno.call(35, 30 if alt else 0, false, 0)
		elif e <= 75: u.righe.append(pre + "navetta distrutta sulla pista."); danno.call(0, 0, true, 50)
		elif alt: u.righe.append(pre + "la navetta non arriva alla pista."); danno.call(0, 0, true, 90)
		else: u.scena = "impatto"; v.navetta_persa = true; _catastrofe(m, v, pre + "la tempesta abbatte la navetta.")
	else: u.scena = "impatto"; v.navetta_persa = true; _catastrofe(m, v, pre + "comandi bloccati, la navetta si schianta.")

static func _t_e(m: Motore, v: Dictionary, u: Dictionary) -> void:
	var t := m.d(100); var pre := "Tabella E, %d: " % t; var torna: bool = u.passo == "orbterra"
	if t <= 40:
		if torna: _bloccati(m, v, pre + "il motore tace: bloccati fra la Luna e la Terra.")
		else: annulla(m, v, pre + "spinta insufficiente, si ricade nell'atmosfera.")
	elif t <= 85: _casa_subito(m, v, u); v.fl.auto_rientro = "C"; annulla(m, v, pre + "veicolo fuori controllo, rientro incontrollato.")
	else:
		var d := m.d(10)
		if d <= 3: annulla(m, v, pre + "i computer correggono, ma la missione è annullata.")
		elif d <= 6: _casa_subito(m, v, u); v.fl.auto_rientro = "C"; annulla(m, v, pre + "motore spento d'autorità, si rientra alla cieca.")
		else: u.scena = "brucia"; _catastrofe(m, v, pre + "l'ugello impazzisce, il veicolo si spezza.")

static func _casa_subito(m: Motore, v: Dictionary, u: Dictionary) -> void:
	v.fl.ritorno = true; v.passi = v.passi.slice(0, v.k) + ["rientro", "recupero"]

static func _t_fi(m: Motore, v: Dictionary, u: Dictionary) -> void:
	var t := m.d(100); var pre := "Tabella %s, %d: " % [u.lett, t]
	if t > 85: _catastrofe(m, v, pre + "un incendio divampa a bordo."); return
	var d := m.d(10)
	if d <= 3: u.righe.append(pre + "accensione in ritardo, ma la spinta è buona.")
	elif d <= 6: annulla(m, v, pre + "riparato con mezzi di fortuna: missione annullata.")
	else: _bloccati(m, v, pre + "il motore non riparte. Equipaggio bloccato.")

static func _t_g(m: Motore, v: Dictionary, u: Dictionary, buio: bool) -> void:
	var t := m.d(100)
	while buio and t >= 13 and t <= 25: t = m.d(100)
	var s := m.d(100); var pre := "Tabella G, %d e %d: " % [t, s]; var esp := _esperti(m, v); var casa := prossimo(v) == "deorb"
	if t <= 12:
		if s <= 25: u.righe.append(pre + "strumenti in avaria, subentra la riserva.")
		elif s <= 50 and esp: u.righe.append(pre + "strumenti riparati dall'equipaggio.")
		elif s <= 75 and v.com and m.d(10) <= 6: u.righe.append(pre + "strumenti riparati con l'aiuto del controllo a terra.")
		elif not v.com: v.fl.auto_rientro = "C"; u.righe.append(pre + "strumenti persi e nessuna voce da terra: il rientro sarà incontrollato.")
		elif m.d(10) <= 4: u.righe.append(pre + "strumenti persi: guida il controllo a terra.")
		else: annulla(m, v, pre + "strumenti persi, missione annullata.")
	elif t <= 25:
		if s <= 25: u.righe.append(pre + "calo di corrente, subentra la riserva.")
		elif s <= 60 and int(v.elettr) == 0:
			v.elettr = 1
			if m.d(10) <= 4: annulla(m, v, pre + "corrente ripristinata, ma a terra non si fidano: missione annullata.")
			else: u.righe.append(pre + "corrente ripristinata dall'equipaggio.")
		else:
			if s > 95: u.righe.append(pre + "blackout totale, e non è finita."); _t_g(m, v, u, true)
			if not v.fin and not v.has("attesa"): _bloccati(m, v, pre + "blackout definitivo: ossigeno per due giorni.")
	elif t <= 42:
		if s <= 25: u.righe.append(pre + "radio muta, subentra la riserva.")
		elif s <= 60 and esp: u.righe.append(pre + "radio riparata dall'equipaggio.")
		else: v.com = false; annulla(m, v, pre + "contatti persi per sempre, missione annullata.")
	elif t <= 54:
		if s <= 25: u.righe.append(pre + "razzetti di manovra, subentra la riserva.")
		elif s <= 50 and esp: u.righe.append(pre + "razzetti riparati dall'equipaggio.")
		elif s > 95: _catastrofe(m, v, pre + "un arco elettrico incendia la cabina.")
		else:
			var ok := false
			if s <= 75 and v.com and m.ha(v.i, "eva"):
				var r := m.d(100); ok = r <= _sic(m, v, "eva") and m.d(10) <= 6
				u.righe.append("Riparazione all'esterno: %s." % ("riuscita" if ok else "fallita"))
			if not ok: v.fl.retro = true; u.righe.append(pre + "razzetti persi: l'assetto per il rientro sarà una lotteria.")
	elif t <= 68:
		if s <= 25: u.righe.append(pre + "solo un indicatore del carburante impazzito.")
		elif s <= 50:
			if m.d(10) <= 6: u.righe.append(pre + "una cella a combustibile si assesta da sola.")
			else: annulla(m, v, pre + "una cella a combustibile muore, missione annullata.")
		elif s <= 75: annulla(m, v, pre + "perdita di propellente, missione annullata.")
		elif m.d(10) <= 3: annulla(m, v, pre + "serbatoio surriscaldato, missione annullata.")
		elif m.d(10) <= 4: _bloccati(m, v, pre + "esplode un serbatoio d'ossigeno: nave alla deriva.")
		else: _catastrofe(m, v, pre + "esplode un serbatoio, fiamme in cabina.")
	elif t <= 85:
		if s <= 25: u.righe.append(pre + "spie dei motori appena fuori scala.")
		elif s <= 50: annulla(m, v, pre + "capriccio del computer, missione annullata.")
		elif s <= 75: _bloccati(m, v, pre + "i motori non si accendono più.")
		else: _catastrofe(m, v, pre + "i motori esplodono.")
	elif t <= 96:
		if s <= 25: u.righe.append(pre + "filtri dell'aria un po' intasati.")
		elif s <= 50:
			if m.d(10) <= 5: u.righe.append(pre + "troppa anidride carbonica, filtro improvvisato con successo.")
			else: annulla(m, v, pre + "troppa anidride carbonica, missione annullata.")
		elif not casa: _catastrofe(m, v, pre + "la cabina perde aria, troppo lontano da casa.")
		elif s <= 75: u.righe.append(pre + "la cabina perde aria: si rientra appena in tempo.")
		else: annulla(m, v, pre + "cabina depressurizzata."); _prova_tutti(m, v, 20, 0)
	else:
		if s <= 25:
			if m.d(10) > 8: annulla(m, v, pre + "acqua contaminata, equipaggio malato: si torna.")
			else: u.righe.append(pre + "acqua dal sapore orribile, ma si tira avanti.")
		elif s <= 50: annulla(m, v, pre + "riciclo dell'acqua rotto, missione annullata.")
		elif s <= 75 and m.d(10) <= 3: u.righe.append(pre + "raffreddamento riparato.")
		else: annulla(m, v, pre + "problemi di bordo, missione annullata.")

static func _t_h(m: Motore, v: Dictionary, u: Dictionary) -> void:
	var t := m.d(100); var pre := "Tabella H, %d: " % t
	var via := func(x: String): annulla(m, v, pre + x)
	var aiuto := func() -> bool: return bordo(v).size() > 1 and m.d(100) <= _sic(m, v, "eva")
	if t <= 37:
		if m.d(10) <= 4: u.righe.append(pre + "tuta riparata al volo, passeggiata riuscita.")
		else:
			if t <= 12: m.cambia(v.i, "eva", -20)
			via.call("problemi alla tuta, passeggiata annullata." if t > 12 else "raffreddamento della tuta rotto. Sicurezza delle tute -20.")
	elif t <= 63:
		var s := m.d(100)
		if s <= 85: u.righe.append(pre + "fatica enorme, ma la passeggiata è completata.")
		elif bordo(v).size() > 1:
			if aiuto.call(): via.call("esausto, riportato dentro da un compagno.")
			else: _uno_muore(m, v, pre + "esausto, il compagno non lo raggiunge.")
		elif m.d(10) <= 7: via.call("esausto, rientra da solo a fatica.")
		else: _uno_muore(m, v, pre + "perde i sensi fuori dalla nave.")
	elif t <= 76:
		if m.d(10) <= 5: via.call("la tuta perde aria, passeggiata annullata.")
		else:
			var d := m.d(10)
			if d <= 3: via.call("grossa perdita, rientra appena in tempo.")
			elif d <= 7 and aiuto.call(): via.call("grossa perdita, lo salva un compagno.")
			else: _uno_muore(m, v, pre + "la tuta perde tutto l'ossigeno.")
	elif t <= 86:
		if m.d(10) <= 8: u.righe.append(pre + "incastrato nel portello, poi tutto bene.")
		else: _uno_muore(m, v, pre + "la tuta si strappa nel portello.")
	elif t <= 94:
		if m.d(10) <= 3: via.call("la camera stagna non si apre, passeggiata annullata.")
		elif m.d(10) <= 3: u.righe.append(pre + "camera stagna bloccata, riparata da fuori.")
		else: _uno_muore(m, v, pre + "chiuso fuori, l'ossigeno finisce.")
	elif m.d(10) <= 8: u.righe.append(pre + "il portello si chiude solo a spallate.")
	else: _bloccati(m, v, pre + "il portello non si chiude: rientrare è impossibile.")

static func _t_k(m: Motore, v: Dictionary, u: Dictionary) -> void:
	var t := m.d(100); var pre := "Tabella K, %d: " % t
	if t > 60: u.righe.append(pre + "accensione buona, si scende."); return
	if m.d(10) <= 6: annulla(m, v, pre + "il motore si spegne: si torna alla capsula.")
	else: v.fl.auto_allunaggio = "M"; u.righe.append(pre + "spinta scarsa: l'allunaggio sarà critico.")

static func _t_l(m: Motore, v: Dictionary, u: Dictionary) -> void:
	var t := m.d(100); var pre := "Tabella L, %d: " % t; var d := m.d(10)
	if t <= 25 or (t <= 50 and d <= 6) or (t > 50 and t <= 75 and d <= 4) or (t > 75 and d <= 2): u.righe.append(pre + "c'è un sito adatto, si scende.")
	elif t <= 50 or (t > 75 and d <= 4): v.fl.due_allunaggio = true; u.righe.append(pre + "sito accidentato: due controlli all'allunaggio.")
	elif t <= 75:
		u.righe.append(pre + "anche il sito di riserva è accidentato.")
		v.attesa = {"tipo": "foto", "i": v.i, "scelte": ["Tenta il sito principale", "Annulla e torna in orbita"]}
	elif d <= 7: annulla(m, v, pre + "nessun sito praticabile, allunaggio annullato.")
	else: u.scena = "schianto"; _catastrofe(m, v, pre + "terreno impossibile, il modulo si schianta.")

static func _t_m(m: Motore, v: Dictionary, u: Dictionary) -> void:
	var t := m.d(100); var pre := "Tabella M, %d: " % t; var d := m.d(10)
	var ko := func(x: String): u.scena = "schianto"; _catastrofe(m, v, pre + x)
	if t <= 25:
		if d <= 8: annulla(m, v, pre + "retrorazzi in avaria, si risale in orbita.")
		else: ko.call("retrorazzi muti, il modulo si schianta.")
	elif t <= 75:
		if d <= 5: u.righe.append(pre + "atterraggio duro, ma i sistemi funzionano.")
		elif d <= 8: v.fl.auto_decluna = "N"; u.righe.append(pre + "atterraggio violento: ripartire sarà un azzardo.")
		else: ko.call("il modulo si schianta al suolo.")
	elif d <= 3: u.righe.append(pre + "manovra ripresa in extremis, sito raggiunto.")
	elif d <= 7:
		if m.d(10) <= 4: u.righe.append(pre + "l'equipaggio trova una radura fra i massi.")
		else: v.fl.auto_decluna = "N"; u.righe.append(pre + "terreno accidentato, modulo danneggiato: ripartire sarà un azzardo.")
	else: ko.call("il modulo si ribalta sul bordo di un cratere.")

static func _t_n(m: Motore, v: Dictionary, u: Dictionary) -> void:
	var t := m.d(100); var pre := "Tabella N, %d: " % t
	if t <= 25: u.righe.append(pre + "errore di programma corretto, si parte.")
	elif t <= 50 and m.d(10) <= 3: u.righe.append(pre + "motore riparato, si parte.")
	elif t > 50 and t <= 70 and m.d(100) <= 25: u.righe.append(pre + "poca spinta, ma basta.")
	elif t <= 80: _bloccati(m, v, pre + "il motore non risponde: bloccati sulla Luna.")
	else: u.scena = "schianto"; _catastrofe(m, v, pre + "il modulo esplode al decollo.")

static func _t_p(m: Motore, v: Dictionary, u: Dictionary) -> void:
	var t := m.d(100); var pre := "Tabella P, %d: " % t
	if t > 60: u.righe.append(pre + "accensione buona, si rientra."); return
	var d := m.d(10)
	if d <= 6: _bloccati(m, v, pre + "motore spento, bloccati in orbita.")
	elif d <= 9: v.fl.auto_recupero = "Q" if v.m.caps == "f" else "D"; u.righe.append(pre + "spinta scarsa: il recupero sarà fuori controllo.")
	else: v.fl.auto_rientro = "C"; u.righe.append(pre + "orbita in caduta, rientro incontrollato.")

# ------------------------------------------------------------------ fine del volo
static func categorie(m: Motore, v: Dictionary) -> Array:
	var x: Dictionary = v.m; var c: Array = []
	match str(x.tipo):
		"sat", "flyby", "sonda", "marte", "venere": return [x.tipo]
		"mod": return []
		"socc": return ["socc"]
	if not v.umana: return []
	c.append("uomo")
	if x.tipo != "sub": c.append(x.tipo)
	if x.get("attr", false): c.append("attr_int" if x.has("con") else "attr")
	if x.get("eva", false): c.append("pass_sp")
	if x.caps == "b": c.append("due")
	if x.caps in ["c", "f"]: c.append("tre")
	if x.caps == "h": c.append("quattro")
	if x.caps == "f": c.append("navetta")
	if x.has("con"): c.append("eq_int")
	return c

static func chiudi(m: Motore, v: Dictionary) -> void:
	var i: int = v.i; var g := m.g(i); var x: Dictionary = v.m
	for p in v.usati:
		if not g.prog.has(p): continue
		var q: Dictionary = g.prog[p]
		q.erase("temp")
		if not p in ["att", "foto"] and int(q.get("esp", 0)) != m.s.turno:
			q.esp = m.s.turno; m.cambia(i, p, 1, m.maxe(i, p))
	if v.get("rinviato", false): return
	if v.cata and v.colpa != "" and not v.colpa in ["att", "foto"] and g.prog.has(v.colpa):
		var f := m.iniziale(i, v.colpa)
		if m.s.opz.reborn:          # la commissione d'inchiesta: si perde terreno, si impara qualcosa
			f = maxi(f, m.sic(i, v.colpa) - 12); g.prog[v.colpa].extra = mini(6, int(g.prog[v.colpa].get("extra", 0)) + 2)
		if f < m.sic(i, v.colpa):
			m.diario("%s: %s riparte da %d%%." % [g.nome, Dati.PROG[v.colpa].n.to_lower(), f], i); g.prog[v.colpa].f = f
	if x.get("caps", "") == "f" and not v.get("navetta_persa", false) and v.eq.size() and not v.cata: g.scorte.f = m.scorta(i, "f") + 1; g.navette += 1
	for a in v.eq: m.astro(i, a).voli += 1
	var cat := categorie(m, v); var con: int = x.get("con", -1); var nomem: String = Dati.MISS[x.tipo].n if Dati.MISS.has(x.tipo) else "Soccorso"
	var fem: bool = x.tipo in ["sonda", "orbl"]
	if x.tipo in ["marte", "venere"] and not v.arrivo and not v.fallita:
		m.s.planetarie.append({"i": i, "m": x, "arrivo": m.s.turno + (2 if m.s.opz.semestri else 1)})
		g.storia.append({"a": m.s.anno, "t": x.tipo, "ok": 2}); v.premi.append(["In viaggio, arrivo l'anno prossimo", 0]); return
	var ok: bool = not v.fallita and not v.cata
	if x.tipo == "socc": ok = v.get("salvati", false) and not v.cata
	if x.tipo == "marte" or x.tipo == "venere": g.storia = g.storia.filter(func(z): return not (z.t == x.tipo and z.ok == 2))
	g.storia.append({"a": m.s.anno, "t": x.tipo, "ok": 1 if ok else (3 if v.cata else 0)})
	if ok:
		if x.tipo in Dati.TAPPE and (v.umana or not x.tipo in Dati.UMANE): g.fatti["t_" + x.tipo] = 1
		var tot := 0
		for c in cat:
			var q := m.assegna(i, c); tot += q
			if q: v.premi.append([Dati.BONUS[c][0], q])
		if con >= 0:
			var sua := int(ceil(tot / 2.0)); tot -= sua; m._budget(con, sua, "missione congiunta")
		if tot: m._budget(i, tot, nomem.to_lower())
		m.diario("%s: %s %s!" % [g.nome, nomem.to_lower(), "riuscita" if fem else "riuscito"], i)
		if x.tipo == "all" and v.umana:
			m.s.vince = [i] if con < 0 else [i, con]
			m.diario("%s: LA LUNA È CONQUISTATA!" % g.nome.to_upper(), i)
	else:
		var pen := 0
		for c in cat: pen = mini(pen, int(Dati.BONUS[c][5])) if c != "socc" else 8
		if cat.is_empty(): pen = -3
		if v.get("prudente", false): pen = int(pen / 2.0)
		if con >= 0: var sua := int(pen / 2.0); pen -= sua; m._budget(con, sua, "missione congiunta fallita")
		v.premi.append(["Missione fallita" if x.tipo != "socc" else "Soccorso tentato", pen]); m._budget(i, pen, nomem.to_lower() + (" fallita" if fem else " fallito"))
		if v.cata: m.diario("%s in lutto: %s." % [g.nome, ", ".join(v.morti)], i)
	var o: Dictionary = g.ordine
	if not o.is_empty() and x.tipo != "socc" and (o.tipo == "luna" and x.tipo == "all" or o.tipo == "sat" and x.tipo == "sat" or o.tipo == "uomo" and v.umana or o.tipo == "civile" and v.umana):
		g.ordine = {}
		if not ok and m.s.opz.rifiuto: m._budget(i, -int(ceil(g.budget / 2.0)), "ordine del governo fallito")
