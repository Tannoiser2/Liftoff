extends Node
# partita intera giocata attraverso l'interfaccia: il posto umano lo muove l'IA. argomenti: reborn voli=tutti seme=3
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var g = load("res://scenes/main.tscn").instantiate(); add_child(g); g.scene_voli = "tutti"; g.ritmo = "calmo"; var passi := {}; var mostrati := {}
	for x in a: if x.begins_with("voli="): g.scene_voli = x.trim_prefix("voli=")
	g.prep.reborn = a.has("reborn"); g.prep.naz[2] = ["europa", "ia", "pratico"]; g.prep.naz[3] = ["asia", "ia", "visionario"]; g.m = null; Engine.time_scale = 40.0
	g.comincia(); var salti := 0; var n := 0; var viste := {}
	while g.m.s.fase != "fine" and n < 60000:
		n += 1; await get_tree().process_frame
		if g.m.s.fase == "lanci" and g.firma != "" and not (g.m.s.volo.has("attesa") and g.m.s.volo.attesa.tipo == "crisi"): passi["%d %s" % [g.m.s.diario.size(), g.firma]] = 1
		if g.in_scena:
			mostrati["%d %s" % [g.m.s.diario.size(), g.firma]] = 1
			viste["%s %s" % [g.m.s.volo.ult.passo, g.m.s.volo.ult.scena]] = 1
			if n % 3 == 0: g.scena.t += 3.0
			if g.scena.t > 60: print("SCENA INFINITA ", g.m.s.volo.ult); g._finita()
			continue
		if g.sopra.get_child_count(): g.chiudi_finestra()
		var t: int = g.m.di_turno()
		if n % 10000 == 9999: print(n, " ", g.m.s.fase, " ", t, " mie ", g.mie, " ", g.m.g(maxi(t,0)).passo, " att ", g.attesa_ia, " ", g.m.s.carta.get("fatta"), g.sopra.get_child_count())
		if t >= 0 and not g.io(t): continue
		var i: int = maxi(0, t); g.m.g(i).car = "metodico"; var c = IA.decidi(g.m, i)
		if c[0] == "piano": g.bozza = c[1].missioni.map(func(y): return g.corpo.get_child(0).get_child(0).nuova_missione(y.tipo).merged(y, true)); g.dich = c[1].dich; g.progetta = true; g.mostra(); g.conferma_piano(i)
		if c[0] == "piano" and g.m.s.fase == "piano" and g.m.di_turno() == i: g.fai(i, "piano", c[1])
		if c[0] != "piano": g.fai(i, c[0], c[1])
	print("passi di volo ", passi.size(), "  con la scena ", mostrati.size()); for q in passi: if not mostrati.has(q): print("SENZA SCENA ", q)
	print("fine ", g.m.s.anno, " vince ", g.m.s.vince, " fotogrammi ", n, " scene diverse ", viste.size()); print(viste.keys()); for k in 5: await get_tree().process_frame
	get_tree().quit()
