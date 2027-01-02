class_name Carrasco
extends Gigas
## O Carrasco de Alvorada: 24 metros, arrasta uma carruagem com o terceiro sino e da a volta no reino pela estrada.
## Nao ataca ate apanhar. Cortar as quatro cordas da carruagem o derruba de joelhos, com o pescoco exposto.

const PASSO := 2.9
const CORDAS := [Vector3(3.4, 0.4, -7.0), Vector3(-3.4, 0.4, -7.0), Vector3(2.2, 0.4, -11.5), Vector3(-2.2, 0.4, -11.5)]
var manso := true
var marco := 0                  # ponto da estrada para onde vai
var cortadas := 0
var joelho := false             # ja ajoelhou com pouca vida
var roda: Array[Dictionary] = []
var visto := false
var carro: Node3D               # a carruagem que ele arrasta, quando o modelo dele nao traz uma
const CARRO := 2.6


func tamanho() -> Array:
	return [["peito", 4.2], ["cabeca", 2.0], ["quadril", 3.4], ["pe.E", 1.9], ["pe.D", 1.9], ["mao.E", 1.6], ["mao.D", 1.6]]


func spared() -> bool:
	return manso


func nasce() -> void:
	if not corpo.tem_osso("corda_1"):
		carro = Node3D.new()
		carro.top_level = true
		add_child(carro)
		Carruagem.monta(carro, false)
		carro.scale = Vector3.ONE * CARRO
		var s := Sino.casca()
		s.position = Vector3(0, 5.4, 0)
		s.scale = Vector3.ONE * 0.8
		carro.add_child(s)
		puxa(1.0)
	go("marcha" if manso else "chase")
	var w := World.me as Reino
	if w and not ghost and not demo:
		var best := 0
		for i in w.estrada.size():
			if w.estrada[i].distance_to(global_position) < w.estrada[best].distance_to(global_position):
				best = i
		marco = (best + 1) % w.estrada.size()
		var v := w.estrada[marco] - global_position
		yaw = atan2(v.x, v.z)


func weak(at: Vector3) -> bool:
	return state in ["ajoelha", "ajoelhado"] and at.distance_to(head_at()) < 4.0


func soft(_at: Vector3) -> float:
	return 3.0


func puxa(k_: float) -> void:
	## A carruagem vem atras, presa ao chao, e vira devagar com ele.
	if not carro:
		return
	var v := rumo() * -17.0
	var p := World.me.on(global_position.x + v.x, global_position.z + v.z)
	var q := carro.global_position.lerp(p, k_) if k_ < 1 else p
	q.y = World.me.h(q.x, q.z)
	var f := (global_position - q) * Vector3(1, 0, 1)
	carro.global_transform = Transform3D(Basis(Vector3.UP, atan2(f.x, f.z)).scaled(Vector3.ONE * CARRO), q)


func _process(d: float) -> void:
	super(d)
	if carro and not dead:
		puxa(1 - exp(-3.0 * d))


func corda(n: int) -> Vector3:
	var o := "corda_%d" % (n + 1)
	if corpo and corpo.tem_osso(o):
		return corpo.osso(o) - Vector3.UP * 1.2
	var p: Vector3 = global_position + Basis(Vector3.UP, yaw) * CORDAS[n]
	return World.me.on(p.x, p.z) + Vector3.UP * 0.4


func cortou() -> void:
	cortadas += 1
	if ghost or dead:
		return
	target.game.shout("Corda cortada: %d de 4" % cortadas)
	if cortadas >= 4:
		act = "ajoelha"
		go("ajoelha")
		corpo.play("ajoelha", 0.2)
		target.game.tell("Ele caiu de joelhos", "Ataque o pescoço")


func take(amount: float, impulse: Vector3, at: Vector3, crit := false) -> void:
	if manso and not dead and amount > 0:
		acorda()
	super(amount, impulse, at, crit)


func acorda() -> void:
	if not manso:
		return
	if ghost:
		return                  # o PC que comanda acorda ele quando o dano chegar la
	manso = false
	var g: Game = target.game
	Rede.news("carrasco_acorda")
	act = "ruge"
	go("ruge")
	corpo.play("ruge" if corpo.real("ruge") else "parado", 0.3, 1.0, 0.0, true)
	if g:
		g.tell(title, "Corte as quatro cordas da carruagem")
		g.tema(kind)
		for i in 4:
			var c := Foe.born("corda") as Ponto
			c.setup("corda", 1.0, target)
			c.full = full * 0.045
			c.hp = c.full
			c.n = i
			c.dono = self
			c.position = corda(i)
			g.add_child(c)
		for i in 4:
			var a := yaw + i * TAU / 4 + 0.7
			var p := global_position + Vector3(sin(a), 0, cos(a)) * 15
			g.place("padre", p, target)


func pensa(d: float) -> void:
	var chao := World.me.h(global_position.x, global_position.z)
	global_position.y = lerpf(global_position.y, chao, 1 - exp(-4 * d))
	rodas(d)
	if manequim():
		return
	if demo:
		return
	var to := target.global_position - global_position
	var gap := Vector2(to.x, to.z).length()
	var dir := Vector3(to.x, 0, to.z).normalized()
	match state:
		"marcha":
			if not manso:
				go("chase")
				return
			marcha(d)
		"ruge":
			velocity = Vector3.ZERO
			face(dir, d, 1.5)
			if clock > 0.5 and clock - d <= 0.5:
				Sfx.at("roar", head_at(), 14, 0.55)
				Fx.jolt(1.0)
			if clock > 2.6:
				wait(0.4, 0.8)
		"chase":
			velocity = Vector3.ZERO
			face(dir, d, 1.1)
			if gap > 11:
				velocity = rumo() * 4.6
				global_position += velocity * d
				passo()
			if hp < full * 0.35 and not joelho:
				joelho = true
				go("ajoelha")
				corpo.play("ajoelha", 0.2)
				return
			if rest <= 0 and target.alive:
				var o: Array[String] = []
				if gap < 13:
					o.append_array(["golpe_pisa", "golpe_pisa", "golpe_corrente"])
				if gap < 24:
					o.append("golpe_corrente")
					if cortadas < 4:
						o.append("golpe_carruagem")
				if gap > 15 and gap < 80:
					o.append("golpe_roda")
				if o:
					bate(o.pick_random())
			corpo.play("andar" if velocity.length() > 0.5 else "parado", 0.35)
		"golpe":
			velocity = Vector3.ZERO
			golpe_(d, dir)
		"ajoelha":
			velocity = Vector3.ZERO
			if clock > 1.0 and not struck:
				struck = true
				quake(global_position + rumo() * 5, 8, 1.4)
			if clock > corpo.dur("ajoelha"):
				go("ajoelhado")
				corpo.play("ajoelhado", 0.2)
		"ajoelhado":
			velocity = Vector3.ZERO
			if clock > 8:
				go("levanta")
				corpo.play("levanta", 0.2)
		"levanta":
			if clock > corpo.dur("levanta"):
				wait(0.3, 0.6)


func marcha(d: float) -> void:
	var w := World.me as Reino
	if not w or w.estrada.is_empty():
		return
	var v := (w.estrada[marco % w.estrada.size()] - global_position) * Vector3(1, 0, 1)
	if v.length() < 6:
		marco = (marco + 1) % w.estrada.size()
	yaw = rotate_toward(yaw, atan2(v.x, v.z), 0.25 * d)
	velocity = rumo() * PASSO
	global_position += velocity * d
	corpo.play("andar", 0.3, PASSO / float(corpo.ficha.get("anim", {}).get("andar", {}).get("vel", PASSO)))
	passo()
	if not visto and target and target.game and not ghost:
		for p: Player in target.game.squad:
			if p.alive and p.global_position.distance_to(global_position) < 55:
				visto = true
				Rede.news("carrasco_visto")
				target.game.echo("carrasco_visto", [])
				break


var lado_ := false


func passo() -> void:
	var m := maxf(corpo.dur("andar") / 2, 0.5)
	var agora := fmod(corpo.t, m * 2) > m
	if agora != lado_:
		lado_ = agora
		var p := corpo.osso("pe.E" if agora else "pe.D")
		heavy_step(World.me.on(p.x, p.z))


func golpe_(d: float, dir: Vector3) -> void:
	var g := corpo.golpe(act)
	if clock < g.de:
		face(dir, d, 1.8)
		ponto_ = corpo.osso(g.osso)
		if clock > g.de * 0.35 and not struck and act in ["golpe_pisa", "golpe_carruagem"]:
			struck = true
			var q := target.global_position if act == "golpe_pisa" else global_position + rumo() * minf(target.global_position.distance_to(global_position), 19.0)
			q = q if q.distance_to(global_position) < 20 else global_position + rumo() * 14
			foot_aim = World.me.on(q.x, q.z)
			Fx.zone(foot_aim, 7.0 if act == "golpe_pisa" else 10.0, g.de - clock, k.glow)
	elif clock < g.ate:
		if act == "golpe_corrente":
			arrasta((clock - g.de) / maxf(g.ate - g.de, 0.05))
	elif struck or act == "golpe_roda" or act == "golpe_corrente":
		if reps == 0:
			reps = 1
			match act:
				"golpe_pisa": quake(foot_aim, 7.0, 1.3)
				"golpe_carruagem":
					quake(foot_aim, 10.0, 1.8)
					Vfx.burst("madeira", foot_aim, 4, 26, 14)
				"golpe_roda":
					var de := corpo.osso("mao.D")
					var v := (target.global_position + target.velocity * 0.5 - de) * Vector3(1, 0, 1)
					solta_roda(World.me.on(de.x, de.z), v.normalized())
	if clock > corpo.dur(act):
		reps = 0
		wait(0.9, 1.7)


func arrasta(u: float) -> void:
	## A corrente varre o chao na frente dele, da esquerda para a direita. Pular escapa.
	var a := yaw + lerpf(1.5, -1.5, u)
	var v := Vector3(sin(a), 0, cos(a))
	var mao := corpo.osso("mao.E")
	var fora := World.me.on(global_position.x + v.x * 19, global_position.z + v.z * 19) + Vector3.UP * 0.8
	Fx.beam(mao, fora, Color(0.5, 0.42, 0.38), 0.6, 0.06)
	Vfx.puff(fora, v.cross(Vector3.UP) * -4 + Vector3.UP * 2, 0.5, 2.4, 0.9, Vfx.MAT[World.me.biome.soil].dust)
	World.me.wreck(fora, 2.5, 120)
	for p: Player in prey():
		if p in levou:
			continue
		var q := (p.global_position - global_position) * Vector3(1, 0, 1)
		var alto := p.global_position.y - World.me.h(p.global_position.x, p.global_position.z)
		if q.length() > 3 and q.length() < 21 and alto < 1.5 and absf(wrapf(atan2(q.x, q.z) - a, -PI, PI)) < 0.16:
			levou.append(p)
			p.hit(dmg, global_position, 16, Player.hot(k.glow))


func solta_roda(de: Vector3, v: Vector3) -> void:
	## A roda da carruagem sai rolando em linha reta. Pule.
	var n := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 1.5
	tm.outer_radius = 2.1
	n.mesh = tm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.28, 0.19, 0.12)
	n.material_override = m
	n.top_level = true
	add_child(n)
	n.global_position = de + Vector3.UP * 2
	roda.append({n = n, p = de, v = v, t = 0.0, got = []})
	Sfx.at("stomp", de, 2, 1.2)


func rodas(d: float) -> void:
	for i in range(roda.size() - 1, -1, -1):
		var r := roda[i]
		r.t += d
		r.p += r.v * 27 * d
		r.p = World.me.on(r.p.x, r.p.z)
		var n: MeshInstance3D = r.n
		n.global_transform = Transform3D(Basis(r.v.cross(Vector3.UP), r.t * 13) * Basis(Vector3.UP, atan2(r.v.x, r.v.z)) * Basis(Vector3.BACK, PI / 2), r.p + Vector3.UP * 2)
		if fmod(r.t, 0.08) < d:
			Vfx.puff(r.p + Vector3.UP * 0.3, Vector3.UP * 2 - r.v * 3, 0.3, 1.3, 0.7, Vfx.MAT[World.me.biome.soil].dust)
		World.me.wreck(r.p, 1.8, 120)
		for p: Player in prey():
			if p not in r.got and p.global_position.distance_to(r.p) < 2.6:
				r.got.append(p)
				p.hit(dmg * 1.1, r.p - r.v, 16)
		if r.t > 3.4:
			Vfx.burst("madeira", r.p, 2, 16, 8)
			n.queue_free()
			roda.remove_at(i)


func die() -> void:
	remove_from_group("foe")
	collision_layer = 0
	hum.stop()
	for r in roda:
		r.n.queue_free()
	roda.clear()
	killed.emit(self)
	corpo.show_flash(0)
	corpo.play("morrer", 0.25)
	Sfx.at("roar", mid(), 12, 0.5)
	Fx.hitstop(220)
	Fx.jolt(1.0)
	var t := create_tween()
	var dura := maxf(corpo.dur("morrer"), 2.0)
	t.tween_interval(dura * 0.75)
	t.tween_callback(func():
		var p := global_position + rumo() * 8
		Vfx.burst(World.me.biome.soil, World.me.on(p.x, p.z), 7, 40, 26)
		Fx.jolt(1.0)
		Sfx.at("boom", p, 8, 0.6))
	t.tween_interval(4.0)
	if carro:
		t.tween_callback(func(): Vfx.burst("madeira", carro.global_position + Vector3.UP * 5, 5, 40, 18))
		t.tween_callback(carro.queue_free)
	t.tween_method(corpo.melt, 0.0, 1.0, 2.0)
	t.tween_callback(queue_free)
