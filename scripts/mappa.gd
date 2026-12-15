class_name Mappa
extends Scena
## La corsa vista da lontano: Terra, Luna e le otto tappe lungo la rotta, con le bandierine di chi ci e' arrivato.

const TAPPE_P := {"sat": Vector3(-7.4, 5.6, 4.5), "sub": Vector3(-5.6, 2.4, 7.2), "orb": Vector3(-1.2, 4.6, 6.2), "flyby": Vector3(22.5, 7.2, -5.0), "sonda": Vector3(25.8, 1.4, -2.2), "pass": Vector3(29.6, 6.4, -5.8), "orbl": Vector3(19.4, 2.6, -2.4), "all": Vector3(22.6, 0.2, -1.6)}
var terra: Node3D; var luna: Node3D; var segni: Node3D; var mot: Motore; var nomi: CanvasLayer; var meta := Vector3(8.5, 1.2, 0)

func monta() -> void:
	var d := Vector3(0.55, 0.45, 0.75); spazio_nero(d); cam.pavimento = -1e9; cam.min_i = -1.0; cam.min_d = 12; cam.max_d = 90
	terra = pianeta("terra", 8.0, d); add_child(terra); terra.position = Vector3(-8, -1.5, 0); terra.rotation = Vector3(0.35, 2.6, 0.2)
	luna = pianeta("luna_mappa", 3.0, d, 0.3); add_child(luna); luna.position = Vector3(24, 3.6, -5)
	nomi = CanvasLayer.new(); nomi.layer = 0; add_child(nomi)      # i nomi in 2D restano nitidi anche se la scena 3D scende di risoluzione
	segni = Node3D.new(); add_child(segni); cam.inquadra(0.10, 0.16, 50, 36)

func soggetto() -> Vector3: return meta

func aggiorna_mappa(m: Motore) -> void:
	mot = m
	for c in segni.get_children(): segni.remove_child(c); c.queue_free()
	for c in nomi.get_children(): nomi.remove_child(c); c.queue_free()
	meta = Vector3(8.5, 1.2, 0) if m else Vector3(-15, 0.5, 0)
	if m == null: return
	var prima := Vector3.ZERO; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in Dati.TAPPE.size():
		var id: String = Dati.TAPPE[k]; var p: Vector3 = TAPPE_P[id]
		if k > 0:
			var a := prima
			for j in range(1, 15):
				var f := j / 14.0; var b := prima.lerp(p, f) + Vector3(0, sin(f * PI) * prima.distance_to(p) * 0.16, sin(f * PI) * 1.2)
				if j % 2: Utile.trave(st, a, b, 0.07)
				a = b
		prima = p
		var sf := SphereMesh.new(); sf.radius = 0.26; sf.height = 0.52; var mt := Utile.mat(Stile.CREMA, 0.5); mt.emission_enabled = true; mt.emission = Stile.CREMA * 0.45; Utile.pezzo(segni, sf, mt, p)
		var l := Stile.lab(Dati.MISS[id].n, 15, Stile.CREMA, Stile.grasso); l.add_theme_constant_override("outline_size", 6); l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85)); nomi.add_child(l); l.set_meta("p", p + Vector3(0, -0.75 if id in ["sub", "sonda", "all", "orbl"] else 1.0, 0))
		if m:
			var q := 0
			for i in m.s.gioc.size():
				if not m.g(i).fatti.has("t_" + id): continue
				Utile.scatola(segni, Vector3(0.05, 1.5, 0.05), p + Vector3(0.45 + q * 0.75, 0.6, 0), Utile.mat(Color(0.8, 0.8, 0.8), 0.5)); var mb := Utile.mat(Stile.naz(m.g(i).naz), 0.7); mb.emission_enabled = true; mb.emission = Stile.naz(m.g(i).naz) * 0.4
				Utile.scatola(segni, Vector3(0.62, 0.42, 0.04), p + Vector3(0.76 + q * 0.75, 1.13, 0), mb); q += 1
	var mr := Utile.mat(Stile.AMBRA, 0.6); mr.emission_enabled = true; mr.emission = Stile.AMBRA * 0.6; Utile.pezzo(segni, st.commit(), mr)

func avanza(dt: float) -> void:
	terra.get_node("globo").rotate_y(dt * 0.025); luna.get_node("globo").rotate_y(dt * 0.01)
	var vw := get_viewport().get_visible_rect().size
	for l in nomi.get_children():
		var p: Vector3 = l.get_meta("p"); l.visible = not cam.is_position_behind(p); var q: Vector2 = cam.unproject_position(p) - l.size / 2; l.position = Vector2(clampf(q.x, 4, vw.x - l.size.x - 4), q.y)
	if cam.automatica: cam.yaw = 0.10 + 0.10 * sin(t * 0.07)
