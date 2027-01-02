class_name Jurado
extends Foe
## Os soldados do Reino do Juramento. Cada golpe segue a animacao: a janela, o osso e o raio vem do bichos.json.

const NEVOA := Color(1.0, 0.20, 0.12)
## golpe -> [de, ate (distancia), dano, avanco (m/s), empurrao]
const GOLPES := {
	vazio = {golpe_corte = [0.0, 3.4, 1.0, 3.5, 7.0], golpe_estocada = [2.4, 6.0, 1.25, 9.0, 8.0], golpe_trombada = [4.0, 9.5, 0.8, 12.5, 15.0]},
	padre = {golpe_gira = [0.0, 4.6, 1.0, 2.5, 10.0], golpe_fumaca = [0.0, 30.0, 0.0, 0.0, 0.0]},
	gargula = {golpe_garra = [0.0, 3.6, 0.8, 6.0, 6.0], golpe_mergulho = [3.0, 26.0, 1.3, 0.0, 14.0]},
	mimico = {golpe_morde = [0.0, 3.0, 1.0, 5.0, 7.0], golpe_lingua = [2.4, 6.5, 0.6, 1.0, -15.0], golpe_salto = [3.0, 9.0, 1.3, 9.0, 10.0]},
	ginete = {golpe_lanca = [0.0, 5.5, 0.9, 3.0, 8.0], golpe_coice = [0.0, 4.2, 1.0, 0.0, 16.0], golpe_investida = [9.0, 36.0, 1.5, 17.0, 17.0]},
	ogro = {golpe_varre = [0.0, 7.5, 0.9, 2.0, 16.0], golpe_pilar = [3.0, 8.5, 1.35, 1.5, 12.0], golpe_crava = [0.0, 4.0, 1.0, 0.0, 14.0], golpe_porta = [5.0, 13.0, 0.8, 11.0, 18.0]},
	espadachim = {golpe_garra = [0.0, 4.4, 0.9, 5.0, 8.0], golpe_soco = [0.0, 4.0, 1.1, 3.0, 15.0], golpe_arranca = [1.5, 5.5, 1.3, 4.5, 9.0], golpe_arremessa = [6.0, 38.0, 1.0, 0.0, 8.0], golpe_chuva = [0.0, 60.0, 1.2, 0.0, 12.0]},
}
var corpo: Corpo
var quanto := 1.0              # elite e maior
var posto := false
var laminas := 0               # espadachim: espadas que ainda tem nas costas
var chovida := false           # ja chamou as espadas de volta
var pedra := false             # gargula virou pedra no ar
var dormindo := false
const RACHA := 1.3              # segundos em que a estatua racha antes de se mexer
var rachando := 0.0
var racha: ShaderMaterial
var chama: FogoAzul            # Cavaleiro sem Cabeca: o fogo no lugar da cabeca
var veu: Veu
var casco_ := 0
var ferida := 0.0
var lenta := 0.0
var levou := []                # quem este golpe ja pegou
var ponto_ := Vector3.ZERO     # osso do golpe no quadro anterior
var chao_ := Vector3.ZERO
var curou := false
var escudo := 0.0              # quanto o escudo ainda aguenta
var base_ := Vector3.ZERO      # mao que segura a arma, no quadro anterior
var nasce_ := 0.9              # quanto dura levantar do chao
var zonzo := 0.55              # quanto dura o tonto de agora
var bloqueou := 0.0
var espada: Node3D             # a que o espadachim tem na mao


func setup(quem: String, boost: float, p: Player, rich := 1.0) -> void:
	super(quem, boost, p, rich)
	quanto = size / k.size
	laminas = 6 if quem == "espadachim" else 0
	escudo = full * {vazio = 0.5, ogro = 0.45}.get(quem, 0.0)


func mid() -> Vector3:
	return global_position + Vector3.UP * k.tall * 0.55 * quanto


func closest(p: Vector3) -> Vector3:
	return global_position + Vector3.UP * clampf(p.y - global_position.y, 0.3, k.tall * quanto)


func head_at() -> Vector3:
	return corpo.osso("cabeca") if corpo else mid()


func head_r() -> float:
	return k.tall * quanto * 0.11


func tone() -> float:
	return {padre = 0.7, gargula = 1.3, mimico = 1.2, ogro = 0.5, ginete = 0.8, espadachim = 0.6}.get(kind, 0.9)


func voz(ataque: bool, db := 0.0) -> void:
	## Cada um tem o seu som: ferro, turibulo, pedra, madeira, lanca, grito, lamina.
	var v: Array = {
		vazio = ["r41_corrente", 1.35, "r41_corrente", 1.6],
		padre = ["r41_reza", 1.0, "r41_turibulo", 0.9],
		gargula = ["r41_pedra", 1.3, "growl", 1.3],
		mimico = ["r41_bau", 1.0, "r41_bau", 1.0],
		ogro = ["r41_grito", 1.15, "r41_grito", 1.3],
		ginete = ["r41_relincho", 1.0, "r41_lanca", 0.9],
		espadachim = ["r41_arranca", 0.8, "r41_arranca", 1.0]}.get(kind, ["alien", 0.9, "alien", 0.9])
	var i := 2 if ataque else 0
	Sfx.at(v[i], mid(), db, v[i + 1])


func spared() -> bool:
	return dormindo


func leave_alone(d: float) -> void:
	# Quem guarda um lugar espera ali, mesmo sem ninguem por perto.
	if not posto:
		super(d)


func flies() -> bool:
	return kind == "gargula" and not dormindo and not pedra


func build() -> void:
	var cs := CollisionShape3D.new()
	var c := CapsuleShape3D.new()
	c.radius = k.rad * quanto
	c.height = maxf(k.tall * quanto, c.radius * 2.05)
	cs.shape = c
	cs.position.y = c.height / 2
	add_child(cs)
	corpo = Corpo.novo(kind)
	rig = corpo
	rig.scale = Vector3.ONE * quanto
	add_child(corpo)
	if corpo.olhos:
		corpo.olhos.alvo = target
	if elite:
		for m in corpo.meshes:
			if m.material_override is StandardMaterial3D:
				m.material_override = (m.material_override as StandardMaterial3D).duplicate()
				m.material_override.albedo_color = m.material_override.albedo_color.lerp(Color(0.5, 0.08, 0.05), 0.45)
	if kind == "espadachim" and corpo.esq and ResourceLoader.exists(Lamina.MODELO):
		espada = corpo.prende("arma")
		var e := (load(Lamina.MODELO) as PackedScene).instantiate() as Node3D
		espada.add_child(e)
		var r := corpo.esq.get_bone_global_rest(corpo.esq.find_bone("arma"))
		e.transform = Transform3D(r.basis.inverse(), Vector3.ZERO)
		espada.visible = false
	if kind == "ginete":
		chama = FogoAzul.novo(0.95 * quanto)
		add_child(chama)
	elif kind in ["vazio", "padre", "ogro", "espadachim"]:
		veu = Veu.novo(corpo, k.tall * quanto / 2.3)
		if veu:
			add_child(veu)
	if dormindo:
		corpo.petrifica(kind == "gargula")
		if kind == "mimico":
			add_child(Disfarce.novo(self))
		corpo.play("pedra" if kind == "gargula" else "dorme", 0.0)
		go("dorme")
		return
	if kind in ["vazio", "espadachim", "ginete"] and corpo.real("acorda") and not demo:
		nasce_ = 1.5
		corpo.play("acorda", 0.0, corpo.dur("acorda") / nasce_)
	if flies():
		global_position.y += 7
	Vfx.burst(World.me.biome.soil, World.me.on(global_position.x, global_position.z), 1.1, 8, 7)
	voz(false, -4)


func paint() -> void:
	pass


func side_with() -> void:
	super()
	if corpo and corpo.olhos:
		corpo.olhos.alvo = null


# ------------------------------------------------------------------ Dormindo: gargula e bau
func wake_up() -> void:
	if not dormindo:
		return
	dormindo = false
	desperta()
	go("spawn")


func desperta() -> void:
	## Igual em todos os PCs. A gargula racha primeiro; o Mimico abre a boca na hora.
	rest = 0.2
	voz(false, 4)
	if kind == "gargula":
		rachando = RACHA
		nasce_ = RACHA + corpo.dur("acorda")
		racha = ShaderMaterial.new()
		racha.shader = load("res://shaders/rachadura.gdshader")
		racha.set_shader_parameter("centro", corpo.global_transform.affine_inverse() * corpo.osso("peito"))
		for m in corpo.meshes:
			m.material_overlay = racha
		return
	nasce_ = corpo.dur("acorda")
	corpo.play("acorda", 0.08)
	Vfx.burst("madeira", mid(), 1.1, 14, 7)


func racha_(d: float) -> void:
	## Po caindo, rachaduras correndo, olhos abrindo. So depois ela se mexe.
	var antes := 1.0 - rachando / RACHA
	rachando = maxf(rachando - d, 0.0)
	var u := 1.0 - rachando / RACHA
	racha.set_shader_parameter("vai", u)
	rig.position = Vector3(sin(clock * 71.0), 0, cos(clock * 63.0)) * 0.012 * u
	if randf() < d * (10.0 + 26.0 * u):
		var q := mid() + Vector3(randf_range(-0.7, 0.7), randf_range(-0.3, 1.1), randf_range(-0.7, 0.7)) * quanto
		Vfx.puff(q, Vector3.DOWN * 0.8, 0.05, randf_range(0.14, 0.30), 0.9, Color(0.55, 0.54, 0.52), false, 1.0, -1.4)
		if randf() < 0.3:
			Vfx.lasca(q, Vector3(randf_range(-1, 1), 0.6, randf_range(-1, 1)), 0.05, Color(0.42, 0.42, 0.43), false, 1.4)
	for x: float in [0.3, 0.62]:
		if antes < x and u >= x:
			Sfx.at("r41_pedra", mid(), 0, 1.5 - x * 0.5)
			Vfx.impact("pedra", mid() + Vector3.UP * 0.5, Vector3.UP, 1.1)
	if antes < 0.55 and u >= 0.55:
		corpo.abre_olhos()
	if rachando <= 0:
		rig.position = Vector3.ZERO
		corpo.play("acorda", 0.08)
		get_tree().create_timer(0.45, false).timeout.connect(solta_pedra)


func solta_pedra() -> void:
	if is_instance_valid(corpo) and corpo.rocha and not dead:
		corpo.petrifica(false)
		corpo.desperta = false
		for m in corpo.meshes:
			if m.material_overlay == racha:
				m.material_overlay = null
		Vfx.burst("pedra", mid(), 1.3, 18, 8)
		Sfx.at("r41_pedra", mid(), 2, 1.2)


func bau() -> bool:
	## Ainda e um bau: nada acontece com ele ate alguem tentar abrir.
	return dormindo and kind == "mimico"


func freeze(t: float) -> void:
	if not bau():
		super(t)


func take(amount: float, impulse: Vector3, at: Vector3, crit := false) -> void:
	if bau():
		return
	if dormindo:
		if ghost:
			super(amount, Vector3.ZERO, at, crit)
			return
		wake_up()
	if escudo > 0 and state != "stagger" and not ghost:
		# Escudo de frente: segura quase tudo ate rachar.
		var v := (at - global_position) * Vector3(1, 0, 1)
		if v.length() > 0.05 and v.normalized().dot(Vector3(sin(yaw), 0, cos(yaw))) > 0.35:
			escudo -= amount
			Fx.sparks(at, Color(1, 0.85, 0.5), 8, 7, 0.05, 0.3)
			Sfx.at("clang" if "clang" in Sfx.bank else "crack", at, -6, 1.6)
			if escudo <= 0:
				Vfx.burst("metal" if "metal" in Vfx.MAT else "pedra", mid(), 1.4, 14, 9)
				Sfx.at("crack", mid(), 4, 0.8)
				zonzo = 1.5
				go("stagger")
			elif state == "chase" and bloqueou <= 0 and corpo.real("bloqueio"):
				bloqueou = 0.5
				corpo.play("bloqueio", 0.05, 1.0, 0.0, true)
			amount *= 0.2
			impulse *= 0.3
	if pedra:
		amount *= 0.25
	if amount > full * 0.1 and ferida <= 0 and state == "chase":
		ferida = 0.45
	super(amount, impulse, at, crit)


func hurt(amount: float, at: Vector3, style: int) -> void:
	if bau() and amount < 9e4:
		return
	super(amount, at, style)
	if corpo and corpo.olhos:
		corpo.olhos.dor(0.8)


# ------------------------------------------------------------------ Andar e escolher o golpe
func _physics_process(d: float) -> void:
	if dormindo and not dead:
		clock += d
		smolder(d)
		if dormindo and kind == "gargula" and not ghost and clock > 0.5:
			var perto := 15.0
			for p: Player in prey():
				if p.alive and not p.remote or p is Paz or Rede.lead():
					if p.alive and p.global_position.distance_to(global_position) < perto and target is not Isca:
						target = p
						wake_up()
						break
		return
	if state == "pedra" and not dead:
		clock += d
		smolder(d)
		if not dead:
			cai(d)
		return
	super(d)


func escolhe(gap: float) -> String:
	var meus: Dictionary = GOLPES[kind]
	if demo in meus:
		return demo
	var lista: Array[String] = []
	for a: String in meus:
		if gap >= meus[a][0] and gap <= meus[a][1]:
			lista.append(a)
	match kind:
		"ginete":
			# Coice so para quem esta atras; lanca so para quem esta na frente.
			var v := (target.global_position - global_position) * Vector3(1, 0, 1)
			var tras := v.normalized().dot(Vector3(sin(yaw), 0, cos(yaw))) < -0.25
			lista.erase("golpe_lanca" if tras else "golpe_coice")
		"padre":
			lista.erase("golpe_fumaca")
			if machucado():
				return "golpe_fumaca"
		"espadachim":
			lista.erase("golpe_chuva")
			if laminas <= 0:
				lista.erase("golpe_arremessa")
				lista.erase("golpe_arranca")
			if hp < full * 0.5 and not chovida and laminas < 6:
				return "golpe_chuva"
	return lista.pick_random() if lista else ""


func machucado() -> bool:
	for f: Foe in get_tree().get_nodes_in_group("foe"):
		if f != self and not f.dead and not f.boss and f.hp < f.full * 0.75 and f.global_position.distance_to(global_position) < 18:
			return true
	return false


func walk(d: float, to: Vector3, gap: float, dir: Vector3) -> Vector3:
	ferida = maxf(ferida - d, 0)
	bloqueou = maxf(bloqueou - d, 0)
	if demo and state == "chase":
		return puppet(d)
	match state:
		"spawn", "stagger":
			if clock > (nasce_ if state == "spawn" else zonzo):
				zonzo = 0.55
				go("chase")
		"empina":
			if clock > corpo.dur("empina") * 0.9:
				wait(0.3, 0.8)
		"wind":
			# A galeria pede o golpe pelo nome.
			ataca(move_id if move_id in GOLPES[kind] else GOLPES[kind].keys()[0], dir)
		"chase":
			var move := Vector3.ZERO
			var want := dir
			if not target.alive:
				want = -dir
			elif kind == "padre" and gap < 9:
				want = -dir if gap < 6 else dir.cross(Vector3.UP) * side
			else:
				want = (dir + dir.cross(Vector3.UP) * side * clampf((gap - 5) * 0.05, 0, 0.5)).normalized()
			if gap > k.reach * 0.55:
				move = want * k.speed * (1.35 if kind == "espadachim" and laminas <= 0 else 1.0)
			face(dir, d, 6 if kind != "ginete" else 2.6)
			if rest <= 0 and target.alive and absf(to.y) < 5.0 + k.tall:
				var a := escolhe(gap)
				if a and (gap < 8 or sees()):
					ataca(a, dir)
			return move
		"hit":
			return desfere(d, to, gap, dir)
	return Vector3.ZERO


func ataca(a: String, dir: Vector3) -> void:
	move_id = a
	charge_dir = dir
	levou.clear()
	curou = false
	chao_ = World.me.on(target.global_position.x, target.global_position.z)
	go("hit")
	corpo.play(a, 0.1, 1.0, 0.0, true)
	voz(true)
	Fx.sparks(head_at(), NEVOA, 6, 3, 0.05, 0.4)


func desfere(d: float, to: Vector3, gap: float, dir: Vector3) -> Vector3:
	var q: Array = GOLPES[kind][move_id]
	var g := corpo.golpe(move_id)
	var fw := Vector3(sin(yaw), 0, cos(yaw))
	if clock < g.de:
		if move_id != "golpe_coice":
			face(dir, d, 7)
		charge_dir = dir
		ponto_ = corpo.ponta(g.osso)
	elif clock < g.ate + 0.03:
		if move_id == "golpe_investida":
			corpo.ritmo = 1.5
			charge_dir = charge_dir.slerp(dir, 1 - exp(-0.7 * d)).normalized()
			face(charge_dir, d, 12)
			if fmod(clock, 0.1) < d:
				Vfx.impact(World.me.biome.soil, World.me.on(global_position.x, global_position.z), Vector3.UP, 1.0)
				barge(global_position + charge_dir * 2, 2.0, 0.25)
			# O cavalo atropela, mesmo que a lanca passe do lado.
			for p: Player in prey():
				if p not in levou and p.global_position.distance_to(global_position + charge_dir * 0.8) < 1.9 * quanto:
					levou.append(p)
					p.hit(dmg * q[2], global_position, q[4])
		fere(g, q)
	especial(g)
	var fim := corpo.dur(move_id)
	if clock > fim:
		if move_id == "golpe_investida" and levou.is_empty() and is_zero_approx(rest * 0.0):
			corpo.play("empina", 0.12)
			go("empina")
		else:
			wait(0.5, 1.3) if kind != "ogro" else wait(1.0, 2.0)
		return Vector3.ZERO
	if clock > g.de * (0.55 if move_id != "golpe_investida" else 0.97) and clock < g.ate and (gap > 1.6 * quanto or move_id == "golpe_investida"):
		return (charge_dir if clock > g.de else fw) * q[3]
	return Vector3.ZERO


func fere(g: Dictionary, q: Array) -> void:
	## Machuca quem estiver no caminho do osso entre o quadro passado e este.
	if g.raio <= 0 or q[2] <= 0:
		return
	var at := corpo.ponta(g.osso)
	var arma := corpo.tem_ponta(g.osso)
	var mao := corpo.osso(g.osso) if arma else at
	if move_id == "golpe_lingua":
		mao = corpo.osso("corpo")
	var r: float = g.raio * quanto * (0.5 if arma else 1.0) + 0.45
	for p: Player in prey():
		if p in levou:
			continue
		var c := p.global_position + Vector3.UP * 0.9
		# O caminho da ponta desde o quadro passado, e a lamina inteira agora.
		var n := Geometry3D.get_closest_point_to_segment(c, ponto_, at)
		var n2 := Geometry3D.get_closest_point_to_segment(c, mao, at)
		n = n if n.distance_to(c) < n2.distance_to(c) else n2
		if n.distance_to(c) < r:
			levou.append(p)
			p.hit(dmg * q[2], global_position, q[4], Player.hot(k.glow))
			Fx.sparks(n, NEVOA, 10, 7, 0.07, 0.4)
	Fx.beam(ponto_, at, Color(NEVOA, 0.5), 0.10 * g.raio, 0.12)
	ponto_ = at


func especial(g: Dictionary) -> void:
	if struck or clock < g.de:
		return
	struck = true
	match move_id:
		"golpe_fumaca":
			fumaca()
		"golpe_pilar", "golpe_crava":
			var p := corpo.ponta(g.osso)
			p = World.me.on(p.x, p.z)
			Vfx.burst(World.me.biome.soil, p, 2.4, 20, 11)
			Fx.ring(p + Vector3.UP * 0.3, NEVOA, 6, 0.5)
			Fx.jolt(0.7, p)
			Sfx.at("r41_passo", p, 4, 1.2)
			World.me.wreck(p, 3.6, 160)
			barge(p, 4.0, 0.5)
			for t: Player in prey():
				if t not in levou and t.global_position.distance_to(p) < 4.6 * quanto:
					levou.append(t)
					t.hit(dmg * 1.35, p, 12, Player.hot(k.glow))
		"golpe_arremessa":
			if laminas > 0:
				laminas -= 1
				veste()
				var s := Lamina.new()
				s.dono = self
				s.dano = dmg
				get_parent().add_child(s)
				var mira := target.global_position + Vector3.UP * 0.7 + target.velocity * 0.25
				s.lanca(corpo.osso("arma"), mira)
		"golpe_chuva":
			chovida = true
			var p := World.me.on(corpo.osso("mao.D").x, corpo.osso("mao.D").z)
			Vfx.burst(World.me.biome.soil, p, 2.0, 18, 10)
			Fx.ring(p + Vector3.UP * 0.3, NEVOA, 12, 0.7)
			Fx.jolt(0.8, p)
			Sfx.at("stomp", p, 4, 0.8)
			for s: Node in get_tree().get_nodes_in_group("lamina_fincada"):
				if (s as Lamina).dono == self:
					(s as Lamina).volta()


func veste() -> void:
	## Mostra nas costas so as espadas que restam.
	var fora := 1 if espada and espada.visible else 0
	for i in 6:
		var m := corpo.peca("costas_%d" % (i + 1))
		if m:
			m.visible = i < laminas - fora


func empunha() -> void:
	## A espada passa das costas para a mao enquanto ele corta ou arremessa.
	if not espada:
		return
	var t := corpo.t
	var sim := false
	if not dead and laminas > 0:
		match corpo.nome:
			"golpe_arranca": sim = t > 0.62 and t < corpo.dur("golpe_arranca") - 0.1
			"golpe_arremessa": sim = t > 0.18 and t < corpo.golpe("golpe_arremessa").de
	if sim != espada.visible:
		espada.visible = sim
		veste()


func recebe() -> void:
	laminas = mini(laminas + 1, 6)
	veste()


func fumaca() -> void:
	var c := corpo.osso("arma")
	for i in 16:
		Vfx.nevoa(c + Vfx.around(Vector3.UP, 1.5) * 1.5, Vfx.around(Vector3.UP, 1.4) * 5, 0.8, 4.2, 2.2, Color(0.55, 0.10, 0.09, 0.9), 1.2, 0.3)
	Fx.ring(global_position + Vector3.UP * 0.4, NEVOA, 15, 0.9)
	Sfx.at("r41_reza", global_position, 0, 1.0)
	var any := false
	for f: Foe in get_tree().get_nodes_in_group("foe"):
		if f != self and not f.dead and not f.boss and f.global_position.distance_to(global_position) < 15 and f.hp < f.full:
			any = true
			if not f.ghost:
				f.hp = minf(f.hp + f.full * 0.3, f.full)
			Fx.beam(c, f.mid(), NEVOA, 0.12, 0.4)
	if any:
		curou = true
		if Proezas.me:
			Proezas.me.mass(false)


# ------------------------------------------------------------------ Gargula
func fly(d: float, to: Vector3, gap: float, dir: Vector3) -> Vector3:
	var alto := World.me.h(global_position.x, global_position.z) + 6.5
	match state:
		"spawn", "stagger":
			if clock > maxf(0.8, nasce_ if state == "spawn" else 0.0):
				nasce_ = 0.9
				go("chase")
			return Vector3.UP * (3.0 if clock > maxf(0.5, nasce_ - 0.55) else 0.0)
		"wind":
			ataca(move_id if move_id in GOLPES.gargula else "golpe_garra", dir)
		"chase":
			if demo:
				return puppet(d)
			face(dir, d, 5)
			var move: Vector3 = (dir if gap > 11 else dir.cross(Vector3.UP) * side) * k.speed
			move.y = (maxf(alto, target.global_position.y + 5.5) - global_position.y) * 2
			if rest <= 0 and target.alive and gap < 22 and sees():
				ataca("golpe_mergulho" if gap > 4 else "golpe_garra", dir)
			return move
		"hit":
			if move_id == "golpe_garra":
				var g := corpo.golpe(move_id)
				ponto_ = corpo.osso(g.osso) if clock < g.de else ponto_
				if clock > g.de and clock < g.ate:
					fere(g, GOLPES.gargula.golpe_garra)
				if clock > corpo.dur(move_id):
					wait(0.8, 1.6)
				return dir * (9 if clock < g.ate else 3) + Vector3.UP * clampf(to.y * 3, -12, 3)
			# Mergulho: sobe em cima de quem mira e vira pedra para cair.
			if clock < corpo.golpe(move_id).de:
				chao_ = World.me.on(target.global_position.x, target.global_position.z)
				var v := chao_ + Vector3.UP * 9 - global_position
				return v.limit_length(1.0) * 17
			vira(true)
	return Vector3.ZERO


func vira(sim: bool) -> void:
	if pedra == sim:
		return
	pedra = sim
	if sim:
		velocity = Vector3(0, -30, 0)
		corpo.petrifica(true)
		corpo.play("queda" if corpo.real("queda") else "pedra", 0.12)
		Sfx.at("r41_pedra", global_position, 2, 1.1)
		Fx.zone(chao_, 3.6, 0.35, NEVOA)
		state = "pedra"
		clock = 0
		Rede.mark(self)
	else:
		corpo.petrifica(false)
		corpo.play("voa", 0.2)
		velocity.y = 10
		wait(1.2, 2.2)


func cai(d: float) -> void:
	velocity = Vector3(0, minf(velocity.y, -30) - 40 * d, 0)
	move_and_slide()
	var fundo := World.me.h(global_position.x, global_position.z)
	if (is_on_floor() or global_position.y < fundo + 0.2) and not struck:
		struck = true
		clock = 0
		global_position.y = maxf(global_position.y, fundo)
		var p := global_position
		if corpo.real("impacto"):
			corpo.play("impacto", 0.03, 1.0, 0.0, true)
		Vfx.burst("pedra", p, 2.0, 18, 10)
		Fx.jolt(0.6, p)
		Sfx.at("stomp", p, 1, 1.2)
		World.me.wreck(p, 2.6, 90)
		for t: Player in prey():
			if t.global_position.distance_to(p) < 3.8 * quanto:
				t.hit(dmg * 1.3, p, 14)
	if struck and clock > 0.8:
		solta_pedra()
	if struck and clock > 1.5 or clock > 4:
		vira(false)


func _process(d: float) -> void:
	super(d)
	if rachando > 0 and not dead:
		racha_(d)
	if chama and corpo:
		chama.segue(corpo.osso("fumaca"), velocity if not dead else Vector3.ZERO, d)
	if veu:
		veu.segue(global_position, velocity, d)
	if dormindo and not dead and corpo:
		corpo.animate(d, Vector3.ZERO)
		if corpo.olhos:
			corpo.olhos.fechado = true
	if corpo and kind == "espadachim":
		empunha()


func go(s: String) -> void:
	super(s)
	if corpo and s == "chase" and state != "dorme":
		corpo.play("voa" if flies() else "parado", 0.2)


func follow(q: Dictionary) -> void:
	## Convidado: o golpe chega pronto e a animacao acompanha.
	var antes := dormindo
	super(q)
	if antes and not dormindo:
		desperta()
	veste()
	if state == "hit":
		levou.clear()
		corpo.play(move_id, 0.1, 1.0, clock, true)


func arms(d: float) -> void:
	if state in ["chase", "spawn"]:
		var v := Vector2(velocity.x, velocity.z).length()
		if state == "spawn" and corpo.nome in ["acorda", "pedra"] or bloqueou > 0 and corpo.nome == "bloqueio":
			pass
		elif kind == "gargula":
			corpo.play("voa")
		elif ferida > 0.2:
			corpo.play("ferido", 0.08)
		elif state == "chase":
			var passo: float = corpo.ficha.get("anim", {}).get("andar", {}).get("vel", 2.2)
			var corrida: float = corpo.ficha.get("anim", {}).get("correr", {}).get("vel", k.speed)
			if v < 0.7:
				corpo.play("parado", 0.25)
			elif v < (passo + corrida) * 0.5:
				corpo.play("andar", 0.2, clampf(v / passo, 0.6, 1.8))
			else:
				corpo.play("correr", 0.2, clampf(v / corrida, 0.6, 1.8))
			if kind == "ginete" and v > 0.7:
				# Galope: tres batidas juntas e uma pausa.
				var n := int(clock * clampf(v * 0.9, 4.0, 11.0))
				if n != casco_:
					casco_ = n
					if n % 4 != 3:
						Sfx.at("r41_casco", global_position, -2)
	elif state == "stagger":
		corpo.play("tonto" if zonzo > 1 and corpo.real("tonto") else "ferido", 0.08)
	if corpo.olhos:
		corpo.olhos.alvo = target if friend < 0 else null
		corpo.olhos.peso_cabeca = 0.0 if state == "hit" else 1.0
		if not dormindo and not corpo.rocha:
			corpo.olhos.fechado = false
	if flies():
		corpo.animate(d, velocity)


func die() -> void:
	remove_from_group("foe")
	collision_layer = 0
	rachando = 0.0
	if Proezas.me and not demo:
		Proezas.me.slain(self)
		Proezas.me.reino(self)
	killed.emit(self)
	for s: Node in get_tree().get_nodes_in_group("lamina_fincada"):
		if (s as Lamina).dono == self:
			(s as Lamina).some()
	corpo.show_flash(0)
	if espada:
		espada.visible = false
	corpo.play("morrer", 0.1)
	if corpo.olhos:
		corpo.olhos.morre()
	else:
		corpo.curl = 1
	if kind == "gargula":
		# Vira pedra ao cair e se parte.
		get_tree().create_timer(0.45, false).timeout.connect(func():
			if is_instance_valid(corpo):
				corpo.petrifica(true))
		get_tree().create_timer(1.62, false).timeout.connect(func():
			if is_instance_valid(corpo):
				Vfx.burst("pedra", corpo.osso("peito"), 2.2, 26, 9)
				Sfx.at("r41_pedra", corpo.osso("peito"), 6, 0.85))
	Sfx.at("die", global_position, -3, tone())
	if kind in ["ginete", "ogro", "vazio"]:
		voz(false, -2)
	Fx.sparks(mid(), NEVOA, 24, 8, 0.11, 0.8)
	if chama:
		chama.apaga()
	if veu:
		veu.fim = true
	if kind == "mimico" and target and target.game and not demo and not Rede.client():
		target.game.drop(Items.roll(true, false, false, target.game.player), mid() + Vector3.UP)
	var fundo := World.me.h(global_position.x, global_position.z)
	var fim := corpo.dur("morrer")
	var t := create_tween()
	t.tween_method(func(x: float):
		if global_position.y > fundo + 0.05 and kind in ["gargula"]:
			global_position.y = maxf(global_position.y - 14 * get_process_delta_time(), fundo)
		corpo.animate(get_process_delta_time(), Vector3.ZERO), 0.0, 1.0, fim + 0.5)
	t.tween_method(corpo.melt, 0.0, 1.0, 0.9)
	t.tween_callback(queue_free)
