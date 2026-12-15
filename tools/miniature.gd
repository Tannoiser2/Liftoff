extends Node
## Rende le miniature dei programmi: xvfb-run godot --path . res://tools/miniature.tscn  (esce mini/NAZ_ID.webp)
func _ready() -> void:
	for nz in Dati.ORD_NAZ:
		for id in Dati.ORDINE + ["foto"]:
			var vp := SubViewport.new(); vp.size = Vector2i(512, 512); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_8X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp)
			var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.7, 0.74, 0.84); e.ambient_light_energy = 0.7; e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
			var w := WorldEnvironment.new(); w.environment = e; vp.add_child(w)
			var l := DirectionalLight3D.new(); l.light_energy = 0.95; vp.add_child(l); l.look_at_from_position(Vector3(5, 6, 7), Vector3.ZERO)
			var n := Node3D.new(); vp.add_child(n); var giu := 0.0; var su := 1.0; var largo := 1.0
			if id in ["A", "B", "C", "G"]:
				var r := Razzo.new(); n.add_child(r); r.costruisci(nz, {"A": 1, "B": 2, "C": 3, "G": 4}[id]); su = r.altezza; largo = su * 0.2
			elif id == "D":
				var st := Node3D.new(); n.add_child(st); var r := Razzo.new(); r.naz = nz; r._booster(st, 15.0, 1.6); r.free(); su = 13.0; giu = -0.6; largo = 5.0
			elif id == "rampa":
				var r := Rampa.new(); r.spoglia = true; n.add_child(r); var z := Razzo.new(); r.add_child(z); z.costruisci(nz, 2); r.adatta(z); z.position.y = Rampa.PIANO; su = 46.0; largo = 34.0
			else:
				var v := Nave.crea(id, nz); n.add_child(v); su = v.alto; giu = v.basso; largo = {"int": 7.0, "att": 6.0, "f": 7.5, "sat": 2.6, "b": 5.0 if nz == "usa" else 8.0, "c": 5.0 if nz == "usa" else 11.0, "d": 7.6, "e": 5.4, "h": 10.5, "son": 4.4, "ast": 1.5, "eva": 1.5, "foto": 2.4}.get(id, 2.4)
				if id == "eva": n.rotation.z = 0.35
				if id in ["sat", "int", "att", "b", "c"]: n.rotation.z = -0.5
			n.rotation.y = 0.55
			var c := Camera3D.new(); vp.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = maxf(su - giu, largo) * 1.08; c.far = 900; c.position = n.basis * Vector3(0, (su + giu) / 2, 0) + Vector3(0, 40, 200); c.look_at(n.basis * Vector3(0, (su + giu) / 2, 0)); c.current = true
			for k in 4: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var im := vp.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); var u := im.get_used_rect(); im = im.get_region(u)
			var q := maxi(u.size.x, u.size.y); var o := Image.create(q, q, false, Image.FORMAT_RGBA8); o.blit_rect(im, Rect2i(Vector2i.ZERO, u.size), (Vector2i(q, q) - u.size) / 2); o.resize(192, 192, Image.INTERPOLATE_LANCZOS)
			o.save_webp("res://mini/%s_%s.webp" % [nz, id], true, 0.9); vp.queue_free()
	get_tree().quit()
