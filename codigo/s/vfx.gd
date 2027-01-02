extends Node3D
## Particulas proprias em MultiMesh: lascas com fisica, fumaca, fogo no chao e marcas.

const CHIPS := 260
const PUFFS := 340
const FIRES := 56
const MAT := {
	pedra = {c = [Color(0.42, 0.42, 0.46), Color(0.6, 0.58, 0.56)], dust = Color(0.62, 0.6, 0.58), s = "rock"},
	madeira = {c = [Color(0.3, 0.19, 0.12), Color(0.72, 0.55, 0.36)], dust = Color(0.55, 0.42, 0.3), s = "wood"},
	terra = {c = [Color(0.3, 0.21, 0.15), Color(0.42, 0.3, 0.2)], dust = Color(0.5, 0.4, 0.3), s = "dirt"},
	neve = {c = [Color(0.86, 0.92, 1), Color(0.98, 0.99, 1)], dust = Color(0.92, 0.96, 1), s = "snow"},
	areia = {c = [Color(0.8, 0.62, 0.38), Color(0.9, 0.74, 0.48)], dust = Color(0.88, 0.72, 0.48), s = "dirt"},
	sangue = {c = [Color(0.42, 0.1, 0.08), Color(0.66, 0.2, 0.14)], dust = Color(0.66, 0.24, 0.18), s = "dirt"},
	cogumelo = {c = [Color(0.9, 0.5, 0.62), Color(0.98, 0.88, 0.8)], dust = Color(0.93, 0.76, 0.78), s = "plop"},
	gelo = {c = [Color(0.55, 0.82, 1), Color(0.85, 0.96, 1)], dust = Color(0.8, 0.93, 1), s = "ice"},
}
var chip: Array[Dictionary] = []
var chip_mm: Array[MultiMesh] = []
var ci := [0, 0]
var puffs: Array[Dictionary] = []
var puff_mm := MultiMesh.new()
var pi := 0
const VEUS := 120
var veus: Array[Dictionary] = []     # farrapos de nevoa do Reino
var veu_mm: MultiMesh
var vi_ := 0
var fires: Array[Dictionary] = []
var fi := 0
const LEAVES := 220
var leaf: Array[Dictionary] = []
var leaf_mm := MultiMesh.new()
var li := 0
var marks: Array[Decal] = []
var mi := 0
var target: Player
var hot := {}
var burn_t := 0.0
const HIDE := Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3(0, -900, 0))


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var d := Lib.parts("world/lascas")
	var cm := StandardMaterial3D.new()
	cm.vertex_color_use_as_albedo = true
	cm.roughness = 1
	cm.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	for k in ["pedra", "casca"]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = d[k]
		mm.instance_count = CHIPS / 2
		for i in CHIPS / 2:
			mm.set_instance_transform(i, HIDE)
			mm.set_instance_color(i, Color.WHITE)
		add(mm, cm)
		chip_mm.append(mm)
	for i in CHIPS:
		chip.append({t = 0.0, p = Vector3.ZERO, v = Vector3.ZERO, b = Basis(), w = Vector3.ZERO, s = 0.1, still = false})
	var ball := SphereMesh.new()
	ball.radial_segments = 12
	ball.rings = 7
	ball.radius = 1
	ball.height = 2
	puff_mm.transform_format = MultiMesh.TRANSFORM_3D
	puff_mm.use_colors = true
	puff_mm.use_custom_data = true
	puff_mm.mesh = ball
	puff_mm.instance_count = PUFFS
	var pm := ShaderMaterial.new()
	pm.shader = load("res://shaders/puff.gdshader")
	add(puff_mm, pm)
	for i in PUFFS:
		puff_mm.set_instance_transform(i, HIDE)
		puffs.append({t = 9.0, life = 1.0, p = Vector3.ZERO, v = Vector3.ZERO, a = 0.1, b = 1.0, drag = 1.0, rise = 0.0, seed = randf(), hot = 0.0, on = false})
	var blade := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in [Vector3(0, 0, -1), Vector3(0.42, 0.12, -0.1), Vector3(0, 0, 0), Vector3(-0.42, 0.12, -0.1), Vector3(0, 0, 1)]:
		st.set_normal(Vector3.UP)
		st.add_vertex(v)
	for i in [0, 1, 2, 0, 2, 3, 1, 4, 2, 2, 4, 3]:
		st.add_index(i)
	st.commit(blade)
	leaf_mm.transform_format = MultiMesh.TRANSFORM_3D
	leaf_mm.use_colors = true
	leaf_mm.mesh = blade
	leaf_mm.instance_count = LEAVES
	for i in LEAVES:
		leaf_mm.set_instance_transform(i, HIDE)
		leaf.append({t = 0.0, p = Vector3.ZERO, v = Vector3.ZERO, s = 0.1, r = randf() * TAU, w = 1.0})
	var bm: StandardMaterial3D = cm.duplicate()
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	add(leaf_mm, bm)
	var fm := ShaderMaterial.new()
	fm.shader = load("res://shaders/flame.gdshader")
	var tongue := tongues()
	for i in FIRES:
		var m := MeshInstance3D.new()
		m.mesh = tongue
		m.material_override = fm
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visible = false
		add_child(m)
		m.set_instance_shader_parameter("seed", randf())
		fires.append({m = m, t = 9.0, life = 1.0, r = 1.0, dmg = 0.0, on = false})
	var scar := scar_tex()
	for i in 56:
		var q := Decal.new()
		q.texture_albedo = scar
		q.size = Vector3(0.5, 0.6, 0.5)
		q.visible = false
		q.upper_fade = 0.1
		q.lower_fade = 0.1
		q.cull_mask = 1 | Base.IN
		q.distance_fade_enabled = true
		add_child(q)
		marks.append(q)


func add(mm: MultiMesh, mat: Material) -> void:
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-400, -200, -400), Vector3(800, 500, 800))
	add_child(n)


func tongues() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := RandomNumberGenerator.new()
	r.seed = 4
	for i in 11:
		var a := i * 2.4
		var c := Vector3(cos(a), 0, sin(a)) * sqrt(i / 11.0) * 0.8
		var hgt := r.randf_range(0.7, 1.5) * (1.15 - c.length() * 0.6)
		var w := r.randf_range(0.2, 0.34)
		for j in 6:
			for y in 4:
				var q := []
				for k: Vector2i in [Vector2i(j, y), Vector2i(j + 1, y), Vector2i(j, y + 1), Vector2i(j + 1, y + 1)]:
					var u := k.y / 4.0
					var ww: float = w * [0.7, 1.0, 0.75, 0.4, 0.0][k.y]
					q.append([c + Vector3(cos(k.x * TAU / 6) * ww, u * hgt - 0.05, sin(k.x * TAU / 6) * ww), Vector2(i / 11.0, u)])
				for z in [0, 2, 1, 1, 2, 3]:
					st.set_uv(q[z][1])
					st.add_vertex(q[z][0])
	st.generate_normals()
	return st.commit()


func scar_tex() -> Texture2D:
	var im := Image.create(64, 64, true, Image.FORMAT_RGBA8)
	var n := FastNoiseLite.new()
	n.frequency = 0.09
	for y in 64:
		for x in 64:
			var v := Vector2(x - 31.5, y - 31.5) / 32
			var a := v.angle()
			var edge := 0.42 + 0.3 * absf(n.get_noise_2d(cos(a) * 40, sin(a) * 40)) * 2 + 0.12 * sin(a * 7)
			var l := v.length()
			var k := smoothstep(edge, edge - 0.14, l)
			im.set_pixel(x, y, Color(0.08, 0.06, 0.06, k * 0.8) if l < edge * 0.62 else Color(0.86, 0.82, 0.76, k * 0.55))
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func lasca(p: Vector3, v: Vector3, s: float, c: Color, wood := false, life := 2.4) -> void:
	var g := int(wood)
	ci[g] = (ci[g] + 1) % (CHIPS / 2)
	var e := chip[ci[g] + g * CHIPS / 2]
	e.t = life
	e.p = p
	e.v = v
	e.s = s
	e.still = false
	e.b = Basis.from_euler(Vector3(randf(), randf(), randf()) * TAU)
	e.w = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 16
	chip_mm[g].set_instance_color(ci[g], c)


func leaves(p: Vector3, r: float, n: int, c: Color, up := 1.0) -> void:
	## Folhas que se soltam e descem planando.
	for i in n:
		li = (li + 1) % LEAVES
		var e := leaf[li]
		var o := around(Vector3.ZERO, 1.0)
		e.t = randf_range(3.0, 6.0)
		e.p = p + o * r * randf()
		e.v = o * randf_range(1, 3) + Vector3.UP * up * randf_range(0.3, 1.6)
		e.s = randf_range(0.07, 0.17)
		e.w = randf_range(1.5, 4.0)
		leaf_mm.set_instance_color(li, c.lightened(randf() * 0.25).darkened(randf() * 0.3))


func puff(p: Vector3, v: Vector3, a: float, b: float, life: float, c := Color.WHITE, hot := false, drag := 2.0, rise := 0.6) -> void:
	pi = (pi + 1) % PUFFS
	var e := puffs[pi]
	e.t = 0.0
	e.life = life
	e.p = p
	e.v = v
	e.a = a
	e.b = b
	e.drag = drag
	e.rise = rise
	e.hot = (1.0 if Fx.hue == 0 else 2.0 + Fx.hue) if hot else 0.0
	e.on = true
	puff_mm.set_instance_color(pi, c)


func nevoa(p: Vector3, v: Vector3, a: float, b: float, life: float, c: Color, drag := 1.0, rise := 0.3) -> void:
	## Nevoa macia: mesmo jeito de usar do puff, sem virar bola.
	if not veu_mm:
		veu_mm = MultiMesh.new()
		veu_mm.transform_format = MultiMesh.TRANSFORM_3D
		veu_mm.use_colors = true
		veu_mm.use_custom_data = true
		var q := QuadMesh.new()
		q.size = Vector2(2.6, 2.6)
		veu_mm.mesh = q
		veu_mm.instance_count = VEUS
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/nevoa.gdshader")
		m.set_shader_parameter("blot", load("res://assets/world/noise.png"))
		add(veu_mm, m)
		for i in VEUS:
			veu_mm.set_instance_transform(i, HIDE)
			veus.append({t = 9.0, life = 1.0, p = Vector3.ZERO, v = Vector3.ZERO, a = 0.1, b = 1.0, drag = 1.0, rise = 0.0, seed = randf(), on = false})
	vi_ = (vi_ + 1) % VEUS
	var e := veus[vi_]
	e.merge({t = 0.0, life = life, p = p, v = v, a = a, b = b, drag = drag, rise = rise, seed = randf(), on = true}, true)
	veu_mm.set_instance_color(vi_, c)


func move_veus(d: float) -> void:
	for i in veus.size():
		var e := veus[i]
		if not e.on:
			continue
		e.t += d
		var k: float = e.t / e.life
		if k >= 1:
			e.on = false
			veu_mm.set_instance_transform(i, HIDE)
			continue
		e.v *= exp(-e.drag * d)
		e.v.y += e.rise * d
		e.p += e.v * d
		veu_mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * lerpf(e.a, e.b, 1 - pow(1 - k, 3))), e.p))
		veu_mm.set_instance_custom_data(i, Color(k, e.seed, 0, 0))


func close_up() -> void:
	## A ultima bola solta aparece mesmo colada na camera (cenas).
	puffs[pi].hot = -1.0


func tinge() -> void:
	## A ultima bola de fogo solta fica roxa.
	puffs[pi].hot = 2.0


func around(n: Vector3, spread: float) -> Vector3:
	return (n + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * spread).normalized()


func impact(kind: String, p: Vector3, n: Vector3, power := 1.0) -> void:
	## Tiro em pedra solta lascas de pedra; em tronco, casca.
	if World.me and World.me.level(p) > p.y:
		World.me.splash(p, 0.6 + power * 0.5)
		Sfx.at("plop", p, -7 + power * 2)
		return
	n = n.normalized()
	var m: Dictionary = MAT.get(kind, MAT.pedra)
	var k := int(4 + 5 * power)
	for i in k:
		var wood := kind == "madeira" and randf() < 0.75
		var s := randf_range(0.03, 0.085) * (0.8 + power * 0.35)
		lasca(p + n * 0.08, around(n, 0.75) * randf_range(3, 7.5) * (0.8 + power * 0.25) + Vector3.UP * 1.5, s, (m.c[0] as Color).lerp(m.c[1], randf()), wood)
	for i in 1 + int(power * 1.5):
		puff(p + n * 0.1, around(n, 0.5) * randf_range(1, 2.6), 0.08, randf_range(0.22, 0.42) * (0.7 + power * 0.5), randf_range(0.4, 0.75), m.dust)
	if kind in ["pedra", "madeira", "gelo", "cogumelo"]:
		mark(p, n, 0.32 + power * 0.22)
	Sfx.at(m.s, p, -7 + power * 2)


func mark(p: Vector3, n: Vector3, s: float) -> void:
	mi = (mi + 1) % marks.size()
	var q := marks[mi]
	q.visible = true
	q.size = Vector3(s, 0.5, s)
	var x := n.cross(Vector3.FORWARD if absf(n.z) < 0.9 else Vector3.RIGHT).normalized()
	q.global_transform = Transform3D(Basis(x, n, x.cross(n)).rotated(n, randf() * TAU), p)


func burst(kind: String, p: Vector3, r: float, chips := 22, dust := 12) -> void:
	## Cratera: pedacos grandes para cima e anel de poeira.
	var m: Dictionary = MAT.get(kind, MAT.terra)
	for i in chips:
		var a := randf() * TAU
		var o := Vector3(cos(a), 0, sin(a))
		lasca(p + o * r * randf() * 0.7 + Vector3.UP * 0.2, o * randf_range(1, 4) * sqrt(r) + Vector3.UP * randf_range(4, 9) * sqrt(r) * 0.75, randf_range(0.04, 0.15) * sqrt(r), (m.c[0] as Color).lerp(m.c[1], randf()), false, 3.2)
	for i in dust:
		var a := i * TAU / dust + randf() * 0.3
		var o := Vector3(cos(a), 0, sin(a))
		puff(p + o * r * 0.4 + Vector3.UP * 0.2, o * r * randf_range(1.2, 2.2) + Vector3.UP * randf_range(0.3, 1.6), r * 0.12, r * randf_range(0.25, 0.45), randf_range(0.7, 1.4), m.dust, false, 2.6)


func flames(p: Vector3, r: float, n: int, up := 6.0) -> void:
	World.me.thaw(p, r * 1.1)
	for i in n:
		var a := randf() * TAU
		var o := Vector3(cos(a), 0, sin(a)) * randf()
		puff(p + o * r * 0.6, o * r * 1.6 + Vector3.UP * up * randf_range(0.4, 1.2), r * 0.16, r * randf_range(0.3, 0.55), randf_range(0.45, 0.95), Color.WHITE, true, 1.6, 3.0)
	Fx.sparks(p, Color(1, 0.55, 0.15), 26, up * 1.7, 0.09, 1.2, Vector3.UP, 55, -7)


func fire(p: Vector3, r: float, life: float, dmg: float, tall := 0.0) -> void:
	## Fogo que fica no chao e queima quem pisa.
	fi = (fi + 1) % FIRES
	var e := fires[fi]
	p.y = World.me.h(p.x, p.z)
	World.me.thaw(p, r * 1.35)
	if is_instance_valid(Critters.me):
		Critters.me.harm(p, r)
	e.t = 0.0
	e.life = life
	e.r = r
	e.dmg = dmg
	e.on = true
	e.m.visible = true
	e.m.set_instance_shader_parameter("hue", float(Fx.hue))
	e.m.global_transform = Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3(r, tall if tall > 0 else 0.7 + r * 0.55, r)), p)


func _process(d: float) -> void:
	hot.clear()
	var w := World.me
	if not w or not is_instance_valid(w):
		return
	for i in CHIPS:
		var e := chip[i]
		if e.t <= 0:
			continue
		e.t -= d
		var g := int(i >= CHIPS / 2)
		if e.t <= 0:
			chip_mm[g].set_instance_transform(i % (CHIPS / 2), HIDE)
			continue
		if not e.still:
			e.v.y -= 19 * d
			e.p += e.v * d
			var wv: Vector3 = e.w
			if wv.length() > 0.1:
				e.b = Basis(wv.normalized(), wv.length() * d) * (e.b as Basis)
			var y: float = w.h(e.p.x, e.p.z) + e.s * 0.4
			if e.p.y < y:
				e.p.y = y
				if absf(e.v.y) < 1.6:
					e.still = true
				e.v = Vector3(e.v.x * 0.5, absf(e.v.y) * 0.32, e.v.z * 0.5)
				e.w *= 0.45
		chip_mm[g].set_instance_transform(i % (CHIPS / 2), Transform3D((e.b as Basis).orthonormalized().scaled(Vector3.ONE * e.s * minf(e.t * 3, 1)), e.p))
	for i in LEAVES:
		var e := leaf[i]
		if e.t <= 0:
			continue
		e.t -= d
		if e.t <= 0:
			leaf_mm.set_instance_transform(i, HIDE)
			continue
		var low := w.h(e.p.x, e.p.z) + 0.03
		if e.p.y > low:
			e.r += d * e.w
			e.v = (e.v as Vector3).lerp(Vector3(1.1 + sin(e.r) * 1.2, -1.25, 0.5 + cos(e.r * 0.8) * 1.2), 1 - exp(-2.2 * d))
			e.p += e.v * d
		else:
			e.p.y = low
		var lay := 0.0 if e.p.y <= low else sin(e.r * 1.7) * 0.9
		leaf_mm.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(lay, e.r, lay * 0.6)).scaled(Vector3.ONE * e.s * minf(e.t * 2, 1)), e.p))
	for i in PUFFS:
		var e := puffs[i]
		if not e.on:
			continue
		e.t += d
		var k: float = e.t / e.life
		if k >= 1:
			e.on = false
			puff_mm.set_instance_transform(i, HIDE)
			continue
		e.v *= exp(-e.drag * d)
		e.v.y += e.rise * d
		e.p += e.v * d
		var s: float = lerpf(e.a, e.b, 1 - pow(1 - k, 3))
		puff_mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * s), e.p))
		puff_mm.set_instance_custom_data(i, Color(k, e.seed, e.hot, 0))
	move_veus(d)
	burn_t -= d
	var burn := 0.0
	for e in fires:
		if not e.on:
			continue
		e.t += d
		var k: float = e.t / e.life
		if k >= 1:
			e.on = false
			e.m.visible = false
			continue
		e.m.set_instance_shader_parameter("age", k)
		if randf() < d * 1.2:
			puff(e.m.global_position + Vector3(randf_range(-0.5, 0.5) * e.r, 0.8, randf_range(-0.5, 0.5) * e.r), Vector3.UP * 1.6, 0.1, 0.45, 1.4, Color(0.13, 0.11, 0.12), false, 0.6, 1.0)
		if e.dmg > 0 and k < 0.85:
			for i in Player.squad.size():
				var p := Player.squad[i]
				if not is_instance_valid(p) or p.fireproof or not p.is_inside_tree():
					continue
				var q: Vector3 = p.global_position - e.m.global_position
				if Vector2(q.x, q.z).length() < e.r * 0.95 and absf(q.y) < 1.3:
					burn = maxf(burn, e.dmg)
					hot[i] = true
	if burn > 0 and burn_t <= 0:
		burn_t = 0.45
		for i in hot:
			if i < Player.squad.size():
				var p := Player.squad[i]
				p.hit(burn, p.global_position + Vector3.UP, 0.0, true)


func clear() -> void:
	for e in chip:
		e.t = minf(e.t, 0.001)
	for e in leaf:
		e.t = minf(e.t, 0.001)
	for e in puffs:
		e.t = 99.0
	for e in fires:
		e.on = false
		e.m.visible = false
	for q in marks:
		q.visible = false


static func kind_of(body: Object) -> String:
	if body and body.has_meta("mat"):
		return body.get_meta("mat")
	return World.me.biome.soil if World.me else "terra"
