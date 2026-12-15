class_name Stile
## Console anni Sessanta: lamiera smaltata, quadranti neri, tasti color crema. Tutti i mattoni dell'interfaccia.

const SMALTO := Color("8b968a"); const SMALTO_S := Color("5f6a61"); const SMALTO_C := Color("a9b2a6"); const NERO := Color("14181a"); const CREMA := Color("ebe4c8")
const AMBRA := Color("eda63c"); const ROSSO := Color("b53a27"); const INK := Color("20261f"); const VERDE := Color("8fce7f"); const GRIGIO := Color("9aa29a")
static var titoli: Font = load("res://font/Michroma-Regular.ttf")
static var testo: Font = load("res://font/B612-Regular.ttf")
static var grasso: Font = load("res://font/B612-Bold.ttf")

static func box(c: Color, r := 4, bordo := Color.TRANSPARENT, sp := 0, mx := 12, my := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.border_color = bordo; s.set_border_width_all(sp)
	s.content_margin_left = mx; s.content_margin_right = mx; s.content_margin_top = my; s.content_margin_bottom = my; return s

static func lab(t: String, d := 16, c := INK, f: Font = null) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_override("font", f if f else testo); l.add_theme_font_size_override("font_size", d); l.add_theme_color_override("font_color", c); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l

## testo che va a capo: ha sempre una larghezza minima, cosi' non si schiaccia in colonna
static func para(t: String, largo: int, d := 16, c := INK, f: Font = null) -> Label:
	var l := lab(t, d, c, f); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = largo; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; return l

static func pan(c := SMALTO, bordo := SMALTO_S, sp := 4, mx := 16, my := 12, r := 4) -> PanelContainer:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", box(c, r, bordo, sp, mx, my)); return p

static func tasto(t: String, f: Callable, acceso := false, d := 16, alto := 46) -> Button:
	var b := Button.new(); b.text = t; b.focus_mode = Control.FOCUS_NONE; b.custom_minimum_size = Vector2(0, alto)
	b.add_theme_font_override("font", grasso); b.add_theme_font_size_override("font_size", d); colora(b, AMBRA if acceso else CREMA); b.pressed.connect(f); return b

static func colora(b: Button, base: Color, ink := INK) -> void:
	for k in ["normal", "hover", "pressed", "disabled"]:
		var c := base.lightened(0.12) if k == "hover" else (base.darkened(0.15) if k == "pressed" else base)
		if k == "disabled": c = SMALTO.lerp(SMALTO_S, 0.25)
		b.add_theme_stylebox_override(k, box(c, 3, NERO if k != "disabled" else SMALTO_S, 2, 12, 6))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(k, ink)
	b.add_theme_color_override("font_disabled_color", Color(INK, 0.45))

static func rosso(b: Button) -> Button: colora(b, ROSSO, Color("fff4e0")); return b

static func h(sep := 10, al := BoxContainer.ALIGNMENT_BEGIN) -> HBoxContainer:
	var x := HBoxContainer.new(); x.add_theme_constant_override("separation", sep); x.alignment = al; return x
static func v(sep := 8) -> VBoxContainer:
	var x := VBoxContainer.new(); x.add_theme_constant_override("separation", sep); return x
static func griglia(n: int, sep := 8) -> GridContainer:
	var g := GridContainer.new(); g.columns = n; g.add_theme_constant_override("h_separation", sep); g.add_theme_constant_override("v_separation", sep); return g
static func molla() -> Control:
	var c := Control.new(); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; c.size_flags_vertical = Control.SIZE_EXPAND_FILL; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; return c
static func foto(p: String, w: int, hh: int) -> TextureRect:
	var t := TextureRect.new(); t.texture = load(p); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.custom_minimum_size = Vector2(w, hh); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; return t
static func quadrante(t: String, d := 20, c := AMBRA, largo := 0) -> PanelContainer:
	var p := pan(NERO, SMALTO_S, 2, 10, 4, 3); var l := lab(t, d, c, titoli); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.custom_minimum_size.x = largo; l.name = "L"; p.add_child(l); return p
static func sicurezza(f: int) -> Color:
	return Color("e2543a") if f < 50 else (AMBRA if f < 75 else Color("7fbf6c"))
static func naz(n: String) -> Color: return Color(Dati.NAZ[n].col)

## barra della sicurezza, con tacca al massimo raggiungibile con la ricerca
class Barra extends Control:
	var f := 0; var m := 0
	func _init(ff: int, mm: int, w := 0.0, hh := 12.0) -> void: f = ff; m = mm; custom_minimum_size = Vector2(w, hh); mouse_filter = Control.MOUSE_FILTER_IGNORE; size_flags_horizontal = Control.SIZE_EXPAND_FILL
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), NERO); draw_rect(Rect2(2, 2, (size.x - 4) * f / 100.0, size.y - 4), Stile.sicurezza(f))
		for k in range(10, 100, 10): draw_rect(Rect2(size.x * k / 100.0, 0, 1, size.y * 0.35), Color(1, 1, 1, 0.22))
		if m > 0: draw_rect(Rect2(2 + (size.x - 4) * m / 100.0 - 1, 0, 2, size.y), CREMA)

## dado a sei facce disegnato, senza caratteri speciali
class Dado extends Control:
	var n := 1
	func _init(k: int, lato := 26.0) -> void: n = k; custom_minimum_size = Vector2(lato, lato); mouse_filter = Control.MOUSE_FILTER_IGNORE; size_flags_vertical = Control.SIZE_SHRINK_CENTER
	func _draw() -> void:
		var l := size.x; draw_style_box(Stile.box(CREMA, 4, NERO, 1), Rect2(0, 0, l, l)); var r := l * 0.09
		var p := {1: [[0, 0]], 2: [[-1, -1], [1, 1]], 3: [[-1, -1], [0, 0], [1, 1]], 4: [[-1, -1], [1, 1], [-1, 1], [1, -1]], 5: [[-1, -1], [1, 1], [-1, 1], [1, -1], [0, 0]], 6: [[-1, -1], [1, 1], [-1, 1], [1, -1], [-1, 0], [1, 0]]}
		for q in p.get(n, []): draw_circle(Vector2(l / 2 + q[0] * l * 0.26, l / 2 + q[1] * l * 0.26), r, INK)

## il percorso della missione: la rampa, un nodo per passo e il missile che ci viaggia sopra
class Rotta extends Control:
	var passi: Array = []; var storia: Array = []; var k := 0; var pos := 0.0; var meta := 0.0; var corre := false; var colore := CREMA; var scoppio := -1.0; var ora := 0.0
	func x_di(q: float) -> float: return 20.0 + (size.x - 40.0) * q / maxf(1.0, passi.size())
	func _process(dt: float) -> void:
		ora += dt; if scoppio >= 0.0: scoppio += dt
		queue_redraw()
	func _draw() -> void:
		var n := passi.size()
		if n == 0: return
		var y := size.y / 2 + 2; draw_line(Vector2(x_di(0), y), Vector2(x_di(n), y), SMALTO_S, 4.0); draw_line(Vector2(x_di(0), y), Vector2(x_di(pos), y), colore.lerp(AMBRA, 0.35), 4.0)
		draw_rect(Rect2(x_di(0) - 8, y + 5, 16, 4), NERO); draw_rect(Rect2(x_di(0) - 9, y - 9, 3, 17), NERO)      # la rampa
		for i in n:
			var c := SMALTO_S
			if i < storia.size(): c = [Color("7fbf6c"), AMBRA, Color("e08a3a"), Color("e2543a")][clampi(int(storia[i].g), 0, 3)]
			var p := Vector2(x_di(i + 1), y); var ora_qui: bool = i == k and not scoppio >= 0.0; draw_circle(p, 8.0 if not ora_qui else 9.0 + sin(ora * 4.0), NERO if not ora_qui else AMBRA); draw_circle(p, 6.0, c if not ora_qui else NERO)
		var m := Vector2(x_di(pos), y + (sin(ora * 23.0) * 0.8 if corre else 0.0)); var s := clampf(size.y / 30.0, 0.8, 1.4)
		if scoppio >= 0.0:
			for j in 9: var a := TAU * j / 9.0 + 0.3; var r := (6.0 + 16.0 * minf(1.0, scoppio * 1.6)) * s; draw_line(m + Vector2(cos(a), sin(a)) * r * 0.4, m + Vector2(cos(a), sin(a)) * r, AMBRA if j % 2 else Color("e2543a"), 3.0)
			return
		var pt := func(l: Array) -> PackedVector2Array: return PackedVector2Array(l.map(func(q): return m + Vector2(q[0], q[1]) * s))
		if corre: var fl := 15.0 + 5.0 * sin(ora * 41.0); draw_colored_polygon(pt.call([[-17, -4], [-17 - fl, 0], [-17, 4]]), AMBRA); draw_colored_polygon(pt.call([[-17, -2.2], [-17 - fl * 0.55, 0], [-17, 2.2]]), Color("fff4d0"))
		draw_colored_polygon(pt.call([[-19, -11], [-12, -11], [-5, 0], [-12, 11], [-19, 11], [-15, 0]]), colore.darkened(0.25))        # pinne
		draw_colored_polygon(pt.call([[-18, -6.5], [9, -6.5], [16, -4.4], [22, 0], [16, 4.4], [9, 6.5], [-18, 6.5]]), NERO)
		draw_colored_polygon(pt.call([[-16.5, -5], [8, -5], [8, 5], [-16.5, 5]]), CREMA); draw_colored_polygon(pt.call([[8, -5], [14.5, -3.4], [20, 0], [14.5, 3.4], [8, 5]]), colore); draw_colored_polygon(pt.call([[-9, -5], [-5, -5], [-5, 5], [-9, 5]]), colore); draw_circle(m + Vector2(3, 0) * s, 2.4 * s, NERO)
