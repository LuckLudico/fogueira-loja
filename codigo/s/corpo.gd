class_name Corpo
extends Rig
## Corpo com esqueleto e animacoes prontas (assets/alien/<id>.glb + bichos.json).
## Enquanto o modelo nao chega, monta um boneco provisorio do mesmo tamanho, que arma e desce o golpe no tempo certo.

## Medidas e tempos de reserva. O que vier no bichos.json passa por cima.
## alto e fundo em metros; "anim": [duracao, inicio do golpe, fim do golpe, osso, raio]
const MEDIDA := {
	vazio = {alto = 2.1, tipo = "homem", arma = 1.3, escudo = true, cor = Color(0.36, 0.38, 0.42), anim = {golpe_corte = [1.1, 0.42, 0.62, "arma", 1.3], golpe_estocada = [1.2, 0.5, 0.7, "arma", 1.1], golpe_trombada = [1.3, 0.45, 0.95, "peito", 1.4]}},
	padre = {alto = 2.6, tipo = "homem", arma = 1.6, cor = Color(0.10, 0.09, 0.11), anim = {golpe_gira = [1.9, 0.6, 1.5, "arma", 1.5], golpe_fumaca = [2.4, 1.0, 1.3, "arma", 2.0]}},
	gargula = {alto = 2.0, tipo = "homem", asa = 2.6, cor = Color(0.42, 0.43, 0.44), anim = {golpe_mergulho = [1.6, 0.5, 1.3, "peito", 1.5], golpe_garra = [0.9, 0.35, 0.55, "mao.D", 1.2], pedra = [2.0, 0.0, 0.0, "", 0.0], acorda = [1.2, 0.0, 0.0, "", 0.0], voa = [1.0, 0.0, 0.0, "", 0.0]}},
	mimico = {alto = 1.3, tipo = "bau", cor = Color(0.40, 0.27, 0.16), anim = {golpe_morde = [0.9, 0.32, 0.5, "boca", 1.5], golpe_salto = [1.2, 0.4, 0.8, "boca", 1.5], dorme = [3.0, 0.0, 0.0, "", 0.0], acorda = [0.9, 0.0, 0.0, "", 0.0]}},
	ginete = {alto = 2.9, tipo = "cavalo", arma = 3.0, cor = Color(0.16, 0.15, 0.18), anim = {golpe_investida = [2.0, 0.55, 1.7, "arma", 1.5], golpe_lanca = [1.1, 0.45, 0.65, "arma", 1.3], empina = [1.8, 0.0, 0.0, "", 0.0]}},
	ogro = {alto = 4.4, tipo = "homem", arma = 3.0, escudo = true, cor = Color(0.40, 0.44, 0.34), anim = {golpe_pilar = [2.0, 0.95, 1.15, "arma", 2.6], golpe_varre = [1.7, 0.7, 1.1, "arma", 2.2], golpe_porta = [1.4, 0.55, 0.85, "peito", 2.4]}},
	espadachim = {alto = 3.2, tipo = "homem", arma = 1.5, costas = 6, cor = Color(0.33, 0.31, 0.30), anim = {golpe_garra = [1.1, 0.4, 0.62, "mao.E", 1.7], golpe_soco = [1.3, 0.55, 0.75, "mao.D", 1.5], golpe_arranca = [0.8, 0.0, 0.0, "", 0.0], golpe_arremessa = [0.9, 0.4, 0.42, "mao.D", 0.0], golpe_chuva = [2.6, 1.0, 1.1, "mao.D", 3.0]}},
	carrasco = {alto = 24.0, tipo = "homem", arma = 9.0, cor = Color(0.30, 0.27, 0.26), anim = {golpe_pisa = [2.4, 1.15, 1.3, "pe.D", 6.0], golpe_corrente = [3.0, 1.2, 1.9, "mao.E", 5.0], golpe_carruagem = [4.0, 1.9, 2.3, "mao.D", 8.0], golpe_roda = [2.6, 1.2, 1.25, "mao.D", 0.0], ajoelha = [2.0, 0.0, 0.0, "", 0.0], ajoelhado = [3.0, 0.0, 0.0, "", 0.0], levanta = [2.2, 0.0, 0.0, "", 0.0]}},
	alvorn = {alto = 14.0, tipo = "dragao", cor = Color(0.86, 0.87, 0.90), anim = {}},
}
const LACO := ["parado", "andar", "anda", "correr", "voa", "plana", "rasante", "cai", "caido", "enrolado", "ajoelhado", "pedra", "dorme"]

var ficha := {}
var medida := {}
var toca: AnimationPlayer
var lingua := -2                  # osso da lingua do mimico; -1 quando nao ha
var guarda := 1.0
var esq: Skeleton3D
var nome := ""                     # animacao de agora
var t := 0.0                       # segundos dela
var ritmo := 1.0
var nos := {}                      # boneco provisorio: nome -> no
var olhos: Olhos
var capa: StandardMaterial3D       # clarao de dano por cima de tudo
var sumiu := 0.0
var vez := {}                      # apelido -> animacao do modelo sorteada desta vez
var fila: Array = []               # animacoes que vem depois da atual (golpe feito de pedacos)
var pontas := {}                   # osso -> ponta da arma, no espaco do osso
var rocha := false                 # gargula de pedra
var desperta := false              # ainda de pedra, mas os olhos ja abriram


static func tem(quem: String) -> bool:
	return ResourceLoader.exists(caminho(quem))


static func caminho(quem: String) -> String:
	return "res://assets/alien/%s.glb" % quem


static func chama(lista: Array) -> void:
	## Comeca a carregar os modelos sem travar o jogo.
	for q: String in lista:
		if tem(q) and not ResourceLoader.has_cached(caminho(q)):
			ResourceLoader.load_threaded_request(caminho(q))


static func novo(quem: String) -> Corpo:
	var c := Corpo.new()
	c.id = quem
	c.name = "Corpo"
	c.ficha = Olhos.ficha(quem)
	c.medida = MEDIDA.get(quem, {alto = 2.0, tipo = "homem", cor = Color(0.4, 0.4, 0.4), anim = {}})
	c.worn = true
	return c


func _ready() -> void:
	tall = medida.alto
	add_child(body)
	body.add_child(head)
	head.position = Vector3(0, tall * 0.9, 0)
	capa = StandardMaterial3D.new()
	capa.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	capa.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	capa.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	capa.albedo_color = Color(1, 1, 1, 0)
	if tem(id):
		de_verdade()
	else:
		boneco()
	play("parado", 0.0)


func de_verdade() -> void:
	var p := caminho(id)
	var cena: PackedScene = ResourceLoader.load_threaded_get(p) if ResourceLoader.load_threaded_get_status(p) in [ResourceLoader.THREAD_LOAD_IN_PROGRESS, ResourceLoader.THREAD_LOAD_LOADED] else load(p)
	var n := cena.instantiate()
	body.add_child(n)
	if n is Node3D:
		(n as Node3D).scale *= float(ficha.get("escala", 1.0))
	for q: Node in n.find_children("*", "Skeleton3D", true, false):
		esq = q
		break
	for q: Node in n.find_children("*", "AnimationPlayer", true, false):
		toca = q
		break
	for q: Node in n.find_children("*", "MeshInstance3D", true, false):
		meshes.append(q)
	if toca:
		toca.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		for a: String in toca.get_animation_list():
			var curta := a.get_slice("|", a.get_slice_count("|") - 1)
			toca.get_animation(a).loop_mode = Animation.LOOP_LINEAR if laco(curta) else Animation.LOOP_NONE
	if esq:
		olhos = Olhos.liga(esq, id)
		for o: String in ficha.get("pontas", {}):
			var i := esq.find_bone(o)
			var q: Array = ficha.pontas[o]
			if i >= 0:
				pontas[o] = esq.get_bone_global_rest(i).affine_inverse() * Vector3(q[0], q[1], q[2])


func laco(a: String) -> bool:
	return dado(a).get("laco", a in LACO)


func certo(a: String, sorteia := false) -> String:
	## O codigo fala "golpe_corte"; o modelo pode ter "corte" e "corte2". Sorteia uma a cada golpe.
	var q: Variant = ficha.get("apelidos", {}).get(a)
	if q is String:
		return q
	if q is Array and q.size() > 0:
		if sorteia or a not in vez:
			vez[a] = q.pick_random()
		return vez[a]
	return a


func dado(a: String) -> Dictionary:
	var j: Variant = ficha.get("junta", {}).get(a)
	if j is Dictionary:
		return j
	return ficha.get("anim", {}).get(certo(a), {})


func peca(quem: String) -> MeshInstance3D:
	## Malha solta do modelo, pelo nome (costas_1, espada...).
	for m in meshes:
		if m.name == quem:
			return m
	return nos.get(quem)


# ------------------------------------------------------------------ Animacao
func real(a: String) -> String:
	if not toca:
		return ""
	a = certo(a)
	if toca.has_animation(a):
		return a
	for q: String in toca.get_animation_list():
		if q.ends_with("|" + a) or q.ends_with("/" + a):
			return q
	return ""


func play(a: String, mix := 0.18, vel := 1.0, de := 0.0, forca := false) -> void:
	ritmo = vel
	if nome == a and not forca:
		return
	nome = a
	t = de
	fila.clear()
	var j: Variant = ficha.get("junta", {}).get(a)
	if j is Dictionary:
		fila = (j.seq as Array).duplicate()
		a = fila.pop_front()
	else:
		a = certo(a, de <= 0.0)
	var r := real(a)
	if r:
		toca.play(r, mix)
		toca.seek(de, true)


func dur(a := "") -> float:
	a = a if a else nome
	var f := dado(a)
	if "dur" in f:
		return f.dur
	if a in medida.anim:
		return medida.anim[a][0]
	var r := real(a)
	return toca.get_animation(r).length if r else {parado = 3.0, andar = 1.0, correr = 0.7, ferido = 0.5, morrer = 1.6}.get(a, 1.5)


func golpe(a: String) -> Dictionary:
	## {de, ate, osso, raio} do golpe desta animacao.
	var f := dado(a)
	if "golpe" in f:
		return {de = float(f.golpe[0]), ate = float(f.golpe[1]), osso = f.get("osso", ""), raio = float(f.get("raio", 1.5))}
	var m: Array = medida.anim.get(a, [1.2, 0.4, 0.7, "", 1.5])
	return {de = m[1], ate = m[2], osso = m[3], raio = m[4]}


func osso(quem: String) -> Vector3:
	## Ponto de um osso, no mundo.
	if esq:
		var i := esq.find_bone(ficha.get("ossos", {}).get(quem, quem))
		if i >= 0:
			return esq.global_transform * esq.get_bone_global_pose(i).origin
	if quem in nos:
		var n: Node3D = nos[quem]
		return n.global_transform * (n.get_meta("ponta", Vector3.ZERO) as Vector3)
	return body.global_transform * Vector3(0, tall * 0.55, tall * 0.25)


func ponta(quem: String) -> Vector3:
	## Ponta da arma deste osso; sem arma, o proprio osso.
	if esq:
		var n: Variant = ficha.get("ossos", {}).get(quem, quem)
		if n is String and n in pontas:
			return esq.global_transform * (esq.get_bone_global_pose(esq.find_bone(n)) * (pontas[n] as Vector3))
	return osso(quem)


func tem_ponta(quem: String) -> bool:
	var n: Variant = ficha.get("ossos", {}).get(quem, quem)
	return n is String and n in pontas


func prende(quem: String) -> Node3D:
	## No que acompanha um osso (para prender cordas e armas).
	var at := BoneAttachment3D.new()
	at.bone_name = ficha.get("ossos", {}).get(quem, quem)
	esq.add_child(at)
	return at


func petrifica(sim: bool) -> void:
	## Troca a pele por pedra, sem perder o relevo do modelo.
	if rocha == sim:
		return
	rocha = sim
	for m in meshes:
		if not is_instance_valid(m) or not m.mesh:
			continue
		for i in m.mesh.get_surface_count():
			if not sim:
				m.set_surface_override_material(i, null)
				continue
			var de := m.mesh.surface_get_material(i) as BaseMaterial3D
			if not de:
				continue
			var p := de.duplicate() as BaseMaterial3D
			p.albedo_color = Color(0.62, 0.63, 0.64)
			p.albedo_texture = pedra_(de.albedo_texture)
			p.metallic = 0.0
			p.metallic_texture = null
			p.roughness = 1.0
			p.emission_enabled = false
			m.set_surface_override_material(i, p)


func abre_olhos() -> void:
	## A pedra ainda segura o corpo; so os olhos voltam a ser de carne.
	desperta = true
	for m in meshes:
		for i in m.mesh.get_surface_count() if is_instance_valid(m) and m.mesh else 0:
			var q := m.mesh.surface_get_material(i)
			if q and (q.resource_name.begins_with("olho") or q.resource_name.begins_with("palp")):
				m.set_surface_override_material(i, null)
	if olhos:
		olhos.acorda()


static var pedras := {}


static func pedra_(de: Texture2D) -> Texture2D:
	## A mesma pintura, quase sem cor e mais clara. Guardada: so e feita uma vez.
	if not de:
		return null
	if de not in pedras:
		var im := de.get_image()
		if im.is_compressed():
			im.decompress()
		im.clear_mipmaps()
		im.resize(mini(im.get_width(), 1024), mini(im.get_height(), 1024), Image.INTERPOLATE_BILINEAR)
		im.adjust_bcs(1.35, 0.75, 0.08)
		im.generate_mipmaps()
		pedras[de] = ImageTexture.create_from_image(im)
	return pedras[de]


func tem_osso(quem: String) -> bool:
	return esq != null and esq.find_bone(ficha.get("ossos", {}).get(quem, quem)) >= 0 or quem in nos


func fim(a: String) -> Vector3:
	## Quanto a animacao desloca o corpo ate o ultimo quadro.
	var f: Variant = dado(a).get("fim")
	if f is Array and f.size() == 3:
		return Vector3(f[0], f[1], f[2])
	return {decola = Vector3(0, 14, 0), desce = Vector3(0, 20, 18)}.get(a, Vector3.ZERO)


func rumo(quem: String) -> Basis:
	if esq:
		var i := esq.find_bone(ficha.get("ossos", {}).get(quem, quem))
		if i >= 0:
			return (esq.global_transform.basis * esq.get_bone_global_pose(i).basis).orthonormalized()
	return (nos[quem] as Node3D).global_basis.orthonormalized() if quem in nos else global_basis.orthonormalized()


func animate(d: float, vel: Vector3, _floor_y := true) -> void:
	time += d
	going = lerpf(going, 1.0 if Vector2(vel.x, vel.z).length() > 0.6 else 0.0, 1 - exp(-9 * d))
	t += d * ritmo
	if fila and toca and toca.current_animation_position >= toca.current_animation_length - 0.02:
		var r := real(fila.pop_front())
		if r:
			toca.play(r, 0.08)
	if toca and toca.is_playing():
		toca.advance(d * ritmo)
	if esq:
		if lingua < -1:
			lingua = esq.find_bone("lingua1") if esq.find_bone("tampa") >= 0 else -1
		if lingua >= 0:
			# De tampa fechada a lingua do mimico nao cabe dentro: fica recolhida ate ele acordar.
			guarda = move_toward(guarda, 0.03 if nome == "dorme" else 1.0, d * 5.0) if t > 0.05 or nome != "dorme" else 0.03
			esq.set_bone_pose_scale(lingua, Vector3.ONE * guarda)
		var i := esq.find_bone("cabeca")
		if i >= 0:
			head.global_position = esq.global_transform * esq.get_bone_global_pose(i).origin
	elif nos:
		pose()
	if olhos and curl > 0 or rocha and olhos and not desperta:
		olhos.fechado = true


func show_flash(v: float) -> void:
	capa.albedo_color.a = v * 0.24 * soft
	for m in meshes:
		if is_instance_valid(m):
			m.material_overlay = capa if v > 0.01 else null


func melt(v: float) -> void:
	sumiu = v
	for m in meshes:
		if is_instance_valid(m):
			m.transparency = v


func plant() -> void:
	pass


func fit() -> void:
	pass


# ------------------------------------------------------------------ Boneco provisorio
func bloco(pai: Node3D, tam: Vector3, em: Vector3, mat: Material, redondo := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	if redondo:
		var c := CapsuleMesh.new()
		c.radius = minf(tam.x, tam.z) / 2
		c.height = maxf(tam.y, c.radius * 2)
		c.radial_segments = 14
		c.rings = 5
		m.mesh = c
	else:
		var b := BoxMesh.new()
		b.size = tam
		m.mesh = b
	m.material_override = mat
	m.position = em
	pai.add_child(m)
	meshes.append(m)
	return m


func eixo(quem: String, pai: Node3D, em: Vector3, ponta := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.position = em
	n.set_meta("ponta", ponta)
	pai.add_child(n)
	nos[quem] = n
	return n


func tinta(c: Color, metal := 0.6, brilho := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metal
	m.roughness = 0.55
	if brilho > 0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = brilho
	return m


func boneco() -> void:
	var h := tall
	var c: Color = medida.cor
	var pele := tinta(c)
	var aco := tinta(Color(0.55, 0.56, 0.58), 0.8)
	var luz := tinta(Color(1.0, 0.22, 0.12), 0.0, 3.0)
	match medida.tipo:
		"bau":
			var b := eixo("peito", body, Vector3(0, h * 0.28, 0))
			bloco(b, Vector3(h * 1.1, h * 0.5, h * 0.75), Vector3.ZERO, pele)
			var k := eixo("boca", body, Vector3(0, h * 0.55, -h * 0.36), Vector3(0, 0, h * 0.8))
			bloco(k, Vector3(h * 1.14, h * 0.32, h * 0.78), Vector3(0, h * 0.14, h * 0.38), aco)
			nos["cabeca"] = k
			head.position = Vector3(0, h * 0.6, h * 0.3)
			for x: float in [-1.0, 1.0]:
				bloco(k, Vector3.ONE * h * 0.12, Vector3(x * h * 0.25, h * 0.12, h * 0.78), luz, true)
			return
		"cavalo":
			var b := eixo("peito", body, Vector3(0, h * 0.42, 0))
			bloco(b, Vector3(h * 0.24, h * 0.27, h * 0.78), Vector3.ZERO, pele)
			bloco(b, Vector3(h * 0.13, h * 0.38, h * 0.16), Vector3(0, h * 0.2, h * 0.44), pele)
			bloco(b, Vector3(h * 0.12, h * 0.14, h * 0.32), Vector3(0, h * 0.37, h * 0.56), pele)
			for i in 4:
				var p := eixo("perna%d" % i, body, Vector3((1 if i % 2 else -1) * h * 0.09, h * 0.36, (1 if i < 2 else -1) * h * 0.3))
				bloco(p, Vector3(h * 0.07, h * 0.38, h * 0.08), Vector3(0, -h * 0.17, 0), pele)
			bloco(b, Vector3(h * 0.2, h * 0.34, h * 0.14), Vector3(0, h * 0.34, -h * 0.05), aco)
			var a := eixo("arma", b, Vector3(h * 0.14, h * 0.32, 0), Vector3(0, 0, medida.arma))
			bloco(a, Vector3(0.07, 0.07, medida.arma), Vector3(0, 0, medida.arma * 0.5), aco)
			bloco(b, Vector3.ONE * h * 0.07, Vector3(0, h * 0.54, -h * 0.05), luz, true)
			nos["cabeca"] = b
			head.position = Vector3(0, h * 0.85, 0.2)
			return
		"dragao":
			var b := eixo("peito", body, Vector3(0, h * 0.42, 0))
			bloco(b, Vector3(6.5, 5.5, 14), Vector3.ZERO, pele)
			var pc := eixo("pescoco", b, Vector3(0, 2.0, 6.5))
			bloco(pc, Vector3(2.6, 2.8, 9), Vector3(0, 2.2, 3.6), pele).rotation.x = -0.55
			var k := eixo("cabeca", pc, Vector3(0, 4.8, 8.0))
			bloco(k, Vector3(2.8, 2.4, 5.0), Vector3(0, 0, 1.6), pele)
			for x: float in [-1.0, 1.0]:
				bloco(k, Vector3.ONE * 0.6, Vector3(x * 1.2, 0.8, 2.2), luz, true)
			eixo("mandibula", k, Vector3(0, -0.9, 0.4), Vector3(0, 0, 4.2))
			bloco(nos["mandibula"], Vector3(2.2, 0.7, 4.2), Vector3(0, 0, 1.9), aco)
			for i in 4:
				var p := eixo(["mao.E", "mao.D", "pe.E", "pe.D"][i], body, Vector3((1 if i % 2 == 0 else -1) * 3.4, h * 0.36, (1 if i < 2 else -1) * 5.0), Vector3(0, -h * 0.34, 1.0))
				bloco(p, Vector3(1.8, h * 0.36, 2.2), Vector3(0, -h * 0.17, 0), pele)
			for x: float in [-1.0, 1.0]:
				var w := eixo("asa.E" if x > 0 else "asa.D", b, Vector3(x * 2.6, 2.6, 2.0))
				bloco(w, Vector3(18, 0.25, 9), Vector3(x * 9, 0, -2), pele)
			var at := b
			for i in 9:
				at = eixo("cauda%d" % (i + 1), at, Vector3(0, 0.0, -7.0 if i == 0 else -3.0))
				bloco(at, Vector3(3.0 - i * 0.28, 2.6 - i * 0.25, 3.2), Vector3(0, 0, -1.5), pele)
			head.position = Vector3(0, 13, 14)
			return
	var q := eixo("quadril", body, Vector3(0, h * 0.48, 0))
	for x: float in [-1.0, 1.0]:
		var lado := "E" if x > 0 else "D"
		var p := eixo("pe." + lado, body, Vector3(x * h * 0.075, h * 0.48, 0), Vector3(0, -h * 0.47, h * 0.04))
		bloco(p, Vector3(h * 0.11, h * 0.48, h * 0.12), Vector3(0, -h * 0.24, 0), pele)
	var b := eixo("peito", q, Vector3.ZERO, Vector3(0, h * 0.2, h * 0.1))
	bloco(b, Vector3(h * 0.27, h * 0.36, h * 0.16), Vector3(0, h * 0.18, 0), pele)
	var k := eixo("cabeca", b, Vector3(0, h * 0.40, 0), Vector3(0, h * 0.05, 0))
	bloco(k, Vector3(h * 0.12, h * 0.15, h * 0.13), Vector3(0, h * 0.04, 0), aco)
	bloco(k, Vector3(h * 0.09, h * 0.015, h * 0.02), Vector3(0, h * 0.055, h * 0.066), luz)
	for x: float in [-1.0, 1.0]:
		var lado := "E" if x > 0 else "D"
		var a := eixo("mao." + lado, b, Vector3(x * h * 0.175, h * 0.33, 0), Vector3(0, -h * 0.38, 0))
		bloco(a, Vector3(h * 0.08, h * 0.40, h * 0.09), Vector3(0, -h * 0.19, 0), pele)
		if x < 0 and medida.get("arma", 0.0) > 0:
			var l := eixo("arma", a, Vector3(0, -h * 0.38, 0), Vector3(0, 0, medida.arma * 0.8))
			bloco(l, Vector3(h * 0.025, h * 0.05, medida.arma), Vector3(0, 0, medida.arma * 0.45), aco)
		if x > 0 and medida.get("escudo", false):
			bloco(a, Vector3(h * 0.30, h * 0.42, h * 0.03), Vector3(0, -h * 0.2, h * 0.1), aco)
		if medida.get("asa", 0.0) > 0:
			var w := eixo("asa." + lado, b, Vector3(x * h * 0.08, h * 0.3, -h * 0.08))
			bloco(w, Vector3(medida.asa, 0.06, 1.0), Vector3(x * medida.asa * 0.5, 0, 0), pele)
	for i in medida.get("costas", 0):
		var l := bloco(b, Vector3(0.1, 0.03, 1.7), Vector3((i - 2.5) * 0.14, h * 0.32, -h * 0.09), aco)
		l.rotation = Vector3(1.9, (i - 2.5) * 0.16, 0)
		nos["costas_%d" % (i + 1)] = l


func arma_(a: String) -> float:
	## -1 armado, +1 desferido, 0 parado.
	var g := golpe(a)
	if t < g.de:
		return -smoothstep(0, g.de * 0.8, t)
	if t < g.ate:
		return lerpf(-1.0, 1.0, smoothstep(g.de, g.ate, t))
	return 1.0 - smoothstep(g.ate, maxf(dur(a), g.ate + 0.1), t)


func pose() -> void:
	var passo := sin(t * TAU / maxf(dur("correr" if nome == "correr" else "andar"), 0.2))
	var anda := 1.0 if nome in ["andar", "correr", "anda"] else 0.0
	var k := arma_(nome) if nome.begins_with("golpe_") or nome in ["mordida", "pata_e", "pata_d", "rabada", "empurra"] else 0.0
	match medida.tipo:
		"bau":
			(nos["boca"] as Node3D).rotation.x = -0.9 * maxf(-k, 0.0) - (0.06 + 0.05 * sin(time * 1.6) if nome == "dorme" else 0.35 * anda * absf(passo))
			body.position.y = absf(passo) * 0.25 * anda
		"cavalo":
			for i in 4:
				(nos["perna%d" % i] as Node3D).rotation.x = passo * 0.8 * anda * (1 if i in [0, 3] else -1)
			(nos["arma"] as Node3D).rotation.x = 0.5 * k
			body.rotation.x = -0.6 * sin(clampf(t / dur("empina"), 0, 1) * PI) if nome == "empina" else 0.0
		"dragao":
			var voa := nome in ["voa", "plana", "rasante", "decola", "cai"]
			for s: String in ["E", "D"]:
				var x := 1.0 if s == "E" else -1.0
				(nos["asa." + s] as Node3D).rotation.z = x * (0.15 + sin(time * 4.2) * (0.5 if nome in ["voa", "decola"] else 0.06)) if voa or nome in ["ruge", "empurra"] else x * 1.15
			(nos["mandibula"] as Node3D).rotation.x = 0.7 if nome in ["sopro", "giro", "ruge", "rasante"] else maxf(-k, 0) * 0.7
			(nos["pescoco"] as Node3D).rotation = Vector3(0.9 if nome in ["rende", "caido", "morre"] else k * 0.5 if nome == "mordida" else sin(time * 0.8) * 0.04, 0, 0)
			(nos["mao.E"] as Node3D).rotation.x = -1.0 * k if nome == "pata_e" else 0.3 * passo * anda
			(nos["mao.D"] as Node3D).rotation.x = -1.0 * k if nome == "pata_d" else -0.3 * passo * anda
			for i in 9:
				(nos["cauda%d" % (i + 1)] as Node3D).rotation.y = (0.20 * k if nome == "rabada" else 0.05 * sin(time * 0.9 - i * 0.5))
			body.position = Vector3(0, -4.0 * smoothstep(0, 1.5, t) if nome in ["rende", "caido", "morre"] else 0.0, 0)
			match nome:
				"decola": body.position.y = 14.0 * smoothstep(0.5, 2.6, t)
				"pousa": body.position.y = 14.0 * (1 - smoothstep(0.0, 1.4, t))
				"desce": body.position = Vector3(0, 20, 18) * smoothstep(0.6, 3.6, t)
		_:
			for s: String in ["E", "D"]:
				var x := 1.0 if s == "E" else -1.0
				(nos["pe." + s] as Node3D).rotation.x = passo * (0.9 if nome == "correr" else 0.5) * anda * x
				(nos["mao." + s] as Node3D).rotation.x = -passo * 0.5 * anda * x + sin(time * 1.7) * 0.04
				if "asa." + s in nos:
					(nos["asa." + s] as Node3D).rotation.z = x * (1.2 if nome in ["pedra", "parado"] else sin(time * 9) * 0.7)
			if k != 0.0:
				var mao: String = "mao.E" if golpe(nome).osso == "mao.E" else "mao.D"
				(nos[mao] as Node3D).rotation.x = -2.6 * maxf(-k, 0) - 0.9 * maxf(k, 0)
			(nos["quadril"] as Node3D).rotation = Vector3(0.25 * k, 0.5 * k, 0)
			if "arma" in nos:
				(nos["arma"] as Node3D).rotation.x = 0.0
			if nome in ["ajoelha", "ajoelhado"]:
				body.position.y = -tall * 0.25 * (smoothstep(0, 1, t) if nome == "ajoelha" else 1.0)
				(nos["quadril"] as Node3D).rotation.x = 0.7
			else:
				body.position.y = 0.0
	if nome == "morrer":
		body.rotation.x = -PI / 2 * smoothstep(0, 0.8, t / dur())
	elif medida.tipo != "cavalo":
		body.rotation.x = -0.25 * sin(clampf(t / dur(), 0, 1) * PI) if nome == "ferido" else 0.0
