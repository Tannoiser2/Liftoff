extends SceneTree
## Ogni esito ha la sua scena? Gioca molte partite, raccoglie tutti gli esiti dei voli con equipaggio e controlla che il catalogo li conosca.
func _init() -> void:
	var err := 0; var fatti := {"l": ScenaLancio.SUOI + ["fermo", "incendio", "espulsione", "ricade", "salita", "stacca"], "m": ScenaLuna.SUOI, "r": ScenaRientro.SUOI, "c": ScenaCabina.MOTIVI, "s": ScenaSpazio.SUOI, "t": ScenaSpazio.TUTE.keys()}; var mot := {}
	for r in Guasti.LISTA: mot[r[2]] = 1
	for p in Guasti.RIMEDI: for q in Guasti.RIMEDI[p]: mot[q] = 1
	for q in mot: if not q.substr(2) in fatti[q[0]]: err += 1; print("MOTIVO SENZA SCENA ", q)
	var a := OS.get_cmdline_user_args(); var n := int(a[0]) if a.size() and a[0].is_valid_int() else 60; var visti := {}; var manca := {}; var esiti := 0; var dadi := RandomNumberGenerator.new(); dadi.seed = 7
	for k in n:
		var m := Motore.new(); var gg: Array = []
		for i in 3: gg.append({"nome": Dati.ORD_NAZ[i], "naz": Dati.ORD_NAZ[i], "tipo": "ia", "car": ["metodico", "audace", "pratico", "visionario"][(i + k) % 4]})
		m.nuova(gg, {"avanzate": true, "semestri": false, "attracco_vero": false, "soccorsi": true, "rifiuto": true, "reborn": k % 2 == 1}, 5000 + k); var giri := 0; var ultimo := ""
		while m.s.fase != "fine" and giri < 20000:
			giri += 1; var i := maxi(0, m.di_turno()); var c := IA.decidi(m, i)
			# i dadi peggiori piu' spesso del vero, per pescare anche i guasti rari; e ogni tanto la navetta
			if c[0] == "passo" and dadi.randf() < 0.45 and not m.s.volo.is_empty(): m.dadi_fissi = [100]
			if c[0] == "passo" and not m.s.volo.is_empty() and m.s.volo.m.get("caps", "") == "c" and k % 5 == 0 and m.s.volo.ult.is_empty(): m.s.volo.m.caps = "f"; m.g(i).prog.f = {"f": 70}
			if m.azione(i, c[0], c[1]) != "": m.g(i).ordine = {}; if m.azione(i, "prosegui") != "" and m.azione(i, "piano", {"missioni": [], "dich": 1}) != "": break
			m.dadi_fissi = []
			var v: Dictionary = m.s.volo
			if v.is_empty() or v.ult.is_empty() or v.has("attesa") or not v.umana or v.ult.scena == "soccorso": continue
			var u: Dictionary = v.ult; var f := "%d %d %s %d" % [m.s.turno, v.i, u.passo, u.righe.size()]
			if f == ultimo: continue
			ultimo = f; esiti += 1
			if int(u.grav) == 0: continue
			var g := Guasti.di(u, v.m, k)
			if g.is_empty(): var t := "%s %s: %s" % [u.lett, u.passo, u.righe[-1]]; manca[t] = manca.get(t, 0) + 1
			else: visti[g.m] = visti.get(g.m, 0) + 1
	print("esiti ", esiti, "  scene diverse viste ", visti.size(), " su ", mot.size()); for t in manca: print("SENZA RIGA (", manca[t], ") ", t); err += 1
	print("non capitate: ", mot.keys().filter(func(q): return not visti.has(q))); quit(1 if err else 0)
