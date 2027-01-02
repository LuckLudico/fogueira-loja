class_name Crianca
extends Player
## Crianca da Lua: espada do Rei nas duas maos, corrida sem fim, raio de sangue e um dominio so dela.

const WALK := 7.4
const RUSH := 14.0
const DMG := {corte = 52.0, volta = 52.0, subida = 64.0, queda = 125.0, xis = 58.0, roda = 60.0, fura = 95.0, lua = 270.0, crava = 105.0}
const RAY_LAST := 6.0
const RAY_UP := 0.34          # tempo de erguer a mao
const RAY_FAR := 90.0
const CAST := 1.02            # a lamina entra no chao
const REST_AFTER := 45.0
const BLOOD := Color(0.72, 0.014, 0.024)
var g: Lua
var act := ""
var act_t := 0.0
var rate := 1.0
var step_i := 0
var combo := 0
var combo_t := 0.0
var bitten := []
var home := false             # dentro do proprio dominio
var rushing := false
var ray_t := -1.0             # tempo com a mao erguida; negativo quando baixa
var ray_end := Vector3.ZERO
var ray_tick := 0.0
var ray_: Raio
var cast_t := -1.0
var hold_t := 0.0             # quanto falta para guardar a espada
var crest: Array[Dictionary] = []
var realm: Dominio
var plunge := false
var brow := 0.0               # frescor do comeco da corrida (camera)
var hum: AudioStreamPlayer3D
var last_tip := Vector3.INF
var armed := true             # sai da capsula sem a espada; vai buscar na estacao


func _init() -> void:
	super()
	g = hero as Lua
	label = "Criança da Lua"
	hp = 170
	max_hp = 170
	shown = 170
	wide = 0.40
	tall = 1.85
	bust = 1.42
	eye = 1.85
	over = 0.80
	zooms = [5.2, 4.7, 6.2]
	orbit = 1.4
	base_hit = DMG.corte
	stride = 1.0
	bat = 0.07
	waits.lance = 5.0
	waits.dash = 1.0
	waits.star = REST_AFTER
	charges = 1


func body() -> Hero:
	return Lua.new()


func _ready() -> void:
	foley.metal = true
	super()
	ray_ = Raio.new()
	add_child(ray_)
	wire()
	Dominio.warm.call_deferred()


func wire() -> void:
	g = hero as Lua
	g.floor_at = func(p: Vector3) -> float: return ground(p)
	g.stepped.connect(tread)
	act = ""
	ray_off()
	cast_t = -1
	hold_t = 0
	rushing = false
	plunge = false


func disarm() -> void:
	armed = false
	hold_t = 0
	g.sword.visible = false
	g.ghost_k = 0


func take_sword() -> void:
	armed = true
	g.sword.visible = true


func max_charges() -> int:
	return 1


func speed_mul() -> float:
	# A capsula nao da segundo impulso para quem corre sem parar: da passada.
	return super() + 0.08 * n("capsula")


func ground(p: Vector3) -> float:
	var low := World.me.h(p.x, p.z)
	if global_position.y - low < 0.5 and not World.me is Estacao:
		return low
	var h := ray(Vector3(p.x, global_position.y + 0.8, p.z), Vector3(p.x, global_position.y - 0.8, p.z), 1)
	return h.position.y if h else global_position.y


func look() -> Vector3:
	return -Basis.from_euler(Vector3(pitch, yaw, 0)).z


func flat_look() -> Vector3:
	return Basis(Vector3.UP, yaw) * Vector3.FORWARD


func in_court() -> bool:
	return World.me is Trono


# ------------------------------------------------------------------ Andar

func pace() -> float:
	if cast_t >= 0:
		return 0.0
	if ray_t >= 0:
		return 3.4
	if act and act != "guarda":
		return 0.8 if act_t < Danca.LINK.get(act, 1.0) else 4.0
	return RUSH if rushing else WALK


func start_dash(_wish: Vector3) -> void:
	pass


func run_logic(d: float) -> void:
	## Shift: corre enquanto segurar. Ao soltar, um segundo ate poder de novo. No dominio, corre sempre.
	var moving := Vector2(cmd.move.x, cmd.move.y).length() > 0.2
	var was := rushing
	if home:
		rushing = moving
	elif rushing:
		if not cmd.hop:
			rushing = false
			charges = 0
			cool.dash = waits.dash
	elif cmd.hop and moving and (charges > 0 or remote):
		rushing = true
	if rushing and not was:
		brow = 1.0
		Sfx.ui("dash", -9, 0.05)
		Sfx.at("asa", global_position, -6, 1.5)
		Vfx.burst(World.me.biome.soil, World.me.on(global_position.x, global_position.z), 0.8, 6, 5)
		if n("veu"):
			veil()
	brow = maxf(brow - d * 2.5, 0)
	sprinting = rushing and moving and act == ""
	if not sprinting or not is_on_floor():
		return
	trail_t -= d
	if trail_t <= 0:
		trail_t = 0.55
		if n("veu"):
			veil()
	if World.me.skin(global_position) > -INF and World.me.wet_at(global_position):
		World.me.part("corpo%d" % slot, global_position, 0.55, 0.25)


func veil() -> void:
	var at := global_position + Vector3.UP * 0.6
	get_tree().create_timer(0.35, false).timeout.connect(func():
		Fx.boom(at, Color(1, 0.3, 0.75), 2.4)
		splash(at, 3, 22 * n("veu"), 3, 0.2))


func tread(p: Vector3, hard: float) -> void:
	if frozen and stroll <= 0 or not alive:
		return
	foley.step(p, hard)
	World.me.step(p, facing, 0.12, 0.26)
	if hard > 5 and World.me.biome.soil != "neve" and not World.me.wet_at(p):
		Vfx.puff(p + Vector3.UP * 0.06, Vector3(randf_range(-1, 1), 0.7, randf_range(-1, 1)) - velocity * 0.05, 0.05, 0.2 + hard * 0.012, 0.4, Vfx.MAT[World.me.biome.soil].dust)


func glide(d: float) -> bool:
	if cast_t >= 0:
		velocity.x = move_toward(velocity.x, 0, 60 * d)
		velocity.z = move_toward(velocity.z, 0, 60 * d)
		velocity.y -= GRAVITY * d
		return true
	if plunge:
		velocity.y = minf(velocity.y - GRAVITY * 1.5 * d, -16)
		var v := flat_look() * 7
		velocity.x = lerpf(velocity.x, v.x, 1 - exp(-4 * d))
		velocity.z = lerpf(velocity.z, v.z, 1 - exp(-4 * d))
		jump_buf = 0
		return true
	if act and act not in ["guarda", "crava"] and is_on_floor():
		var v := drive()
		if v != Vector3.INF:
			velocity.x = lerpf(velocity.x, v.x, 1 - exp(-20 * d))
			velocity.z = lerpf(velocity.z, v.z, 1 - exp(-20 * d))
			velocity.y -= GRAVITY * d
			return true
	return false


func drive() -> Vector3:
	## Avanco de cada golpe: o corpo vai junto com a lamina, sem atravessar quem esta na frente.
	var win: Array = Danca.CUT.get(act, [0, 0])
	var from: float = win[0] - 0.24
	if act_t < from or act_t > win[1]:
		return Vector3.INF
	var speed: float = {corte = 7.0, volta = 7.0, subida = 6.0, queda = 7.0, xis = 9.0, roda = 9.0, fura = 34.0, lua = 15.0}.get(act, 0.0)
	var gap := 9.0
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		var m := e.closest(chest()) - chest()
		if m.length() < gap and (m * Vector3(1, 0, 1)).normalized().dot(flat_look()) > 0.6:
			gap = maxf(m.length() - e.size * 0.5, 0.0)
	if gap < 1.7:
		return Vector3.ZERO
	if gap < 7 and act not in ["fura", "lua"]:
		speed *= 1.7
	return flat_look() * minf(speed, (gap - 1.2) * 16)


# ------------------------------------------------------------------ Golpes

func act_now() -> void:
	var d := get_physics_process_delta_time()
	home = is_instance_valid(realm) and realm.inside()
	run_logic(d)
	billows(d)
	if cast_t >= 0:
		casting(d)
		return
	beam(d)
	combo_t -= d
	if combo_t <= 0 and act == "":
		combo = 0
	if plunge:
		advance(d)
		if is_on_floor():
			land_blade()
		return
	advance(d)
	if act == "" and hold_t > 0 and ray_t < 0:
		hold_t -= d
		if hold_t <= 0 and is_on_floor():
			go_act("guarda")
	if ray_t >= 0:
		return
	var free: bool = act in ["", "guarda"] or act_t > Danca.LINK.get(act, 1.0)
	if cmd.fire and free:
		fire()
	elif cmd.lance and lance_ready() and free and not has("cao"):
		raise_hand()
	elif cmd.star and cool.star <= 0 and is_on_floor() and not is_instance_valid(realm) and not is_instance_valid(Dominio.now_) and not World.me is Dominio:
		star()
	elif free and act not in ["", "guarda"] and Vector2(cmd.move.x, cmd.move.y).length() > 0.3 and is_on_floor():
		# Quer andar: solta a pose e sai com a espada na mao.
		go_act("")


func go_act(id: String) -> void:
	act = id
	act_t = 0.0
	step_i = 0
	bitten.clear()
	if violet:
		vio.arc.clear()
	last_tip = Vector3.INF
	rate = Danca.TEMPO.get(id, 1.0) * (quick() if id not in ["guarda", "abre"] else 1.0)
	g.play(id)


func fire() -> void:
	## Proximo passo da danca. No ar, a lamina aponta para baixo e desce com o corpo.
	shots += 1
	hold_t = 3.2
	if not is_on_floor() and global_position.y - ground(global_position) > 1.6:
		plunge = true
		go_act("mergulho")
		velocity.y = maxf(velocity.y, 5.0)
		aim_t = 0.6
		Sfx.at("asa", chest(), 0, 1.25)
		return
	var list: Array = Danca.DENTRO if home else Danca.FORA
	var id: String = list[combo % list.size()]
	combo = (combo + 1) % list.size()
	combo_t = 0.9
	go_act(id)
	aim_t = (Danca.CUT[id][1] + 0.12) / rate
	track()
	if act_t == 0:
		Sfx.at("arm_tine", chest(), -6, 1.0)


func advance(d: float) -> void:
	if act == "":
		return
	var was := act_t
	act_t += d * rate
	var win: Array = Danca.CUT.get(act, [99, 0])
	if was < win[0] and act_t >= win[0]:
		whoosh()
		gear.slash()
	if act_t > win[0] and was < win[1]:
		sweep(maxf(was, win[0]), minf(act_t, win[1]))
		if violet and act_t >= win[1]:
			vio.loose(DMG[act] * 0.7)
	match act:
		"queda":
			if was < 0.45 and act_t >= 0.45:
				slam(3.6, 1.0)
		"lua":
			g.ghost_k = smoothstep(0.30, 0.95, act_t) * (1 - smoothstep(1.45, 1.9, act_t))
			if was < 1.21 and act_t >= 1.21:
				moonfall()
		"roda":
			if step_i == 0 and act_t > 0.62 or step_i == 1 and act_t > 0.98:
				step_i += 1
				if violet:
					vio.loose(DMG.roda * 0.7)
				bitten.clear()
				whoosh()
				ring_wave()
		"xis":
			if step_i == 0 and act_t > 0.76:
				step_i = 1
				if violet:
					vio.loose(DMG.xis * 0.7)
				bitten.clear()
				whoosh()
		"mergulho":
			return
	var keys: Array = Danca.keys(act)
	if act_t >= keys[-1][0]:
		g.ghost_k = 0
		act = ""
		g.act = ""


func whoosh() -> void:
	Sfx.at("espada", chest(), 0 if act not in ["queda", "lua"] else 6, {corte = 1.05, volta = 1.15, subida = 1.0, queda = 0.8, xis = 1.25, roda = 1.1, fura = 1.4, lua = 0.62}.get(act, 1.0))
	if act in ["fura", "queda"]:
		Sfx.at("raspa", chest(), -8, 1.4)
	if home and act in ["xis", "fura", "roda"]:
		var side := flat_look().cross(Vector3.UP)
		wave(flat_look().rotated(Vector3.UP, {xis = 0.12 if step_i == 0 else -0.12}.get(act, 0.0)), 2.2 if act != "fura" else 1.3, 30.0 if act != "fura" else 44.0)
		if act == "fura":
			World.me.gash(global_position + side * 0.2, global_position + flat_look() * 9, 1.1)


func sweep(a: float, b: float) -> void:
	## Caminho da lamina neste instante, lido direto da curva do golpe: nao depende dos quadros por segundo.
	if g.woven.is_empty() or g.own.n != g.act_n:
		return
	var far := Lua.BLADE + (1.5 if has("foice") else 0.75)
	var turn := Basis(Vector3.UP, yaw + PI)
	var tilt := Basis(turn.x, -pitch * 0.55)
	var n_ := maxi(int((b - a) / 0.02), 1)
	for i in n_ + 1:
		var q := Golpes.at(g.woven, lerpf(a, b, i / float(n_)))
		var root: Vector3 = global_position + Vector3.UP * (1.25 + q.j)
		var dir: Vector3 = tilt * (Basis(turn.y, q.s) * turn * Golpes.ray(q.az, q.el))
		var tip := root + dir * far
		if violet:
			vio.note(dir, root)
		cut(root, tip, (tip - last_tip).normalized() if last_tip != Vector3.INF else dir.cross(Vector3.UP))
		last_tip = tip


func cut(a: Vector3, b: Vector3, swept: Vector3) -> void:
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e in bitten or e.dead or e == carried:
			continue
		var m := e.closest(Geometry3D.get_closest_point_to_segment(e.mid(), a, b))
		var q := Geometry3D.get_closest_point_to_segment(m, a, b)
		var o := m - q
		o.y *= 0.45      # a lamina e larga: quem e baixo ou alto tambem leva
		if o.length() > (1.5 if has("foice") else 0.55) + e.size * 0.55:
			continue
		bitten.append(e)
		var at := m if not e.boss else q.lerp(m, 0.7)
		var heavy: bool = act in ["queda", "lua", "fura"]
		var skull := head_on(a, (b - a).normalized(), Lua.BLADE + 0.6, 1.5) == e
		if real():
			Feats.shot(skull)
		var out_ := (e.mid() - global_position) * Vector3(1, 0, 1)
		var dmg: float = DMG[act] * gear.mais.deep(e, out_.normalized())
		var shove := swept * (6.0 if not heavy else 10.0)
		if has("foice"):
			# A foice engancha: quem e cortado vem para perto.
			dmg *= 1.4
			shove = -out_.normalized() * clampf(out_.length() * 4.0, 0.0, 14.0)
		strike(e, dmg, shove + Vector3.UP * (8.0 if act == "subida" else 2.0), e.head_at() if skull else at, 1.0)
		gear.mais.shade(e, dmg, at)
		if is_instance_valid(e) and not e.dead and n("presa") and shots % 5 == 0 and not remote:
			e.chill(self, 0.8 + 0.5 * n("presa"))
		Fx.sparks(at, BLOOD, 18, 11, 0.07, 0.6, swept, 38)
		Fx.sparks(at, Color(1, 0.75, 0.7), 6, 16, 0.04, 0.22, swept, 24)
		Fx.hitstop(75 if heavy else 42)
		Fx.jolt(0.45 if heavy else 0.26)
		Sfx.at("impacto", at, 0, 1.25 if not heavy else 0.85)
		Sfx.at("osso", at, -7, 1.3)
	if is_instance_valid(Critters.me):
		Critters.me.harm_line(a, b)
	if in_court():
		(World.me as Trono).cleave(a, b, swept)
	else:
		var h := ray(a, b, 1)
		if h and "arvore%d" % h.collider.get_instance_id() not in bitten:
			bitten.append("arvore%d" % h.collider.get_instance_id())
			Vfx.impact(surface(h), h.position, h.normal, 1.4)
			World.me.thaw(h.position, 0.9)
			World.me.chop(h, DMG[act] * 1.2 * brawn(), swept)
			if surface(h) in ["pedra", "gelo", "metal"]:
				Fx.sparks(h.position, Color(1, 0.8, 0.5), 14, 9, 0.04, 0.35, h.normal, 50)
				Sfx.at("raspa", h.position, -4, 1.3)


func strike(e: Foe, dmg: float, push: Vector3, at: Vector3, proc: float) -> void:
	# Dentro do dominio tudo o que ela faz dobra.
	super(e, dmg * (2.0 if home else 1.0) * (1.25 if violet else 1.0), push, at, proc)


func slam(r: float, k: float) -> void:
	## A lamina bate no chao na frente dela.
	var at := global_position + flat_look() * 2.3
	var low := World.me.on(at.x, at.z)
	if absf(low.y - global_position.y) > 1.6:
		low.y = global_position.y
	splash(low + Vector3.UP * 0.6, r, 55 * k, 9, 0.4)
	World.me.raze(low, r, 90 * k * brawn())
	World.me.thaw(low, 1.8)
	Vfx.burst(World.me.biome.soil, low, 1.8, 16, 7)
	Fx.jolt(0.55)
	rumble(0.3, 0.7, 0.18)
	Sfx.at("martelo", low, 3, 1.15)
	Sfx.at("raspa", low, -2, 0.9)
	World.me.gash(global_position + flat_look() * 0.6, global_position + flat_look() * 4.2, 1.0)
	World.me.burst(low, 1.5)
	drops(low, 14, 8)
	if home:
		wave(flat_look(), 2.4, 28.0)


func land_blade() -> void:
	plunge = false
	var k := clampf(-fall_v / 26.0, 0.5, 1.4)
	go_act("crava")
	var p := global_position
	splash(p + Vector3.UP * 0.7, 3.6 + k, DMG.crava * k, 12, 1.0)
	World.me.raze(p, 3.5, 110 * k * brawn())
	Vfx.burst(World.me.biome.soil, World.me.on(p.x, p.z), 2.4, 22, 10)
	Fx.ring(p + Vector3.UP * 0.2, BLOOD, 3.6 + k, 0.35)
	Fx.jolt(0.7)
	Fx.hitstop(50)
	rumble(0.5, 1.0, 0.25)
	Sfx.at("martelo", p, 5, 0.95)
	Sfx.at("raspa", p, 0, 0.8)
	World.me.burst(p, 2.2)
	drops(p, 22, 10)
	if violet:
		vio.fan(p + Vector3.UP * 0.6, PackedVector3Array(range(61).map(func(i: int) -> Vector3: return Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 60))), DMG.crava * 0.7)
	if home:
		for i in 5:
			wave(flat_look().rotated(Vector3.UP, (i - 2) * 0.62), 1.7, 24.0)


func drops(p: Vector3, many: int, up: float) -> void:
	if home or in_court():
		Fx.sparks(p + Vector3.UP * 0.2, BLOOD, many, up, 0.07, 0.9, Vector3.UP, 38, -17)


# ------------------------------------------------------------------ So no dominio

func wave(dir: Vector3, w_: float, speed: float) -> void:
	## Crista de sangue que corre pelo chao do dominio.
	crest.append({p = global_position + dir * 1.8, v = dir * speed, w = w_, t = 0.0, bitten = []})


func ring_wave() -> void:
	World.me.burst(global_position, 3.0)
	drops(global_position + flat_look() * 2, 16, 8)


func billows(d: float) -> void:
	for i in range(crest.size() - 1, -1, -1):
		var c := crest[i]
		c.t += d
		c.p += c.v * d
		if not home or c.t > 1.0:
			crest.remove_at(i)
			continue
		World.me.roll(c)
		var fw := (c.v as Vector3).normalized()
		var side := fw.cross(Vector3.UP)
		if randf() < d * 30:
			drops(c.p + side * randf_range(-1, 1) * c.w, 3, 6)
		for e: Foe in get_tree().get_nodes_in_group("foe"):
			if e in c.bitten or e.dead:
				continue
			var o: Vector3 = e.closest(c.p + Vector3.UP * 0.8) - c.p
			if absf(o.dot(side)) < c.w * (1 + c.t) + e.size * 0.4 and absf(o.dot(fw)) < 1.2 and o.y < 3.2:
				c.bitten.append(e)
				strike(e, 34, fw * 9 + Vector3.UP * 4, c.p + o, 0.3)


func moonfall() -> void:
	## O fim da danca: a lamina de sangue no tamanho da do Rei cai inteira na frente dela.
	var dir := flat_look()
	var a := global_position + dir * 0.5
	var b := global_position + dir * (Lua.BLADE * Rei.S + 0.8)
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e.dead:
			continue
		var m := e.closest(Geometry3D.get_closest_point_to_segment(e.mid(), a, b))
		var q := Geometry3D.get_closest_point_to_segment(m, a, b)
		if Vector2(m.x - q.x, m.z - q.z).length() < 1.7 + e.size * 0.5 and m.y - q.y < 9 and e not in bitten:
			bitten.append(e)
			strike(e, DMG.lua, dir * 6 + Vector3.UP * 9, m, 1.0)
	World.me.gash(a, b, 2.0)
	for i in 6:
		var p := a.lerp(b, (i + 0.5) / 6.0)
		World.me.burst(p, 2.0)
		drops(p, 16, 15)
	if in_court():
		(World.me as Trono).cleave(a + Vector3.UP * 0.8, b + Vector3.UP * 0.8, dir.cross(Vector3.UP))
	Fx.hitstop(110)
	Fx.jolt(1.0)
	rumble(0.8, 1.0, 0.4)
	Fx.lamp(a.lerp(b, 0.4) + Vector3.UP * 2, Color(1, 0.12, 0.08), 18, 7, 0.4)
	Sfx.at("martelo", a, 9, 0.7)
	Sfx.at("splash", a.lerp(b, 0.3), 8, 0.5)
	Sfx.far("lamento", b, 0, 1.2)
	for s in [-1.0, 1.0]:
		wave(dir.rotated(Vector3.UP, s * 0.9), 3.0, 22.0)


# ------------------------------------------------------------------ Raio de sangue

func raise_hand() -> void:
	ray_t = 0.0
	ray_tick = 0.0
	hold_t = maxf(hold_t, 0.0)
	go_act("raio")
	rate = 2.3
	aim_t = 0.5
	track()
	ray_end = aim_at
	Sfx.at("raio_carga", chest(), 0, 1.5)


func beam(d: float) -> void:
	if ray_t < 0:
		return
	aim_t = maxf(aim_t, 0.25)
	ray_t += d
	if not cmd.lance or ray_t > RAY_LAST + RAY_UP or carried:
		var used := clampf((ray_t - RAY_UP) / RAY_LAST, 0.0, 1.0)
		ray_off()
		spend_lance(waits.lance * maxf(used, 0.2))
		if act == "raio":
			go_act("")
		return
	if ray_t < RAY_UP:
		return
	if ray_t - d < RAY_UP:
		Sfx.at("raio", chest(), 4, 1.15)
		Apex.heed(self, chest(), (aim_point() - chest()).normalized())
		Fx.jolt(0.35)
		kick += 0.02
	var from := g.palm_at()
	var dir := (aim_point() - from).normalized()
	# O jato tem peso: chega ao alvo em um instante, nao na hora.
	ray_end = ray_end.lerp(aim_at, 1 - exp(-16 * d))
	var to := (ray_end - from)
	var h := ray(chest(), chest() + to.normalized() * RAY_FAR, 1)
	var far: float = chest().distance_to(h.position) if h else RAY_FAR
	var end: Vector3 = from + to.normalized() * far
	if h:
		end = h.position
	ray_end = end
	Fx.shake = maxf(Fx.shake, 0.16)
	var here := end
	here.y = World.me.skin(end) if World.me.skin(end) > -INF else here.y
	if absf(here.y - end.y) < 0.6:
		World.me.part("raio%d" % slot, end, 0.9, 0.55)
	if randf() < d * 34:
		Fx.sparks(end, BLOOD, 5, 8, 0.07, 0.7, h.normal if h else -dir, 50, -16)
	ray_tick -= d
	if ray_tick > 0:
		return
	ray_tick = 0.12
	if h:
		World.me.chop(h, 16 * brawn(), dir)
		if randf() < 0.4:
			Vfx.impact(surface(h), end, h.normal, 0.8)
	if is_instance_valid(Critters.me):
		Critters.me.harm_line(from, end)
	var any := false
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e == carried or e.dead:
			continue
		var m := e.closest(Geometry3D.get_closest_point_to_segment(e.mid(), from, end))
		var q := Geometry3D.get_closest_point_to_segment(m, from, end)
		if q.distance_to(m) < 0.55 + e.size * 0.7:
			var skull := e.head_at().distance_to(Geometry3D.get_closest_point_to_segment(e.head_at(), from, end)) < e.head_r() * 1.1
			by = "lance"
			strike(e, 15, dir * 1.2, e.head_at() if skull else q, 0.25)
			Fx.sparks(q, BLOOD, 4, 7, 0.06, 0.4, -dir, 60)
			any = true
	by = ""
	gear.mais.trident(from, end, true)
	if home and any and randf() < 0.5:
		pillar(end)


func pillar(at: Vector3) -> void:
	## No dominio o teto responde ao raio: uma coluna fina cai onde ele acerta.
	var top := at + Vector3(randf_range(-1.5, 1.5), 24, randf_range(-1.5, 1.5))
	Fx.beam(top, at, Color(0.85, 0.02, 0.03), 0.22, 0.25)
	splash(at, 2.2, 12, 3, 0.0)
	World.me.burst(World.me.on(at.x, at.z), 1.0)


func ray_off() -> void:
	ray_t = -1
	if is_instance_valid(ray_):
		ray_.off()


func ray_show() -> void:
	## O desenho do raio acompanha a mao em todo quadro.
	gear.mais.ray_show()
	if ray_t < 0 or not alive:
		if ray_.core.visible or ray_.ball.visible:
			ray_.off()
		return
	var from := g.palm_at()
	if ray_t < RAY_UP:
		ray_.charge(from, 0.16 * smoothstep(0.08, RAY_UP, ray_t))
		return
	var x := ray_t - RAY_UP
	var thick := 0.15 * smoothstep(0, 0.10, x) * (1 - 0.5 * smoothstep(RAY_LAST - 0.6, RAY_LAST, x)) * (1.35 if home else 1.0) * (1 + 0.08 * sin(x * 43))
	ray_.lay(from, ray_end, thick, smoothstep(RAY_LAST - 0.7, RAY_LAST, x) * 0.6)
	ray_.charge(from, thick * 0.8)
	Sfx.bed("raio_som", -10)


# ------------------------------------------------------------------ Dominio

func star() -> void:
	go_act("abre")
	cast_t = 0.0
	hold_t = 3.0
	velocity = Vector3.ZERO
	aim_t = 0
	Sfx.at("coracao", chest(), 6, 0.9)
	Sfx.at("lamento", chest(), 0, 0.9)
	if not remote:
		Rede.tell("dominio", global_position)
	spread(global_position)


func spread(at: Vector3) -> void:
	realm = Dominio.new()
	realm.setup(self, at)
	get_parent_node_3d_().add_child(realm)


func get_parent_node_3d_() -> Node:
	return game if game else get_parent()


func mirror(what: String, a: Variant) -> void:
	if what == "dominio" and a is Vector3 and (a as Vector3).is_finite():
		if not is_instance_valid(realm) and alive:
			global_position = a
			cmd.star = false
			go_act("abre")
			cast_t = 0.0
			hold_t = 3.0
			spread(a)
		return
	if what == "dominio_fim":
		if is_instance_valid(realm):
			realm.finish()
		return
	super(what, a)


func steer(d: float) -> void:
	taps.erase("star")      # o dominio chega com o lugar certo, por "mirror"
	super(d)
	cmd.star = false


func casting(d: float) -> void:
	var was := cast_t
	cast_t += d
	act_t += d * rate
	if was < CAST and cast_t >= CAST:
		Fx.jolt(1.0)
		Fx.hitstop(90)
		rumble(0.8, 1.0, 0.5)
		Sfx.at("martelo", global_position, 8, 0.8)
		Sfx.at("splash", global_position, 8, 0.5)
		Fx.sparks(global_position + flat_look() * 0.5, BLOOD, 60, 13, 0.1, 1.2, Vector3.UP, 50, -16)
		if is_instance_valid(realm):
			realm.open()
	if cast_t > 1.75:
		cast_t = -1
		go_act("")


func domain_over() -> void:
	## O dominio acabou: so agora a recarga comeca a contar.
	home = false
	crest.clear()
	cool.star = waits.star
	combo = 0


func timers(d: float) -> void:
	super(d)
	if is_instance_valid(realm) and not realm.over:
		cool.star = waits.star


func star_off() -> void:
	# Ela nao tem o canhao da 2B: so larga o raio.
	star_t = -1.0
	hero.grab = 0
	ray_off()


func hit(dmg: float, from: Vector3, shove := 4.0, fire_ := false) -> void:
	if cast_t >= 0:
		return
	super(dmg, from, shove, fire_)


func bruise() -> void:
	# A armadura e o mergulho aguentam a queda.
	if plunge or act == "crava":
		return
	super()


# ------------------------------------------------------------------ Corpo

func animate(d: float) -> void:
	d = clampf(d, 0.0005, 0.033)
	var flat := Vector3(velocity.x, 0, velocity.z)
	if alive:
		if aim_t > 0 or act and act not in ["guarda", "abre"] and act_t < Danca.LINK.get(act, 9.0):
			facing = lerp_angle(facing, yaw + PI, 1 - exp(-22 * d))
		elif flat.length() > 0.6 and stroll <= 0 and cast_t < 0:
			facing = lerp_angle(facing, atan2(flat.x, flat.z), 1 - exp(-11 * d))
	hero.rotation.y = facing
	hero.drift = velocity
	g.vel = hero.basis.orthonormalized().inverse() * velocity
	g.ground = is_on_floor() or aboard != null or frozen and velocity.length() < 0.6
	g.fast = move_toward(g.fast, smoothstep(9.0, 12.5, flat.length()), d * 5)
	g.held = act not in ["", "guarda", "raio"] or hold_t > 0
	g.up_look = pitch
	g.aim_at = aim_at if aim_t > 0 or ray_t >= 0 else Vector3.INF
	g.cry = move_toward(g.cry, 1.0 if home or cast_t > 0.5 else 0.0, d * (1.4 if home or cast_t > 0.5 else 0.7))
	if act:
		g.act_t = act_t + Engine.get_physics_interpolation_fraction() * get_physics_process_delta_time() * rate
	else:
		g.act = ""
		g.ghost_k = maxf(g.ghost_k - d * 3, 0)
	var acc := hero.basis.orthonormalized().inverse() * ((flat - last_v) / maxf(d, 0.001))
	last_v = flat
	var p := hero.pose
	# Inclina na curva e no arranque.
	var goal := Vector2(clampf(acc.x * 0.004, -0.24, 0.24), clampf(acc.z * 0.003, -0.16, 0.20) * g.w.move)
	g.lean_v = g.lean_v.lerp(goal, 1 - exp(-7 * d))
	p.lean = Vector2(-g.lean_v.x * 0.6, 0)
	dip_v += (-p.dip * 190 - dip_v * 17) * d
	p.dip = clampf(p.dip + dip_v * d, -0.1, 0.42)
	p.flinch = lerpf(p.flinch, 0, 1 - exp(-8 * d))
	p.recoil = lerpf(p.recoil, 0, 1 - exp(-16 * d))
	momentum(d, flat)
	if alive:
		hero.flash(hurt * 0.6)
	else:
		farewell(d)
	foley.tick(d)
	g.gest = foley.gest
	g.gest_t = foley.gest_t
	g.gest_k = lerpf(g.gest_k, foley.weight(), 1 - exp(-10 * d))
	if stroll > 0:
		g.fast = 0
	g.solve(d)
	ray_show()
	scratch(d)


var scrape := 0.0


func scratch(d: float) -> void:
	## A ponta da espada risca o chao e abre a agua, como a do Rei.
	if not g.held or g.blade_b == Vector3.INF or g.was_b == Vector3.INF:
		return
	var p := g.blade_b
	var tip := (g.blade_b - g.was_b).length() / maxf(d, 0.001)
	if tip < 0.7 or tip > 200:
		return
	var skin := World.me.skin(p)
	var hard := clampf(tip / 45.0, 0, 1)
	scrape -= d
	if skin > -INF:
		if p.y > skin + 0.45:
			return
		World.me.part("ponta%d" % slot, p, lerpf(0.30, 0.85, hard), hard)
		if scrape <= 0:
			scrape = lerpf(0.14, 0.02, hard)
			Fx.sparks(Vector3(p.x, skin + 0.1, p.z), BLOOD if in_court() else Color(0.78, 0.94, 0.95), 2 + int(hard * 5), lerpf(2, 8, hard), 0.05, 0.7, Vector3.UP, 42, -14)
		return
	if p.y > World.me.h(p.x, p.z) + 0.30 or scrape > 0:
		return
	scrape = 0.03
	Fx.sparks(p, Color(1, 0.72, 0.4), 3, 5, 0.03, 0.3, Vector3.UP - velocity.normalized(), 40)
	if randf() < 0.12:
		Sfx.at("raspa", p, -12, 1.3)


func fall_apart(_d: float) -> void:
	pass


func farewell(d: float) -> void:
	## Queda: ela crava a espada, ajoelha, olha para cima e se desfaz em fumaca.
	if act != "adeus":
		ray_off()
		plunge = false
		cast_t = -1
		hero.flash(0)
		go_act("adeus")
		rate = 1.0
		Sfx.at("raspa", chest(), 0, 0.7)
	act_t += d
	g.act_t = act_t
	g.ground = true
	if act_t > 1.05 and act_t - d <= 1.05:
		Sfx.at("c_pedra", global_position, 0, 0.8)
		Fx.jolt(0.4)
	g.fade = clampf((act_t - 2.2) / 2.2, 0, 1)


func camera(d: float, at: Vector3) -> void:
	super(d, at)
	if act == "lua" or cast_t >= 0:
		arm.spring_length = lerpf(arm.spring_length, 8.4, 1 - exp(-6 * d))
	if sprinting:
		cam.fov = lerpf(cam.fov, Cfg.v.fov + 12.0, 1 - exp(-5 * d))
