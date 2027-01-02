class_name Paz
extends Player
## Protetor da Paz: tiro pesado por segundo, soco com foguete, voo de dez segundos e o Defensor K-9.

const TIRO := 90.0             # dano do tiro
const VOO := 10.0              # segundos no ar com o tanque cheio
const ENCHE := 4.0             # segundos para encher de 0 a 100
const SOCO := 0.62             # duracao do soco
const SEAT := -50              # lugar do robo aliado
const PURPLE := Color(0.72, 0.25, 1.0)
const HOT := Color(1.0, 0.55, 0.18)

static var pal: Paz            # o aliado consertado desta partida
var g: Guarda
var fuel := 1.0
var flying := false
var fly_t := 0.0
var spent := false             # tanque vazio: so volta a voar depois de soltar o botao
var punch_t := -1.0
var landed_ := false
var hum: AudioStreamPlayer3D
var drop_: Casulo              # capsula no chao, esperando
var k9: K9
var side_ := 1.0
var brain := 0.0
var goal_ := Vector3.ZERO
var prey_: Foe
var sync_ := 0.0
var stuck_ := 0.0
var burst_ := 0                # tiros que faltam na rajada
var burst_t := 0.0
var turret_t := 0.0
var bomb_t := 0.0
var dead_t := -1.0
var lie_ := 0.0
var idle_ := 9.0               # tempo com o jato desligado
var dry_ := false             # esvaziou no ar: precisa juntar um pouco antes de religar
var wall_ := 0.0               # escudo do quadro anterior


func _init() -> void:
	super()
	g = hero as Guarda
	label = "Protetor da Paz"
	hp = 180
	max_hp = 180
	shown = 180
	wide = 0.48
	tall = 1.98
	bust = 1.46
	eye = 1.90
	over = 0.85
	zooms = [5.0, 4.1, 6.0]
	orbit = 1.45
	base_hit = TIRO
	stride = 1.0
	bat = 0.07
	waits.lance = 5.0
	waits.dash = ENCHE
	waits.star = 300.0
	charges = 1


func body() -> Hero:
	return Guarda.new()


func heat() -> bool:
	## Visao de calor: enxerga o Mutante Beta.
	return true


func _ready() -> void:
	foley.metal = true
	super()
	if not remote and not ally:
		cam.cull_mask |= Mutante.HEAT
	hum = AudioStreamPlayer3D.new()
	hum.stream = Sfx.loops["jato_paz"]
	hum.bus = "Efeitos"
	hum.unit_size = 7
	hum.volume_db = -60
	hum.position.y = 1.2
	add_child(hum)
	wire()


func wire() -> void:
	g = hero as Guarda
	punch_t = -1
	flying = false


func max_charges() -> int:
	return 1


func volt() -> float:
	return super() * 2.0          # conduz melhor que todo mundo


func max_shield() -> float:
	return super() * 1.25


func strike(e: Foe, dmg: float, push: Vector3, at: Vector3, proc: float) -> void:
	e.mech = giant()
	super(e, dmg * (0.67 if giant() and by != "k9" else 1.0) * ((1.3 if punch_t >= 0 and by == "lance" else 1.2) if violet and not giant() else 1.0), push, at, proc)


func refuel(d: float) -> float:
	## No chao enche em 4 s; no ar demora 50% mais. Sempre meio segundo depois de desligar.
	idle_ += d
	if idle_ < 0.5:
		return 0.0
	if is_on_floor():
		dry_ = false
	return d / (ENCHE * (0.5 if has("tanque") else 1.0) * (1.0 if is_on_floor() else 1.5)) * cool_rate()


func tank() -> float:
	# A capsula de impulso vira tanque extra.
	return VOO * (1 + 0.2 * n("capsula")) * (1.5 if has("tanque") else 1.0)


func giant() -> bool:
	return is_instance_valid(k9) and not k9.over


func pace() -> float:
	return K9.PACE if giant() else super()


func speed_mul() -> float:
	return minf(super(), 1.3) if giant() else super()


func chest() -> Vector3:
	return global_position + Vector3.UP * (K9.BUST if giant() else bust)


func tint() -> Color:
	return PURPLE if violet else HOT


# ------------------------------------------------------------------ Voo

func start_dash(_wish: Vector3) -> void:
	pass          # o voo comeca em glide, com o botao preso


func timers(d: float) -> void:
	super(d)
	charges = 1 if fuel > 0.05 else 0
	if violet:
		fuel = 1.0          # a cratera refez o tanque: nao acaba mais
	elif flying or giant() and k9.jet:
		idle_ = 0
		fuel = maxf(fuel - d / tank(), 0)
		dry_ = dry_ or fuel <= 0
	else:
		fuel = minf(fuel + refuel(d), 1)
	if not cmd.hop:
		spent = false
	cool.dash = (1 - fuel) * waits.dash
	if burst_ > 0:
		burst_t -= d
		if burst_t <= 0:
			burst_ -= 1
			burst_t = 0.09
			boom_now()
	helpers(d)
	if punch_t >= 0:
		punching(d)


func glide(d: float) -> bool:
	if giant():
		stride_k9(d)
		return true
	var on: bool = cmd.hop and not spent and fuel > 0 and not carried
	if on and not flying:
		if fuel < (0.3 if dry_ else 0.05):
			return false
		if not is_on_floor() and not violet:
			fuel -= 0.05       # religar no ar gasta: toque atras de toque nao sustenta
		flying = true
		if n("veu"):
			sap_boom()
		World.me.thaw(global_position, 2.2)
		fly_t = 0
		velocity.y = maxf(velocity.y, 7.5)
		Sfx.at("dash", global_position, -4, 0.8)
		Vfx.burst(World.me.biome.soil, World.me.on(global_position.x, global_position.z), 1.2, 8, 9)
	elif flying and not on:
		flying = false
		spent = fuel <= 0
		fall_v = 0
	if not flying:
		return false
	fly_t += d
	if fuel <= 0:
		flying = false
		spent = true
		return false
	# Vai para a frente como quem corre; olhar para cima e para baixo muda a altura.
	var wish := Basis(Vector3.UP, yaw) * Vector3(cmd.move.x, 0, cmd.move.y)
	if wish.length() < 0.15:
		wish = Basis(Vector3.UP, yaw) * Vector3.FORWARD
	var sp := (SPRINT * stride + gear.run) * 1.3 * speed_mul()
	var flat := Vector3(velocity.x, 0, velocity.z).move_toward(wish.normalized() * sp, 46 * d)
	var high := global_position.y - World.me.h(global_position.x, global_position.z)
	var rise := clampf(sin(pitch) * sp * 0.85, -10, 9)
	if fly_t < 0.45:
		rise = maxf(rise, 6.5)
	elif high < 2.2 and rise > -2.0:
		rise = maxf(rise, 3.0)
	if high > 45:
		rise = minf(rise, 0)
	velocity = Vector3(flat.x, move_toward(velocity.y, rise, 34 * d), flat.z)
	fall_v = 0
	coyote = 0          # o jato conta como estar no ar: nao devolve pulo nenhum
	if is_on_floor() and fly_t > 0.5 and rise < -1:
		flying = false
		spent = true
	return true


func bruise() -> void:
	if giant():
		return
	super()


# ------------------------------------------------------------------ Ataques

func act_now() -> void:
	if giant():
		if cmd.fire and fire_t <= 0:
			k9.fire()
		if cmd.lance:
			k9.snipe()
		if cmd.star and k9.endless and k9.ready_ and not ally:
			cmd.star = false
			var left_ := clampf(k9.hp / k9.full, 0.05, 1.0)
			news("sai", left_)
			step_out(left_)
		return
	super()
	cmd.star = false


func fire() -> void:
	if punch_t >= 0 and punch_t < 0.4 or gear.mais.cut_t >= 0 or gear.mais.spun():
		return
	aim_t = 1.1
	track()
	fire_t = 1.0 / quick()
	shots += 1
	if has("rajada"):
		burst_ = 2
		burst_t = 0.09
	boom_now()


func boom_now() -> void:
	track()
	hero.pose.aim = 1.0
	hero.pose.recoil = 2.4
	kick += 0.020
	Fx.jolt(0.20, global_position)
	blast(chest(), aim_at, 1.0)
	Sfx.at("paz_tiro", chest(), 2, randf_range(0.95, 1.05))


func helpers(d: float) -> void:
	## Torreta, nanorreparo, blindagem e bombas de voo.
	if has("torreta") and not giant():
		turret_t -= d
		if turret_t <= 0:
			turret_t = 0.5
			var best: Foe = null
			for f: Foe in get_tree().get_nodes_in_group("foe"):
				if not f.dead and not f.spared() and f.friend < 0 and f.mid().distance_to(global_position) < 30 and (not best or f.mid().distance_to(global_position) < best.mid().distance_to(global_position)):
					best = f
			if best:
				var gun: Torre = g.live_.get("eq_torreta")
				var m := gun.muzzle() if is_instance_valid(gun) else global_position + Vector3.UP * 2.1
				if is_instance_valid(gun):
					gun.at(best.mid())
					gun.kick()
				Fx.beam(m, best.mid(), tint(), 0.05, 0.12)
				Fx.flash(m, tint(), 0.2, 0.06)
				strike(best, Pets.raw(self, "torreta", 14) * Achados.bite(self, "torreta", best), Vector3.ZERO, best.mid(), 0.2)
	if is_instance_valid(g.live_.get("eq_reparo")):
		g.live_.eq_reparo.busy = safe_t > 3 and hp < max_hp
	if has("reparo") and safe_t > 3 and hp < max_hp:
		mend(max_hp * 0.08 * d)
	if has("bombas") and flying:
		bomb_t -= d
		if bomb_t <= 0:
			bomb_t = 1.0
			var at := World.me.on(global_position.x, global_position.z)
			Fx.beam(global_position, at, tint(), 0.10, 0.25)
			Fx.boom(at + Vector3.UP * 0.4, tint(), 4.5)
			Sfx.at("boom", at, -6, 1.3)
			splash(at, 5.0, 80, 9, 0.3)
	if has("blindagem") and shield <= 0 and wall_ > 0:
		Fx.ring(global_position + Vector3.UP * 0.6, Color(0.4, 0.75, 1), 9, 0.5)
		Sfx.at("barreira", chest(), 2)
		splash(global_position + Vector3.UP, 9, 60, 22, 0.0)
	wall_ = shield


func blast(a: Vector3, to: Vector3, k: float) -> void:
	## O tiro: acerta quem estiver na linha e estoura em volta.
	var dir := (to - a).normalized()
	var h := ray(a, a + dir * 240, 1 | 4)
	var skull := head_on(a, dir, a.distance_to(h.position) if h else 240.0)
	if skull and (not h or h.collider != skull):
		h = {collider = skull, position = skull.head_at() - dir * skull.head_r() * 0.6, normal = -dir}
	if real():
		Feats.shot(skull != null)
	var end: Vector3 = h.position if h else a + dir * 240
	if is_instance_valid(Critters.me):
		Critters.me.harm_line(a, end)
	var c := tint()
	var show := func(m: Vector3) -> void:
		Fx.beam(m, end, c, 0.13 * k, 0.24)
		Fx.beam(m, end, Color(1, 0.95, 0.85), 0.05 * k, 0.14)
		Fx.flash(m, c, 0.42 * k, 0.09)
		Fx.lamp(m, c, 7 * k, 4, 0.12)
		for i in 5:
			Vfx.puff(m, dir * randf_range(1, 4) * k + Vfx.around(Vector3.UP, 1.0) * 0.6, 0.05 * k, 0.24 * k, 0.6, Color(0.75, 0.75, 0.78), false, 3.5)
	if giant():
		k9.queue.append(show)
	else:
		hero.queue.append(func(): show.call(g.muzzle_at()); hero.shot(1.6))
	if not h:
		return
	var foe := h.collider as Foe
	var one := 0.45 if has("rajada") and not giant() else 1.0
	if has("perfura") and not giant():
		# Lanca de luz: atravessa todo mundo ate a parede.
		var w := ray(a, a + dir * 240, 1)
		var far: Vector3 = w.position if w else a + dir * 240
		Fx.beam(a + dir, far, c, 0.16, 0.25)
		for e: Foe in get_tree().get_nodes_in_group("foe"):
			var x := e.closest(Geometry3D.get_closest_point_to_segment(e.mid(), a, far))
			var q := Geometry3D.get_closest_point_to_segment(x, a, far)
			if e != foe and q.distance_to(x) < 0.5 + e.size * 0.7:
				strike(e, TIRO, dir * 4, q, 0.7)
	Fx.boom(end, c, 2.4 * k)
	Fx.sparks(end, c, 16, 9, 0.07, 0.45, h.normal, 60)
	Sfx.at("impacto", end, -4, 1.15)
	if foe:
		strike(foe, TIRO * one, dir * 5, end, one)
	else:
		Vfx.impact(surface(h), end, h.normal, 2.0 * k)
		World.me.thaw(end, 1.8)
		World.me.chop(h, TIRO * brawn(), dir)
	var wide_ := (4.2 if violet else 2.8) * k * (0.0 if has("perfura") and not giant() else 1.0)
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e != foe and e.closest(end).distance_to(end) - e.size * 0.6 < wide_:
			strike(e, TIRO * one * (0.75 if violet else 0.5), (e.mid() - end).normalized() * 4, e.closest(end), 0.5)


func lance() -> void:
	## Soco com foguete: o punho acende e abre tudo na frente.
	if punch_t >= 0 or gear.mais.plasma_start():
		return
	spend_lance(waits.lance)
	punch_t = 0
	landed_ = false
	aim_t = 0.9
	fire_t = maxf(fire_t, SOCO)
	track()
	Sfx.at("soco_foguete", chest(), 3)


func punching(d: float) -> void:
	var was := punch_t
	punch_t += d
	var dir := (aim_point() - chest()).normalized()
	var flat := (dir * Vector3(1, 0, 1)).normalized()
	aim_t = maxf(aim_t, 0.35)
	if punch_t > 0.10 and punch_t < 0.26:
		# O foguete puxa o corpo junto.
		velocity += flat * 95 * d
		trail_t -= d
		if trail_t <= 0:
			trail_t = 0.03
			var e := (g.bone["forearm.L"] as Node3D).global_position
			Vfx.puff(e, -flat * 5, 0.1, 0.5, 0.35, tint(), true)
	if was < 0.21 and punch_t >= 0.21:
		smash(dir, flat)
	if punch_t >= SOCO:
		punch_t = -1


func smash(dir: Vector3, flat: Vector3) -> void:
	var o := chest() + dir * 1.1
	var c := tint()
	kick += 0.03
	Fx.jolt(0.8, global_position)
	Fx.flash(o, Color(1, 0.9, 0.7), 1.3, 0.12)
	Fx.lamp(o, c, 14, 7, 0.3)
	Sfx.at("martelo", o, 2, 1.1)
	Sfx.at("boom", o, -5, 1.4)
	var b := Basis(Quaternion(Vector3.UP, dir))
	for i in 4:
		var r := Fx.take("ring", c if i else Color(1, 0.9, 0.75), 0.26 + i * 0.09, Vector3.ONE * 0.4, Vector3(1.8 + i * 1.1, 1.0, 1.8 + i * 1.1))
		Fx.live[-1].b = b
		r.global_position = o + dir * (0.4 + i * 1.5)
	Fx.sparks(o, c, 60, 22, 0.09, 0.55, dir, 38)
	for i in 14:
		var v := (dir + Vfx.around(Vector3.UP, 1.0) * 0.55).normalized()
		Vfx.puff(o, v * randf_range(8, 20), 0.2, randf_range(0.7, 1.4), randf_range(0.3, 0.6), c, true, 4.0)
	var low := World.me.on(global_position.x + flat.x * 2.5, global_position.z + flat.z * 2.5)
	if absf(low.y - global_position.y) < 2.5:
		Vfx.burst(World.me.biome.soil, low, 3.0, 22, 14)
	World.me.raze(o + flat * 2.5, 4.0, 160 * brawn())
	World.me.chip(o + flat * 2.0, 3.5, 160 * brawn())
	by = "lance"
	var long_ := 8.0 * (2.0 if has("punho") else 1.0)
	if has("punho"):
		for i in 5:
			var q := World.me.on(global_position.x + flat.x * (3 + i * 3), global_position.z + flat.z * (3 + i * 3))
			Vfx.burst(World.me.biome.soil, q, 2.2, 10, 8)
			Fx.ring(q + Vector3.UP * 0.2, c, 3.5, 0.4 + i * 0.06)
	var any := false
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e == carried:
			continue
		var m := e.closest(o)
		var v := m - chest()
		var gap := v.length() - e.size * 0.5
		if gap < 2.6 or gap < long_ and v.normalized().dot(dir) > 0.55:
			strike(e, 170 * lerpf(1.0, 0.65, clampf(gap / long_, 0, 1)), dir * (-13 if has("magneto") else 15) + Vector3.UP * 5, m, 1.0)
			any = true
	by = ""
	if any:
		Fx.hitstop(60)


# ------------------------------------------------------------------ Capsula e Defensor K-9

func star() -> void:
	## Chama a capsula: cai do ceu alguns passos a frente.
	if giant() or is_instance_valid(drop_) or World.me is Estacao:
		return
	var at := clearing()
	if at == Vector3.INF:
		if hud:
			hud.say("Sem céu aberto para a cápsula")
		Sfx.ui("deny", -4)
		cool.star = 1.0
		return
	cool.star = waits.star
	news("capsula", at)
	summon(at)


func gift() -> void:
	## Arsenal K-9: comeca cada mundo com a capsula ao lado, sem gastar a recarga.
	if giant() or is_instance_valid(drop_) or World.me is Estacao or not alive:
		return
	var at := clearing()
	if at == Vector3.INF:
		return
	news("capsula", at)
	summon(at)


func clearing() -> Vector3:
	## Chao firme e ceu aberto alguns passos a frente.
	var f := Basis(Vector3.UP, yaw) * Vector3.FORWARD
	var at := Vector3.INF
	for q: float in [7.0, 9.0, 5.5]:
		for a: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.8, -1.8, 2.6, -2.6]:
			var p := World.me.on(global_position.x + f.rotated(Vector3.UP, a).x * q, global_position.z + f.rotated(Vector3.UP, a).z * q)
			if absf(p.y - global_position.y) > 5 or World.me.pit_at(p.x, p.z) or World.me.up(p.x, p.z).y < 0.72 or World.me is Topo and not (World.me as Topo).firm(p, p.y):
				continue
			if ray(p + Vector3.UP * 60, p + Vector3.UP * 0.6, 1):
				continue
			at = p
			break
		if at != Vector3.INF:
			break
	return at


func step_out(left_: float) -> void:
	## Arsenal K-9: o dono desce, e o mecha se dobra de volta na capsula com a vida que tinha.
	if not giant() or not k9.ready_:
		return
	var at := global_position
	var turn_ := k9.turned
	dismount(false)
	drop_ = Casulo.new()
	drop_.own = self
	drop_.game = game
	drop_.position = at
	drop_.rotation.y = turn_
	drop_.kept = left_
	drop_.t = Casulo.FALL
	drop_.calm_ = true
	(game if game else get_parent()).add_child(drop_)
	hero.position = Vector3.ZERO
	global_position = at + Basis(Vector3.UP, turn_) * Vector3(0, 0.2, 3.6)
	velocity = Vector3.ZERO
	fall_v = 0
	reset_physics_interpolation()
	Sfx.at("encaixe", at + Vector3.UP * 2, 6, 0.6)


func summon(at: Vector3) -> void:
	if is_instance_valid(drop_):
		drop_.queue_free()
	drop_ = Casulo.new()
	drop_.own = self
	drop_.game = game
	drop_.position = at
	drop_.rotation.y = atan2(global_position.x - at.x, global_position.z - at.z)
	(game if game else get_parent()).add_child(drop_)
	if hud:
		hud.title("Defensor K-9", "Entre na cápsula")


func board_() -> void:
	## Entrou: a capsula se desmonta e vira o mecha em volta dele.
	if giant() or not alive or not is_instance_valid(drop_):
		return
	news("mecha", true)
	mount()


func mount() -> void:
	if not is_instance_valid(drop_):
		summon(global_position)
		drop_.t = Casulo.FALL
	flying = false
	punch_t = -1
	velocity = Vector3.ZERO
	global_position = drop_.global_position + Vector3.UP * 0.1
	reset_physics_interpolation()
	facing = drop_.rotation.y
	k9 = K9.new()
	k9.p = self
	k9.pod = drop_
	k9.kept = drop_.kept
	drop_.used = true
	drop_ = null
	add_child(k9)
	girth(true)
	if hud:
		hud.title("Defensor K-9", "Transformando")


func girth(big: bool) -> void:
	## O corpo de colisao acompanha o tamanho.
	for c in get_children():
		if c is CollisionShape3D:
			var s := c.shape as CapsuleShape3D
			s.radius = 1.25 if big else wide
			s.height = 7.6 if big else tall
			c.position.y = s.height / 2 + 0.005
			break


func dismount(boom := true) -> void:
	## O mecha explode e ele sai la de dentro com a vida cheia.
	if not is_instance_valid(k9):
		return
	var o := global_position
	if boom:
		news("mecha", false)
		k9.burst()
	k9.queue_free()
	k9 = null
	girth(false)
	hero.visible = true
	if not boom:
		return
	hp = max_hp
	if shield <= 0:
		guard.wake()
	shield = max_shield()
	global_position = o + Vector3.UP * 4.6
	reset_physics_interpolation()
	velocity = Vector3.UP * 13 - Basis(Vector3.UP, yaw) * Vector3.FORWARD * 5
	fuel = 1.0
	fall_v = 0
	safe_t = 0
	dash_t = 0.0
	if hud:
		hud.blink = 0.6
	if not remote:
		by = "k9"
		for e: Foe in get_tree().get_nodes_in_group("foe"):
			var m := e.closest(o + Vector3.UP * 2)
			var x := maxf(m.distance_to(o + Vector3.UP * 2) - e.size * 0.9, 0)
			if x < 13:
				strike(e, (840 if has("arsenal") else 420) * lerpf(1, 0.5, x / 13), ((m - o).normalized() + Vector3.UP * 0.5) * 16, m, 0.0)
		by = ""


func stride_k9(d: float) -> void:
	## Passos lentos e compridos.
	var wish := Basis(Vector3.UP, yaw) * Vector3(cmd.move.x, 0, cmd.move.y)
	if not k9.ready_:
		wish = Vector3.ZERO
	var flat := Vector3(velocity.x, 0, velocity.z).move_toward(wish * K9.PACE * speed_mul(), 11 * d)
	velocity.x = flat.x
	velocity.z = flat.z
	# Sentinela: mochila a jato, com o mesmo tanque do voo dele.
	var on: bool = k9.turbo and k9.ready_ and cmd.hop and not spent and fuel > (0.0 if k9.jet else 0.12)
	if k9.jet and not on:
		spent = fuel <= 0
	if on and not k9.jet:
		Sfx.at("dash", global_position + Vector3.UP * 3, 4, 0.55)
		Vfx.burst(World.me.biome.soil, World.me.on(global_position.x, global_position.z), 3.0, 18, 16)
		Fx.jolt(0.4, global_position)
	k9.jet = on
	if on:
		var high := global_position.y - World.me.h(global_position.x, global_position.z)
		var rise := clampf(5.5 + sin(pitch) * 9.0, -6.0, 9.0) if high < 34 else minf(sin(pitch) * 9.0, 0.0)
		if high < 2.5:
			rise = maxf(rise, 6.0)
		velocity.y = move_toward(velocity.y, rise, 26 * d)
		flat = Vector3(velocity.x, 0, velocity.z).move_toward(wish * K9.PACE * 1.9 * speed_mul(), 16 * d)
		velocity.x = flat.x
		velocity.z = flat.z
		fall_v = 0
	elif not is_on_floor():
		velocity.y -= GRAVITY * 1.2 * d
	# Tronco caido, pedra, degrau: ele e alto demais para parar por isso, passa por cima.
	if is_on_wall() and wish.length() > 0.2:
		var on_ := global_position + wish.normalized() * 1.9
		var h := ray(on_ + Vector3.UP * 3.4, on_ + Vector3.DOWN * 0.2, 1)
		if h and h.position.y - global_position.y > 0.05 and h.position.y - global_position.y < 2.6:
			velocity.y = maxf(velocity.y, 7.0)
		World.me.raze(on_, 1.6, 900)
	jump_buf = 0
	sprinting = false


func bounds(d: float) -> void:
	super(d)
	if is_instance_valid(k9) and (falling > 0 or not alive):
		dismount(false)


func swallowed() -> void:
	## Buraco sem fundo: o mecha explode e o joga de volta na beirada; o robo aliado cai onde da para reanimar.
	if giant():
		stand_back()
		dismount()
		return
	if ally:
		stand_back()
	super()


func step(d: float) -> void:
	if is_instance_valid(k9) and (frozen or game and game.phase == "leave"):
		dismount(false)
	if ally and not remote:
		think(d)
	super(d)
	if ally and Rede.lead():
		sync_ -= d
		if sync_ <= 0:
			sync_ = 0.07
			Rede.news("paz_corpo", [global_position, velocity, yaw, pitch, cmd.move, cmd.fire, cmd.lance, cmd.hop, hp, max_hp, power])


func hit(dmg: float, from: Vector3, shove := 4.0, fire_ := false) -> void:
	if is_instance_valid(k9):
		if remote or not alive or k9.over or not k9.ready_ or game and game.safe():
			return
		k9.hurt_by(dmg * tough * gear.soften() * Items.brace_of(n("fivela")), from)
		return
	super(dmg, from, shove * 0.8, fire_)


func landed() -> void:
	if giant():
		if fall_v < -7:
			for s in ["L", "R"]:
				k9.footfall(s)
			k9.sink = 1.0
			Fx.jolt(0.8, global_position)
			if not remote:
				splash(global_position + Vector3.UP, 7.0, 120, 14, 0.0)
		fall_v = 0
		return
	super()


func unstick(d: float) -> void:
	if not giant():
		super(d)


func elbow_room(d: float) -> void:
	if not giant():
		super(d)


func soak(d: float) -> void:
	if giant():
		return
	super(d)
	if World.me.biome.lake != "magma" and World.me.wet_at(global_position) and not (game and game.safe()):
		# Agua nos circuitos.
		hp -= d
		safe_t = 0
		if randf() < d * 3:
			Fx.sparks(global_position + Vector3.UP * 0.5, Color(0.6, 0.85, 1), 6, 4, 0.04, 0.3)
		perish()


func star_show(_d: float) -> void:
	pass


func star_off() -> void:
	star_t = -1.0


func fall_apart(d: float) -> void:
	## Trava em pe, a corrente corre pelo corpo e ele tomba inteiro, duro, de cara no chao.
	if dead_t < 0:
		dead_t = 0.0
		star_off()
		hero.tree.active = false
		hero.flash(0)
		g.burn = 0.0
		Sfx.at("mech", chest(), 3, 0.6)
		var low := ray(global_position + Vector3.UP, global_position + Vector3.DOWN * 60, 1)
		lie_ = low.position.y - global_position.y if low else 0.0
	var was := dead_t
	dead_t += d
	hero.position.y = lie_ * smoothstep(0.0, 0.5, dead_t)
	if dead_t < 1.5:
		hero.rotation.z = sin(dead_t * 95.0) * 0.012 * (1.5 - dead_t)
		if randf() < d * 26:
			var a := hero.global_position + Vector3(randf_range(-0.35, 0.35), randf_range(0.2, 1.9), randf_range(-0.3, 0.3))
			Fx.bolt(a, hero.global_position + Vector3(randf_range(-0.35, 0.35), randf_range(0.2, 1.9), randf_range(-0.3, 0.3)), Color(0.5, 0.8, 1))
			Fx.lamp(a, Color(0.5, 0.8, 1), 5, 3, 0.1)
			Fx.sparks(a, Color(0.7, 0.9, 1), 5, 5, 0.04, 0.35)
		return
	hero.rotation.z = 0
	var k := clampf((dead_t - 1.5) / 0.62, 0, 1)
	hero.rotation.x = PI / 2 * k * k
	hero.position.y = lie_ + 0.22 * k
	if was < 2.12 and dead_t >= 2.12:
		var at := hero.global_position + Basis(Vector3.UP, facing) * Vector3(0, 0, 1.0)
		Sfx.at("martelo", at, 0, 1.2)
		Sfx.at("arm_passo", at, 2, 0.6)
		Fx.sparks(at, Color(1, 0.75, 0.35), 26, 8, 0.06, 0.6)
		Vfx.burst(World.me.biome.soil, at, 1.6, 12, 12)
		Fx.jolt(0.5, at)


func revive(k := 0.4) -> void:
	dead_t = -1.0
	super(k)


func drop_dead() -> void:
	if is_instance_valid(k9):
		dismount(false)
	punch_t = -1
	flying = false
	super()


# ------------------------------------------------------------------ Rede

func news(what: String, a: Variant = null) -> void:
	tell_(what, a)


func mirror(what: String, a: Variant) -> void:
	match what:
		"capsula" when a is Vector3 and (a as Vector3).is_finite():
			summon(a)
		"mecha" when a is bool:
			if a:
				mount()
			else:
				dismount()
		"sai" when a is float and giant():
			step_out(clampf(a, 0.05, 1.0))
		"sniper" when a is Vector3 and giant():
			k9.shoot_big(a)
		_:
			super(what, a)


func steer(d: float) -> void:
	taps.erase("star")      # a capsula chega com o lugar certo, por "mirror"
	taps.erase("dash")
	super(d)
	cmd.star = false


# ------------------------------------------------------------------ Aliado

static func join(g_: Node, at: Vector3) -> Paz:
	## O robo consertado passa a lutar pelo grupo.
	if is_instance_valid(pal):
		return pal
	var p := Paz.new()
	p.ally = true
	p.bot = true
	p.remote = Rede.client()
	p.seat = SEAT
	p.slot = 9
	p.tag = "R7"
	p.game = g_
	g_.add_child(p)
	p.global_position = at
	p.yaw = randf() * TAU
	p.net_p = at
	p.cool.star = 60.0
	p.reset_physics_interpolation()
	Player.allies.append(p)
	pal = p
	p.died.connect(func(): g_.fallen(p))
	return p


func _exit_tree() -> void:
	if ally:
		Player.allies.erase(self)
		if pal == self:
			pal = null


func heed_(a: Array) -> void:
	## O PC que comanda manda onde o robo esta.
	if not (a[0] is Vector3 and a[1] is Vector3):
		return
	net_p = a[0]
	net_v = a[1]
	net_t = 0
	net_yaw = a[2]
	net_pitch = a[3]
	cmd.move = a[4]
	cmd.fire = a[5]
	cmd.lance = a[6] and not giant()
	cmd.hop = a[7]
	if alive and a[8] > 0:
		hp = a[8]
	max_hp = maxf(a[9], 1)
	might = a[10]


func boss_() -> Player:
	## Quem ele segue: o jogador de pe mais perto; se todos cairam, o caido mais perto.
	var best: Player = null
	for p in Player.squad:
		if is_instance_valid(p) and (not best or p.alive and not best.alive or p.alive == best.alive and p.global_position.distance_squared_to(global_position) < best.global_position.distance_squared_to(global_position)):
			best = p
	return best


func aim_point() -> Vector3:
	if not ally:
		return super()
	if remote or not is_instance_valid(prey_):
		var a := chest()
		var d := -Basis.from_euler(Vector3(pitch, yaw, 0)).z
		var h := ray(a, a + d * 220, 1 | 4)
		return h.position if h else a + d * 220
	return prey_.mid()


func think(d: float) -> void:
	## Cerebro do aliado: fica perto, atira de longe, soca quem encosta, voa para alcancar e levanta quem caiu.
	for a in ["fire", "lance", "jump", "star", "use", "hop", "dash"]:
		cmd[a] = false
	cmd.move = Vector2.ZERO
	if not alive or frozen or not is_inside_tree():
		return
	var o := boss_()
	if not o:
		return
	# Cresce junto com o grupo.
	power = o.power if o.power > 0 else power
	var top := 180.0 + 16 * (o.level - 1)
	if top > max_hp:
		hp += top - max_hp
		max_hp = top
	brain -= d
	if brain <= 0:
		brain = randf_range(0.25, 0.45)
		prey_ = pick()
		side_ = -side_ if randf() < 0.08 else side_
	if is_instance_valid(prey_) and (prey_.dead or prey_.spared()):
		prey_ = null
	var gap := o.global_position - global_position
	var flat := gap * Vector3(1, 0, 1)
	if flat.length() > 85 or gap.y > 40 or gap.y < -60:
		global_position = o.global_position + Basis(Vector3.UP, o.yaw) * Vector3(3.5 * side_, 6, 3)
		velocity = Vector3.ZERO
		Fx.ring(global_position, HOT, 3, 0.4)
		reset_physics_interpolation()
		return
	var want := o.global_position + Basis(Vector3.UP, o.yaw) * Vector3(3.6 * side_, 0, 2.2)
	if not o.alive:
		want = o.global_position          # vai levantar
	var to := (want - global_position) * Vector3(1, 0, 1)
	var foe := prey_ if is_instance_valid(prey_) else null
	var near_ := foe.mid().distance_to(global_position) - foe.size if foe else 99.0
	if foe:
		var v := foe.mid() + foe.velocity * 0.02 - chest()
		yaw = lerp_angle(yaw, atan2(-v.x, -v.z), 1 - exp(-9 * d))
		pitch = lerpf(pitch, asin(clampf(v.normalized().y, -0.95, 0.95)), 1 - exp(-9 * d))
		cmd.fire = absf(angle_difference(yaw, atan2(-v.x, -v.z))) < 0.18
		cmd.lance = near_ < 4.5 and cmd.fire and not giant()
		if giant():
			cmd.lance = near_ > 5 and foe.hp > foe.full * 0.15
		if near_ < 7 and o.alive and not giant():
			# Abre distancia, sem fugir do grupo.
			var away := ((global_position - foe.global_position) * Vector3(1, 0, 1)).normalized()
			to = to.limit_length(3) + (away + away.cross(Vector3.UP) * 0.6 * side_) * 5
		if foe.boss and cool.star <= 0 and not giant() and not is_instance_valid(drop_) and gap.length() < 40:
			star()
	elif to.length() > 1.5:
		yaw = lerp_angle(yaw, atan2(-to.x, -to.z), 1 - exp(-6 * d))
		pitch = lerpf(pitch, 0.0, 1 - exp(-4 * d))
	if is_instance_valid(drop_) and drop_.ready_():
		to = (drop_.global_position - global_position) * Vector3(1, 0, 1)
		if to.length() < 3.2:
			board_()
			return
	if to.length() > (0.6 if not o.alive else 1.6):
		var w := Basis(Vector3.UP, -yaw) * to.normalized()
		cmd.move = Vector2(w.x, w.z) * clampf(to.length() / 3, 0.35, 1)
	# Voa para alcancar quem esta longe, no alto, ou quando empaca.
	stuck_ = stuck_ + d if cmd.move.length() > 0.5 and Vector2(velocity.x, velocity.z).length() < 1.2 else 0.0
	if not giant():
		if flat.length() > 24 or gap.y > 3.5 or stuck_ > 0.5 or flying and (flat.length() > 9 or gap.y > 1.0):
			cmd.hop = fuel > (0.02 if flying else 0.35)
			if cmd.hop and not foe:
				pitch = clampf(gap.y * 0.08, -0.4, 0.6)
			elif cmd.hop and gap.y > 2:
				pitch = maxf(pitch, 0.4)
		if stuck_ > 0.3 and is_on_floor():
			cmd.jump = true


func pick() -> Foe:
	var best: Foe = null
	var score := 48.0
	for f: Foe in get_tree().get_nodes_in_group("foe"):
		if f.dead or f.spared() or f.friend >= 0:
			continue
		var x := f.mid().distance_to(global_position) - (8.0 if f == prey_ else 0.0) - (6.0 if f.target == self else 0.0)
		if x < score and not ray(chest(), f.mid(), 1):
			best = f
			score = x
	return best


# ------------------------------------------------------------------ Corpo

func animate(d: float) -> void:
	if ally and remote and giant():
		pass
	super(d)
	if not alive or not is_instance_valid(g) or not g.ready_:
		g.burn = 0.0
		return
	g.burn = lerpf(g.burn, 1.0 if flying else 0.0, 1 - exp(-(14 if flying else 8) * d))
	g.cruise = lerpf(g.cruise, clampf(Vector2(velocity.x, velocity.z).length() / 9.0, 0, 1), 1 - exp(-6 * d))
	g.punch = clampf(punch_t / SOCO, 0.001, 1) if punch_t >= 0 else 0.0
	g.violet = violet
	if hum:
		var k := g.burn if not giant() else 0.0
		if k > 0.03 and not hum.playing:
			hum.play()
		elif k <= 0.03 and hum.playing:
			hum.stop()
		hum.volume_db = linear_to_db(maxf(k, 0.001)) - 2
		hum.pitch_scale = 0.9 + 0.2 * k
	if flying and randf() < d * 40:
		var o: Node3D = g.nozzle[randi() % 4]
		Vfx.puff(o.global_position - o.global_basis.y * 0.5, Vector3.DOWN * 6 + velocity * 0.4, 0.06, 0.32, 0.45, PURPLE if violet else Color(0.7, 0.7, 0.74), false, 3.0)
	if giant():
		k9.show_(d)


func camera(d: float, at: Vector3) -> void:
	if ally:
		return
	super(d, at)
	var big := k9.view() if is_instance_valid(k9) else 0.0
	if big > 0:
		pivot.global_position.y = lerpf(pivot.global_position.y, at.y + K9.EYE, big)
		arm.spring_length = lerpf(arm.spring_length, lerpf(zooms[0], K9.FAR if aim_t <= 0 else K9.FAR * 0.86, big), 1 - exp(-6 * d))
		arm.position.x = lerpf(over, 3.4, big)
		if not k9.ready_:
			# Transformacao: a camera da a volta por ele.
			var k := k9.orbit()
			pivot.rotation = Vector3(lerpf(pitch, 0.10, k.y), yaw + k.x, 0)
			arm.position.x = lerpf(over, 0.0, k.y)
	elif arm.position.x != over and not close_by():
		arm.position.x = lerpf(arm.position.x, over, 1 - exp(-6 * d))
