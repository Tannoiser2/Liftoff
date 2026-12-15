extends Node3D
func _ready() -> void:
	var a := {}; for q in OS.get_cmdline_user_args(): var z := q.split("="); a[z[0]] = z[1]
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.2, 0.24, 0.3); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.7, 0.75, 0.85); e.ambient_light_energy = 0.4; e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var w := WorldEnvironment.new(); w.environment = e; add_child(w); var l := DirectionalLight3D.new(); l.light_energy = 0.95; add_child(l); l.look_at_from_position(Vector3(5, 6, 7), Vector3.ZERO)
	var px := 0.0; var vec: Array = a.v.split(","); var mh := 1.0; var mb := 0.0
	for q in vec:
		var z: Array = q.split(":"); var n := Nave.crea(z[0], z[1] if z.size() > 1 else "usa"); if z.size() > 2: n.gesto = z[2]; n._fase = 1.0
		var pas := float(a.get("passo", "8")); add_child(n); n.position.x = px; px += pas; mh = maxf(mh, n.alto); mb = minf(mb, n.basso); n.rotation.y = float(a.get("gira", "0.5"))
		print(q, " alto ", n.alto, " basso ", n.basso); var bb := AABB(); for m in n.find_children("*", "MeshInstance3D", true, false): if m.visible and not m in n.fiamme: bb = bb.merge((n.global_transform.affine_inverse() * m.global_transform) * m.get_aabb())
		print("   vero y ", bb.position.y, " .. ", bb.end.y, "  x ", bb.position.x, " .. ", bb.end.x, " z ", bb.position.z, " .. ", bb.end.z); if a.has("f"): n.accendi(true); n.anima(0.1)
	var c := Camera3D.new(); add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = float(a.get("h", str((mh - mb) * 1.15))); var m := Vector3((px - float(a.get("passo", "8"))) / 2, (mh + mb) / 2, 0); c.look_at_from_position(m + Vector3(0, 12, 60), m); c.far = 300
	for k in 9: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(a.get("foto", "/root/mod.jpg"), 0.9); get_tree().quit()
