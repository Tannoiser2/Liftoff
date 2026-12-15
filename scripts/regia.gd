class_name Regia
extends Camera3D
# Telecamera unica: la regia automatica sceglie le inquadrature, ma in ogni momento
# si puo' prenderla in mano. Mouse: sinistro sposta, destro ruota, rotella zoom.
# Tocco: un dito sposta, due dita zoom + rotazione (segue le dita) + inclinazione.

signal presa_in_mano
var automatica := true
var yaw := 0.6; var incl := 0.12; var dist := 70.0; var campo := 45.0; var spost := Vector3.ZERO
var da := {}; var verso := {}; var tt := 1.0; var durata := 0.0
var soggetto := Vector3(0, 20, 0); var seguito := Vector3(0, 20, 0); var rigido := 0.0
var scossa := 0.0
var pavimento := 1.6; var min_d := 6.0; var max_d := 600.0; var min_i := -0.15
var _dita := {}
var _r := RandomNumberGenerator.new()

func _ready() -> void:
	far = 24000.0; near = 0.4

func inquadra(y: float, i: float, d: float, f := 45.0, s := Vector3.ZERO, dur := 0.0) -> void:
	if not automatica: return
	da = {"y": yaw, "i": incl, "d": dist, "f": campo, "s": spost}
	verso = {"y": y, "i": i, "d": d, "f": f, "s": s}
	durata = dur; tt = 0.0
	if dur <= 0.0: _applica(1.0); tt = 1.0

func _applica(k: float) -> void:
	k = smoothstep(0.0, 1.0, k)
	yaw = lerpf(da.y, verso.y, k); incl = lerpf(da.i, verso.i, k); dist = lerpf(da.d, verso.d, k); campo = lerpf(da.f, verso.f, k); spost = da.s.lerp(verso.s, k)

func aggiorna(dt: float, sogg: Vector3) -> void:
	if automatica and tt < 1.0:
		tt = minf(1.0, tt + dt / maxf(durata, 0.001)); _applica(tt)
	soggetto = sogg
	var c := soggetto + spost
	var p := c + Vector3(sin(yaw) * cos(incl), sin(incl), cos(yaw) * cos(incl)) * dist
	p.y = maxf(p.y, pavimento)
	var tr := Vector3.ZERO
	if scossa > 0.001:
		tr = Vector3(_r.randf_range(-1, 1), _r.randf_range(-1, 1), _r.randf_range(-1, 1)) * scossa * dist * 0.006
		scossa = maxf(0.0, scossa - dt * scossa * 1.4)
	fov = campo
	look_at_from_position(p + tr, c + tr * 0.4, Vector3.UP)

func _mano() -> void:
	if automatica:
		automatica = false; presa_in_mano.emit()

func _sposta(d: Vector2) -> void:
	var k := dist * tan(deg_to_rad(campo * 0.5)) * 2.0 / get_viewport().get_visible_rect().size.y
	spost += (-global_basis.x * d.x + Vector3.UP * d.y) * k
	spost = spost.limit_length(400.0)
	if pavimento > -100.0: spost.y = maxf(spost.y, -soggetto.y + 1.0)

func _unhandled_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: _mano(); dist = maxf(min_d, dist * 0.92)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: _mano(); dist = minf(max_d, dist * 1.087)
	elif e is InputEventMouseMotion:
		if e.button_mask & MOUSE_BUTTON_MASK_LEFT: _mano(); _sposta(e.relative)
		elif e.button_mask & (MOUSE_BUTTON_MASK_RIGHT | MOUSE_BUTTON_MASK_MIDDLE):
			_mano(); yaw -= e.relative.x * 0.006; incl = clampf(incl + e.relative.y * 0.005, min_i, 1.45)
	elif e is InputEventScreenTouch:
		if e.pressed: _dita[e.index] = e.position
		else: _dita.erase(e.index)
	elif e is InputEventScreenDrag and _dita.has(e.index):
		var prima: Vector2 = _dita[e.index]
		if _dita.size() == 1:
			_mano(); _sposta(e.position - prima)
		elif _dita.size() == 2:
			var altro: Vector2
			for k in _dita: if k != e.index: altro = _dita[k]
			_mano()
			var v0 := prima - altro; var v1: Vector2 = e.position - altro
			if v0.length() > 8.0 and v1.length() > 8.0:
				dist = clampf(dist * v0.length() / v1.length(), min_d, max_d)
				yaw += wrapf(v1.angle() - v0.angle(), -PI, PI)          # la scena gira col verso delle dita
			incl = clampf(incl + (e.position.y - prima.y) * 0.5 * 0.006, min_i, 1.45)
		_dita[e.index] = e.position
