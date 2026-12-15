extends Node
# gira le schermate e le fotografa
var g; var n := 0; var dest := "/root/g"
func foto(nome: String) -> void:
	for k in 14: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%02d_%s.jpg" % [dest, n, nome], 0.9); n += 1
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("dest="): dest = a.trim_prefix("dest=")
	g = load("res://scenes/main.tscn").instantiate(); add_child(g); g.scene_voli = "tutti"
	await foto("menu"); g.preparazione(); await foto("prep")
	g.prep.reborn = OS.get_cmdline_user_args().has("reborn"); g.prep.naz[2] = ["europa", "ia", "metodico"]; g.comincia(); g.m.rng.seed = 5
	while g.m.di_turno() != 0: var t: int = g.m.di_turno(); var c = IA.decidi(g.m, t); g._esegui(t, c[0], c[1])
	await foto("evento"); g.fai(0, "carta", {"k": 0}); await foto("evento_fatto")
	while g.m.s.fase != "piano" or g.m.di_turno() != 0: var t: int = g.m.di_turno(); var c = IA.decidi(g.m, t); g._esegui(t, c[0], c[1])
	for p in ["sat", "A"]: g.fai(0, "compra", {"id": p})
	await foto("acquisti"); g.fai(0, "prosegui", {}); g.fai(0, "ricerca", {"id": "A", "n": 4}); await foto("ricerca")
	# avanti veloce: un programma maturo
	for p in Dati.ORDINE: if p != "rampa" and p != "G" and p != "h": g.m.g(0).prog[p] = {"f": 88}; g.m.g(0).scorte[p] = 2
	for k in 7: g.m._recluta(0, k % 4)
	g.m.g(0).rampe = [0, 0]; g.m.g(0).dich = 2; g.fai(0, "prosegui", {}); var pp = g.corpo.get_child(0).get_child(0); g.progetta = true
	pp._metti(pp.nuova_missione("all")); await foto("progetto")
	pp.scelto = 1; pp._metti(pp.nuova_missione("orb")); g.bozza[1].attr = true; pp.monta(); await foto("progetto2")
	print(g.m.controlla_piano(0, g.bozza, 1))
	g.bozza.pop_back(); g.conferma_piano(0)
	while g.m.s.fase == "piano": var t: int = g.m.di_turno(); var c = IA.decidi(g.m, t); g._esegui(t, c[0], c[1])
	while g.m.s.volo.i != 0:
		g.in_scena = false; var t: int = g.m.di_turno(); var c = IA.decidi(g.m, t); g._esegui(t, c[0], c[1])
	g._mappa(); g.in_scena = false; g.mostra(); await foto("rampa")
	g.m.dadi_fissi = [1]; g.fai(0, "passo", {}); await foto("decollo"); g._finita(); await foto("esito")
	g.m.dadi_fissi = [100, 100, 80, 20] if not g.prep.reborn else [100]; g.fai(0, "passo", {}); g._finita(); await foto("guasto")
	g.primati(); await foto("primati"); g.diario(); await foto("diario"); g.regole(); await foto("regole"); g.opzioni(); await foto("opzioni"); g.chiudi_finestra()
	g.spionaggio(0); await foto("spie"); g.chiudi_finestra()
	g.m.s.volo = {}; g.m.s.lanci = []; g.m.s.fase = "riepilogo"; g.in_scena = false; g.mostra(); await foto("riepilogo")
	g.m.s.vince = [0]; g.m.s.fase = "fine"; g.mostra(); for k in 60: await get_tree().process_frame
	await foto("fine"); get_tree().quit()
