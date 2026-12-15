extends SceneTree
## Partite automatiche fra IA: godot --headless --path . -s tests/sim.gd -- [quante|corto]
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var n := 12 if a.is_empty() or not a[0].is_valid_int() else int(a[0])
	var anni := {}; var vinte := {}; var senza := 0; var errori := 0; var voli := {}; var mosse := 0; var morti := 0
	var car := ["metodico", "audace", "pratico", "visionario"]
	for k in n:
		var m := Motore.new(); var gg: Array = []; var ng := 2 + k % 3
		for i in ng: gg.append({"nome": Dati.NAZ[Dati.ORD_NAZ[i]].nome, "naz": Dati.ORD_NAZ[i], "tipo": "ia", "car": car[(i + k) % 4]})
		m.nuova(gg, {"avanzate": k % 4 != 3, "semestri": k % 7 == 5, "attracco_vero": false, "reborn": a.has("reborn")}, 1000 + k)
		var giri := 0
		while m.s.fase != "fine" and giri < 20000:
			giri += 1
			var i := maxi(0, m.di_turno()); var c := IA.decidi(m, i); var e := m.azione(i, c[0], c[1])
			if e != "":
				errori += 1
				if errori < 12: print("ERRORE ", k, " ", m.s.anno, " ", m.s.fase, " ", c, " -> ", e)
				if m.s.fase == "piano":
					m.g(i).ordine = {}; e = m.azione(i, "piano", {"missioni": [], "dich": 0}) if m.g(i).passo == "missioni" else m.azione(i, "prosegui")
				if e != "": break
			if giri % 40 == 0: m.carica(JSON.parse_string(JSON.stringify(m.s)))
		mosse += giri
		if m.s.fase != "fine": print("NON FINITA ", k, " ", m.s.fase); errori += 1
		for x in m.s.gioc:
			morti += x.perdite
			for z in x.storia:
				if not voli.has(z.t): voli[z.t] = [0, 0, 0]
				voli[z.t][0] += 1
				if z.ok == 1: voli[z.t][1] += 1
				if z.ok == 3: voli[z.t][2] += 1
			for id in x.scorte: if x.scorte[id] < 0: errori += 1; print("SCORTA NEGATIVA ", id)
		if m.s.get("senza_luna", false): senza += 1
		else:
			anni[m.s.anno] = anni.get(m.s.anno, 0) + 1
			var w: String = m.g(m.s.vince[0]).car; vinte[w] = vinte.get(w, 0) + 1
	print("partite ", n, "  errori ", errori, "  senza Luna ", senza, "  mosse medie ", mosse / n, "  astronauti persi a partita ", snappedf(float(morti) / n, 0.1))
	print("anno della Luna ", anni); print("vittorie ", vinte); print("missioni [tentate, riuscite, catastrofi] ", voli)
	quit(1 if errori else 0)
