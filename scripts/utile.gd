class_name Utile
# Geometria costruita a codice: solidi di rotazione e travi.

static func tornio(prof: PackedVector2Array, seg := 40, a0 := 0.0, a1 := TAU, doppio := false) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y0 := prof[0].y
	var y1 := prof[prof.size() - 1].y
	var h := y1 - y0 if absf(y1 - y0) > 0.0001 else 1.0
	for i in prof.size() - 1:
		var p := prof[i]
		var q := prof[i + 1]
		var t := q - p
		if t.length() < 0.0001:
			continue
		var nr := t.y / t.length()
		var ny := -t.x / t.length()
		for s in seg:
			var u0 := float(s) / seg
			var u1 := float(s + 1) / seg
			var t0 := lerpf(a0, a1, u0)
			var t1 := lerpf(a0, a1, u1)
			var w0 := 1.0 - t0 / TAU
			var w1 := 1.0 - t1 / TAU
			var c := [[p, t0, w0], [p, t1, w1], [q, t1, w1], [p, t0, w0], [q, t1, w1], [q, t0, w0]]
			for e in c:
				var r: Vector2 = e[0]
				var an: float = e[1]
				st.set_normal(Vector3(cos(an) * nr, ny, sin(an) * nr))
				st.set_uv(Vector2(e[2], 1.0 - (r.y - y0) / h))
				st.add_vertex(Vector3(cos(an) * r.x, r.y, sin(an) * r.x))
			if doppio:
				for k in [0, 2, 1, 3, 5, 4]:
					var r: Vector2 = c[k][0]
					var an: float = c[k][1]
					st.set_normal(-Vector3(cos(an) * nr, ny, sin(an) * nr))
					st.set_uv(Vector2(c[k][2], 1.0 - (r.y - y0) / h))
					st.add_vertex(Vector3(cos(an) * r.x, r.y, sin(an) * r.x))
	return st.commit()

static func trave(st: SurfaceTool, a: Vector3, b: Vector3, sx: float, sz := -1.0) -> void:
	if sz < 0.0:
		sz = sx
	var d := (b - a).normalized()
	var su := Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT
	var x := d.cross(su).normalized() * sx * 0.5
	var z := x.normalized().cross(d).normalized() * sz * 0.5
	var v := [a - x - z, a + x - z, a + x + z, a - x + z, b - x - z, b + x - z, b + x + z, b - x + z]
	var centro := (a + b) * 0.5
	for f in [[0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7], [0, 3, 2, 1], [4, 5, 6, 7]]:
		var n: Vector3 = (v[f[1]] - v[f[0]]).cross(v[f[2]] - v[f[0]]).normalized()
		var m: Vector3 = (v[f[0]] + v[f[2]]) * 0.5
		var fuori := n.dot(m - centro) > 0.0
		if not fuori:
			n = -n
		# Godot: facce frontali in senso orario
		var o := [0, 2, 1, 0, 3, 2] if fuori else [0, 1, 2, 0, 2, 3]
		for k in o:
			st.set_normal(n)
			st.set_uv(Vector2(0, 0))
			st.add_vertex(v[f[k]])

static func mat(c: Color, ruv := 0.75, met := 0.0, tex: Texture2D = null) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = ruv
	m.metallic = met
	if tex:
		m.albedo_texture = tex
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m

static func pezzo(padre: Node, mesh: Mesh, m: Material, pos := Vector3.ZERO, rot := Vector3.ZERO) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = mesh
	i.material_override = m
	i.position = pos
	i.rotation = rot
	padre.add_child(i)
	return i

static func scatola(padre: Node, dim: Vector3, pos: Vector3, m: Material) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = dim
	return pezzo(padre, b, m, pos)
