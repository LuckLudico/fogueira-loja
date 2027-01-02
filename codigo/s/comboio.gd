class_name Comboio
extends Node3D
## As duas carruagens do Carrasco, a jaula e a do sino: seguem presas por cordas, perdem rodas e vao parar na mao dele.

const PASTA := "res://assets/world/reino41/"
const ATRAS := 19.0             # do gigante ate o meio da primeira
const ENTRE := 16.5
var dono: Node3D                # quem puxa
var corpo: Corpo
var tam := 1.0
var carros: Array[Node3D] = []
var cordas: Array[Corda41] = []
var juntas: Array[Corda41] = []
var anda := [0.0, 0.0]          # quanto cada uma rodou
var modo := "puxa"              # da primeira: puxa, mao, cai, solta
var vel := Vector3.ZERO
var na_mao := 0.0
var sobra: Array[Node3D] = []   # rodas que ainda estao no lugar
var torta := [Vector2.ZERO, Vector2.ZERO]
var roda_mao: Node3D
var relogio := 0.0


static func tem() -> bool:
	return ResourceLoader.exists(PASTA + "carruagem_jaula.glb") and ResourceLoader.exists(PASTA + "carruagem_sino.glb")


static func novo(de: Node3D, c: Corpo) -> Comboio:
	var q := Comboio.new()
	q.dono = de
	q.corpo = c
	q.top_level = true
	q.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	return q


static func acha(n: Node, nome: String) -> Node3D:
	return n.find_child(nome, true, false) as Node3D


func _ready() -> void:
	for f: String in ["carruagem_jaula", "carruagem_sino"]:
		var k := (load(PASTA + f + ".glb") as PackedScene).instantiate() as Node3D
		add_child(k)
		carros.append(k)
		var b := AnimatableBody3D.new()
		b.sync_to_physics = false
		b.set_meta("mat", "madeira")
		var cs := CollisionShape3D.new()
		var s := BoxShape3D.new()
		s.size = Vector3(5.6, 5.4, 8.8)
		cs.shape = s
		cs.position.y = 4.0
		b.add_child(cs)
		k.add_child(b)
		for i in 4:
			var r := acha(k, "roda_%d" % (i + 1))
			if r:
				sobra.append(r)
	var d := frente()
	carros[0].global_position = dono.global_position - d * ATRAS
	carros[1].global_position = carros[0].global_position - d * ENTRE
	for i in 2:
		assenta(i, d)
	for i in 4:
		if corpo.tem_osso("corda_%d" % (i + 1)):
			cordas.append(Corda41.nova(self, corpo.prende("corda_%d" % (i + 1)), acha(carros[0], "gancho_%d" % (1 + i % 2)), 1.03))
	for i in 2:
		juntas.append(Corda41.nova(self, acha(carros[0], "engate_%d" % (i + 1)), acha(carros[1], "gancho_%d" % (i + 1)), 1.05, 0.07))
	for c in cordas + juntas:
		c.chao = chao


func chao(p: Vector3) -> float:
	return World.me.h(p.x, p.z) if World.me else 0.0


func frente() -> Vector3:
	var y: float = dono.yaw if "yaw" in dono else dono.rotation.y
	return Vector3(sin(y), 0, cos(y))


func assenta(i: int, d: Vector3, mistura := 1.0) -> void:
	## Rodas no chao, seguindo a ladeira; roda perdida deixa o canto baixo.
	var k := carros[i]
	var p := k.global_position
	var l := Vector3.UP.cross(d).normalized()
	var a := Vector3(p.x, 0, p.z)
	var f := chao(a + d * 3.4)
	var t := chao(a - d * 3.4)
	var e := chao(a + l * 3.4)
	var r := chao(a - l * 3.4)
	var z := (d * 6.8 + Vector3.UP * (f - t)).normalized()
	var x := (l * 6.8 + Vector3.UP * (e - r)).normalized()
	var b := Basis(x, z.cross(x).normalized(), z).orthonormalized()
	b = b * Basis(Vector3.BACK, torta[i].x) * Basis(Vector3.RIGHT, torta[i].y)
	var y := maxf((f + t) / 2, maxf((e + r) / 2, chao(a))) - absf(torta[i].x) * 2.0
	p.y = lerpf(p.y, y, mistura)
	k.global_transform = Transform3D(k.global_basis.orthonormalized().slerp(b, mistura), p)


func reboca(i: int, ate: Vector3, longe: float, d: float) -> void:
	var k := carros[i]
	var v := (ate - k.global_position) * Vector3(1, 0, 1)
	var l := v.length()
	if l < 0.1:
		return
	var n := v / l
	var passo := 0.0
	if l > longe:
		passo = (l - longe) * (1 - exp(-6 * d))
	elif l < longe * 0.62:
		passo = -(longe * 0.62 - l) * (1 - exp(-3 * d))
	k.global_position += n * passo
	var z := k.global_basis.z * Vector3(1, 0, 1)
	assenta(i, z.normalized().slerp(n, clampf(absf(passo) * 0.16, 0, 1)).normalized() if z.length() > 0.1 and z.normalized().dot(n) > -0.98 else n, 1 - exp(-7 * d))
	anda[i] += passo
	for j in 4:
		var r := acha(k, "roda_%d" % (j + 1))
		if r:
			r.rotation.x = anda[i] / 2.3
	if absf(passo) > 0.02 and fmod(relogio, 0.35) < d and World.me:
		var p := k.global_position - k.global_basis.z * 3.4
		Vfx.puff(Vector3(p.x, chao(p) + 0.3, p.z), Vector3.UP * 0.8, 0.5, 2.6, 1.2, Vfx.MAT[World.me.biome.soil].dust)


func _process(d: float) -> void:
	if not is_instance_valid(dono) or not is_inside_tree():
		return
	relogio += d
	match modo:
		"puxa":
			if presas() > 0:
				reboca(0, dono.global_position, ATRAS, d)
		"mao":
			na_mao = minf(na_mao + d * 1.6, 1)
			var m := corpo.osso("mao.E")
			var fora := ((m - dono.global_position) * Vector3(1, 0, 1)).normalized()
			var alvo := m + fora * 9.0 + Vector3.DOWN * 16.6
			alvo.y = maxf(alvo.y, chao(alvo) + 0.6)
			var antes := carros[0].global_position
			var p := antes.lerp(alvo, 1 - exp(-(3.0 + 9.0 * na_mao) * d))
			vel = vel.lerp((p - antes) / maxf(d, 0.001), 0.3)
			var z := (m - p).normalized()
			var x := Vector3.UP.cross(z).normalized()
			carros[0].global_transform = Transform3D(carros[0].global_basis.orthonormalized().slerp(Basis(x, z.cross(x), z), 1 - exp(-6 * d)), p)
		"cai":
			vel.y -= 26 * d
			var p := carros[0].global_position + vel * d
			vel.x *= exp(-1.2 * d)
			vel.z *= exp(-1.2 * d)
			carros[0].global_position = p
			if p.y <= chao(p) + 0.2:
				modo = "puxa"
				p.y = chao(p)
				carros[0].global_position = p
				var z := carros[0].global_basis.z * Vector3(1, 0, 1)
				assenta(0, z.normalized() if z.length() > 0.1 else frente())
				Vfx.burst("madeira", p + Vector3.UP * 2, 3, 22, 12)
				Vfx.burst(World.me.biome.soil, p, 3, 20, 12)
				Fx.jolt(0.8, p)
				Sfx.at("boom", p, 4, 0.8)
				for c in cordas:
					if is_instance_valid(c) and not c.cortada:
						c.arruma()
	if not juntas.is_empty() and is_instance_valid(juntas[0]) and not juntas[0].cortada:
		reboca(1, carros[0].global_position, ENTRE, d)
	var s := acha(carros[1], "sino")
	if s:
		s.rotation.z = sin(relogio * 2.1) * 0.10


func presas() -> int:
	var n := 0
	for c in cordas:
		if is_instance_valid(c) and not c.cortada:
			n += 1
	return n


func corta(i: int) -> void:
	if i < cordas.size() and is_instance_valid(cordas[i]):
		cordas[i].corta(11)


func ponto(i: int) -> Vector3:
	## Onde bater para cortar: perto da carruagem, ao alcance de quem esta no chao.
	if i < cordas.size() and is_instance_valid(cordas[i]) and cordas[i]._p.size() > 12:
		return cordas[i]._p[12]
	return carros[0].global_position + Vector3.UP * 2


func pega() -> void:
	if modo == "mao":
		return
	modo = "mao"
	na_mao = 0
	vel = Vector3.ZERO
	# A do sino fica para tras: o engate nao aguenta o tranco.
	for c in juntas:
		if is_instance_valid(c):
			c.corta()
	Sfx.at("r41_rompe", carros[0].global_position, 6, 1.15)


func larga() -> void:
	if modo != "mao":
		return
	modo = "cai"
	vel = vel.limit_length(9)


func meio() -> Vector3:
	return carros[0].global_position + carros[0].global_basis.y * 3.0


func arranca_roda() -> bool:
	## Solta uma roda da carruagem e poe na mao dele.
	if sobra.is_empty():
		return false
	var r: Node3D = sobra.pop_back()
	var i := 0 if carros[0].is_ancestor_of(r) else 1
	var x := signf(carros[i].to_local(r.global_position).x)
	var z := signf(carros[i].to_local(r.global_position).z)
	torta[i] = (torta[i] + Vector2(-0.09 * x, 0.05 * z)).clampf(-0.2, 0.2)
	roda_mao = Node3D.new()
	roda_mao.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(roda_mao)
	var q := r.duplicate() as Node3D
	roda_mao.add_child(q)
	q.transform = Transform3D.IDENTITY
	r.visible = false
	Vfx.burst("madeira", r.global_position, 1.6, 14, 8)
	Sfx.at("crack", r.global_position, 4, 0.9)
	return true


func leva_roda(t: Transform3D) -> void:
	if is_instance_valid(roda_mao):
		roda_mao.global_transform = t


func fica(pai: Node) -> void:
	## O dono morreu: as carruagens ficam no mundo.
	modo = "solta" if modo == "puxa" else modo
	larga()
	for c in cordas:
		if is_instance_valid(c):
			c.corta()
	if is_instance_valid(roda_mao):
		roda_mao.queue_free()
	set_process(false)
	for c in carros:
		c.reparent(pai)
