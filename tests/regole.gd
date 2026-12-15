extends SceneTree
## Prove puntuali delle regole: dadi imposti, esiti attesi.
var bad := 0; var fatte := 0
func vero(c: bool, t: String) -> void:
	fatte += 1
	if not c: bad += 1; print("NO: ", t)
func mot(o := {}) -> Motore:
	var m := Motore.new(); var opz := {"avanzate": true}; opz.merge(o, true)
	m.nuova([{"nome": "USA", "naz": "usa", "tipo": "uomo"}, {"nome": "URSS", "naz": "urss", "tipo": "ia", "car": "metodico"}], opz, 5)
	for p in Dati.ORDINE:
		if p == "rampa": continue
		for i in 2: m.g(i).prog[p] = {"f": 80}; m.g(i).scorte[p] = 5
	for k in 8: m._recluta(0)
	return m
func volo(m: Motore, x: Dictionary) -> Dictionary:
	m.s.fase = "lanci"; m.s.lanci = [{"i": 0, "m": x}]; m._prossimo_lancio(); return m.s.volo
func orb(m: Motore) -> Dictionary: return {"tipo": "orb", "razzo": "B", "caps": "a", "umana": true, "eq": [m.g(0).astro[0].id]}
func _init() -> void:
	var m := mot()
	vero(m.controlla_missione(0, {"tipo": "orb", "razzo": "A", "caps": "c", "umana": true, "eq": []}) != "", "peso o equipaggio sbagliato va rifiutato")
	vero(m.peso({"tipo": "all", "razzo": "G", "caps": "c", "mod": "d", "umana": true}) == 2800, "peso capsula a tre piu' modulo a due: 2800")
	vero(Volo.passi(m, {"tipo": "all", "caps": "c"}).size() == 20, "allunaggio: venti passi, trovati %d" % Volo.passi(m, {"tipo": "all", "caps": "c"}).size())
	# tappe saltate: 3% l'una
	var v := volo(m, {"tipo": "orbl", "razzo": "C", "caps": "c", "umana": true, "eq": m.g(0).astro.slice(0, 3).map(func(a): return a.id)})
	vero(v.malus == 18, "sei tappe saltate: -18, trovato %d" % v.malus)
	# tutto liscio: premi del primo volo orbitale
	m = mot(); m.g(0).graziate = ["sat", "sub"]; v = volo(m, orb(m)); m.dadi_fissi = [1, 1, 1, 1, 1, 1]
	while not v.fin: Volo.esegui(m, v)
	var b: int = m.g(0).budget; m._lanci(0, "fine_volo", {})
	vero(m.g(0).budget - b == 40, "uomo nello spazio 24 + orbita 16, trovato %d" % (m.g(0).budget - b))
	vero(m.g(0).astro[0].voli == 1, "un volo d'esperienza")
	for caso in [[[100, 10], "rinvio"], [[100, 55, 5, 10], "esplosione"], [[100, 65], "incendio"], [[100, 73, 3, 90], "espulsione"], [[100, 85, 5], "esplosione"], [[100, 95], "salita"], [[100, 78, 8, 5], "salita"]]:
		m = mot(); v = volo(m, orb(m)); m.dadi_fissi = caso[0].duplicate(); Volo.esegui(m, v)
		vero(v.ult.scena == caso[1], "decollo %s: atteso %s, trovato %s" % [caso[0], caso[1], v.ult.scena])
	# tabella semplice
	m = mot({"avanzate": false}); v = volo(m, orb(m)); m.dadi_fissi = [100, 36]; Volo.esegui(m, v); vero(v.get("rinviato", false), "semplice A, 36: rinvio")
	m = mot({"avanzate": false}); v = volo(m, orb(m)); m.dadi_fissi = [100, 35]; Volo.esegui(m, v); vero(v.cata, "semplice A, 35: catastrofe")
	# Reborn: la crisi si decide
	m = mot({"reborn": true}); v = volo(m, orb(m)); m.dadi_fissi = [100]; Volo.esegui(m, v)
	vero(v.has("attesa") and v.attesa.tipo == "crisi", "reborn: crisi"); var sc: int = m.scorta(0, "B")
	for k in v.attesa.scelte.size(): if v.attesa.scelte[k].k == "ferma": Volo.scelta(m, v, k); break
	vero(v.fin and m.scorta(0, "B") == sc + 1, "reborn: conto fermato, razzo restituito")
	m = mot({"reborn": true}); v = volo(m, orb(m)); m.dadi_fissi = [1, 100]; Volo.esegui(m, v); Volo.esegui(m, v); m.dadi_fissi = [1]; Volo.scelta(m, v, 0)
	vero(v.ult.ok and not v.fallita and Volo.prossimo(v) == "attivita", "reborn: riparazione riuscita, si prosegue")
	# primati: due dopo tre vale come secondo
	m = mot(); m.assegna(1, "tre"); vero(m.primato(0, "due") == 4, "equipaggio di due dopo un tre altrui: secondo posto")
	# esperienza del nuovo programma
	vero(Dati.iniziale("B", func(p): return p in ["A", "C"]) == 65, "due stadi con uno e tre stadi sicuri: 65")
	# salvataggio: andata e ritorno JSON
	var t := JSON.stringify(m.s); var n := Motore.new(); n.carica(JSON.parse_string(t)); vero(JSON.stringify(n.s) == t, "salvataggio identico")
	print("prove ", fatte, "  fallite ", bad); quit(1 if bad else 0)
