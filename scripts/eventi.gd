class_name Eventi
## Le 64 carte Evento. `prepara` mostra la carta e le eventuali scelte, `risolvi` la applica.

const RZ := ["A", "B", "C", "G"]
const CP := ["a", "b", "c", "f", "h"]
const ST := ["sat", "int", "son"]
const MD := ["e", "d"]

static func prepara(m: Motore, i: int, id: int) -> void:
	var c := {"id": id, "i": i, "fatta": false, "scelte": [], "esito": [], "dadi": []}
	m.s.carta = c
	var x := m.g(i); var sc: Array = []
	var altri: Array = range(m.s.gioc.size()).filter(func(j): return j != i)
	match id:
		3:
			for p in [m.avanzato(i, CP), m.avanzato(i, MD)]: if p != "": sc.append({"t": Dati.PROG[p].n, "p": p})
		4:
			for p in Dati.ORDINE: if m.ha(i, p) and Dati.PROG[p].dado > 0: sc.append({"t": "%s, ora %d%%" % [Dati.PROG[p].n, m.sic(i, p)], "p": p})
		5, 6, 7, 8:
			for j in altri:
				for p in Dati.ORDINE:
					if p in ["ast", "rampa"] or not m.ha(i, p) or not m.ha(j, p): continue
					var io := m.sic(i, p); var lui := m.sic(j, p)
					if (id < 7 and lui > io) or (id > 6 and io < lui):
						sc.append({"t": "%s di %s, %d%% contro %d%%" % [Dati.PROG[p].s, m.nome(j), lui, io], "p": p, "j": j})
			sc.sort_custom(func(a, b): return absi(m.sic(a.j, a.p) - m.sic(i, a.p)) > absi(m.sic(b.j, b.p) - m.sic(i, b.p)))
			sc = sc.slice(0, 10)
		13, 14, 15, 16, 44, 45:
			var p := bersaglio(m, i, id)
			if p != "":
				var q: int = 10 if id < 20 else 6 * int(Dati.PROG[p].dado)
				if x.cassa >= q: sc.append({"t": "Paga %d MB" % q, "paga": q})
				sc.append({"t": "Accetta la perdita", "paga": 0})
		40, 41:
			if bersaglio(m, i, id) != "":
				if x.cassa >= 10: for j in altri: sc.append({"t": "Paga 10 MB a %s" % m.nome(j), "paga": 10, "j": j})
				sc.append({"t": "Accetta il sabotaggio", "paga": 0})
		49, 50: for j in altri: sc.append({"t": "Lo scienziato va da %s" % m.nome(j), "j": j})
		64: for j in altri: sc.append({"t": "Alleato: %s" % m.nome(j), "j": j})
		18, 19, 20, 21:
			sc.append({"t": "Obbedisci"})
			if m.s.opz.rifiuto: sc.append({"t": "Rifiuta: budget -20%", "no": true})
	c.scelte = sc

static func bersaglio(m: Motore, i: int, id: int) -> String:
	match id:
		1, 15, 30, 40, 45: return m.avanzato(i, CP)
		2, 13, 16, 31, 32, 41, 44: return m.avanzato(i, RZ)
		14: return m.avanzato(i, ST)
	return ""

static func temp(m: Motore, i: int, p: String, q: int) -> void:
	m.g(i).prog[p].temp = int(m.g(i).prog[p].get("temp", 0)) - q

static func risolvi(m: Motore, i: int, a: Dictionary) -> String:
	var c: Dictionary = m.s.carta; var id: int = c.id; var x := m.g(i); var k := int(a.get("k", 0))
	if c.scelte.size() and (k < 0 or k >= c.scelte.size()): return "Scelta non valida."
	var q: Dictionary = c.scelte[k] if c.scelte.size() else {}
	var e: Array = c.esito; var nulla := "Nessun effetto: non hai ancora il programma."
	var p := bersaglio(m, i, id)
	match id:
		1, 2, 3, 4:
			if id > 2: p = q.get("p", "")
			if p == "": e.append(nulla)
			else:
				var t := 0
				for z in 6: var v := m.d(6); c.dadi.append(v); t += v
				var f := m.sic(i, p); m.cambia(i, p, t, 100 if id in [1, 4] else m.maxr(i, p))
				if id in [1, 4]: x.prog[p].f = mini(int(x.prog[p].f), maxi(f, m.maxe(i, p)))
				e.append("%s: sicurezza da %d%% a %d%%." % [Dati.PROG[p].n, f, m.sic(i, p)])
		5, 6, 7, 8:
			if q.is_empty(): e.append("Nessun programma da confrontare: nessun effetto.")
			elif id < 7: x.prog[q.p].f = m.sic(q.j, q.p); e.append("%s: ora %d%%, come %s." % [Dati.PROG[q.p].n, m.sic(i, q.p), m.nome(q.j)])
			else: m.g(q.j).prog[q.p].f = m.sic(i, q.p); e.append("%s di %s scende a %d%%." % [Dati.PROG[q.p].n, m.nome(q.j), m.sic(i, q.p)])
		9, 10, 11, 12: x.carte.append(["razzo", "caps", "mod", "sat"][id - 9]); e.append("Carta conservata: annullerà il prossimo guasto.")
		13, 14, 15, 16, 40, 41, 44, 45:
			if p == "": e.append(nulla)
			elif int(q.paga) > 0:
				x.cassa -= int(q.paga)
				if q.has("j"): m.g(q.j).cassa += int(q.paga)
				e.append("Pagati %d MB%s." % [q.paga, " a " + m.nome(q.j) if q.has("j") else ""])
			else:
				var per: int = {13: 5, 14: 10, 15: 3, 16: 5, 40: 10, 41: 20, 44: 20, 45: 10}[id]
				temp(m, i, p, per); e.append("%s: -%d%% nella prossima missione." % [Dati.PROG[p].n, per])
		17, 48, 58:
			var z: int = {17: 50, 48: 30, 58: 20}[id]; m._budget(i, -mini(z, int(x.budget * z / 100.0)), "taglio del governo"); e.append("Il tuo budget scende a %d MB." % x.budget)
		18, 19, 20, 21:
			if q.has("no"): m._budget(i, -int(x.budget * 0.2), "ordine rifiutato"); e.append("Ordine rifiutato: budget a %d MB." % x.budget)
			else:
				m._budget(i, [30, 10, 20, 30][id - 18], "sostegno del governo")
				x.ordine = {"tipo": ["luna", "sat", "uomo", "civile"][id - 18], "scade": m.s.turno + (5 if m.s.opz.semestri else 2),
					"testo": ["un uomo sulla Luna entro tre anni.", "il prossimo lancio dev'essere un satellite orbitale.", "il prossimo lancio deve avere un equipaggio.", "nel prossimo lancio un astronauta nuovo su una capsula a più posti."][id - 18]}
				e.append("Budget a %d MB. L'ordine resta in vigore." % x.budget)
		22: x.eff.ric = int(x.eff.get("ric", 0)) - 1; e.append("Quest'anno ogni dado di ricerca vale 1 in meno.")
		23, 24, 25, 26, 27, 28: x.eff.ric = int(x.eff.get("ric", 0)) + 1; e.append("Quest'anno ogni dado di ricerca vale 1 in più.")
		29: x.eff.ric = int(x.eff.get("ric", 0)) - 2; e.append("Quest'anno ogni dado di ricerca vale 2 in meno.")
		30, 31, 32:
			if p == "": e.append(nulla)
			else: m.cambia(i, p, -25 if id == 32 else -15); e.append("%s scende a %d%%." % [Dati.PROG[p].n, m.sic(i, p)])
		33: x.eff.no_ast = true; e.append("Quest'anno niente nuovi astronauti.")
		34: m._budget(i, 30, "entusiasmo del pubblico"); e.append("Il budget sale a %d MB." % x.budget)
		35: x.sconto_ast = true; e.append("Da ora ogni nuovo astronauta costa 1 MB.")
		36, 37, 38, 39:
			var t := 0
			for z in (2 if id == 36 else 1): var v := m.d(10); c.dadi.append(v); t += v
			x.cassa += t; e.append("Ricevi %d MB." % t)
		42, 43: x.eff.meta = true; e.append("Quest'anno l'hardware costa la metà.")
		46: x.eff.errore = true; e.append("Il tuo prossimo lancio di quest'anno ha il 50% di probabilità di esplodere in rampa.")
		47:
			if not m.ha(i, "ast"): e.append(nulla)
			else:
				for z in 3: m._recluta(i, 2)
				e.append("Tre piloti esperti entrano nel programma.")
		49, 50:
			x.eff.ric = int(x.eff.get("ric", 0)) - 1
			if q.has("j"): m.g(q.j).eff.ric = int(m.g(q.j).eff.get("ric", 0)) + 1; e.append("Lo scienziato ora lavora per %s." % m.nome(q.j))
		51, 52, 54, 53:
			if x.astro.is_empty(): e.append("Non hai astronauti.")
			else:
				var z: Dictionary = x.astro[m.d(x.astro.size()) - 1]
				if id == 53: for w in x.astro: if int(w.voli) > int(z.voli): z = w
				if id == 51: z.fermo = m.s.turno; e.append("%s resta a terra per quest'anno." % z.nome)
				else:
					x.astro.erase(z)
					if id == 52: e.append("%s lascia il programma." % z.nome)
					else: x.morti.append(z.nome); e.append("%s non c'è più." % z.nome)
			if id == 52 and not x.astro.is_empty() or id == 52 and e.size(): m._budget(i, -5, "cattiva stampa")
			if id == 53: x.eff.no_uomo = true; e.append("Quest'anno niente missioni con equipaggio.")
		55: x.eff.influenza = true; e.append("Al primo lancio con equipaggio volerà la riserva.")
		56: var z := int(x.cassa * 0.1); x.cassa -= z; e.append("Spariscono %d MB." % z)
		57: x.eff.un_lancio = true; e.append("Quest'anno un solo lancio.")
		59: x.rampe[0] = 15; e.append("La rampa principale va riparata: 15 MB.")
		60:
			for z in ["int", "son"]:
				if m.ha(i, z): x.prog[z].extra = 5
			e.append("Massimi alzati del 5% per sonde e satelliti interplanetari che possiedi." if m.ha(i, "int") or m.ha(i, "son") else nulla)
		61: x.eff.no_caps = true; e.append("Quest'anno niente nuove capsule.")
		62: x.eff.no_razzi = true; e.append("Quest'anno niente nuovi razzi.")
		63:
			for z in [m.avanzato(i, CP), m.avanzato(i, MD)]: if z != "": m.cambia(i, z, -10); e.append("%s scende a %d%%." % [Dati.PROG[z].n, m.sic(i, z)])
			if e.is_empty(): e.append(nulla)
		64: if q.has("j"): x.eff.congiunta = q.j; e.append("La prossima missione sarà congiunta con %s." % m.nome(q.j))
	var b = Dati.evento(id).budget
	if b:
		var f := 0 if x.budget <= 50 else (1 if x.budget <= 100 else (2 if x.budget <= 150 else 3))
		c.fascia = f; m._budget(i, int(b[f]), "carta Evento")
		e.append("Budget %s%d: ora %d MB." % ["+" if b[f] >= 0 else "-", absi(int(b[f])), x.budget])
	c.fatta = true
	m.diario("%s, evento: %s." % [x.nome, Dati.evento(id).titolo], i)
	return ""
