class_name Rex
extends Player
## Rex: tita de magma. Socos, pedra rapida, salto carregado e Super Nova.

const PUNCH := [42.0, 42.0, 58.0, 110.0]
const HIT_AT := [0.18, 0.18, 0.22, 0.36]
const MOUTH := Vector3(0, 2.30, 0.30)   # fresta da boca no corpo parado
const LOAD := 1.4            # segundos ate a carga maxima do salto
const NOVA := 3.0
const NOVA_END := 3.95
const LAKE := 10.0           # segundos ate um lago evaporar
var g: Golem
var combo := 0
var combo_t := 0.0
var strike_in := -1.0        # tempo ate o soco acertar
var now := 0                 # golpe em andamento
var lunge := 0.0
var load_t := -1.0           # carga do salto; negativo quando solto
var leap_t := -1.0           # tempo no ar do salto; negativo no chao
var leap_k := 0.0
var bumped := []             # quem ja levou o encontrao deste salto ou investida
var trail: Array[Dictionary] = []   # pegadas acesas
var trail_n := 0.0
var melt_t := 0.0
var boil := 0.0              # tempo dentro do lago atual
var pool_i := -1
var steam_t := 0.0
var wet := false
var sol := MeshInstance3D.new()
var sol_mat := ShaderMaterial.new()
var path := MultiMeshInstance3D.new()
var goal_ring := MeshInstance3D.new()


func _init() -> void:
	super()
	g = hero as Golem
	label = "Rex"
	hp = 250
	max_hp = 250
	shown = 250
	wide = 0.75
	tall = 2.2
	bust = 1.85
	eye = 2.55
	over = 1.05
	zooms = [6.4, 5.6, 8.5]
	orbit = 2.2
	fireproof = true
	brace_ = 0.4
	base_hit = PUNCH[0]
	stride = 1.0
	bat = 0.07
	item_k = 1.2          # vida dos itens rende 20% a mais
	tough = 0.8           # e a pedra tira 20% de todo golpe
	waits.lance = 1.5
	waits.dash = 2.5
	charges = 1


func body() -> Hero:
	return Golem.new()


func _ready() -> void:
	foley.stone = true
	super()
	wire()
	var s := SphereMesh.new()
	s.radius = 1
	s.height = 2
	s.radial_segments = 48
	s.rings = 24
	sol.mesh = s
	sol_mat.shader = load("res://shaders/sol.gdshader")
	sol.material_override = sol_mat
	sol.top_level = true
	sol.visible = false
	# Trajeto do salto enquanto carrega.
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var dot := SphereMesh.new()
	dot.radius = 0.09
	dot.height = 0.18
	dot.radial_segments = 8
	dot.rings = 4
	mm.mesh = dot
	mm.instance_count = 40
	path.multimesh = mm
	path.top_level = true
	path.custom_aabb = AABB(Vector3.ONE * -2000, Vector3.ONE * 4000)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(1, 0.62, 0.2)
	path.material_override = glow
	var tor := TorusMesh.new()
	tor.inner_radius = 0.93
	tor.outer_radius = 1.0
	tor.rings = 40
	tor.ring_segments = 6
	goal_ring.mesh = tor
	goal_ring.material_override = glow
	goal_ring.top_level = true
	for n_: GeometryInstance3D in [sol, path, goal_ring]:
		n_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n_.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(n_)
	path.visible = false
	goal_ring.visible = false


func wire() -> void:
	g = hero as Golem
	g.floor_at = func(p: Vector3) -> float: return ground(p)
	g.stepped.connect(tread)
	leap_t = -1
	load_t = -1
	strike_in = -1


func max_charges() -> int:
	return 1 + n("capsula")


func bruise() -> void:
	pass


func ground(p: Vector3) -> float:
	## Chao debaixo de um ponto: terreno, ou a pedra em que ele esta em cima.
	var low := World.me.h(p.x, p.z)
	if global_position.y - low < 0.8:
		return low
	var h := ray(Vector3(p.x, global_position.y + 0.9, p.z), Vector3(p.x, global_position.y - 0.9, p.z), 1)
	return h.position.y if h else global_position.y


func look() -> Vector3:
	return -Basis.from_euler(Vector3(pitch, yaw, 0)).z


# ------------------------------------------------------------------ Socos

var force := 1.0          # Soco Carregado: quanto o proximo soco vale
var deep := false         # e se ele abre a fenda


func pace() -> float:
	if load_t >= 0:
		return 3.2
	return super() if strike_in < 0 else 5.5


func act_now() -> void:
	var d := get_physics_process_delta_time()
	combo_t -= d
	lunge -= d
	if combo_t <= 0:
		combo = 0
	if strike_in >= 0:
		strike_in -= d
		if strike_in < 0:
			punch(now)
	if leap_t >= 0:
		leap_t += d
		bump(2.3, 60 + 140 * leap_k, 14)
		if is_on_floor() and leap_t > 0.08:
			slam()
	if has("azul") or gear.mais.ember_t > 0:
		# Correntes trancadas ou virou brasa: nem soco, nem pedra.
		pass
	else:
		if has("carga2"):
			gear.mais.load_punch(d)
		elif cmd.fire and fire_t <= 0 and dash_t <= 0 and load_t < 0:
			fire()
		if cmd.lance and lance_ready() and load_t < 0 and fire_t <= 0.3:
			if has("tapa"):
				gear.slap()
			elif has("lanca"):
				gear.mais.throw_spear()
			else:
				toss()
	charge(d)
	if cmd.star and cool.star <= 0 and leap_t < 0 and is_on_floor():
		star()
	burn_trail(d)


func fire() -> void:
	## Proximo soco do combo: direita, esquerda, gancho e martelo.
	var rate := quick()
	now = combo
	combo = (combo + 1) % 4
	shots += 1
	g.swing(now, rate)
	strike_in = HIT_AT[now] / rate
	fire_t = g.act_len() * 0.9 / rate
	combo_t = fire_t + 0.7
	aim_t = fire_t + 0.35
	track()
	# Avanca um pouco; se ha alguem na frente, chega ate ele.
	lunge = strike_in
	Sfx.ui("soco", -9 if now < 3 else -5, 0.08)


func toss() -> void:
	## Pedra rapida: arranca um naco de magma do braco esquerdo e arremessa.
	spend_lance(waits.lance)
	aim_t = maxf(aim_t, 0.6)
	track()
	strike_in = -1
	fire_t = maxf(fire_t, 0.28)
	g.swing(1, 1.7)
	Sfx.ui("dash", -9)
	get_tree().create_timer(0.1, false).timeout.connect(func():
		if not alive:
			return
		var hand := g.skel.global_transform * g.skel.get_bone_global_pose(g.skel.find_bone("hand.L")).origin
		if ray(chest(), hand, 1):
			hand = chest()
		Fx.hue = g.hue
		var s := Pedra.new()
		s.who = self
		get_parent().add_child(s)
		s.global_position = hand
		s.old = hand
		s.vel = (aim_point() - hand).normalized() * 62
		Apex.heed(self, hand, s.vel.normalized(), 62.0)
		kick += 0.012
		Sfx.ui("soco", -8, 0.1)
		Vfx.puff(hand, s.vel * 0.1, 0.15, 0.6, 0.3, Color.WHITE, true)
		Fx.hue = 0)


func warm_up(e: Foe, b: float) -> void:
	## Pegadas acesas: mantem o fogo, sem somar.
	if violet or has("negra"):
		ignite(e, b)
	else:
		e.burn = maxf(e.burn, b * fire_k())


func reach_out() -> Vector3:
	var f := Basis(Vector3.UP, yaw) * Vector3.FORWARD
	var gap := 7.0
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		var m := e.closest(chest()) - chest()
		if m.length() < gap and m.normalized().dot(look()) > 0.75:
			gap = maxf(m.length() - e.size * 0.9, 0.1)
	if gap < 1.9:
		return Vector3.ZERO
	return f * (6.0 if gap > 6.5 else 15.0)


func punch(i: int) -> void:
	var dir := look()
	var big := i == 3
	var c := chest() + dir * 1.8
	if big:
		var f := Basis(Vector3.UP, yaw) * Vector3.FORWARD
		c = global_position + f * 2.2 + Vector3.UP * 0.5
	var r := (4.4 if big else 2.1) * gear.mais.wide()
	var got := caught(c, r)
	var dmg: float = PUNCH[i] * (1.5 if violet else 1.0) * force
	var skull := head_on(chest(), dir, 4.5, 1.7)
	if real() and not got.is_empty():
		Feats.shot(skull in got)
	for e: Foe in got:
		var at := e.closest(c)
		if e.boss:
			at = c.lerp(at, 0.3)
		strike(e, dmg, dir * [7.0, 7.0, 5.0, 10.0][i] + Vector3.UP * [1.0, 1.0, 9.0, 5.0][i], at, 1.0)
		if is_instance_valid(e) and not e.dead:
			ignite(e, dmg * 0.4 * power)
			if n("presa") and shots % 5 == 0:
				if not remote:
					e.chill(self, 0.8 + 0.5 * n("presa"))
		Fx.sparks(at, Color(1, 0.7, 0.3), 14, 10, 0.08, 0.4, dir, 50)
	if is_instance_valid(Critters.me):
		Critters.me.harm(c, r)
	var fist := g.skel.global_transform * g.skel.get_bone_global_pose(g.skel.find_bone(["hand.R", "hand.L", "hand.R", "hand.R"][i])).origin
	for k in 5:
		Vfx.puff(fist, dir * randf_range(3, 8) + Vfx.around(Vector3.UP, 1.0) * 1.5, 0.1, randf_range(0.2, 0.42), randf_range(0.22, 0.4), Color.WHITE, true, 3.0, 2.0)
	if big:
		var low := World.me.on(c.x, c.z)
		if absf(low.y - global_position.y) > 2:
			low = c
		World.me.raze(c, r, dmg * brawn())
		World.me.chip(c, r, dmg * brawn())
		World.me.thaw(low, 2.8)
		Vfx.burst(World.me.biome.soil, low, 2.4, 20, 9)
		Vfx.flames(low, 1.5, 9, 6)
		Fx.ring(low + Vector3.UP * 0.2, Fx.EMBER, r, 0.4)
		Fx.lamp(low + Vector3.UP, Fx.EMBER, 12, 6, 0.35)
		Fx.jolt(0.7)
		Sfx.at("martelo", c, 8, 1.0)
		gear.quake(low)
		if deep:
			gear.mais.rift(global_position, Basis(Vector3.UP, yaw) * Vector3.FORWARD)
		Sfx.at("stomp", c, -2, 0.85)
	else:
		var h := ray(chest(), chest() + dir * 3.4, 1)
		if h:
			Vfx.impact(surface(h), h.position, h.normal, 2.0)
			World.me.thaw(h.position, 1.2)
			World.me.chop(h, dmg * brawn(), dir)
			Sfx.at("thump", h.position, 2, 0.8)
			Fx.jolt(0.25)
	if not got.is_empty():
		Fx.hitstop(85 if big else 45)
		Fx.jolt(0.55 if big else 0.3)
		Sfx.at("impacto", c, 2, [1.0, 1.05, 0.9, 0.7][i])
	force = 1.0
	deep = false


func caught(c: Vector3, r: float) -> Array:
	## Quem esta dentro de uma esfera: pelo corpo fisico ou pelo ponto mais perto.
	var out := []
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = SphereShape3D.new()
	q.shape.radius = r
	q.transform.origin = c
	q.collision_mask = 4
	for x in get_world_3d().direct_space_state.intersect_shape(q, 24):
		if x.collider is Foe and not x.collider.dead and x.collider not in out:
			out.append(x.collider)
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e not in out and e.closest(c).distance_to(c) < r + e.size * 0.6:
			out.append(e)
	return out


func bump(r: float, dmg: float, force: float) -> void:
	for e: Foe in caught(chest(), r):
		if e in bumped:
			continue
		bumped.append(e)
		var out := (e.mid() - chest()).normalized()
		strike(e, dmg, (velocity.normalized() + out).normalized() * force + Vector3.UP * 5, e.closest(chest()), 1.0)
		if is_instance_valid(e) and not e.dead:
			ignite(e, dmg * 0.35 * power)
		Fx.hitstop(40)
		Fx.jolt(0.4)
		Sfx.at("impacto", chest(), 2, 0.9)


# ------------------------------------------------------------------ Salto

func charge(d: float) -> void:
	var can: bool = leap_t < 0 and charges > 0
	if cmd.hop and can and (load_t >= 0 or coyote > 0):
		if load_t < 0:
			load_t = 0
			Sfx.ui("charge", -14)
		load_t = minf(load_t + d * (1.4 if has("meteoro") else 1.0), LOAD)
		aim_t = maxf(aim_t, 0.15)
		fire_t = maxf(fire_t, 0.05)
		if load_t >= LOAD:
			Fx.shake = maxf(Fx.shake, 0.2)
		preview()
	elif load_t >= 0:
		if can and not cmd.hop:
			leap()
		load_t = -1
	path.visible = load_t >= 0
	goal_ring.visible = load_t >= 0


func shoot() -> Vector3:
	var k := smoothstep(0, LOAD, load_t)
	var dir := (look() + Vector3.UP * 0.65).normalized()
	dir.y = maxf(dir.y, 0.32)
	# Alcance cresce com o quadrado da saida: 20% mais curto pede raiz de 0,8.
	return dir.normalized() * lerpf(14, 46, k) * (sqrt(0.8) if has("verde") else sqrt(1.2) if has("branca") else 1.0)


func preview() -> void:
	var p := global_position + Vector3.UP * 0.3
	var v := shoot()
	var mm := path.multimesh
	var end := false
	for i in 40:
		if not end:
			for j in 2:
				var next := p + v * 0.05
				v.y -= GRAVITY * 0.05
				var h := ray(p, next, 1)
				p = h.position if h else next
				if h:
					end = true
					break
		var fly: bool = not end and i > 0
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (lerpf(1.3, 0.7, i / 40.0) if fly else 0.0001)), p))
	var k := load_t / LOAD
	goal_ring.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, World.me.up(p.x, p.z))).scaled(Vector3(1, 0.4, 1) * (3.0 + 3.0 * k)), p + Vector3.UP * 0.12)


func leap() -> void:
	leap_k = load_t / LOAD
	charges -= 1
	if cool.dash <= 0:
		cool.dash = waits.dash
	velocity = shoot()
	leap_t = 0
	bumped.clear()
	jump_buf = 0
	coyote = 0
	fall_v = 0
	facing = atan2(velocity.x, velocity.z)
	var low := global_position
	Vfx.burst(World.me.biome.soil, World.me.on(low.x, low.z), 1.4 + 2 * leap_k, 10 + int(16 * leap_k), 6)
	Vfx.flames(low, 0.9 + leap_k, 8, 5)
	World.me.thaw(low, 1.6 + 1.4 * leap_k)
	Fx.ring(low + Vector3.UP * 0.2, Fx.EMBER, 2.5 + 3 * leap_k, 0.35)
	Fx.jolt(0.3 + 0.4 * leap_k)
	Sfx.at("salto_t", low, 1 + 5 * leap_k, 1.0)
	if n("veu"):
		sap_boom()
	foley.jump(false)
	Sfx.at("stomp", low, -4 + 4 * leap_k, 1.2)


func glide(d: float) -> bool:
	if leap_t >= 0 and dash_t <= 0:
		jump_buf = 0
		var wish := Basis(Vector3.UP, yaw) * Vector3(cmd.move.x, 0, cmd.move.y)
		velocity += wish * 9 * d
		velocity.y -= GRAVITY * d
		trail_t -= d
		if trail_t <= 0:
			trail_t = 0.05
			Vfx.puff(global_position + Vector3.UP * 0.9 + Vfx.around(Vector3.UP, 1.5) * 0.5, velocity * 0.55, 0.25, randf_range(0.2, 0.42), 0.35, Color.WHITE, true, 1.5, 1.0)
		return true
	if lunge > 0 and is_on_floor() and dash_t <= 0:
		var v := reach_out()
		velocity.x = lerpf(velocity.x, v.x, 1 - exp(-22 * d))
		velocity.z = lerpf(velocity.z, v.z, 1 - exp(-22 * d))
		return true
	return false


func slam() -> void:
	## Chegada do salto: cratera de fogo, maior quanto mais carregado.
	var k := leap_k
	leap_t = -1
	g.w.land = 1.0
	var p := global_position
	var big := 1.4 if has("meteoro") else 1.0
	var r := (3.5 + 4 * k) * big
	velocity *= 0.2
	bumped.clear()
	splash(p + Vector3.UP * 0.8, r, (60 + 140 * k) * big, 13, 1.0)
	for e: Foe in caught(p + Vector3.UP, r):
		ignite(e, (24 + 40 * k) * power)
	if is_instance_valid(Critters.me):
		Critters.me.harm(p, r)
	World.me.thaw(p, r * 0.8)
	Vfx.burst(World.me.biome.soil, p, 1.8 + 2.4 * k, 18 + int(20 * k), 12)
	Vfx.flames(p, 1.4 + 1.2 * k, 12, 7)
	Vfx.mark(p, World.me.up(p.x, p.z), 2.0 + 2.2 * k)
	for i in 4 + int(5 * k):
		var a := i * TAU / (4 + int(5 * k)) + randf() * 0.4
		Vfx.fire(p + Vector3(cos(a), 0, sin(a)) * r * randf_range(0.35, 0.7), 0.7, 1.5, 0)
	Fx.ring(p + Vector3.UP * 0.2, Fx.EMBER, r, 0.4)
	Fx.lamp(p + Vector3.UP, Fx.EMBER, 14, 6 + 5 * k, 0.4)
	Fx.jolt(0.6 + 0.6 * k)
	Fx.hitstop(int(30 + 40 * k))
	Sfx.at("boom", p, -4 + 7 * k, 1.1 - 0.3 * k)
	Sfx.at("stomp", p, 2, 0.8)
	fall_v = 0


func landed() -> void:
	if leap_t >= 0:
		slam()
		return
	var hard := clampf(-fall_v / 30, 0, 1)
	g.w.land = maxf(g.w.land, 0.35 + hard)
	Fx.jolt(0.15 + hard * 0.6)
	foley.land(hard)
	var p := World.me.on(global_position.x, global_position.z)
	Vfx.burst(World.me.biome.soil, p, 0.9 + hard * 2.4, int(4 + hard * 20), 8 + int(hard * 9))
	World.me.thaw(global_position, 1.2 + hard * 1.5)
	fall_v = 0


func start_dash(_wish: Vector3) -> void:
	## Rex nao arranca: o Shift dele e o salto.
	pass


func jet(_t: float) -> void:
	pass


func elbow_room(_d: float) -> void:
	pass


# ------------------------------------------------------------------ Super Nova

func star() -> void:
	cool.star = waits.star
	star_t = 0
	dash_t = 0
	load_t = -1
	strike_in = -1
	path.visible = false
	goal_ring.visible = false
	sol.scale = Vector3.ONE * 0.01
	motes = 0
	Sfx.ui("sol_carga", 4, 0)


func star_off() -> void:
	star_t = -1
	sol.visible = false
	g.nova = -1


func star_step(d: float) -> void:
	if cmd.dash and charges > 0 and star_t < NOVA:
		star_off()
		cool.star = 3.0
		return
	velocity = Vector3(move_toward(velocity.x, 0, 60 * d), velocity.y - GRAVITY * d, move_toward(velocity.z, 0, 60 * d))
	move_and_slide()
	satellite(d)
	soak(d)
	if not alive:
		star_off()
		return
	var was := star_t
	star_t += d
	melt_t -= d
	if star_t < NOVA and melt_t <= 0:
		melt_t = 0.2
		World.me.thaw(global_position, 1.5 + star_t * 1.4)
	if was < NOVA and star_t >= NOVA:
		var s := Star.new()
		s.who = self
		var far := 28.0 if has("sol") else 14.0
		s.radius = far
		s.glare = 3.5 if far < 20 else 6.5
		s.force = 1.5 if has("sol") else 1.0
		get_parent().add_child(s)
		s.global_position = global_position + Vector3.UP * 1.3
		s.blast()
		for e: Foe in caught(global_position + Vector3.UP, far):
			ignite(e, 90 * power)
		if has("novas"):
			get_tree().create_timer(1.0, false).timeout.connect(second)
		sol.visible = false
		kick += 0.06
	if star_t >= NOVA_END:
		star_off()


func second() -> void:
	## Supernova Gemea.
	if not alive:
		return
	var s := Star.new()
	s.who = self
	s.radius = 14
	s.glare = 3.4
	s.force = 0.5
	get_parent().add_child(s)
	s.global_position = global_position + Vector3.UP * 1.3
	Fx.hue = g.hue
	s.blast()
	Fx.hue = 0


func _physics_process(d: float) -> void:
	Fx.hue = g.hue
	super(d)
	Fx.hue = 0


func _process(d: float) -> void:
	Fx.hue = g.hue
	super(d)
	Fx.hue = 0


func nova_show(d: float) -> void:
	if star_t < 0:
		return
	g.nova = star_t / NOVA if star_t < NOVA else 1.2
	if star_t >= NOVA:
		return
	var k := star_t / NOVA
	var c := get_global_transform_interpolated().origin + Vector3.UP * 1.25
	sol.visible = true
	sol.global_position = c
	# Cresce em pulsos e treme perto do fim.
	var s := lerpf(0.25, 2.9, smoothstep(0, 1, k)) * (1 + 0.04 * sin(star_t * lerpf(9, 40, k)))
	sol.scale = Vector3.ONE * s
	sol.rotation.y += d * (1 + 3 * k)
	sol_mat.set_shader_parameter("power", k)
	sol_mat.set_shader_parameter("hue", float(g.hue))
	Fx.shake = maxf(Fx.shake, 0.5 * k * k)
	motes -= d
	if motes > 0:
		return
	motes = lerpf(0.06, 0.014, k)
	var o := c + Vfx.around(Vector3.UP, 1.4) * randf_range(3, 5 + 3 * k)
	Fx.beam(o, o.lerp(c, 0.4), Fx.EMBER.lerp(Fx.GOLD, randf()), 0.03 + 0.04 * k, 0.16)
	if randf() < 0.3:
		Fx.lamp(c, Color(1, 0.62, 0.25), 9 + 9 * k, 3 + 8 * k, 0.14)
	if randf() < 0.35:
		# Linguas de plasma saltando da superficie.
		var out := Vfx.around(Vector3.UP, 1.6)
		Vfx.puff(c + out * s, out * 3.0 + Vector3.UP * 2, 0.15, 0.7, 0.5, Color.WHITE, true, 1.5, 2.0)


# ------------------------------------------------------------------ Fogo, agua e lava

func tread(i: int, p: Vector3) -> void:
	## Cada apoio deixa uma pegada em chamas por 1,5 s.
	if not alive or not World.me:
		return
	var foot_ := i > 1
	var y := World.me.h(p.x, p.z)
	if World.me.level(p) > y + 0.02 and World.me.biome.lake != "magma":
		Vfx.puff(p + Vector3.UP * 0.4, Vector3(0, 2.2, 0), 0.2, 1.0, 1.1, Color(0.93, 0.95, 0.97), false, 0.9, 1.0)
		World.me.step(p, facing, 0.4, 0.5)
	else:
		World.me.step(p, facing, 0.42 if foot_ else 0.36, 0.62 if foot_ else 0.4)
		if absf(p.y - y) < 0.35:
			Vfx.fire(p, 0.42 if foot_ else 0.34, 1.5, 0, 0.42)
			trail.append({p = Vector3(p.x, y, p.z), t = 1.5})
			gear.mais.trod(Vector3(p.x, y, p.z))
	var fast := Vector2(velocity.x, velocity.z).length()
	foley.step(p, fast)
	Fx.jolt(0.05 if fast < 7 else 0.09)


func burn_trail(d: float) -> void:
	for e in trail:
		e.t -= d
	trail = trail.filter(func(e): return e.t > 0)
	melt_t -= d
	if melt_t <= 0 and is_on_floor():
		melt_t = 0.25
		World.me.thaw(global_position, 1.25)
	trail_n -= d
	if trail_n > 0:
		return
	trail_n = 0.25
	for f: Foe in get_tree().get_nodes_in_group("foe"):
		if f.flies():
			continue
		for e in trail:
			if f.global_position.distance_to(e.p) < 0.6 + 0.6 * f.size:
				warm_up(f, 12 * power)
				break


const FORCE := 34.0       # segundos ate o corpo dele nao aguentar o calor
var core_ := 0.0          # super nova forcada pelo calor, 0 a 1
var cooling := false
var steam_n := 0.0


func swelter(d: float, out: bool) -> void:
	## Calor extremo nao fere o Rex: vira uma super nova que ele nao controla.
	if World.me.biome.peril != "calor":
		super(d, out)
		return
	peril = peril + d if out else 0.0
	steam_n -= d
	if out and peril > 10:
		if core_ == 0:
			Sfx.ui("sol_carga", 2, 0)
		cooling = false
		core_ = minf(core_ + d / FORCE, 1)
		safe_t = 0
		if steam_n <= 0:
			steam_n = lerpf(0.5, 0.08, core_)
			var c := chest()
			Fx.sparks(c, Color(1, 0.65, 0.2), 4 + int(8 * core_), 4 + 7 * core_, 0.07, 0.8, Vector3.UP, 100, 1)
			if randf() < 0.35:
				Sfx.at("crepita", c, -8 + 8 * core_, 1.3 - 0.5 * core_)
			if core_ > 0.55 and randf() < 0.3:
				Sfx.at("r_grunhido", c, 0, 0.9)
				hero.pose.flinch = 0.7
		if core_ >= 1:
			erupt()
	elif core_ > 0:
		if not cooling:
			# Voltou a tempo: segura a explosao, mas gasta a Super Nova.
			cooling = true
			cool.star = waits.star
			Sfx.ui("vapor", 2, 0)
			hud.say("Super Nova contida")
		core_ = maxf(core_ - d / 1.5, 0)
		if steam_n <= 0:
			steam_n = 0.03
			var o := Vfx.around(Vector3.UP, 1.4)
			Vfx.puff(chest() + o * 0.5, o * 4 + Vector3.UP * 3, 0.3, 1.8, 1.4, Color(0.94, 0.96, 0.98), false, 1.4, 1.2)


func erupt() -> void:
	## Forte demais ate para ele.
	core_ = 0
	sol.visible = false
	var s := Star.new()
	s.who = self
	s.radius = 34
	s.glare = 9.0
	s.force = 4.0
	get_parent().add_child(s)
	s.global_position = global_position + Vector3.UP * 1.3
	s.blast()
	Fx.hitstop(200)
	hp = 0
	perish()


func heat_show(d: float) -> void:
	g.strain = core_ if not cooling else 0.0
	if core_ <= 0 or star_t >= 0:
		if star_t < 0 and core_ <= 0:
			sol.visible = false
		return
	var c := get_global_transform_interpolated().origin + Vector3.UP * 1.25
	sol.visible = true
	sol.global_position = c
	sol.scale = Vector3.ONE * (lerpf(0.2, 3.3, core_ * core_) * (1 + 0.06 * sin(peril * lerpf(8, 44, core_))))
	sol.rotation.y += d * (1 + 4 * core_)
	sol_mat.set_shader_parameter("power", core_)
	sol_mat.set_shader_parameter("hue", float(g.hue))
	Fx.shake = maxf(Fx.shake, 0.45 * core_ * core_)
	motes -= d
	if motes <= 0 and not cooling:
		motes = lerpf(0.12, 0.016, core_)
		var o := c + Vfx.around(Vector3.UP, 1.4) * randf_range(3, 7)
		Fx.beam(o, o.lerp(c, 0.4), Fx.EMBER.lerp(Fx.GOLD, randf()), 0.03 + 0.05 * core_, 0.16)


func regen() -> float:
	return 0.0 if wet else super()


func soak(d: float) -> void:
	var w := World.me
	var i := w.lake_at(global_position)
	wet = false
	steam_t -= d
	var wash := w.drench(global_position + Vector3.UP * 0.6)
	if wash > 0:
		# Agua corrente apaga a brasa: a queda castiga, o riacho queima menos.
		wet = true
		if not (game and game.safe()):
			hp -= d * (15.0 if wash == 2 else 4.0)
			hurt = maxf(hurt, 0.5)
			safe_t = 0
			low_life = false
			perish()
		if steam_t <= 0:
			steam_t = 0.05 if wash == 2 else 0.1
			var at := global_position + Vector3(randf_range(-0.9, 0.9), randf_range(0.6, 2.2), randf_range(-0.9, 0.9))
			Vfx.puff(at, Vector3(randf_range(-1, 1), 3.4, randf_range(-1, 1)), 0.3, 1.5, 1.3, Color(0.93, 0.95, 0.97), false, 0.8, 1.0)
			if randf() < 0.14:
				Sfx.at("vapor", at, -8, 1.2)
		return
	if i < 0:
		boil = maxf(boil - d * 2, 0)
		if not w.at_sea(global_position):
			return
		# O mar inteiro ele nao seca: so perde vida e solta vapor.
		wet = true
		if not (game and game.safe()):
			hp -= d
			safe_t = 0
			low_life = false
			perish()
		if steam_t <= 0:
			steam_t = 0.12
			var at := global_position + Vector3(randf_range(-0.8, 0.8), 0.3, randf_range(-0.8, 0.8))
			Vfx.puff(at, Vector3(randf_range(-0.4, 0.4), 2.4, randf_range(-0.4, 0.4)), 0.2, 1.0, 1.3, Color(0.93, 0.95, 0.97), false, 0.8, 1.0)
			if randf() < 0.1:
				Sfx.at("vapor", at, -14, 1.4)
		return
	if w.biome.lake == "magma":
		# Em casa: a lava devolve 1 de vida por segundo.
		mend(d)
		if steam_t <= 0:
			steam_t = 0.35
			Fx.sparks(global_position + Vector3.UP * 0.4, Color(1, 0.7, 0.25), 6, 3, 0.06, 0.9, Vector3.UP, 45, 1.5)
		return
	if i != pool_i:
		pool_i = i
		boil = 0
	wet = true
	boil = minf(boil + d, LAKE * 0.6) if i in w.fed else boil + d   # a cachoeira nao deixa secar
	if not (game and game.safe()):
		hp -= d
		safe_t = 0
		low_life = false
		perish()
	if steam_t <= 0:
		# Quanto mais tempo dentro, mais o lago inteiro ferve.
		var k := boil / LAKE
		steam_t = lerpf(0.16, 0.05, k)
		var q := w.lakes[i]
		var o := Vector2.from_angle(randf() * TAU) * sqrt(randf()) * lerpf(1.2, q.z * 0.8, k)
		var c := Vector2(global_position.x, global_position.z).lerp(Vector2(q.x, q.y), k)
		var at := Vector3(c.x + o.x, q.w + 0.2, c.y + o.y)
		Vfx.puff(at, Vector3(randf_range(-0.4, 0.4), randf_range(1.8, 3.2), randf_range(-0.4, 0.4)), 0.2, randf_range(0.8, 1.4) * (1 + k), randf_range(1.0, 1.7), Color(0.93, 0.95, 0.97), false, 0.8, 1.0)
		w.ripple(at, 0.5 + k)
		if randf() < 0.12:
			Sfx.at("vapor", at, -14 + 8 * k, 1.4)
	if boil >= LAKE:
		boil = 0
		w.dry(i)


# ------------------------------------------------------------------ Corpo

func animate(d: float) -> void:
	d = clampf(d, 0.0005, 0.033)
	var flat := Vector3(velocity.x, 0, velocity.z)
	if alive:
		if aim_t > 0 and star_t < 0 and leap_t < 0:
			facing = lerp_angle(facing, yaw + PI, 1 - exp(-20 * d))
		elif flat.length() > 0.6:
			facing = lerp_angle(facing, atan2(flat.x, flat.z), 1 - exp(-10 * d))
	hero.rotation.y = facing
	hero.drift = velocity
	g.vel = hero.basis.orthonormalized().inverse() * velocity
	# Na cela e na capsula ele esta preso, nao caindo: fica de pe, respirando.
	g.ground = is_on_floor() and leap_t < 0 or star_t >= 0 or aboard != null or frozen and velocity.length() < 0.6
	g.leap = leap_t >= 0
	g.loading = load_t >= 0
	g.load_ = maxf(load_t, 0) / LOAD
	g.ram = dash_t > 0
	g.up_look = pitch
	if star_t < 0:
		g.nova = -1
	nova_show(d)
	heat_show(d)
	var acc := (flat - last_v) / maxf(d, 0.001)
	last_v = flat
	var side := (hero.basis.orthonormalized().inverse() * acc).x
	var p := hero.pose
	p.lean = p.lean.lerp(Vector2(clampf(-side * 0.003, -0.2, 0.2), 0), 1 - exp(-6 * d))
	p.flinch = lerpf(p.flinch, 0, 1 - exp(-8 * d))
	p.recoil = lerpf(p.recoil, 0, 1 - exp(-16 * d))
	momentum(d, flat)
	if alive:
		g.fire_k = lerpf(g.fire_k, 0.3 if wet else 1.0, 1 - exp(-3 * d))
		g.heat_k = lerpf(g.heat_k, 0.12 if cooling and core_ > 0 else (0.55 if wet else 1.0 + core_ * 1.5), 1 - exp(-(9 if cooling and core_ > 0 else 3) * d))
		hero.flash(hurt * 0.6)
	else:
		if g.dying < 0:
			g.dying = 0
			star_off()
			path.visible = false
			goal_ring.visible = false
			hero.flash(0)
			g.ground = true
			Sfx.at("growl", global_position, 4, 0.6)
			Vfx.flames(chest(), 1.2, 10, 4)
		var was := g.dying
		g.dying += d
		g.ground = true
		if was < 1.25 and g.dying >= 1.25:
			Sfx.at("stomp", global_position, 2, 0.7)
			Fx.jolt(0.6)
			Vfx.burst(World.me.biome.soil, World.me.on(global_position.x, global_position.z), 2.4, 14, 12)
		g.fire_k = maxf(g.fire_k - d * 0.45, 0)
		g.heat_k = maxf(g.heat_k - d * 0.3, 0.06)
		if randf() < d * 6:
			Vfx.puff(chest() - Vector3.UP * 0.9, Vector3(randf_range(-0.3, 0.3), 1.5, randf_range(-0.3, 0.3)), 0.2, 0.9, 1.6, Color(0.2, 0.18, 0.18), false, 0.8, 0.8)
	foley.tick(d)
	g.gest = foley.gest
	g.gest_t = foley.gest_t
	g.gest_k = lerpf(g.gest_k, foley.weight(), 1 - exp(-12 * d))
	g.solve(d)
	g.chains(d)


func camera(d: float, at: Vector3) -> void:
	super(d, at)
	if load_t >= 0:
		arm.spring_length = lerpf(arm.spring_length, 7.6, 1 - exp(-5 * d))
	if leap_t >= 0:
		cam.fov = lerpf(cam.fov, Cfg.v.fov + 10, 1 - exp(-6 * d))
