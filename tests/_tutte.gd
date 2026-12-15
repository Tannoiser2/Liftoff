extends Node
## Fa scorrere tutte le scene del catalogo, per ogni passo in cui possono capitare, e controlla che finiscano.
const PASSI := {"A": ["decollo"], "E": ["orbita"], "F": ["rotta", "orbluna", "rottaterra", "orbterra"], "G": ["attivita", "viaggio"], "H": ["eva", "passeggiata"], "K": ["discesa"], "L": ["foto"], "M": ["allunaggio"], "N": ["decluna"], "O": ["attracco", "attracco2", "acceso"], "C": ["rientro"], "D": ["recupero"], "Q": ["recupero"], "P": ["deorb"]}
func _ready() -> void:
	Engine.time_scale = 1.0; var l: Array = []
	for r in Guasti.LISTA: for p in PASSI[r[0]]: l.append([p, r[2], "f" if r[0] == "Q" or r[2] in ["l:mare", "l:plana", "l:plana_ko"] else ["a", "b", "c"][l.size() % 3]])
	for p in Guasti.RIMEDI: for q in Guasti.RIMEDI[p]: l.append([p, q, "c"])
	for p in ["decollo", "orbita", "rotta", "viaggio", "attracco", "orbluna", "discesa", "foto", "allunaggio", "passeggiata", "decluna", "attluna", "attracco2", "rottaterra", "viaggio2", "orbterra", "attterra", "deorb", "rientro", "recupero", "eva", "attivita", "acceso"]: for c in 4: l.append([p, "", ["b", "c", "f", "c"][c]])
	var ag := OS.get_cmdline_user_args(); var qui := int(ag[0]) if ag.size() else 0; var di_ := int(ag[1]) if ag.size() > 1 else 1; l = range(l.size()).filter(func(z): return z % di_ == qui).map(func(z): return l[z])
	var n := 0; var male := 0; var max_t := 0.0; var lungo := ""
	for e in l:
		for gr in ([1, 3] if e[1] != "" else [0]):
			n += 1; var sc: String = "ok" if e[1] == "" else {"m:spento": "annullato", "m:niente_sito": "annullato", "m:risale": "annullato", "m:cresta": "schianto", "m:cade": "schianto", "m:esplode": "schianto", "m:bloccati": "bloccato"}.get(e[1], "problema" if gr == 1 else "perso"); if e[1].begins_with("l:") and gr == 3: sc = "salita"
			var u := {"passo": e[0], "scena": sc, "ok": gr < 3, "grav": gr, "righe": []}; if e[1] != "": u.motivo = e[1]; u.voce_a = "a"; u.voce_b = "b"
			var s := Scena.per(u, {"tipo": "all", "razzo": ["A", "B", "C"][n % 3], "umana": true, "mod": "d" if n % 2 else "e", "caps": e[2] if e[0] != "attracco" or e[2] != "a" else "c"}, Dati.ORD_NAZ[n % 4], {"caso": n, "eq": 1 + n % 3, "lem": 2}); var fin := [false]; s.finita.connect(func(): fin[0] = true); add_child(s); var g := 0
			while not fin[0] and g < 1000: g += 1; await get_tree().process_frame
			if not fin[0]: male += 1; print("NON FINISCE ", e, " ", gr)
			if s.t > max_t: max_t = s.t; lungo = str(e)
			s.queue_free(); await get_tree().process_frame
	print("scene provate ", n, "  che non finiscono ", male, "  la piu' lunga ", snappedf(max_t, 0.1), " s ", lungo); get_tree().quit()
