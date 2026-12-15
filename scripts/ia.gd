class_name IA
## Gli avversari: ogni direttore ha una strada per la Luna, stima la riuscita di ogni missione
## e investe dove un punto di sicurezza rende di piu' per MB speso.

## strade per la Luna: razzo, ausiliari, capsula, spinta, modulo
const STRADE := {
	"metodico": {"n": "Metodico", "d": "un passo alla volta, sicurezza prima di tutto", "v": ["C", false, "c", false, "d"], "pre": ["sat", "A", "a", "ast", "B", "int", "son", "eva", "att"], "rischio": 0.52},
	"audace": {"n": "Audace", "d": "due posti, modulo leggero e poca pazienza", "v": ["B", true, "b", true, "e"], "pre": ["sat", "A", "ast", "a", "F", "eva", "att", "D"], "rischio": 0.34},
	"pratico": {"n": "Pratico", "d": "salta le tappe inutili e tiene d'occhio i conti", "v": ["C", false, "c", false, "d"], "pre": ["sat", "A", "ast", "a", "eva", "att"], "rischio": 0.42},
	"visionario": {"n": "Visionario", "d": "tutto sul razzo gigante", "v": ["G", false, "h", false, ""], "pre": ["sat", "A", "ast", "a", "B", "eva"], "rischio": 0.40},
}
const METODICO_R := {"n": "Metodico", "v": ["C", false, "c", false, "d"], "pre": ["sat", "A", "a", "ast", "eva", "att"], "rischio": 0.46}
const VALORE_LUNA := 260.0

static func strada(m: Motore, i: int) -> Dictionary:
	var q: Dictionary = STRADE.get(m.g(i).car, STRADE.metodico)
	if m.s.opz.reborn and m.g(i).car == "metodico": return METODICO_R      # nella Reborn la gara e' piu' svelta
	return q

static func missione_luna(m: Motore, i: int) -> Dictionary:
	var v: Array = strada(m, i).v
	var x := {"tipo": "all", "razzo": v[0], "aus": v[1], "caps": v[2], "kick": v[3], "mod": v[4], "umana": true, "eq": []}
	if m.s.opz.attracco_vero and v[4] == "e": x.att_vero = true
	return x

static func necessari(m: Motore, i: int) -> Array:
	var l := missione_luna(m, i); var r: Array = [l.razzo, l.caps, "ast", "eva"]
	if l.aus: r.append("D")
	if l.kick: r.append("F")
	if l.mod != "": r.append_array([l.mod, "att"])
	return r

# ------------------------------------------------------------------ stima di una missione
## probabilita' [riuscita, catastrofe], con sicurezze `f` (id -> valore) e tiro salvezza medio
static func stima(m: Motore, i: int, x: Dictionary, extra := {}) -> Array:
	var v := {"i": i, "m": x, "malus": int(x.get("malus", 0)), "fl": {}, "umana": x.tipo in Dati.UMANE and x.get("umana", true)}
	var sv := 0.0
	if v.umana and x.eq.size():
		for a in x.eq: sv += mini(70, int(m.astro(i, int(a)).get("voli", 0)) * 10)
		sv /= x.eq.size() * 100.0
	var p := 1.0; var kat := 0.0
	for s in Volo.passi(m, x):
		var id := Volo.prog(v, s)
		var f := Volo.soglia(m, v, s)
		if extra.has(id): f = mini(100, f + int(extra[id]))
		var q := f / 100.0; var l := Volo.lettera(v, s)
		var guaio := 1.0 - q
		if v.umana and m.s.opz.reborn: guaio *= 0.42      # la crisi si puo' quasi sempre raddrizzare
		if not v.umana: p *= q; continue
		if Volo.SEMPLICE["D" if l == "Q" else l][0]: guaio *= 1.0 - sv
		var minore: float = {"A": 0.10, "C": 0.12, "D": 0.45, "Q": 0.55, "E": 0.05, "F": 0.26, "I": 0.26, "J": 0.26, "G": 0.48, "H": 0.55, "K": 0.55, "L": 0.65, "M": 0.4, "N": 0.33, "O": 0.0, "P": 0.55}[l]
		var mort: float = {"A": 0.35, "C": 0.8, "D": 0.45, "Q": 0.25, "E": 0.4, "F": 0.45, "I": 0.45, "J": 0.45, "G": 0.25, "H": 0.18, "K": 0.05, "L": 0.08, "M": 0.35, "N": 0.65, "O": 0.5 if s == "attracco2" else 0.0, "P": 0.45}[l]
		kat += p * guaio * mort; p *= 1.0 - guaio * (1.0 - minore)
	return [p, minf(1.0, kat)]

static func guadagno(m: Motore, i: int, x: Dictionary) -> float:
	var v := {"i": i, "m": x, "umana": x.tipo in Dati.UMANE and x.get("umana", true)}
	var t := 0.0
	for c in Volo.categorie(m, v): t += m.primato(i, c)
	return t

static func valore(m: Motore, i: int, x: Dictionary, extra := {}) -> float:
	var e := stima(m, i, x, extra); var w := guadagno(m, i, x); var r: float = strada(m, i).rischio
	var f: Dictionary = m.g(i).fatti
	if x.tipo == "all" and x.get("umana", true):
		var fretta := 0.0
		for j in m.s.gioc.size(): if j != i and (m.g(j).fatti.has("t_orbl") or m.g(j).fatti.has("t_pass")): fretta = 0.14
		# quando la ricerca non ha piu' nulla da dare, aspettare serve solo ai rivali
		var fatto := true
		for p in necessari(m, i): if Dati.PROG[p].dado > 0 and m.sic(i, p) < m.maxr(i, p) - 3: fatto = false
		if fatto: fretta += 0.06 + 0.03 * maxi(0, m.s.anno - 1965)
		if m.s.anno >= 1973: fretta += 0.15
		if e[0] < maxf(0.08, r - fretta): return -50.0
		return VALORE_LUNA * e[0] - 60.0 * e[1]
	if x.tipo in Dati.TAPPE and not f.has("t_" + x.tipo): w += 9.0
	if x.tipo == "sonda" and m.sic(i, "foto") < 90: w += 10.0

	if x.tipo == "mod": w += 3.0 if m.sic(i, "att") < 95 else -5.0
	if x.tipo in Dati.UMANE: w += 4.0
	var hw := 0.0
	for p in m.pezzi(x): hw += Dati.PROG[p].uni * (0.1 if p == "f" else 0.35)
	var perdita: float = 10.0 if v_umana(x) else 3.0
	# provare l'attracco e' l'unico modo di migliorarlo: conta arrivarci, non riuscire la missione
	var scuola := 0.0
	if x.get("attr", false) and "att" in necessari(m, i) and m.sic(i, "att") < 92:
		var q := 1.0
		var vv := {"i": i, "m": x, "malus": 0, "fl": {}}
		for p in ["decollo", "orbita", "attivita", "acceso"]: q *= Volo.soglia(m, vv, p) / 100.0
		scuola = q * (5.0 + m.sic(i, "att") * 0.1) * (1.7 if m.sic(i, "att") < 80 else 0.7)
	# allena gli equipaggi: ogni volo vale un 10% di tiro salvezza, e i soldi fermi non volano
	if v_umana(x):
		for a in x.eq: w += 3.0 if int(m.astro(i, int(a)).get("voli", 0)) < 4 else 0.0
		if x.tipo in ["pass", "orbl"] and m.sic(i, x.caps) < 88: w -= 12.0
	var paura: float = 70.0 * r + 10.0 - minf(18.0, maxf(0.0, m.g(i).cassa - 120) * 0.1)
	return w * e[0] - perdita * (1.0 - e[0]) - (paura if v_umana(x) else 0.0) * e[1] - hw + scuola

static func v_umana(x: Dictionary) -> bool: return x.tipo in Dati.UMANE and x.get("umana", true)

# ------------------------------------------------------------------ candidati
static func candidati(m: Motore, i: int) -> Array:
	var r: Array = []
	var rz := Dati.RAZZI.filter(func(p): return m.ha(i, p))
	var mett := func(x: Dictionary) -> void:
		for p in rz:         # il razzo piu' sicuro fra quelli che portano il carico
			for aus in [false, true]:
				if aus and not m.ha(i, "D"): continue
				var y := x.duplicate(true); y.razzo = p; y.aus = aus
				if m.portata(y) < m.peso(y) or (p == "A" and not y.tipo in ["sat", "sub", "orb", "mod"]): continue
				if y.get("caps", "") == "h" and p != "G": continue
				r.append(y)
	if m.ha(i, "sat"): mett.call({"tipo": "sat"})
	if m.ha(i, "int"):
		for t in ["flyby", "marte", "venere"]: mett.call({"tipo": t})
	if m.ha(i, "son"): mett.call({"tipo": "sonda"})
	if m.ha(i, "ast"):
		for c in Dati.CAPSULE:
			if not m.ha(i, c): continue
			mett.call({"tipo": "sub", "caps": c, "umana": true, "eq": []})
			var ev := m.ha(i, "eva") and m.sic(i, "eva") > 60
			mett.call({"tipo": "orb", "caps": c, "umana": true, "eq": [], "eva": ev})
			if m.ha(i, "att") and m.ha(i, "sat"):
				mett.call({"tipo": "orb", "caps": c, "umana": true, "eq": [], "eva": ev, "attr": true})
				mett.call({"tipo": "orb", "caps": c, "umana": false, "eq": [], "attr": true})
			for t in ["pass", "orbl"]:
				if c == "a" or (c in ["b", "f"] and not m.ha(i, "F")): continue
				mett.call({"tipo": t, "caps": c, "umana": true, "eq": [], "kick": c in ["b", "f"] or (c == "c" and m.ha(i, "F") and m.sic(i, "F") > m.sic(i, c))})
		var ln := missione_luna(m, i)
		if necessari(m, i).all(func(p): return m.ha(i, p)): r.append(ln)
	return r

static func _equipaggia(m: Motore, i: int, x: Dictionary, usati: Array) -> bool:
	if not v_umana(x): return true
	var l: Array = m.astro_pronti(i).filter(func(a): return not a.id in usati)
	l.sort_custom(func(a, b): return a.voli > b.voli)
	var n: int = Dati.PROG[x.caps].posti
	if l.size() < n: return false
	x.eq = l.slice(0, n).map(func(a): return a.id); return true

## il miglior gruppo di missioni per quest'anno; compra = si puo' ancora comprare hardware
static func scegli(m: Motore, i: int, compra: bool, extra := {}) -> Array:
	var g := m.g(i); var n := mini(int(g.dich), m.rampe_ok(i))
	if g.eff.get("un_lancio", false): n = mini(n, 1)
	var fatte: Array = []; var usati: Array = []; var uso := {}; var cassa: int = g.cassa
	var ord: Dictionary = g.ordine; var civ := false
	var tipi := {}
	for giro in n:
		var best := {}; var bv := -3.0 if giro == 0 else 0.5      # un lancio dichiarato e mancato costa 3
		for x in candidati(m, i):
			if giro == 0 and not ord.is_empty() and ord.tipo != "luna" and not _ordine_ok(ord.tipo, x): continue
			if tipi.has(x.tipo) and x.tipo != "orb": continue
			if v_umana(x) and g.eff.get("no_uomo", false): x.umana = false
			var us := usati
			if not _equipaggia(m, i, x, us):
				x.umana = false; x.eva = false; x.eq = []
				if x.tipo == "all": continue
			if giro == 0 and ord.get("tipo", "") == "civile":
				var nov: Array = m.astro_pronti(i).filter(func(a): return a.voli == 0)
				if nov.is_empty() or x.eq.size() < 2: continue
				if not x.eq.any(func(a): return m.astro(i, a).voli == 0): x.eq[x.eq.size() - 1] = nov[0].id
			if v_umana(x) and g.eff.get("influenza", false) and m.astro_pronti(i).size() < usati.size() + x.eq.size() * 2: continue
			var costo := 0; var ok := true
			for p in m.pezzi(x):
				if m.scorta(i, p) - int(uso.get(p, 0)) <= 0:
					if not compra: ok = false
					elif p in ["a", "b", "c", "h"] and g.eff.get("no_caps", false): ok = false
					elif p in Dati.RAZZI and g.eff.get("no_razzi", false): ok = false
					else: costo += m.costo_uni(i, p)
			if not ok or costo > cassa: continue
			var v := valore(m, i, x, extra)
			if x.tipo == "all" and v > 0: v += 100
			if v > bv: bv = v; best = x; best._c = costo
		if best.is_empty(): break
		cassa -= int(best._c); best.erase("_c"); tipi[best.tipo] = 1; usati.append_array(best.get("eq", []))
		for p in m.pezzi(best): uso[p] = int(uso.get(p, 0)) + 1
		fatte.append(best)
	return fatte

static func _ordine_ok(t: String, x: Dictionary) -> bool:
	if t == "sat": return x.tipo == "sat"
	return v_umana(x) and (t != "civile" or x.caps != "a")

# ------------------------------------------------------------------ decisioni
## restituisce [comando, dati] per il giocatore i
static func decidi(m: Motore, i: int) -> Array:
	var s := m.s; var g := m.g(i)
	match str(s.fase):
		"evento": return _carta(m, i) if not s.carta.fatta else ["avanti", {}]
		"piano":
			match str(g.passo):
				"acquisti": return _acquisti(m, i)
				"ricerca": return _ricerca(m, i)
				_: return _missioni(m, i)
		"lanci":
			var v: Dictionary = s.volo
			if v.fin: return ["fine_volo", {}]
			if v.has("attesa"):
				if v.attesa.tipo == "crisi":
					var a: Array = v.attesa.scelte; var r: int = a[0].p; var k := 0
					for z in a.size():
						if a[z].k == "ferma" and r < 72: k = z
						if a[z].k == "rischia" and r < 70 and v.ult.passo in ["discesa", "foto", "viaggio", "attluna", "viaggio2", "attterra", "deorb", "orbterra", "rottaterra"]: k = z
						if a[z].k == "rientra" and r < 60 and not v.ult.passo in ["discesa", "foto", "allunaggio"]: k = z
					return ["scelta", {"k": k}]
				if v.attesa.tipo == "foto": return ["scelta", {"k": 0 if m.sic(v.i, prog_mod(v)) > 80 and s.anno > 1971 else 1}]
				if int(v.i) == i: return ["scelta", {"k": 0}]
				var x := Volo.soccorso(m, i, v.dove, v.persi.size()); var p := stima_soccorso(m, i, x)
				return ["scelta", {"k": 0 if p > 0.55 else 1}]
			return ["passo", {}]
		"riepilogo": return ["avanti", {}]
	return ["avanti", {}]

static func prog_mod(v: Dictionary) -> String: return "h" if v.m.caps == "h" else v.m.mod

static func stima_soccorso(m: Motore, i: int, x: Dictionary) -> float:
	if x.is_empty(): return 0.0
	var p := 1.0 if x.has("lancio") else 0.5
	p *= m.sic(i, x.razzo) / 100.0 * pow(m.sic(i, x.caps) / 100.0, 5 if x.dove == "orbita" else 11)
	return p * maxf(m.sic(i, "att"), m.sic(i, "eva") / 2.0) / 100.0

static func _carta(m: Motore, i: int) -> Array:
	var c: Dictionary = m.s.carta; var n: int = c.scelte.size()
	if n == 0: return ["carta", {"k": 0}]
	var best := 0; var bv := -1e9; var nec := necessari(m, i)
	for k in n:
		var q: Dictionary = c.scelte[k]; var v := 0.0
		if q.has("no"): v = -m.g(i).budget * 0.2
		elif int(c.id) in [18, 19, 20, 21]:
			v = {18: -8.0 if not m.g(i).fatti.has("t_orbl") else 20.0, 19: 4.0 if m.ha(i, "sat") else -40.0, 20: 8.0 if m.avanzato(i, Dati.CAPSULE) != "" and m.ha(i, "ast") else -40.0, 21: 6.0 if m.ha(i, "b") or m.ha(i, "c") else -40.0}[int(c.id)]
		elif q.has("paga"): v = 10.0 - float(q.paga) if int(q.paga) == 0 and m.g(i).cassa < 35 else (0.0 if int(q.paga) == 0 else 2.0)
		if q.has("p"):
			var io := m.sic(i, q.p); var peso := 2.0 if q.p in nec else 0.6
			if q.has("j"): v = absf(m.sic(q.j, q.p) - io) * peso
			else: v = minf(21.0, m.maxr(i, q.p) - io) * peso
		if q.has("j"): v -= m.punti(q.j) / 100000.0      # non aiutare chi e' davanti
		if v > bv: bv = v; best = k
	return ["carta", {"k": best}]

static func _acquisti(m: Motore, i: int) -> Array:
	var g := m.g(i)
	for r in g.rampe: if int(r) > 0 and g.cassa >= int(r): return ["ripara", {}]
	if m.s.opz.reborn and g.cassa > 45:          # servizi segreti
		var bj := -1; var bp := ""; var bd := 17
		for j in m.s.gioc.size():
			for p in necessari(m, i):
				if m.perche_no_spia(i, j, p) == "" and m.sic(j, p) - m.sic(i, p) > bd: bd = m.sic(j, p) - m.sic(i, p); bj = j; bp = p
		if bj >= 0: return ["spia", {"j": bj, "id": bp}]
	# 1. hardware delle missioni scelte, contando la ricerca che si fara' subito dopo
	var extra := _attesa_ricerca(m, i)
	var sc := scegli(m, i, true, extra); var uso := {}
	for x in sc: for p in m.pezzi(x): uso[p] = int(uso.get(p, 0)) + 1
	for p in uso: if m.scorta(i, p) < uso[p] and m.perche_no(i, p) == "": return ["compra", {"id": p}]
	# 2. astronauti per la capsula piu' grande, con qualche riserva
	if m.ha(i, "ast") and m.perche_no(i, "ast") == "":
		var posti := 1
		for c in Dati.CAPSULE: if m.ha(i, c): posti = maxi(posti, Dati.PROG[c].posti)
		if g.astro.size() < posti + 2: return ["compra", {"id": "ast"}]
	# 3. nuovi programmi, lasciando i soldi per la ricerca in corso
	var lista: Array = strada(m, i).pre + necessari(m, i)
	var aperti := 0; var fame := 0
	for p in g.prog:
		if Dati.PROG[p].dado > 0 and m.sic(i, p) < mini(75, m.maxr(i, p) - 5): aperti += 1; fame += Dati.PROG[p].dado * 5
	for p in lista:
		if m.ha(i, p): continue
		if aperti >= 3 and not p in ["ast", "att"]: break
		if p == "att" and not (m.ha(i, "b") or m.ha(i, "c") or m.ha(i, "B") or m.s.anno > 1961): continue
		if m.s.turno == 1 and not p in ["sat", "A"]: break
		if m.perche_no(i, p) == "" and g.cassa - Dati.PROG[p].ini >= mini(fame, 45): return ["compra", {"id": p}]
		break     # si risparmia per il prossimo della lista
	if g.rampe.size() < 3 and g.cassa >= 30 + fame + 25 and m.s.anno >= 1958 and (g.rampe.size() == 1 or m.s.anno >= 1962): return ["compra", {"id": "rampa"}]
	return ["prosegui", {}]

static func _pesi(m: Motore, i: int) -> Dictionary:
	# quanto conta ogni programma: le volte che lo si usa in vista della Luna e nelle prossime tappe
	var w := {}
	var ln := missione_luna(m, i); var v := {"m": ln}
	for s in Volo.passi(m, ln): var p := Volo.prog(v, s); w[p] = float(w.get(p, 0)) + 1.0
	if ln.aus: w["D"] = 0.6
	for p in m.g(i).prog: if not w.has(p): w[p] = {"sat": 1.0, "A": 1.6, "a": 2.6, "int": 0.9, "son": 1.1, "B": 1.2}.get(p, 0.4)
	for c in ["b", "c", "h", "f"]: if c in w and not m.ha(i, ln.razzo): w[c] *= 0.5
	return w

static func _prossimo_dado(m: Motore, i: int, cassa: int, f: Dictionary, n: Dictionary) -> String:
	var w := _pesi(m, i); var best := ""; var bv := 0.0
	for p in m.g(i).prog:
		var q: Dictionary = Dati.PROG[p]
		if q.dado == 0 or q.dado > cassa or int(n.get(p, 0)) >= m.dadi_liberi(i, p) or float(f[p]) >= m.maxr(i, p): continue
		var v: float = w.get(p, 0.3) * minf(3.5, m.maxr(i, p) - f[p]) / maxf(8.0, f[p]) / float(q.dado)
		if v > bv: bv = v; best = p
	return best

static func _attesa_ricerca(m: Motore, i: int) -> Dictionary:
	var f := {}; var n := {}; var c: int = int(m.g(i).cassa * 0.7); var ex := {}
	for p in m.g(i).prog: f[p] = float(m.sic(i, p))
	for k in 60:
		var p := _prossimo_dado(m, i, c, f, n)
		if p == "": break
		f[p] += 3.2; n[p] = int(n.get(p, 0)) + 1; c -= Dati.PROG[p].dado
	for p in n: ex[p] = int(minf(f[p], m.maxr(i, p)) - m.sic(i, p))
	return ex

static func _ricerca(m: Motore, i: int) -> Array:
	var f := {}; var n := {}; var c: int = m.g(i).cassa - _riserva(m, i)
	for p in m.g(i).prog: f[p] = float(m.sic(i, p))
	for k in 60:
		var p := _prossimo_dado(m, i, c, f, n)
		if p == "": break
		f[p] += 3.5; n[p] = int(n.get(p, 0)) + 1; c -= Dati.PROG[p].dado
	for p in n: return ["ricerca", {"id": p, "n": mini(n[p], m.dadi_liberi(i, p))}]
	return ["prosegui", {}]

static func _riserva(m: Motore, i: int) -> int:
	# qualche MB per l'anticipo e per il prossimo programma importante
	for p in strada(m, i).pre + necessari(m, i):
		if not m.ha(i, p): return 3 + int(maxf(0.0, minf(m.g(i).cassa * 0.45, Dati.PROG[p].ini - m.g(i).budget * 0.8)))
	return 4

static func _missioni(m: Motore, i: int) -> Array:
	var g := m.g(i)
	var ms := scegli(m, i, false)
	var cassa: int = g.cassa
	for x in ms:
		if m.s.opz.reborn and not x.tipo in ["all", "mod", "sat"]:      # un alleato con tecnologia migliore
			var io: float = stima(m, i, x)[0]; var bj := -1; var bv := 0.14
			for j in m.s.gioc.size():
				if j == i or m.punti(j) > m.punti(i) + 40000: continue
				var y: Dictionary = x.duplicate(true); y.con = j; var z: float = stima(m, i, y)[0] - io
				if z > bv: bv = z; bj = j
			if bj >= 0: x.con = bj
		x.antic = 0
		var ambita := false
		for c in Volo.categorie(m, {"i": i, "m": x, "umana": v_umana(x)}):
			if not i in m.s.primati.get(c, []) and m.s.primati.get(c, []).size() < 2: ambita = true
		var rivali := false
		for j in m.s.gioc.size(): if j != i and int(m.g(j).dich) > 0: rivali = true
		if ambita and rivali: x.antic = mini(m.rng.randi_range(0, 5 if x.tipo == "all" else 3), mini(cassa, m.max_anticipo())); cassa -= x.antic
	if ms.size() > 1 and not g.ordine.is_empty(): ms[0].antic = maxi(ms[0].get("antic", 0), 0)
	var e := m.controlla_piano(i, ms, 0)
	while e != "" and ms.size(): ms.pop_back(); e = m.controlla_piano(i, ms, 0)
	# lanci da dichiarare: quanti avranno probabilmente senso l'anno prossimo
	var d := 0
	if avanz(m, i): d = mini(g.rampe.size(), 1 + (1 if g.budget > 85 else 0) + (1 if g.budget > 130 else 0))
	return ["piano", {"missioni": ms, "dich": d}]

static func avanz(m: Motore, i: int) -> bool:
	for p in Dati.RAZZI: if m.ha(i, p) and (m.ha(i, "sat") or m.ha(i, "ast")): return true
	return false
