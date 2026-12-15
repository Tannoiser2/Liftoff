extends Node
# gira le schermate e le fotografa
var g; var n := 0; var salta := []; var dest := "/root/g"
func foto(nome: String) -> void:
	if salta.size() and not salta.any(func(q): return nome.begins_with(q)): return
	for k in 14: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%02d_%s.jpg" % [dest, n, nome], 0.9); n += 1
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("dest="): dest = a.trim_prefix("dest=")
		elif a.begins_with("solo="): salta = a.trim_prefix("solo=").split(",")
	g = load("res://scenes/main.tscn").instantiate(); add_child(g); g.scene_voli = "tutti"
	await foto("menu"); g.preparazione(); await foto("prep")
	g.prep.reborn = OS.get_cmdline_user_args().has("reborn"); g.prep.naz[2] = ["europa", "ia", "metodico"]; g.comincia(); g.m.rng.seed = 5
	while g.m.di_turno() != 0: var t: int = g.m.di_turno(); var c = IA.decidi(g.m, t); g._esegui(t, c[0], c[1])
	await foto("evento"); g.fai(0, "carta", {"k": 0}); await foto("evento_fatto")
	while g.m.s.fase != "piano" or g.m.di_turno() != 0: var t: int = g.m.di_turno(); var c = IA.decidi(g.m, t); g._esegui(t, c[0], c[1])
	for p in ["sat", "A"]: g.fai(0, "compra", {"id": p})
	await foto("porto")
	for z in ["razzi", "capsule", "moduli", "satelliti", "uomini", "rampe", "elenco"]:
		g.corpo.get_child(0).get_child(0)._zona(z); g.porto._gt = 0.99; g.porto.cam.tt = 0.99; g.porto.cam.durata = 0.01
		await foto("zona_" + z)
	g.corpo.get_child(0).get_child(0)._zona(""); g.fai(0, "prosegui", {}); g.fai(0, "ricerca", {"id": "A", "n": 4}); await foto("ricerca")
	# avanti veloce: un programma maturo
	for p in Dati.ORDINE: if p != "rampa" and p != "G" and p != "h": g.m.g(0).prog[p] = {"f": 88}; g.m.g(0).scorte[p] = 2
	for k in 7: g.m._recluta(0, k % 4)
	g.m.g(0).rampe = [0, 0]; g.m.g(0).dich = 2; g.fai(0, "prosegui", {}); var pp = g.corpo.get_child(0).get_child(0); g.progetta = true
	pp._metti(pp.nuova_missione("all")); await foto("progetto")
	pp.scelto = 1; pp._metti(pp.nuova_missione("orb")); g.bozza[1].attr = true; pp.monta(); await foto("progetto2"); g.progetta = false; g.m.g(0).passo = "ricerca"; g.mostra(); await foto("maturo"); for k in 40: await get_tree().process_frame
	for z in ["razzi", "capsule", "moduli", "satelliti", "uomini", "rampe"]: g.corpo.get_child(0).get_child(0)._zona(z); g.porto._gt = 0.99; g.porto.cam.tt = 0.99; g.porto.cam.durata = 0.01; await foto("mat_" + z)
	g.m.g(0).passo = "missioni"; g.progetta = true; g.mostra()
	print(g.m.controlla_piano(0, g.bozza, 1))
	g.bozza.pop_back(); g.conferma_piano(0)
	while g.m.s.fase == "piano": var t: int = g.m.di_turno(); var c = IA.decidi(g.m, t); g._esegui(t, c[0], c[1])
	while g.m.s.volo.i != 0:
		g.in_scena = false; var t: int = g.m.di_turno(); var c = IA.decidi(g.m, t); g._esegui(t, c[0], c[1])
	g._mappa(); g.in_scena = false; g.mostra(); await foto("rampa")
	g.m.dadi_fissi = [1]; g.fai(0, "passo", {}); await foto("decollo"); g._finita(); await foto("esito")
	var mn: Dictionary = g.m.s.volo.duplicate(true)
	for q in ["orbita", "rotta", "viaggio", "orbluna", "discesa", "rottaterra"]:
		if salta.size() and not "tratto" in salta: break
		var vv: Dictionary = mn.duplicate(true); vv.k = vv.passi.find(q) + 1; vv.fin = false; vv.ult = {"passo": q, "scena": "ok", "ok": true, "grav": 0, "righe": ["Tutto bene."], "soglia": 80}; vv.storia = vv.passi.slice(0, vv.k).map(func(_z): return {"g": 0}); vv.erase("attesa"); g.m.s.volo = vv; g._vuota(g.corpo); g._gira(vv)
		while g.scena is Traiettoria and g.scena.t < 2.6: await get_tree().process_frame
		await foto("tratto_" + q)
	g.in_scena = false; g._metti_traiettoria(g.m.s.volo, g.m.s.volo.k, true); g._vuota(g.corpo); g._hud(g.m.s.volo, false); await foto("tratto_fermo"); g.m.s.volo = mn; g.in_scena = false
	g.m.dadi_fissi = [100, 100, 80, 20] if not g.prep.reborn else [100]; g.fai(0, "passo", {}); g._finita(); await foto("guasto")
	g.primati(); await foto("primati"); g.diario(); await foto("diario"); g.regole(); await foto("regole"); g.opzioni(); await foto("opzioni"); g.chiudi_finestra()
	g.spionaggio(0); await foto("spie"); g.chiudi_finestra()
	g.m.s.volo = {}; g.m.s.lanci = []; g.m.s.fase = "riepilogo"; g.in_scena = false; g.mostra(); await foto("riepilogo")
	g.m.s.vince = [0]; g.m.s.fase = "fine"; g.mostra(); for k in 60: await get_tree().process_frame
	await foto("fine"); get_tree().quit()
