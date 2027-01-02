class_name Reino
extends World
## Reino do Juramento: castelo, catedral, vila e a Jura, a espada de 210 metros que Alvorn guarda.
## O desenho do mapa vem de assets/world/reino41 (altura.res, mapa.json, pecas). O que faltar usa pedra de outros mundos.

const NOME := "Reino do Juramento"
const POVO := ["vazio", "padre", "gargula", "mimico", "ginete", "ogro", "espadachim"]
const MODELOS := ["vazio", "padre", "gargula", "mimico", "ginete", "ogro", "espadachim", "carrasco", "alvorn"]
const PASTA := "res://assets/world/reino41/"
const ARENA := 75.0
const MURO := 84.0
## peca -> lugar (x, z), giro, raio plano, altura e a pedra provisoria
const LUGAR := {
	portao = [Vector2(0, 336), 0.0, 46.0, 46.0, "aqueduto"],
	castelo = [Vector2(-225, 55), 1.3, 62.0, 62.0, "fortaleza"],
	catedral = [Vector2(228, 40), -1.4, 54.0, 70.0, "orgao"],
	arvore = [Vector2(-150, -75), 0.9, 32.0, 60.0, "toco_mae"],
	torre = [Vector2(285, -150), 2.2, 20.0, 60.0, "torreira"],
	cemiterio = [Vector2(-285, -165), 0.8, 50.0, 40.0, "dragoneira"],
	jura = [Vector2(0, -268), 0.0, ARENA, 210.0, "espada"],
}
const VILA := Vector2(112, 148)
const PONTE := Vector2(0, 235)
const JURA := Vector3(0, 0, -268)
const ESTRADA := 110.0
static var mapa_ := {}
static var campo_desligado := false

var mapa := {}
var onde := {}                 # peca -> Transform3D
var punho := 150.0             # altura da base do punho da Jura
var estrada: Array[Vector3] = []
var sinos: Array[Vector3] = []
var velas: Array[Vector3] = []
var cranios: Array[Vector3] = []
var fonte := Vector3.ZERO
var mago := Vector3.ZERO       # alto da torre
var muro: ShaderMaterial
var muro_no: MeshInstance3D
var correntes: Array[Dictionary] = []
var espada: Jura               # o modelo da espada gigante
var luta := false              # Alvorn desceu: o ceu fica vermelho
var campo: Campo               # flores vermelhas do monte
var trilhas: Array[Array] = [] # [pontos, largura, com lajes]
var ninho := Transform3D()     # onde o Alvorn dorme: base do punho, na inclinacao da espada


static func card() -> Dictionary:
	return BIOMES[7]


func _init(_stage := 7, seed_ := 1) -> void:
	super(7, seed_)
	if mapa_.is_empty() and FileAccess.file_exists(PASTA + "mapa.json"):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(PASTA + "mapa.json"))
		if j is Dictionary:
			mapa_ = j
	mapa = mapa_


func lugar(id: String) -> Vector2:
	var q: Dictionary = mapa.get("pecas", {}).get(id, {})
	if "p" in q:
		return Vector2(q.p[0], q.p[-1])
	return LUGAR[id][0] if id in LUGAR else VILA if id == "vila" else PONTE


func giro(id: String) -> float:
	return float(mapa.get("pecas", {}).get(id, {}).get("giro", LUGAR[id][1] if id in LUGAR else -2.5 if id == "vila" else 0.0))


func jura() -> Vector3:
	var q := lugar("jura")
	return on(q.x, q.y)


func build() -> void:
	me = self
	Corpo.chama(MODELOS)
	var j := lugar("jura")
	var c: Array = mapa.get("chegada", [0, 394])
	start = Vector2(c[0], c[-1])
	temple_at = Vector3(j.x, 0, j.y)
	keep = [Vector3(start.x, start.y, 14), Vector3(j.x, j.y, ARENA + 6)]
	for id: String in LUGAR:
		if id != "jura":
			var q := lugar(id)
			altars.append(Vector4(q.x, q.y, LUGAR[id][2], 0))
			keep.append(Vector3(q.x, q.y, LUGAR[id][2] + 4))
	var v := lugar("vila")
	altars.append(Vector4(v.x, v.y, 33, 0))
	keep.append(Vector3(v.x, v.y, 37))
	for i in 3:
		# Lagos rasos onde nao ha construcao.
		var q: Vector2 = [Vector2(-44, 26), Vector2(52, -40), Vector2(-196, -338)][i]
		lakes.append(Vector4(q.x, q.y, [20.0, 15.0, 26.0][i], 0))
		keep.append(Vector3(q.x, q.y, [20.0, 15.0, 26.0][i]))
	var via: Array = mapa.get("estrada", [])
	if via.is_empty():
		for i in 60:
			var q := anel(i * TAU / 60)
			via.append([q.x, q.y])
	for q: Array in via:
		estrada.append(Vector3(q[0], 0, q[-1]))
	add_child(prints)
	sky()
	await rest()
	await terrain()
	await rest()
	water()
	titans()
	await rest()
	ponte()
	vila()
	await rest()
	for i in estrada.size():
		estrada[i] = on(estrada[i].x, estrada[i].z)
	caminhos()
	await rest()
	pontos()
	beira()
	await rest()
	rocks()
	await rest()
	trees()
	await rest()
	trunks()
	await rest()
	for i in 2400:
		var q := spot(2.2)
		if q != Vector3.INF and level(q) == -INF and way_out(q):
			spots.append(q)
			claim(q.x, q.z, 1.7)
		if spots.size() > 150:
			break
	skyline()
	var alto_ := jura()
	claim(alto_.x, alto_.z, 99)          # no topo do monte so ha flores
	await cover()
	if not campo_desligado:
		soil_mat.set_shader_parameter("flores", Vector4(alto_.x, alto_.z, 96, 176))
		campo = Campo.novo(self, alto_)
		add_child(campo)
		await campo.planta()
	muralha()
	weather()
	air()
	add_child(Clima.new(self))
	add_child(Teto.new(self))
	tumble()
	show_bare()
	temple_at = jura()
	ready_ = true


func height_raw(a: FastNoiseLite, b: FastNoiseLite, _w: FastNoiseLite, x: float, z: float) -> float:
	## Vale largo cercado de montanha: castelo e torre em rochedos, arena numa cratera rasa e o desfiladeiro da ponte.
	var s: float = b.get_noise_2d(x, z)
	var t: float = a.get_noise_2d(x, z) * 3.0 + 1.0
	var r: float = sqrt(x * x + z * z)
	var y: float = 10.0 + a.get_noise_2d(x * 0.35, z * 0.35) * 12.0 + s * 0.6 + (floorf(t) + smoothstep(0.55, 0.95, t - floorf(t))) * 2.4
	# A estrada corre por um chao mais manso.
	var e0: float = absf(r - anel(atan2(z, x)).length())
	if e0 < 17.0:
		y = lerpf(11.5 + a.get_noise_2d(x * 0.35, z * 0.35) * 12.0, y, smoothstep(5.0, 17.0, e0))
	# Rochedo do castelo, com a ladeira de frente para a porta.
	var cx: float = x + 225.0
	var cz: float = z - 55.0
	var f: float = cx * 0.9636 + cz * 0.2675
	var l: float = absf(cz * 0.9636 - cx * 0.2675)
	var d: float = sqrt(cx * cx + cz * cz) + s * 7.0
	var alto: float = 19.0 * (1.0 - smoothstep(66.0, 92.0, d))
	if f > 0.0:
		alto = lerpf(alto, 19.0 * (1.0 - smoothstep(58.0, 150.0, f)), 1.0 - smoothstep(9.0, 21.0, l))
	y = lerpf(y, 12.0 + s * 0.8, 1.0 - smoothstep(66.0, 130.0, d)) + alto
	# Outeiro da catedral e agulha de pedra da torre.
	y += 7.0 * (1.0 - smoothstep(58.0, 104.0, sqrt((x - 228.0) * (x - 228.0) + (z - 40.0) * (z - 40.0))))
	d = sqrt((x - 285.0) * (x - 285.0) + (z + 150.0) * (z + 150.0)) + s * 8.0
	y += 13.0 * (1.0 - smoothstep(27.0, 62.0, d))
	# Baixada dos dragoes.
	y -= 6.0 * (1.0 - smoothstep(46.0, 84.0, sqrt((x + 285.0) * (x + 285.0) + (z + 165.0) * (z + 165.0))))
	# Monte da Jura: topo liso a 46 m, encosta quebrada e um caminho reto que sobe pelo lado da estrada.
	d = sqrt(x * x + (z + 268.0) * (z + 268.0))
	if d < 200.0:
		var ld: float = smoothstep(6.0, 22.0, absf(x)) if z > -268.0 else 1.0
		var e: float = d + s * 13.0 * ld
		var k: float = smoothstep(92.0, 176.0, e)
		# Degraus de rocha na encosta, menos no caminho.
		k = lerpf(k, (floorf(k * 4.0) + smoothstep(0.35, 0.9, k * 4.0 - floorf(k * 4.0))) / 4.0, 0.62 * ld)
		y = lerpf(46.0 + s * 0.45, y, k)
		y += (2.6 + s * 7.0) * ld * smoothstep(90.0, 97.0, d) * (1.0 - smoothstep(99.0, 112.0, d))
	# Desfiladeiro: corta o mapa de lado a lado e acaba perto das beiradas. Na boca da ponte os dois lados se igualam.
	var meio: float = 235.0 + sin(x * 0.011) * 14.0
	y = lerpf(y, 15.0, (1.0 - smoothstep(20.0, 52.0, absf(x))) * smoothstep(148.0, 176.0, z))
	d = absf(z - meio) + s * 9.0 * smoothstep(14.0, 30.0, absf(x))
	y -= 44.0 * (1.0 - smoothstep(38.0, 66.0, d)) * (1.0 - smoothstep(230.0, 345.0, absf(x)))
	# Montanhas em volta do vale.
	var m: float = smoothstep(414.0, 468.0, r) * (1.0 - smoothstep(478.0, 536.0, maxf(absf(x), absf(z))))
	y += m * (34.0 + 46.0 * absf(a.get_noise_2d(x * 1.3 + 700.0, z * 1.3)) + 26.0 * absf(s))
	return y


static func anel(a: float) -> Vector2:
	## A estrada que da a volta no vale, por onde o Carrasco passa.
	var q: float = maxf(-sin(a), 0.0)
	return Vector2(cos(a), sin(a)) * (ESTRADA + 5.0 * sin(a * 3.0 + 1.0) - 14.0 * q * q)


func terrain() -> void:
	await super()
	if not ResourceLoader.exists(PASTA + "altura.res"):
		return
	# Terreno esculpido: 721 x 721 alturas, de metro e meio em metro e meio.
	var r: Resource = load(PASTA + "altura.res")
	var novo := PackedFloat32Array()
	if r is Image:
		var im: Image = r
		if im.get_format() != Image.FORMAT_RF:
			im = im.duplicate()
			im.convert(Image.FORMAT_RF)
		novo = im.get_data().to_float32_array()
	elif r.get("alturas") is PackedFloat32Array:
		novo = r.get("alturas")
	if novo.size() != N * N:
		push_warning("altura.res: esperava %d alturas, vieram %d" % [N * N, novo.size()])
		return
	for n in find_children("Chao*", "", false, false):
		n.queue_free()
	# Costura com o chao distante na beirada.
	for j in N:
		for i in N:
			var x := i * STEP - SIZE / 2
			var z := j * STEP - SIZE / 2
			var m := maxf(absf(x), absf(z))
			if m > SIZE / 2 - 50:
				novo[j * N + i] = lerpf(novo[j * N + i], hs[j * N + i], smoothstep(SIZE / 2 - 50, SIZE / 2 - 3, m))
	hs = novo
	await skin_ground()


func sky() -> void:
	super()
	roof.set_shader_parameter("clouds", 0.72)
	env.fog_density = mist_ * 0.6
	env.adjustment_saturation = 1.0


# ------------------------------------------------------------------ Construcoes
func titans() -> void:
	for id: String in LUGAR:
		var q := lugar(id)
		if id == "jura" and ResourceLoader.exists(PASTA + "jura.glb"):
			finca(on(q.x, q.y))
			continue
		var d: Array = LUGAR[id]
		var s := 1.0
		var qual := id
		if not Titas.tem(id):
			qual = d[4]
			var box := Titas.malha(qual).get_aabb()
			s = float(d[3]) / maxf(box.end.y, 1.0)
			if id != "jura":
				s = minf(s, float(d[2]) * 1.15 / maxf(maxf(box.size.x, box.size.z) / 2, 1.0))
		ergue(id, qual, Transform3D(Basis(Vector3.UP, giro(id)).scaled(Vector3.ONE * s), on(q.x, q.y)))
	if espada:
		return
	var p: Dictionary = Titas.info.get("jura", {}).get("pontos", {})
	punho = float(mapa.get("punho", p.get("punho", [0, 150.0, 0])[1]))


func finca(em: Vector3) -> void:
	## A Jura de verdade: 172 m de lamina e punho, tombada, com as espadas menores em volta.
	onde["jura"] = Transform3D(Basis(), em)
	espada = Jura.new()
	espada.position = em
	add_child(espada)
	for n: Node in espada.find_children("corrente_*", "", true, false):
		(n as Node3D).visible = false          # as correntes que caem de verdade sao as de baixo
	ninho = espada.ninho()
	punho = ninho.origin.y - em.y
	for i in 10:
		claim(em.x + cos(i * TAU / 10) * 9, em.z + sin(i * TAU / 10) * 9, 6)
	espadas()


func na_lamina(y: float) -> Vector3:
	## Ponto da espada a tantos metros do chao, no meio da folha.
	var o := jura()
	return o + (ninho.origin - o) * (y / maxf(punho, 1.0)) if espada else o + Vector3.UP * y


func ergue(id: String, qual: String, t: Transform3D) -> void:
	onde[id] = t
	var mat := ruin()
	var m := Lib.piece(self, Titas.arquivo(qual), qual, mat)
	m.transform = t
	m.set_meta("tita", id)
	m.add_to_group("gigante")
	m.lod_bias = 4.0
	Titas.vivo(m, qual, self)
	var f := (Lib.parts(Titas.arquivo(qual))[qual + "_c"] as Mesh).get_faces()
	for v in f.size():
		f[v] = t.basis * f[v]
	var cs := ConcavePolygonShape3D.new()
	cs.backface_collision = true
	cs.set_faces(f)
	solid_seen.append([f, Transform3D(Basis(), t.origin)])
	block(cs, Transform3D(Basis(), t.origin), "pedra")
	for o: Array in Titas.planta(qual):
		var c := t * Vector3(o[0], 0, o[1])
		claim(c.x, c.z, 2.2 * t.basis.get_scale().x)


func caixa(tam: Vector3, t: Transform3D, mat: Material) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = tam
	m.mesh = b
	m.material_override = mat
	m.transform = t
	add_child(m)
	var s := BoxShape3D.new()
	s.size = tam
	block(s, t, "pedra")


func ponte() -> void:
	## Ponte do Juramento: 150 m por cima do desfiladeiro.
	var q := lugar("ponte")
	if Titas.tem("ponte"):
		ergue("ponte", "ponte", Transform3D(Basis(Vector3.UP, giro("ponte")), Vector3(q.x, maxf(h(q.x, q.y + 80), h(q.x, q.y - 80)) + 0.05, q.y)))
		return
	var mat := ruin()
	var a := on(q.x, q.y + 74)
	var b := on(q.x, q.y - 74)
	onde["ponte"] = Transform3D(Basis(), (a + b) / 2)
	for i in 15:
		var u := (i + 0.5) / 15.0
		var p := a.lerp(b, u) + Vector3.UP * (sin(u * PI) * 5.0 - 0.9)
		var p2 := a.lerp(b, u + 0.02) + Vector3.UP * (sin((u + 0.02) * PI) * 5.0 - 0.9)
		var g := Transform3D(Basis.looking_at(p2 - p, Vector3.UP), p)
		caixa(Vector3(9.5, 1.8, 10.3), g, mat)
		for x: float in [-4.6, 4.6]:
			caixa(Vector3(0.7, 1.1, 10.3), g * Transform3D(Basis(), Vector3(x, 1.4, 0)), mat)
		if i % 3 == 1:
			var y := h(p.x, p.z) - 2
			caixa(Vector3(6.0, p.y - y, 3.2), Transform3D(Basis(), Vector3(p.x, (p.y + y) / 2 - 0.8, p.z)), mat)


func vila() -> void:
	## Vila Calada: nove casas em volta de um poco.
	var q := lugar("vila")
	if Titas.tem("vila"):
		ergue("vila", "vila", Transform3D(Basis(Vector3.UP, giro("vila")), on(q.x, q.y)))
		return
	onde["vila"] = Transform3D(Basis(), on(q.x, q.y))
	var mat := ruin()
	for i in 9:
		var a := i * TAU / 9 + 0.2
		var r := 20.0 + 5.0 * (i % 2)
		var p := on(q.x + cos(a) * r, q.y + sin(a) * r)
		var g := Transform3D(Basis(Vector3.UP, -a + PI / 2), p)
		for x: float in [-3.0, 3.0]:
			caixa(Vector3(0.5, 4.2, 7.0), g * Transform3D(Basis(), Vector3(x, 1.7, 0)), mat)
			caixa(Vector3(4.2, 0.35, 8.0), g * Transform3D(Basis(Vector3.BACK, -0.7 * signf(x)), Vector3(x * 0.53, 4.9, 0)), mat)
		caixa(Vector3(6.0, 4.2, 0.5), g * Transform3D(Basis(), Vector3(0, 1.7, 3.3)), mat)
		claim(p.x, p.z, 5)


func lado(id: String, longe: float, a := 0.0) -> Vector3:
	## Ponto livre ao pe de uma construcao, do lado que olha para o meio do mapa.
	var q := lugar(id)
	var v := (-q).normalized().rotated(a) * longe
	return on(q.x + v.x, q.y + v.y)


func lista(nome_: String) -> Array[Vector3]:
	var o: Array[Vector3] = []
	for q: Array in mapa.get(nome_, []):
		o.append(Vector3(q[0], q[1], q[2]) if q.size() > 2 else on(q[0], q[1]))
	return o


func caminhos() -> void:
	## Estrada e trilhas: terra batida, lajes gastas e nada nascendo no meio.
	var volta: Array[Vector2] = []
	for p in estrada:
		volta.append(Vector2(p.x, p.z))
	volta.append(volta[0])
	trilhas.append([volta, 3.1, true])
	var cs := lugar("castelo")
	var ct := lugar("catedral")
	var j := lugar("jura")
	var v := lugar("vila")
	for q: Array in [
		[[Vector2(0, 402), Vector2(0, 380), Vector2(0, 306)], 3.4],
		[[Vector2(0, 163), Vector2(2, 136), Vector2(0, 110)], 3.2],
		[[cs + Vector2(118, -24), cs + Vector2(98, 6), cs + Vector2(76, 21), cs + Vector2(42, 12)], 3.0],
		[[ct + Vector2(-120, -14), ct + Vector2(-90, 12), ct + Vector2(-66, 12), ct + Vector2(-47, 8)], 2.8],
		[[Vector2(94, -48), Vector2(160, -88), Vector2(230, -112), Vector2(262, -133), Vector2(273, -141)], 1.9],
		[[Vector2(-92, -52), Vector2(-150, -124), Vector2(-205, -150), Vector2(-238, -162)], 2.1],
		[[Vector2(-98, -40), Vector2(-110, -44), Vector2(-124, -54)], 1.9],
		[[v + Vector2(-46, -58), v + Vector2(-31, -41), v + Vector2(-19, -26), v + Vector2(-9, -12)], 2.2],
		[[j + Vector2(0, 176), j + Vector2(0, 150), j + Vector2(0, 92), j + Vector2(0, 74)], 2.9]]:
		trilhas.append([q[0], q[1], true])
	var lajes := [[], [], [], [], []]
	var tem_laje := Titas.tem("laje1")
	for q: Array in trilhas:
		var larg: float = q[1]
		var solta := 0.0
		var total := 0.0
		for i in q[0].size() - 1:
			total += (q[0][i] as Vector2).distance_to(q[0][i + 1])
		var anda := 0.0
		for i in q[0].size() - 1:
			var a: Vector2 = q[0][i]
			var b: Vector2 = q[0][i + 1]
			var l := a.distance_to(b)
			var r := (b - a) / maxf(l, 0.01)
			var lado_ := Vector2(-r.y, r.x)
			var n := ceili(l / 1.25)
			for k in n:
				var c := a.lerp(b, (k + 0.5) / n)
				anda += l / n
				expose(c.x + rng.randf_range(-0.4, 0.4), c.y + rng.randf_range(-0.4, 0.4), larg * rng.randf_range(0.95, 1.3))
				if k % 3 == 0:
					claim(c.x, c.y, larg + 1.1)
				if not tem_laje:
					continue
				solta = rng.randf_range(-0.5, 0.5)
				var m := int(larg * 2 / 1.3)
				for g in m:
					var fora_ := absf((g + 0.5) / m * 2 - 1)
					if rng.randf() > 0.93 - 0.42 * fora_ * fora_:
						continue
					var p := c + lado_ * ((g + 0.5) / m * 2 - 1) * larg * 0.95 + r * (solta * 0.5 + rng.randf_range(-0.16, 0.16))
					var cima := up(p.x, p.y)
					var gira := Basis(Vector3.UP, atan2(lado_.x, lado_.y) + rng.randf_range(-0.22, 0.22) + PI * (rng.randi() % 2))
					var z_ := gira.x.cross(cima).normalized()
					var base := Basis(cima.cross(z_).normalized(), cima, z_)
					base = base.rotated(base.x.normalized(), rng.randf_range(-0.035, 0.035)).scaled(Vector3.ONE * rng.randf_range(0.82, 1.04))
					lajes[rng.randi() % 5].append(Transform3D(base, on(p.x, p.y) + cima * rng.randf_range(-0.055, 0.0)))
	if tem_laje:
		var mat := ruin()
		for i in 5:
			scatter(Lib.parts(Titas.arquivo("laje%d" % (i + 1)))["laje%d" % (i + 1)], mat, lajes[i], 150.0, false)


var formas_ := {}
var pedra_: ShaderMaterial


func enfeita(id: String, x: float, z: float, giro_: float, raio := 2.0, fundo := 0.12) -> bool:
	## Peca de beira de estrada: so entra se couber e o chao for plano o bastante.
	if not Titas.tem(id) or not open_at(x, z, raio) or up(x, z).y < 0.9:
		return false
	var t := Transform3D(Basis(Vector3.UP, giro_), on(x, z) - Vector3.UP * fundo)
	if pedra_ == null:
		pedra_ = ruin()
	var m := Lib.piece(self, Titas.arquivo(id), id, pedra_)
	m.transform = t
	m.visibility_range_end = 330.0
	m.lod_bias = 2.0
	Titas.vivo(m, id, self)
	if id not in formas_:
		var cs := ConcavePolygonShape3D.new()
		cs.backface_collision = true
		cs.set_faces((Lib.parts(Titas.arquivo(id))[id + "_c"] as Mesh).get_faces())
		formas_[id] = cs
	block(formas_[id], t, "madeira" if id in ["carroca", "gaiola"] else "pedra")
	claim(x, z, raio)
	return true


func beira() -> void:
	## O que sobrou do reino ao longo dos caminhos.
	const RAIOS := {poste = 1.4, cova = 1.9, carroca = 4.6, estandarte = 1.3, gaiola = 2.4, muroq = 9.0, ajoelhado = 2.9, reicaido = 9.5}
	var fila := ["cova", "carroca", "estandarte", "gaiola", "muroq", "cova", "ajoelhado", "estandarte", "reicaido", "gaiola", "cova", "muroq"]
	var vez := 0
	for q: Array in trilhas:
		var larg: float = q[1]
		var monte: bool = q == trilhas[-1]
		var falta := 9.0 if monte else 14.0
		var lado_ := 1.0
		for i in q[0].size() - 1:
			var a: Vector2 = q[0][i]
			var b: Vector2 = q[0][i + 1]
			var l := a.distance_to(b)
			var r := (b - a) / maxf(l, 0.01)
			var k := falta
			while k < l:
				var c := a + r * k
				var p := Vector2(-r.y, r.x) * lado_
				if monte:
					# Monges de pedra com velas e estandartes dos dois lados da subida.
					var id: String = "estandarte" if int(k / 15.0) % 2 else "ajoelhado"
					for s: float in [-1.0, 1.0]:
						var v := c + p * s * (larg + 3.4)
						enfeita(id, v.x, v.y, atan2(-p.x * s, -p.y * s) + (PI if id == "estandarte" else 0.0), RAIOS[id] * 0.8, 0.3)
					k += 15.0
					continue
				var v := c + p * (larg + 1.9)
				enfeita("poste", v.x, v.y, atan2(p.y, -p.x), RAIOS.poste)
				var id: String = fila[vez % fila.size()]
				var raio: float = RAIOS[id]
				for tenta in 3:
					var w := c + r * rng.randf_range(6, 13) + p * (1.0 if tenta == 1 else -1.0) * (larg + raio + rng.randf_range(0.8, 4.0))
					if enfeita(id, w.x, w.y, atan2(c.x - w.x, c.y - w.y) + rng.randf_range(-0.5, 0.5), raio, 0.25):
						vez += 1
						break
				lado_ = -lado_
				k += 27.0
			falta = k - l


func espadas() -> void:
	## Campo das Espadas: as laminas de quem ja tentou.
	if not ResourceLoader.exists(Lamina.MODELO):
		return
	var cena := (load(Lamina.MODELO) as PackedScene).instantiate()
	var molde := cena.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var o := jura()
	var lista_ := []
	for i in 900:
		if lista_.size() >= 300:
			break
		var a := rng.randf() * TAU
		var d := 10.0 + 100.0 * pow(rng.randf(), 0.8)
		var x := o.x + cos(a) * d
		var z := o.z + sin(a) * d
		if absf(x - o.x) < 4.0 and z > o.z + 40.0:
			continue
		var tam := rng.randf_range(0.9, 1.45) if rng.randf() < 0.86 else rng.randf_range(1.9, 3.6)
		# Ponta para baixo, cabo para cima, cada uma tombada para um lado.
		var b := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, PI / 2 + rng.randf_range(-0.34, 0.34)) * Basis(Vector3.BACK, rng.randf() * TAU)
		lista_.append(Transform3D(b.scaled(Vector3.ONE * tam), on(x, z) + Vector3.UP * 1.5 * tam))
	scatter(molde.mesh, molde.get_active_material(0), lista_, 330.0, true)
	cena.queue_free()


var sangue := 0.0              # quanto o ceu ja avermelhou, 0 a 1


func clima_proprio() -> void:
	## Em cima do monte o ceu fecha num vermelho escuro; na luta ele toma tudo.
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	var o := Vector3.ZERO
	var quer := 0.0
	if hs.is_empty():
		return                     # o chao ainda nao existe
	o = jura()
	if cam:
		quer = smoothstep(210, 95, Vector2(cam.global_position.x - o.x, cam.global_position.z - o.z).length()) * (1.0 if luta else 0.5)
	sangue = move_toward(sangue, quer, get_process_delta_time() * 0.22)
	if sangue < 0.004:
		return
	var k := sangue
	var dim := lerpf(0.55, 1.0, light)
	for q: Array in [["zenith", Color(0.060, 0.014, 0.022)], ["mid", Color(0.17, 0.034, 0.046)], ["horizon", Color(0.50, 0.105, 0.095)], ["cloud", Color(0.34, 0.085, 0.085)], ["shade", Color(0.075, 0.018, 0.028)]]:
		roof.set_shader_parameter(q[0], (roof.get_shader_parameter(q[0]) as Color).lerp(q[1] * dim, k))
	env.ambient_light_color = env.ambient_light_color.lerp(Color(0.52, 0.34, 0.37), k * 0.8)
	env.fog_light_color = env.fog_light_color.lerp(Color(0.27, 0.050, 0.058) * dim, k)
	env.fog_density = lerpf(env.fog_density, 0.0019, k)
	sun.light_color = sun.light_color.lerp(Color(1.0, 0.72, 0.64), k * 0.8)


func thaw(p: Vector3, r: float) -> void:
	super(p, r)
	if campo:
		campo.onda(p, 1.3 + r * 2.0, clampf(0.45 + r * 0.38, 0.5, 2.2), r * 0.7 if r >= 1.5 else 0.0)


func soot(p: Vector3, r: float, n: int) -> void:
	super(p, r, n)
	if campo:
		campo.queima(p, r)


func marcas(id: String, nome_: String, chao := false) -> Array[Vector3]:
	## Pontos anotados no proprio modelo, ja no mundo.
	var o: Array[Vector3] = []
	if Titas.tem(id) and id in onde:
		for q: Array in (Titas.info[id].pontos as Dictionary).get(nome_, []):
			var p: Vector3 = (onde[id] as Transform3D) * Vector3(q[0], q[1], q[2])
			o.append(on(p.x, p.z) if chao else p)
	return o


func pontos() -> void:
	sinos = lista("sinos")
	if sinos.size() < 2:
		sinos = marcas("castelo", "sino") + marcas("catedral", "sino")
	if sinos.size() < 2:
		sinos = [lado("castelo", 50), lado("catedral", 46)]
	velas = lista("velas")
	if velas.size() < 13:
		velas = marcas("catedral", "velas")
	if velas.size() < 13:
		velas.clear()
		for i in 13:
			velas.append(lado("catedral", 52, (i - 6) * 0.07))
	cranios = lista("cranios")
	if cranios.size() < 7:
		cranios = marcas("cemiterio", "cranios", true)
	if cranios.size() < 7:
		cranios.clear()
		for i in 7:
			cranios.append(lado("cemiterio", 40.0 + 7.0 * (i % 2), (i - 3) * 0.33))
	var f := lista("fonte")
	if f.is_empty():
		f = marcas("arvore", "fonte")
	fonte = f[0] if f else lado("arvore", 30)
	f = lista("mago")
	if f.is_empty():
		f = marcas("torre", "mago")
	mago = f[0] if f else (onde["torre"] as Transform3D).origin + Vector3.UP * 42
	for p in sinos + velas + cranios + [fonte]:
		claim(p.x, p.z, 2.0)


# ------------------------------------------------------------------ Nevoa e correntes da Jura
func muralha() -> void:
	var o := jura()
	muro_no = MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = MURO + 6
	c.bottom_radius = MURO
	c.height = 64
	c.cap_top = false
	c.cap_bottom = false
	c.radial_segments = 96
	c.rings = 1
	muro_no.mesh = c
	muro = ShaderMaterial.new()
	muro.shader = load("res://shaders/nevoa_muro.gdshader")
	muro.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	muro_no.material_override = muro
	muro_no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	muro_no.position = o + Vector3.UP * 26
	add_child(muro_no)
	var ferro := StandardMaterial3D.new()
	ferro.albedo_color = Color(0.20, 0.18, 0.18)
	ferro.metallic = 0.75
	ferro.roughness = 0.5
	var elo := TorusMesh.new()
	elo.inner_radius = 0.85
	elo.outer_radius = 1.45
	elo.rings = 14
	elo.ring_segments = 8
	elo.material = ferro
	var forjado: Mesh = elo
	if ResourceLoader.exists("res://assets/world/reino41/elo.glb"):
		# Elo de ferro batido, com travessao e solda, ja enferrujado.
		var cena := (load("res://assets/world/reino41/elo.glb") as PackedScene).instantiate()
		forjado = (cena.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh.duplicate()
		cena.queue_free()
		var velho := Lib.fine(false, 0.5, 0.55, 3.0).duplicate() as ShaderMaterial
		velho.set_shader_parameter("old", 0.20)
		velho.set_shader_parameter("dust_", Color(0.16, 0.13, 0.12))
		forjado.surface_set_material(0, velho)
	for i in 4:
		var a := PI / 4 + i * PI / 2
		var pe := on(o.x + cos(a) * (MURO + 9), o.z + sin(a) * (MURO + 9))
		var alto := na_lamina(punho * 0.62) + Vector3(cos(a) * 5.0, 0, sin(a) * 2.0) if espada else o + Vector3(cos(a) * 3.0, punho * 0.78, sin(a) * 3.0)
		var n := 62
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = forjado
		mm.instance_count = n
		var m := MultiMeshInstance3D.new()
		m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		m.multimesh = mm
		m.custom_aabb = AABB(o + Vector3(-130, -60, -130), Vector3(260, 290, 260))
		add_child(m)
		correntes.append({no = m, a = alto, b = pe, n = n, solta = -1.0, longe = o + Vector3(cos(a), 0, sin(a)) * 24})
		pendura(correntes[-1], 0.0)


func pendura(c: Dictionary, cai: float) -> void:
	## Curva da corrente; "cai" em segundos desde que arrebentou la em cima.
	var mm: MultiMesh = (c.no as MultiMeshInstance3D).multimesh
	var forjada := not (mm.mesh is TorusMesh)
	var a: Vector3 = c.a
	var b: Vector3 = c.b
	var deita := 0.0
	if cai > 0:
		# Solta, a ponta chicoteia para longe da espada e a sobra fica em ziguezague no chao.
		var k := smoothstep(0.0, 2.3, cai)
		a = Vector3(lerpf(a.x, c.longe.x, k), a.y, lerpf(a.z, c.longe.z, k))
	var lado_ := ((b - a) * Vector3(1, 0, 1)).normalized().cross(Vector3.UP)
	var antes := a
	for i in int(c.n):
		var u := (i + 0.5) / float(c.n)
		var p := a.lerp(b, u) - Vector3.UP * sin(u * PI) * 16.0
		if cai > 0:
			var y0 := p.y - 14.0 * cai * cai * (1.1 - u)
			p += lado_ * sin(i * 0.47 + c.longe.x) * 5.0 * smoothstep(0.0, 2.3, cai) * sin(u * PI)
			var piso := h(p.x, p.z) + 0.55
			deita = 1.0 if y0 <= piso else 0.0
			p.y = maxf(y0, piso)
		var v := (p - antes).normalized() if p.distance_to(antes) > 0.01 else Vector3.DOWN
		antes = p
		var z := v.cross(Vector3.UP).normalized() if absf(v.y) < 0.99 else Vector3.RIGHT
		var y := z.cross(v).normalized()
		if deita > 0:
			# Encostado no chao, nenhum elo fica em pe: cada um tomba para um lado.
			var t := 0.42 if i % 2 == 0 else -0.52
			var y_ := y * cos(t) + z * sin(t)
			z = z * cos(t) - y * sin(t)
			y = y_
		elif i % 2:
			var q := y
			y = z
			z = -q
		mm.set_instance_transform(i, Transform3D(Basis(v, y, z) if forjada else Basis(v * 1.35, y, z), p))


func rompe(i: int) -> void:
	if i >= correntes.size() or correntes[i].solta >= 0:
		return
	correntes[i].solta = 0.0
	if espada:
		espada.racha += 0.12
	var a: Vector3 = correntes[i].a
	Fx.boom(a, Jurado.NEVOA, 9)
	Fx.sparks(a, Color(1, 0.6, 0.3), 40, 16, 0.25, 1.4)
	Sfx.far("r41_rompe", a, 12, 0.85)
	Sfx.far("boom", a, 6, 0.5)
	Fx.jolt(0.9)


func _process(d: float) -> void:
	super(d)
	for c in correntes:
		if c.solta >= 0 and c.solta < 5:
			c.solta += d
			pendura(c, c.solta)
