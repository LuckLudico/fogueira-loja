class_name Campo
extends Node3D
## Campo de flores vermelhas do Monte da Jura. Dobra com o vento das asas, com quem corre e com cada tiro;
## explosao arranca petalas, chama branca queima, e as petalas soltas voam e deitam de novo.
## onda(): algo bateu aqui. rastro(): um tiro passou. queima(): a chama pegou. bicho: o dragao, seguido sozinho.

const LADO := 340.0             # area coberta pelas texturas
const MOITA := 0.80             # distancia entre moitas
const CEL := 16.0
const ONDAS := 20
const PX := 512
static var me: Campo

var w: World
var o := Vector3.ZERO
var plano := 92.0               # topo do monte
var fora := 168.0               # pe do monte
var agora := 0.0
var bicho: Alvorn
var mats: Array[ShaderMaterial] = []
var ev_a := PackedVector4Array()
var ev_b := PackedVector4Array()
var est := PackedVector4Array()
var n_est := 0
var buf := PackedByteArray()
var im: Image
var tex: ImageTexture
var sujo := false
var tex_t := 0.0
var tiro_t := 0.0
var asa_t := 0.0
var antes := {}                 # quem sopra -> onde estava
var petalas: GPUParticles3D


static func novo(mundo: World, em: Vector3) -> Campo:
	var c := Campo.new()
	c.w = mundo
	c.o = em
	me = c
	return c


func _exit_tree() -> void:
	if me == self:
		me = null


func planta() -> void:
	## Semeia tudo. Chamar depois do chao e dos caminhos.
	ev_a.resize(ONDAS)
	ev_b.resize(ONDAS)
	for i in ONDAS:
		ev_b[i] = Vector4(-99, 0.01, 0, 0)
	est.resize(24)
	buf.resize(PX * PX * 2)
	im = Image.create_from_data(PX, PX, false, Image.FORMAT_RG8, buf)
	tex = ImageTexture.create_from_image(im)
	var quanto: float = Cfg.much([0.30, 0.55, 0.85, 1.0])
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/flor.gdshader")
	m.set_shader_parameter("pelada", tex)
	m.set_shader_parameter("meio", Vector2(o.x, o.z))
	m.set_shader_parameter("lado", LADO)
	mats.append(m)
	var malhas: Array[Mesh] = [moita(0), moita(1), moita(2), moita(3)]
	var celas: Array[Vector2i] = []
	var n := ceili(fora / CEL)
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			if Vector2((i + 0.5) * CEL, (j + 0.5) * CEL).length() < fora + 4:
				celas.append(Vector2i(i, j))
	var listas := []
	listas.resize(celas.size())
	var seed_ := w.rng.randi()
	var lote := WorkerThreadPool.add_group_task(func(k: int): listas[k] = semeia(celas[k], quanto, seed_ + k * 7919), celas.size())
	while not WorkerThreadPool.is_group_task_completed(lote):
		await get_tree().process_frame
	WorkerThreadPool.wait_for_group_task_completion(lote)
	for k in celas.size():
		var b: PackedFloat32Array = listas[k]
		if b.is_empty():
			continue
		var meio := Vector3(o.x + (celas[k].x + 0.5) * CEL, 0, o.z + (celas[k].y + 0.5) * CEL)
		meio.y = w.h(meio.x, meio.z)
		for l in 4:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = malhas[l]
			mm.instance_count = b.size() / 12
			mm.buffer = b
			var q := MultiMeshInstance3D.new()
			q.multimesh = mm
			q.material_override = m
			q.position = meio
			q.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			q.extra_cull_margin = 1.5
			q.visibility_range_begin = [0.0, 20.0, 48.0, 125.0][l]
			q.visibility_range_end = [20.0, 48.0, 125.0, 560.0][l]
			add_child(q)
	solta(int(quanto * 15000))


func semeia(c: Vector2i, quanto: float, s: int) -> PackedFloat32Array:
	var r := RandomNumberGenerator.new()
	r.seed = s
	var b := PackedFloat32Array()
	var mx: float = o.x + (float(c.x) + 0.5) * CEL
	var mz: float = o.z + (float(c.y) + 0.5) * CEL
	var my: float = w.h(mx, mz)
	var n: int = int(CEL / MOITA)
	for j in n:
		for i in n:
			var x: float = mx - CEL * 0.5 + (float(i) + r.randf()) * MOITA
			var z: float = mz - CEL * 0.5 + (float(j) + r.randf()) * MOITA
			var t: float = r.randf()
			var d: float = Vector2(x - o.x, z - o.z).length()
			var onde: float = 1.0 - smoothstep(plano * 0.96, fora, d) * 0.72
			# Clareiras: manchas onde so cresce metade.
			onde *= 0.80 + 0.3 * smoothstep(-0.35, 0.25, sin(x * 0.11 + sin(z * 0.07) * 2.0) * cos(z * 0.13 + sin(x * 0.05) * 2.0))
			if d < 8.0 or d > fora or t > quanto * onde:
				continue
			if absf(x - o.x) < 2.7 and z > o.z + 30.0 and w.bare_at(x, z):
				continue
			if d > plano and w.up(x, z).y < 0.74:
				continue
			var a: float = r.randf() * TAU
			var e: float = r.randf_range(0.78, 1.28)
			var cs: float = cos(a) * e
			var sn: float = sin(a) * e
			b.append_array(PackedFloat32Array([cs, 0.0, sn, x - mx, 0.0, e * r.randf_range(0.85, 1.2), 0.0, w.h(x, z) - my - 0.03, -sn, 0.0, cs, z - mz]))
	return b


static func moita(nivel: int) -> ArrayMesh:
	## Cinco lirios-aranha. 0: petalas vincadas e estames; 1: petalas simples; 2 e 3: so a mancha de cor.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := RandomNumberGenerator.new()
	r.seed = 41
	for f in 5:
		var a := f * TAU / 5 + r.randf() * 0.8
		var pe := Vector3(cos(a), 0, sin(a)) * r.randf_range(0.10, 0.44)
		var alto := r.randf_range(0.44, 0.72)
		var c := pe + Vector3(r.randf_range(-0.09, 0.09), alto, r.randf_range(-0.09, 0.09))
		var sorte := r.randf()
		var verde := Color(0.10, 0.17, 0.07, 0)
		var tira := func(q: Array, larg: Array, k0: Color, k1: Color, lado_: Vector3, cima: Vector3):
			for i in q.size() - 1:
				var v0: Vector3 = q[i]
				var v1: Vector3 = q[i + 1]
				var g0 := k0.lerp(k1, i / float(q.size() - 1))
				var g1 := k0.lerp(k1, (i + 1) / float(q.size() - 1))
				g0.a = k0.a
				g1.a = k0.a
				var s0: Vector3 = lado_ * float(larg[i]) * 0.5
				var s1: Vector3 = lado_ * float(larg[i + 1]) * 0.5
				for p: Array in [[v0 - s0, g0], [v0 + s0, g0], [v1 + s1, g1], [v0 - s0, g0], [v1 + s1, g1], [v1 - s1, g1]]:
					st.set_color(p[1])
					st.set_normal(cima)
					st.set_uv(Vector2(c.x, c.y))
					st.set_uv2(Vector2(c.z, sorte))
					st.add_vertex(p[0])
		if nivel < 2:
			tira.call([pe, pe.lerp(c, 0.55) + Vector3(0.015, 0, 0), c], [0.022, 0.018, 0.014], verde, verde.lightened(0.05), Vector3(cos(a + 1.2), 0, sin(a + 1.2)), Vector3(0.3, 0.9, 0.3))
			for g in (3 if nivel == 0 else 1):
				var b := a + g * 2.2 + 0.5
				var v := Vector3(cos(b), 0, sin(b))
				tira.call([pe, pe + v * 0.10 + Vector3.UP * 0.22, pe + v * 0.27 + Vector3.UP * 0.25] if nivel == 0 else [pe, pe + v * 0.2 + Vector3.UP * 0.26], [0.03, 0.026, 0.0], verde.darkened(0.3), verde.lightened(0.07), Vector3(-v.z, 0, v.x), Vector3.UP)
		var esc := Color(0.27, 0.004, 0.014, 1)
		var viva := Color(0.66, 0.026, 0.036, 1)
		var np: int = [7, 6, 3, 2][nivel]
		for g in np:
			var b := a + g * TAU / np + r.randf_range(-0.12, 0.12)
			var v := Vector3(cos(b), 0, sin(b))
			var l := Vector3(-v.z, 0, v.x)
			var k := r.randf_range(0.88, 1.14)
			if nivel == 0:
				# Petala com vinco no meio e borda ondulada: duas metades dobradas.
				var eixo := [c, c + v * 0.060 * k + Vector3.UP * 0.056, c + v * 0.122 * k + Vector3.UP * 0.058, c + v * 0.163 * k + Vector3.UP * 0.012, c + v * 0.150 * k - Vector3.UP * 0.044, c + v * 0.112 * k - Vector3.UP * 0.066]
				var meia := [0.006, 0.0165, 0.021, 0.0185, 0.014, 0.001]
				for s: float in [-1.0, 1.0]:
					for i in 5:
						var onda_ := 0.006 * (1 if (i + g) % 2 else -1)
						var q0: Vector3 = eixo[i]
						var q1: Vector3 = eixo[i + 1]
						var b0: Vector3 = q0 + l * s * float(meia[i]) + Vector3.UP * (float(meia[i]) * 0.55 + onda_ * 0.5) + v * 0.004
						var b1: Vector3 = q1 + l * s * float(meia[i + 1]) + Vector3.UP * (float(meia[i + 1]) * 0.55 - onda_ * 0.5) + v * 0.004
						var nn := ((q1 - q0).cross(b0 - q0) * s).normalized()
						if nn.y < 0 and i < 3:
							nn = -nn
						var g0 := esc.lerp(viva, i / 5.0)
						var g1 := esc.lerp(viva, (i + 1) / 5.0)
						var h0 := Color(g0.r * 1.22 + 0.03, g0.g, g0.b, 1)
						var h1 := Color(g1.r * 1.22 + 0.03, g1.g, g1.b, 1)
						for p: Array in [[q0, g0], [b0, h0], [b1, h1], [q0, g0], [b1, h1], [q1, g1]]:
							st.set_color(p[1])
							st.set_normal(nn)
							st.set_uv(Vector2(c.x, c.y))
							st.set_uv2(Vector2(c.z, sorte))
							st.add_vertex(p[0])
				# Estames longos, curvados para cima.
				var e := (v + l * 0.45).normalized()
				tira.call([c, c + e * 0.13 * k + Vector3.UP * 0.05, c + e * 0.215 * k + Vector3.UP * 0.15], [0.004, 0.003, 0.006], viva, Color(0.60, 0.13, 0.05, 1), Vector3(-e.z, 0, e.x), Vector3.UP)
			elif nivel == 1:
				tira.call([c, c + v * 0.12 * k + Vector3.UP * 0.06, c + v * 0.16 * k - Vector3.UP * 0.04], [0.02, 0.055, 0.0], esc, viva, l, (Vector3.UP + v * 0.4).normalized())
			elif nivel == 2:
				tira.call([c - Vector3.UP * 0.02, c + v * 0.18 * k + Vector3.UP * 0.05], [0.13, 0.15], esc.lerp(viva, 0.45), viva, l, Vector3.UP)
			elif f < 3:
				tira.call([c - v * 0.2, c + v * 0.24 * k + Vector3.UP * 0.03], [0.26, 0.26], esc.lerp(viva, 0.5), esc.lerp(viva, 0.8), l, Vector3.UP)
	return st.commit()


func solta(n: int) -> void:
	## Petalas soltas: uma so nuvem de particulas que nunca acaba.
	var lado := 228
	var fl := PackedFloat32Array()
	fl.resize(lado * lado)
	for j in lado:
		for i in lado:
			fl[j * lado + i] = w.h(o.x + ((i + 0.5) / lado - 0.5) * LADO, o.z + ((j + 0.5) / lado - 0.5) * LADO)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/petala_voo.gdshader")
	m.set_shader_parameter("alturas", ImageTexture.create_from_image(Image.create_from_data(lado, lado, false, Image.FORMAT_RF, fl.to_byte_array())))
	m.set_shader_parameter("meio", o)
	m.set_shader_parameter("lado", LADO)
	m.set_shader_parameter("raio", 118.0)
	m.set_shader_parameter("base_", n)
	m.set_shader_parameter("por", 220)
	mats.append(m)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Oito passos da base a ponta: [comprimento, meia largura, altura da curva].
	var q := [[-0.90, 0.06, 0.02], [-0.55, 0.19, -0.02], [-0.15, 0.27, 0.02], [0.25, 0.27, 0.12], [0.58, 0.19, 0.27], [0.80, 0.09, 0.45], [0.88, 0.0, 0.60]]
	for k in q.size() - 1:
		for l: float in [-1.0, 1.0]:
			var quad := [[k, 0.0], [k, l], [k + 1, l], [k, 0.0], [k + 1, l], [k + 1, 0.0]]
			for v: Array in quad:
				var e: Array = q[v[0]]
				st.set_uv(Vector2(v[1], v[0] / 6.0))
				st.set_normal(Vector3(-v[1] * 0.45, 1, -0.5 * v[0] / 6.0).normalized())
				st.add_vertex(Vector3(e[1] * v[1], e[2] + e[1] * 0.45 * absf(v[1]), e[0]))
	var malha := st.commit()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/petala.gdshader")
	malha.surface_set_material(0, sm)
	petalas = GPUParticles3D.new()
	petalas.amount = n + 24 * 220
	petalas.lifetime = 90000.0
	petalas.explosiveness = 1.0
	petalas.fixed_fps = 0
	petalas.interpolate = false
	petalas.local_coords = false
	petalas.process_material = m
	petalas.draw_pass_1 = malha
	petalas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	petalas.visibility_aabb = AABB(Vector3(-170, -60, -170), Vector3(340, 160, 340))
	petalas.position = o
	add_child(petalas)


# ------------------------------------------------------------------ O que mexe o campo
func perto(p: Vector3, folga: float) -> bool:
	return Vector2(p.x - o.x, p.z - o.z).length() < fora + folga


func poe(a: Vector2, b: Vector2, raio: float, forca: float) -> void:
	var qual := 0
	var menos := INF
	for i in ONDAS:
		var v := ev_b[i].z * exp(-(agora - ev_b[i].x) * 1.5) * ev_b[i].y
		if v < menos:
			menos = v
			qual = i
	if menos < forca * raio:
		ev_a[qual] = Vector4(a.x, a.y, b.x, b.y)
		ev_b[qual] = Vector4(agora, raio, forca, 0)


func onda(p: Vector3, raio: float, forca: float, arranca_ := 0.0) -> void:
	## Explosao, pouso, batida de asa: o campo abre em volta do ponto.
	if mats.is_empty() or not perto(p, raio):
		return
	var alto := maxf(p.y - w.h(p.x, p.z), 0)
	forca *= 1 - smoothstep(raio * 0.5 + 0.5, raio * 1.3 + 2.0, alto)
	if forca < 0.06:
		return
	poe(Vector2(p.x, p.z), Vector2(p.x, p.z), raio, forca)
	if arranca_ > 0:
		pinta(p, arranca_, 0)
	if forca > 1.2:
		Sfx.at("r41_petalas", p, -6)
	if forca > 0.5:
		est[n_est % 24] = Vector4(p.x, p.y, p.z, clampf(raio * 0.42, 0.5, 26.0))
		n_est += 1


func rastro(a: Vector3, b: Vector3) -> void:
	## Um tiro riscou o ar: so mexe onde passa rente as flores.
	if mats.is_empty() or agora - tiro_t < 0.045 or a.distance_squared_to(b) < 30:
		return
	var n := 12
	var de := Vector3.INF
	var ate := Vector3.INF
	for i in n + 1:
		var q := a.lerp(b, i / float(n))
		if perto(q, 0) and q.y - w.h(q.x, q.z) < 2.3:
			if de == Vector3.INF:
				de = q
			ate = q
		elif de != Vector3.INF:
			break
	if de == Vector3.INF or de.distance_to(ate) < 1.5:
		return
	tiro_t = agora
	poe(Vector2(de.x, de.z), Vector2(ate.x, ate.z), 1.9, 0.75)


func queima(p: Vector3, r: float) -> void:
	if mats.is_empty() or not perto(p, r):
		return
	pinta(p, r, 1)
	onda(p, r * 3.2, 0.9)


func pinta(p: Vector3, r: float, canal: int) -> void:
	var k := PX / LADO
	var u := (p.x - o.x + LADO / 2) * k
	var v := (p.z - o.z + LADO / 2) * k
	var q := r * k + 0.7
	for j in range(maxi(int(v - q), 0), mini(int(v + q) + 2, PX)):
		for i in range(maxi(int(u - q), 0), mini(int(u + q) + 2, PX)):
			var l := Vector2(i + 0.5 - u, j + 0.5 - v).length() / q
			if l < 1:
				var at := (j * PX + i) * 2 + canal
				buf[at] = maxi(buf[at], int(255 * minf((1 - l) * 1.9, 1)))
	sujo = true


func quem_sopra(a: PackedVector4Array, b: PackedVector4Array, quem: Variant, p: Vector3, raio: float, forca: float, d: float) -> void:
	var v: Vector3 = (p - (antes.get(quem, p) as Vector3)) / maxf(d, 0.004)
	antes[quem] = p
	if forca > 0.03 and a.size() < 12 and perto(p, raio):
		a.append(Vector4(p.x, p.z, raio, forca))
		b.append(Vector4(v.x, v.z, 0, 0))


func _process(d: float) -> void:
	if mats.is_empty():
		return
	var cam := get_viewport().get_camera_3d()
	visible = not cam or cam.global_position.distance_to(o) < 560
	agora += d
	if not visible:
		return
	var a := PackedVector4Array()
	var b := PackedVector4Array()
	if is_instance_valid(bicho) and bicho.corpo and bicho.is_inside_tree():
		var p := bicho.global_position
		var alto := maxf(p.y - w.h(p.x, p.z), 0)
		var anda := p.distance_to(antes.get("corpo", p)) / maxf(d, 0.004)
		quem_sopra(a, b, "corpo", p, 15.0 if alto > 3 else 8.0, clampf(1.3 - alto / 30.0, 0, 1.2) * clampf(anda / 18.0, 0.0, 1.7), d)
		if alto < 6:
			for k: String in ["mao.E", "mao.D", "cauda9", "cauda6", "mandibula"]:
				var q := bicho.corpo.osso(k)
				quem_sopra(a, b, k, q, 3.6, clampf(1.2 - (q.y - w.h(q.x, q.z)) / 4.0, 0, 1), d)
		# Cada batida de asa empurra o campo para baixo e para fora.
		if bicho.corpo.nome in ["voa", "decola", "plana", "desce", "cai"] and alto < 48:
			asa_t -= d
			if asa_t <= 0:
				asa_t = 0.85
				onda(Vector3(p.x, w.h(p.x, p.z), p.z), 40.0, 1.35 * (1 - alto / 52.0))
	if w.is_inside_tree():
		for p: Node3D in get_tree().get_nodes_in_group("hero"):
			if p.is_visible_in_tree():
				quem_sopra(a, b, p, p.global_position, 1.5, clampf(1.1 - (p.global_position.y - w.h(p.global_position.x, p.global_position.z)) / 3.0, 0, 1), d)
	tex_t -= d
	if sujo and tex_t <= 0:
		sujo = false
		tex_t = 0.06
		im.set_data(PX, PX, false, Image.FORMAT_RG8, buf)
		tex.update(im)
	# So vai para a placa de video o que ainda mexe.
	var la := PackedVector4Array()
	var lb := PackedVector4Array()
	for i in ONDAS:
		if agora - ev_b[i].x < 3.2:
			la.append(ev_a[i])
			lb.append(ev_b[i])
	var vivas := la.size()
	la.resize(ONDAS)
	lb.resize(ONDAS)
	var n := a.size()
	a.resize(12)
	b.resize(12)
	for m in mats:
		m.set_shader_parameter("agora", agora)
		m.set_shader_parameter("n_ev", vivas)
		m.set_shader_parameter("ev_a", la)
		m.set_shader_parameter("ev_b", lb)
		m.set_shader_parameter("n_fo", n)
		m.set_shader_parameter("fo_a", a)
		m.set_shader_parameter("fo_b", b)
	mats[-1].set_shader_parameter("n_est", n_est)
	mats[-1].set_shader_parameter("est", est)
