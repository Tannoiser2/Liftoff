class_name Rete
extends Node
## Ponte fra Godot e la pagina web (web/js/ponte.js): stanza su Firebase e memoria del browser.
## Fuori dal browser salva in user:// e non apre stanze.

signal evento(e: Dictionary)
var fr = null

func _ready() -> void:
	if OS.has_feature("web"): fr = JavaScriptBridge.get_interface("FR")

func _process(_d: float) -> void:
	if fr == null: return
	var s = fr.preleva()
	if s == null or str(s) == "" or str(s) == "[]": return
	var l = JSON.parse_string(str(s))
	if l is Array:
		for e in l: if e is Dictionary: evento.emit(e)

func c_e() -> bool: return fr != null
func parametri() -> Dictionary:
	var d := {}
	if fr == null:
		for a in OS.get_cmdline_user_args(): var kv := a.split("="); d[kv[0]] = kv[1] if kv.size() > 1 else ""
		return d
	var p = JSON.parse_string(str(fr.parametri())); return p if p is Dictionary else d
func apri(miei: Array) -> void: if fr: fr.apri(JSON.stringify(miei))
func entra(codice: String, posto := -1, nome := "") -> void: if fr: fr.entra(codice, posto, nome)
func esci() -> void: if fr: fr.esci()
func stato(d: Dictionary) -> void: if fr: fr.stato(JSON.stringify(d))
func manda(posto: int, k: String, v: Dictionary) -> void: if fr: fr.manda(posto, k, JSON.stringify(v))
func qr(t: String) -> String: return str(fr.qr(t)) if fr else ""
func salva(k: String, v: String) -> void:
	if fr: fr.salva(k, v)
	elif not OS.get_cmdline_user_args().has("senza_salvataggi"):
		var f := FileAccess.open("user://%s.json" % k, FileAccess.WRITE)
		if f: f.store_string(v)
func carica(k: String) -> String:
	if fr: var s = fr.carica(k); return "" if s == null else str(s)
	return FileAccess.get_file_as_string("user://%s.json" % k) if FileAccess.file_exists("user://%s.json" % k) else ""
func schermo_intero() -> void:
	if fr: fr.schermoIntero()
	else:
		var w := get_window(); w.mode = Window.MODE_WINDOWED if w.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
