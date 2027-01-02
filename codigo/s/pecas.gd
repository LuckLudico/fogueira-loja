class_name Pecas
## Pecas soltas dos mutagenicos novos. Usa o modelo pronto quando ele existe em "hero/itens"; enquanto nao chega, monta um no codigo.

static var made := {}
static var mats := {}
static var arcs := {}


static func ready_(id: String) -> String:
	## Nome da peca feita no Blender, se ja chegou.
	var n := "eq_" + id
	return n if n in Lib.parts("hero/itens") else ""


static func mesh(id: String) -> Mesh:
	var n := ready_(id)
	if n:
		return Lib.parts("hero/itens")[n]
	if id not in made:
		made[id] = build(id)
	return made[id]


static func put(parent: Node, id: String) -> MeshInstance3D:
	## Todas com a frente em +Z e o cabo na origem.
	if ready_(id):
		return Lib.item(parent, ready_(id))
	var m := MeshInstance3D.new()
	m.mesh = mesh(id)
	m.material_override = Lib.toon(3.4, 0.8)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	return m


# Cor com alfa 0 brilha no material "toon"; com alfa 1 e materia comum.
static func prism(st: SurfaceTool, rings: Array, col: Color, cap := Color(0, 0, 0, -1)) -> void:
	## Corpo por secoes: cada uma e [centro, lista de pontos]. Todas com o mesmo numero de pontos.
	for i in rings.size() - 1:
		var a: Array = rings[i]
		var b: Array = rings[i + 1]
		var n: int = a.size()
		for j in n:
			var q: Array = [a[j], b[j], b[(j + 1) % n], a[(j + 1) % n]]
			st.set_color(cap if cap.a >= 0 and i == rings.size() - 2 else col)
			for v: Vector3 in [q[0], q[2], q[1], q[0], q[3], q[2]]:
				st.add_vertex(v)
	for e in [[rings[0], true], [rings[-1], false]]:
		var l: Array = e[0]
		for j in range(1, l.size() - 1):
			st.set_color(col)
			for v: Vector3 in ([l[0], l[j], l[j + 1]] if e[1] else [l[0], l[j + 1], l[j]]):
				st.add_vertex(v)


static func loop(z: float, r: float, n := 8, sq := 1.0, o := Vector3.ZERO, turn := 0.0) -> Array:
	var out := []
	for i in n:
		var a := i * TAU / n + turn
		out.append(o + Vector3(cos(a) * r, sin(a) * r * sq, z))
	return out


static func build(id: String) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var iron := Color(0.16, 0.17, 0.20, 1)
	var steel := Color(0.55, 0.58, 0.64, 1)
	var gold := Color(0.80, 0.60, 0.30, 1)
	var luz := Color(0.50, 0.88, 1.0, 0)
	var pale := Color(0.90, 0.98, 1.0, 0)
	var lava := Color(1.0, 0.36, 0.06, 0)
	match id:
		"lamina_luz":
			prism(st, [loop(-0.55, 0.01, 4, 0.3), loop(-0.35, 0.09, 4, 0.22), loop(0.35, 0.06, 4, 0.2), loop(0.75, 0.002, 4, 0.2)], luz, pale)
		"katana":
			prism(st, [loop(-0.02, 0.055, 10), loop(0.05, 0.062, 10)], iron)
			prism(st, [loop(0.05, 0.066, 10), loop(0.075, 0.066, 10)], gold)
			var l := []
			for i in 11:
				var u := i / 10.0
				l.append(loop(0.07 + u * 1.5, 0.045 * (1 - u * u * 0.75) + 0.002, 4, 0.30, Vector3(0, u * u * 0.10, 0)))
			prism(st, l, luz, pale)
		"lanca":
			var l := []
			for q in [[-1.3, 0.01], [-1.0, 0.07], [0.3, 0.075], [0.5, 0.17], [0.75, 0.13], [1.5, 0.004]]:
				l.append(loop(q[0], q[1], 6, 0.85, Vector3.ZERO, q[0] * 0.7))
			prism(st, l, Color(0.05, 0.045, 0.06, 1))
			for i in 3:
				var a := i * TAU / 3
				var o := Vector3(cos(a), sin(a), 0) * 0.075
				prism(st, [loop(-0.9, 0.002, 4, 1, o), loop(-0.2, 0.022, 4, 1, o * 1.02), loop(0.45, 0.016, 4, 1, o * 1.7), loop(1.0, 0.002, 4, 1, o * 1.0)], lava)
		"mina":
			for q in [[0.0, 0.30, 0.05, iron], [0.05, 0.24, 0.10, steel]]:
				prism(st, [turned(loop(q[0], q[1], 12)), turned(loop(q[2], q[1] * 0.86, 12))], q[3])
			prism(st, [turned(loop(0.10, 0.13, 12)), turned(loop(0.17, 0.08, 12)), turned(loop(0.19, 0.01, 12))], luz)
			for i in 4:
				var a := i * TAU / 4
				prism(st, [turned(loop(0.0, 0.05, 4, 1, Vector3(cos(a) * 0.30, sin(a) * 0.30, 0))), turned(loop(0.13, 0.02, 4, 1, Vector3(cos(a) * 0.27, sin(a) * 0.27, 0)))], gold)
		"canos":
			for i in 6:
				var a := i * TAU / 6
				var o := Vector3(cos(a), sin(a), 0) * 0.062
				prism(st, [loop(-0.05, 0.022, 8, 1, o), loop(0.42, 0.020, 8, 1, o)], steel)
				prism(st, [loop(0.42, 0.014, 8, 1, o), loop(0.424, 0.012, 8, 1, o)], Color(1.0, 0.50, 0.15, 0))
			for z in [0.0, 0.2, 0.36]:
				prism(st, [loop(z, 0.095, 14), loop(z + 0.035, 0.095, 14)], iron)
		"lamina_plasma":
			prism(st, [loop(-0.16, 0.05, 8), loop(0.02, 0.055, 8)], iron)
			prism(st, [loop(0.02, 0.10, 6, 0.5), loop(0.07, 0.10, 6, 0.5)], gold)
			prism(st, [loop(0.06, 0.10, 4, 0.25), loop(0.5, 0.125, 4, 0.2), loop(1.7, 0.09, 4, 0.2), loop(2.25, 0.002, 4, 0.2)], luz, pale)
		"colosso_canhao":
			prism(st, [loop(-0.34, 0.10, 8), loop(-0.28, 0.15, 8), loop(0.12, 0.15, 8), loop(0.18, 0.11, 8)], iron)
			prism(st, [loop(0.16, 0.085, 10), loop(0.74, 0.075, 10)], steel)
			prism(st, [loop(0.70, 0.105, 10), loop(0.84, 0.105, 10)], iron)
			prism(st, [loop(0.84, 0.07, 10), loop(0.85, 0.05, 10)], luz)
			for s in [-1.0, 1.0]:
				prism(st, [loop(-0.20, 0.03, 4, 1, Vector3(s * 0.15, 0.02, 0)), loop(0.06, 0.03, 4, 1, Vector3(s * 0.15, 0.02, 0))], luz)
		"foice":
			# No lugar da espada: cabo ao longo de +Z e a lamina em arco na ponta.
			var l := []
			for i in 9:
				var u := i / 8.0
				l.append(loop(lerpf(-0.55, 1.55, u), 0.021 + 0.006 * sin(u * 30), 8, 1, Vector3(0, sin(u * PI * 1.6) * 0.035, 0)))
			prism(st, l, Color(0.07, 0.05, 0.06, 1))
			prism(st, [loop(1.46, 0.045, 8), loop(1.52, 0.055, 8), loop(1.64, 0.02, 8)], Color(0.45, 0.42, 0.45, 1))
			var fora := []
			var dentro := []
			for i in 17:
				var u := i / 16.0
				var a := lerpf(0.25, 2.25, u)
				var c := Vector3(0, -0.72, 1.02)
				fora.append(c + Vector3(0, cos(a) * 0.98, sin(a) * 0.72) * Vector3(1, 1, 1))
				dentro.append(c + Vector3(0, cos(a) * lerpf(0.72, 0.98, u), sin(a) * lerpf(0.50, 0.72, u)))
			for i in 16:
				for s in [-1.0, 1.0]:
					var w := Vector3(s * 0.014 * (1 - i / 17.0), 0, 0)
					var w2 := Vector3(s * 0.014 * (1 - (i + 1) / 17.0), 0, 0)
					var q := [fora[i] + w, fora[i + 1] + w2, dentro[i + 1], dentro[i]]
					st.set_color(Color(0.62, 0.66, 0.78, 1) if i % 4 else Color(0.85, 0.05, 0.08, 0))
					for v: Vector3 in ([q[0], q[1], q[2], q[0], q[2], q[3]] if s > 0 else [q[0], q[2], q[1], q[0], q[3], q[2]]):
						st.add_vertex(v)
				st.set_color(Color(0.10, 0.08, 0.10, 1))
				var e := Vector3(0.014 * (1 - i / 17.0), 0, 0)
				for v: Vector3 in [fora[i] - e, fora[i + 1] - e, fora[i + 1] + e, fora[i] - e, fora[i + 1] + e, fora[i] + e]:
					st.add_vertex(v)
	st.generate_normals()
	return st.commit()


static func turned(l: Array) -> Array:
	## Deita a secao: o eixo Z vira a altura.
	return l.map(func(v: Vector3) -> Vector3: return Vector3(v.x, v.z, -v.y))


# ------------------------------------------------------------------ Asas, arcos e domo

static func wing(parent: Node, side: float, c: Color, blood: bool) -> Node3D:
	## Asa de laminas de luz (2B) ou de sangue (Rainha). O eixo X aponta para fora.
	var key := "asa%s%s" % [side, blood]
	if key not in made:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n := 9 if blood else 7
		for i in n:
			var u := i / float(n - 1)
			var a := lerpf(1.15, -0.85, u)
			var long := lerpf(1.95, 0.75, u) * (1.15 if blood else 1.0) * (1.0 + 0.10 * sin(i * 2.3))
			var dir := Vector3(cos(a) * side, sin(a), 0)
			var up := Vector3(-dir.y, dir.x, 0) * side
			var o := Vector3(side * 0.12, 0.05 - u * 0.10, -0.015 * i)
			var last := [o - up * 0.02, o + up * 0.02]
			for s in range(1, 9):
				var x := s / 8.0
				var w := (0.13 if not blood else 0.15) * sin(pow(x, 0.6) * PI) + 0.004
				var mid := o + dir * long * x - up * x * x * 0.34 + Vector3(0, 0, -0.25 * x * x)
				var now := [mid - up * w, mid + up * w * (0.55 if blood else 1.0)]
				for v in [[last[0], 0.0, x - 0.125], [last[1], 1.0, x - 0.125], [now[1], 1.0, x], [last[0], 0.0, x - 0.125], [now[1], 1.0, x], [now[0], 0.0, x]]:
					st.set_uv(Vector2(v[2], v[1]))
					st.set_color(Color(u, 0, 0, 1))
					st.add_vertex(v[0])
				last = now
		st.generate_normals()
		made[key] = st.commit()
	var m := MeshInstance3D.new()
	m.mesh = made[key]
	var k := "asa%s" % c.to_html()
	if k not in mats:
		var s := ShaderMaterial.new()
		s.shader = load("res://shaders/asa_luz.gdshader")
		s.set_shader_parameter("ink", c)
		s.set_shader_parameter("dark", 1.0 if blood else 0.0)
		mats[k] = s
	m.material_override = mats[k]
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.set_meta("lado", side)
	parent.add_child(m)
	return m


static func arc(parent: Node3D, at: Vector3, dir: Vector3, tilt: float, r: float, c: Color, life: float) -> void:
	## Rastro de um corte: meia-lua que abre e some.
	if "arco" not in made:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 28:
			var q := []
			for j in [i, i + 1]:
				var u: float = j / 28.0
				var a := lerpf(-1.35, 1.35, u)
				var fat := 0.42 * sin(u * PI)
				q.append([Vector3(sin(a), 0, cos(a)), Vector3(sin(a) * (1 - fat), 0, cos(a) * (1 - fat)), u])
			for v in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				st.set_uv(Vector2(q[v[0]][2], v[1]))
				st.add_vertex(q[v[0]][v[1]])
		made.arco = st.commit()
	var m := MeshInstance3D.new()
	m.mesh = made.arco
	var s := ShaderMaterial.new()
	s.shader = load("res://shaders/arco.gdshader")
	s.set_shader_parameter("ink", c)
	m.material_override = s
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.top_level = true
	parent.add_child(m)
	m.global_transform = Transform3D((Basis.looking_at(-dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.RIGHT) * Basis(Vector3.BACK, tilt)).scaled(Vector3.ONE * r * 1.6), at)
	var t := m.create_tween()
	t.tween_method(func(x: float) -> void: s.set_shader_parameter("go", x), 0.0, 1.0, life)
	t.tween_callback(m.queue_free)


static func dome(parent: Node, r: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2
	s.radial_segments = 64
	s.rings = 32
	m.mesh = s
	if "domo" not in mats:
		var c := ShaderMaterial.new()
		c.shader = load("res://shaders/domo.gdshader")
		mats.domo = c
	m.material_override = mats.domo
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	return m
