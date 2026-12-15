class_name Dati
## Tutti i numeri del gioco, dal Foglio di Ricerca e Sviluppo e dalle Appendici del regolamento.
## Dove testo e foglio non coincidono (tute EVA 15/18 MB, stadi 60/65%) vale il foglio di gioco.

const NAZ := {
	"usa": {"nome": "Stati Uniti", "col": "3f74b8"}, "urss": {"nome": "Unione Sovietica", "col": "b8392b"},
	"europa": {"nome": "Europa", "col": "3f9460"}, "asia": {"nome": "Asia", "col": "d39b2c"},
}
const ORD_NAZ := ["usa", "urss", "europa", "asia"]

## ini = costo del programma, uni = costo di un'unità, peso, port = portata, f0 = sicurezza iniziale,
## dado = costo di un dado di ricerca, maxr = massimo con la ricerca, maxe = massimo con l'esperienza
const PROG := {
	"sat": {"n": "Satellite orbitale", "s": "Satellite", "g": "S", "ini": 6, "uni": 1, "peso": 300, "f0": 40, "dado": 1, "maxr": 95, "maxe": 98},
	"int": {"n": "Satellite interplanetario", "s": "Interplanetario", "g": "S", "ini": 24, "uni": 4, "peso": 600, "f0": 40, "dado": 3, "maxr": 90, "maxe": 93},
	"son": {"n": "Sonda lunare", "s": "Sonda lunare", "g": "S", "ini": 30, "uni": 6, "peso": 1200, "f0": 40, "dado": 4, "maxr": 85, "maxe": 88},
	"att": {"n": "Modulo d'attracco", "s": "Attracco", "g": "S", "ini": 18, "uni": 2, "peso": 300, "f0": 45, "dado": 0, "maxr": 0, "maxe": 98},
	"A": {"n": "Razzo a uno stadio", "s": "Uno stadio", "g": "R", "ini": 24, "uni": 3, "port": 500, "f0": 10, "dado": 2, "maxr": 85, "maxe": 98},
	"B": {"n": "Razzo a due stadi", "s": "Due stadi", "g": "R", "ini": 60, "uni": 12, "port": 1500, "f0": 10, "dado": 4, "maxr": 90, "maxe": 98},
	"C": {"n": "Razzo a tre stadi", "s": "Tre stadi", "g": "R", "ini": 84, "uni": 18, "port": 3200, "f0": 5, "dado": 6, "maxr": 95, "maxe": 98},
	"G": {"n": "Razzo gigante", "s": "Gigante", "g": "R", "ini": 150, "uni": 30, "port": 4800, "f0": 5, "dado": 7, "maxr": 95, "maxe": 98},
	"D": {"n": "Razzi ausiliari", "s": "Ausiliari", "g": "R", "ini": 12, "uni": 3, "port": 1000, "f0": 10, "dado": 2, "maxr": 85, "maxe": 98},
	"F": {"n": "Motore di spinta", "s": "Spinta", "g": "V", "ini": 12, "uni": 3, "peso": 300, "f0": 10, "dado": 1, "maxr": 95, "maxe": 98},
	"a": {"n": "Capsula a un posto", "s": "Un posto", "g": "V", "ini": 18, "uni": 2, "peso": 500, "posti": 1, "f0": 10, "dado": 1, "maxr": 80, "maxe": 93},
	"b": {"n": "Capsula a due posti", "s": "Due posti", "g": "V", "ini": 24, "uni": 6, "peso": 700, "posti": 2, "f0": 10, "dado": 2, "maxr": 85, "maxe": 98},
	"c": {"n": "Capsula a tre posti", "s": "Tre posti", "g": "V", "ini": 36, "uni": 12, "peso": 1300, "posti": 3, "f0": 10, "dado": 5, "maxr": 90, "maxe": 98},
	"f": {"n": "Mininavetta a tre posti", "s": "Mininavetta", "g": "V", "ini": 60, "uni": 30, "peso": 1000, "posti": 3, "f0": 5, "dado": 7, "maxr": 95, "maxe": 98},
	"h": {"n": "Capsula-modulo a quattro posti", "s": "Quattro posti", "g": "V", "ini": 60, "uni": 30, "peso": 4300, "posti": 4, "f0": 5, "dado": 7, "maxr": 90, "maxe": 98},
	"e": {"n": "Modulo lunare a un posto", "s": "Modulo 1 posto", "g": "V", "ini": 42, "uni": 8, "peso": 700, "posti": 1, "f0": 10, "dado": 4, "maxr": 90, "maxe": 98},
	"d": {"n": "Modulo lunare a due posti", "s": "Modulo 2 posti", "g": "V", "ini": 30, "uni": 8, "peso": 1500, "posti": 2, "f0": 10, "dado": 2, "maxr": 90, "maxe": 98},
	"eva": {"n": "Tute spaziali", "s": "Tute", "g": "E", "ini": 18, "uni": 0, "f0": 30, "dado": 1, "maxr": 98, "maxe": 98},
	"foto": {"n": "Ricognizione fotografica", "s": "Ricognizione", "g": "E", "ini": 0, "uni": 0, "f0": 65, "dado": 0, "maxr": 0, "maxe": 100},
	"ast": {"n": "Astronauti e addestramento", "s": "Astronauti", "g": "E", "ini": 18, "uni": 2, "f0": 0, "dado": 0, "maxr": 0, "maxe": 0},
	"rampa": {"n": "Rampa di lancio in più", "s": "Nuova rampa", "g": "E", "ini": 30, "uni": 30, "f0": 0, "dado": 0, "maxr": 0, "maxe": 0},
}
const ORDINE := ["sat", "int", "son", "att", "A", "B", "C", "G", "D", "F", "a", "b", "c", "f", "h", "e", "d", "eva", "ast", "rampa"]
const RAZZI := ["A", "B", "C", "G"]
const CAPSULE := ["a", "b", "c", "f", "h"]
const MODULI := ["e", "d"]

## Sicurezza iniziale con le tecnologie affini già al 75%
static func iniziale(id: String, ok: Callable) -> int:
	var f: int = PROG[id].f0
	match id:
		"sat": f = 60 if ok.call("son") else (50 if ok.call("int") else 40)
		"int": f = 50 if ok.call("son") else (45 if ok.call("sat") else 40)
		"son": f = 50 if ok.call("int") else (45 if ok.call("sat") else 40)
		"A": if ok.call("B") or ok.call("C") or ok.call("D") or ok.call("G"): f = 35
		"B": f = _doppio(ok.call("A") or ok.call("D"), ok.call("C") or ok.call("G"), 10, 25, 40, 65)
		"C": f = _doppio(ok.call("A") or ok.call("D"), ok.call("B") or ok.call("G"), 5, 15, 35, 60)
		"G": f = _doppio(ok.call("A") or ok.call("D"), ok.call("B") or ok.call("C"), 5, 10, 25, 35)
		"D": if ok.call("A") or ok.call("B") or ok.call("C") or ok.call("G"): f = 30
		"F": if ok.call("A") or ok.call("B") or ok.call("C") or ok.call("D") or ok.call("G"): f = 25
		"a": if ok.call("b") or ok.call("c") or ok.call("h"): f = 40
		"b": f = 40 if ok.call("c") or ok.call("h") else (20 if ok.call("a") else 10)
		"c": f = 40 if ok.call("h") or (ok.call("a") and ok.call("b")) else (30 if ok.call("b") else (20 if ok.call("a") else 10))
		"d": f = 40 if ok.call("h") else (30 if ok.call("e") else 10)
		"e": f = 40 if ok.call("h") else (30 if ok.call("d") else 10)
		"h":
			var cap: bool = ok.call("a") or ok.call("b") or ok.call("c")
			if cap and (ok.call("d") or ok.call("e")): f = 35
			elif ok.call("c"): f = 25
			elif ok.call("b"): f = 15
			elif ok.call("a"): f = 10
	return f

static func _doppio(x: bool, y: bool, v0: int, v1: int, v2: int, v3: int) -> int:
	return v3 if x and y else (v2 if y else (v1 if x else v0))

## Le otto tappe nell'ordine del regolamento (saltarne una costa 3% al primo lancio che la salta)
const TAPPE := ["sat", "sub", "orb", "flyby", "sonda", "pass", "orbl", "all"]
const MISS := {
	"sat": {"n": "Satellite orbitale", "d": "Il primo bip dallo spazio."},
	"sub": {"n": "Volo suborbitale", "d": "Su e giù: il primo salto oltre l'atmosfera."},
	"orb": {"n": "Volo orbitale", "d": "Un equipaggio attorno alla Terra, con attracco e passeggiata a scelta."},
	"mod": {"n": "Modulo d'attracco", "d": "Porta in orbita il bersaglio per gli attracchi di quest'anno."},
	"flyby": {"n": "Satellite attorno alla Luna", "d": "Un satellite interplanetario fotografa la Luna."},
	"sonda": {"n": "Sonda sulla Luna", "d": "Si posa sul suolo e migliora molto la ricognizione."},
	"marte": {"n": "Satellite verso Marte", "d": "Due passi quest'anno, due il prossimo."},
	"venere": {"n": "Satellite verso Venere", "d": "Due passi quest'anno, due il prossimo."},
	"pass": {"n": "Passaggio attorno alla Luna", "d": "Dodici uomini hanno visto la faccia nascosta: tocca a te."},
	"orbl": {"n": "Orbita lunare", "d": "Si entra in orbita attorno alla Luna e si torna."},
	"all": {"n": "Allunaggio", "d": "Venti passi. Chi torna a casa vince la corsa."},
}
const UMANE := ["sub", "orb", "pass", "orbl", "all"]
const LUNARI := ["pass", "orbl", "all"]

## Effetti delle missioni sul budget: primo, secondo, terzo, successive, fallimento
const BONUS := {
	"sat": ["Satellite orbitale", 16, 10, 6, 2, -3], "uomo": ["Uomo nello spazio", 24, 12, 6, 2, -10],
	"orb": ["Volo orbitale", 16, 10, 6, 2, -10], "attr": ["Attracco con equipaggio", 11, 7, 4, 1, -2],
	"pass_sp": ["Passeggiata spaziale", 11, 7, 4, 1, -2], "attr_int": ["Attracco internazionale", 12, 6, 4, 2, -4],
	"due": ["Equipaggio di due", 10, 4, 2, 0, -10], "tre": ["Equipaggio di tre", 20, 10, 5, 0, -10],
	"quattro": ["Equipaggio di quattro", 30, 16, 10, 0, -10], "navetta": ["Navetta riutilizzabile", 30, 16, 10, 4, -10],
	"eq_int": ["Equipaggio internazionale", 12, 6, 4, 2, -4], "flyby": ["Satellite attorno alla Luna", 6, 4, 3, 2, -3],
	"marte": ["Satellite verso Marte", 8, 6, 4, 2, -3], "venere": ["Satellite verso Venere", 8, 6, 4, 2, -3],
	"pass": ["Passaggio attorno alla Luna", 15, 7, 3, 1, -10], "orbl": ["Orbita lunare", 30, 14, 10, 4, -10],
	"sonda": ["Sonda sulla Luna", 20, 12, 8, 4, -6], "all": ["Allunaggio", 0, 0, 0, 0, -10],
	"socc": ["Soccorso", 12, 12, 12, 12, 8],
}

const PASSI := {
	"decollo": ["Decollo", "A"], "orbita": ["Accensione orbitale", "E"], "attivita": ["Attività in orbita", "G"],
	"acceso": ["Accensione del modulo", "O"], "attracco": ["Attracco", "O"], "eva": ["Passeggiata spaziale", "H"],
	"rotta": ["Rotta per la Luna", "F"], "viaggio": ["In viaggio", "G"], "viaggio2": ["Viaggio di ritorno", "G"],
	"orbluna": ["Ingresso in orbita lunare", "J"], "attluna": ["Attività in orbita lunare", "G"],
	"discesa": ["Discesa verso la Luna", "K"], "foto": ["Ricognizione", "L"], "allunaggio": ["Allunaggio", "M"],
	"passeggiata": ["Passeggiata lunare", "H"], "decluna": ["Decollo dalla Luna", "N"], "attracco2": ["Nuovo attracco", "O"],
	"rottaterra": ["Rotta per la Terra", "I"], "orbterra": ["Ingresso in orbita terrestre", "E"], "attterra": ["Attività in orbita", "G"],
	"deorb": ["Uscita dall'orbita", "P"], "rientro": ["Rientro", "C"], "recupero": ["Recupero", "D"],
	"rottap": ["Rotta per il pianeta", "F"], "orbpian": ["Orbita del pianeta", "J"], "attpian": ["Attività attorno al pianeta", "G"],
	"aggancio": ["Incontro con i naufraghi", "O"],
}
const NOMI := {
	"usa": ["Walker", "Hayes", "Colton", "Reed", "Mercer", "Dalton", "Brooks", "Sawyer", "Tucker", "Maddox", "Flynn", "Garrett", "Lowell", "Parker", "Quinn", "Boone"],
	"urss": ["Volkov", "Sokolova", "Morozov", "Orlov", "Petrenko", "Zaitsev", "Lebedev", "Kuzmina", "Baranov", "Gorin", "Melnik", "Fedorova", "Antonov", "Rybakov", "Belov", "Karpov"],
	"europa": ["Rossetti", "Moreau", "Lindqvist", "Keller", "Navarro", "Whitfield", "De Vries", "Colombo", "Dubois", "Hartmann", "Silva", "Bianchi", "Nilsen", "Fontana", "Berger", "Marini"],
	"asia": ["Tanaka", "Li Wei", "Sharma", "Kimura", "Chen Yu", "Rao", "Park", "Nakano", "Zhang Min", "Patel", "Sato", "Liu Yang", "Gupta", "Ono", "Wang Jun", "Mehta"],
}
static var _ev: Array = []
static func eventi() -> Array:
	if _ev.is_empty():
		_ev = JSON.parse_string(FileAccess.get_file_as_string("res://dati/eventi.json"))
	return _ev
static func evento(id: int) -> Dictionary:
	return eventi()[id - 1]
