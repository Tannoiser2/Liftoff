extends Node
# scatti di una scena: passo=orbita esito=ok tipo=all razzo=C caps=c mod=d naz=usa tempi=1,3 foto=/root/s
func _ready() -> void:
	var o := {"passo": "orbita", "esito": "ok", "tipo": "orb", "razzo": "B", "caps": "b", "naz": "usa", "tempi": "1,4,7", "foto": "/root/s", "grav": "0"}
	for a in OS.get_cmdline_user_args(): var q := a.split("="); o[q[0]] = q[1]
	var u := {"passo": o.passo, "scena": o.esito, "ok": o.esito in ["ok", "problema"], "grav": int(o.grav)}
	for k in ["para", "in_volo"]: if o.has(k): u[k] = o[k]
	var x := {"tipo": o.tipo, "razzo": o.razzo, "umana": true, "mod": o.get("mod", "d"), "kick": o.has("kick"), "aus": o.has("aus")}
	if o.caps != "": x.caps = o.caps
	if o.has("m"): u.motivo = o.m; u.ok = int(o.grav) < 2; var gr := Guasti.LISTA.filter(func(r): return r[2] == o.m); u.voce_a = gr[0][3] if gr.size() else ""; u.voce_b = gr[0][4] if gr.size() else ""
	var s := Scena.per(u, x, o.naz, {"salvati": o.has("salvati"), "caso": int(o.get("caso", 0)), "eq": int(o.get("eq", 2)), "lem": 2}); s.voce.connect(func(t): print("%.1f " % s.t, t)); s.finita.connect(func(): print("fine %.1f" % s.t)); add_child(s)
	var k := 0
	for t in o.tempi.split(","):
		while s.t < float(t) and not s.chiusa: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%d.jpg" % [o.foto, k], 0.88); k += 1
	get_tree().quit()
