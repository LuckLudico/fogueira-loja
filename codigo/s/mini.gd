class_name Mini
extends Node3D
## Filhote de dragao do Ovo: voa ao lado, cospe fogo em quem chega perto e vira mochila quando o dono esta caindo.

const S := 0.125                      # tamanho em relacao ao dragao grande
const TALL := 2.95
const SPAN := 2.0
const NEAR := 15.0                    # raio que ele protege
const NEAR_BARE := 26.0
var who: Player
var rig := Rig.new()
var neck: Array[Node3D] = []
var tails: Array[Node3D] = []
var wings: Array[Dictionary] = []
var skinw := ArrayMesh.new()
var mat: ShaderMaterial
var fold := 0.0
var fold_w := 0.0
var flap := randf() * 6
var beat_k := 1.0
var beat_w := 1.0
var glide := 0.0
var grip_r := 1.35
var bare := false                     # so osso: voltou com o dono
var back := false                     # agarrado nas costas
const RIDE := 90.0                    # segundos nas costas
var ride_t := 0.0
var heal := 0.0
var grab := 0.0                       # 0 solto, 1 colado nas costas
var state := "siga"
var clock := 0.0
var air := true
var vel := Vector3.ZERO
var yaw := 0.0
var last_yaw := 0.0
var lean := Vector2.ZERO
var prey_: Foe
var rest := 0.0
var tick := 0.0
var gape := 0.1
var gaze := Vector2.ZERO              # subida e giro do pescoco
var gaze_w := Vector2.ZERO
var ray_: Raio
var jet: AudioStreamPlayer3D
var push_t := 0.0                     # batida forte de pulo
var limp: Limp
var eyes: MeshInstance3D
var seat := 0.0
var perch := 0.0                      # 0 solto, 1 agachado em cima de alguem
var flop := 0.0                       # 1 = de barriga para cima
var squint := 0.0                     # olhos quase fechados
var honra: World                      # mundo em que se despediu dos irmaos: +25% de dano ali
var luto := 0.0
var small := 1.0                      # encolhe para caber na capsula


func _init(p: Player) -> void:
	who = p


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(rig)
	rig.scale = Vector3.ONE * S
	rig.mat_ = Lib.toon(2.5, 0.22)
	rig.start("filhote", TALL)
	for q in [[1.0, 0.0, 1.45, 1.45, 1.45, 1.5, 0], [-1.0, 0.0, 1.45, 1.45, 1.45, 1.5, 1], [0.85, -0.05, -1.45, 1.55, 1.5, -1.5, 1], [-0.85, -0.05, -1.45, 1.55, 1.5, -1.5, 0]]:
		var fr: bool = q[2] > 0
		var x := signf(q[0])
		rig.limb(Vector3(q[0], q[1], q[2]), Vector3(x * 1.2, 0, q[5]), q[3], q[4], ["arm", "fore", "claw"] if fr else ["thigh", "shin", "foot"], Vector3(x * 0.3, 0.2, -1.0 if fr else 1.0), q[6], 0.42)
	var at: Node3D = rig.body
	for i in 3:
		var n := Node3D.new()
		n.position = Vector3(0, 0.42, 1.95) if i == 0 else Vector3(0, 0, 0.92)
		at.add_child(n)
		rig.add(n, ["na", "nb", "nc"][i])
		neck.append(n)
		at = n
	rig.body.remove_child(rig.head)
	at.add_child(rig.head)
	rig.head.position = Vector3(0, 0, 0.85)
	rig.head.scale = Vector3.ONE * 1.5      # cabeca grande de filhote
	rig.jaw_n = Node3D.new()
	rig.jaw_n.position = Vector3(0, -0.22, 0.2)
	rig.head.add_child(rig.jaw_n)
	rig.add(rig.jaw_n, "jaw")
	eyes = rig.add(rig.head, "olhos")
	at = rig.body
	for i in 5:
		var n := Node3D.new()
		n.position = Vector3(0, 0.1, -2.05) if i == 0 else Vector3(0, 0, -1.15)
		at.add_child(n)
		rig.add(n, ["ta", "tb", "tc", "td", "te"][i])
		tails.append(n)
		at = n
	for x in [1.0, -1.0]:
		var w := {x = x, a = rig.add(rig.body, "wa"), b = rig.add(rig.body, "wb"), f = []}
		for i in 4:
			w.f.append(rig.add(rig.body, "dedo"))
		wings.append(w)
	var pelt := MeshInstance3D.new()
	mat = ShaderMaterial.new()
	mat.shader = load("res://shaders/asa.gdshader")
	mat.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	mat.set_shader_parameter("whole", 1.0)
	pelt.mesh = skinw
	pelt.material_override = mat
	pelt.custom_aabb = AABB(Vector3.ONE * -24, Vector3.ONE * 48)
	rig.body.add_child(pelt)
	rig.gait = 0.64
	rig.stride = 1.2
	rig.beat = 0.16
	rig.lift = 0.6
	rig.foot_w = 0.3
	jet = AudioStreamPlayer3D.new()
	jet.stream = Sfx.loops["fogueira"]
	jet.bus = "Efeitos"
	jet.unit_size = 9
	jet.volume_db = -60
	add_child(jet)
	global_position = spot()
	yaw = who.facing
	for g in rig.legs:
		rig.grip(g, true)
		g.foot = global_position
	Fx.ring(global_position, Color(1, 0.35, 0.15), 1.6, 0.6)
	Sfx.at("rugido", global_position, -10, 2.1)
	if bare:
		strip(false)


func spot() -> Vector3:
	## Lugar dele ao lado do dono.
	var b := Basis(Vector3.UP, who.yaw)
	var t := Time.get_ticks_msec() * 0.001
	return who.global_position + b * Vector3(-1.5 - who.wide, who.tall + 0.35 + sin(t * 1.7) * 0.14, 0.5 + sin(t * 0.7) * 0.25)


func mount() -> Transform3D:
	## Encaixe nas costas do dono: corpo em pe, garras nos ombros, cabeca por cima do ombro direito.
	var p := who.get_global_transform_interpolated().origin
	var b := Basis(Vector3.UP, who.facing)
	var rex := who is Rex
	var lean_: float = who.hero.pose.lean.y if who.hero else 0.0
	var at := p + b * (Vector3(0, 1.80, -0.78) if rex else Vector3(-0.12, 1.30 - lean_ * 0.1, -0.46 - lean_ * 0.25) if who is Crianca else Vector3(0.02, 1.17 - lean_ * 0.1, -0.36 - lean_ * 0.25))
	return Transform3D(b * Basis(Vector3.RIGHT, -1.05 + lean_ * 0.8), at)


func beat_now() -> void:
	## O dono pulou no ar: uma batida forte atras dele.
	push_t = 0.42
	flap = PI * 0.5
	Sfx.at("asa", global_position, -4, 1.35)
	for i in 8:
		var a := i * TAU / 8
		Vfx.puff(who.global_position + Vector3(cos(a), 0.2, sin(a)) * 0.6, Vector3(cos(a) * 3, -3.5, sin(a) * 3), 0.15, 0.7, 0.45, Color(0.95, 0.9, 0.88), false, 2.0)


func maw() -> Vector3:
	var a: float = rig.jaw_n.rotation.x * 0.5
	return rig.head.global_transform * (rig.jaw_n.position + Vector3(0, -sin(a), cos(a)) * 1.2)


func saudade(d: float) -> void:
	## Cemiterio de Dragoes: para diante dos ossos, baixa a cabeca e sai mais bravo.
	luto = maxf(luto - d, 0)
	if honra == World.me or not World.me is Reino or limp or who.remote and not Rede.playing:
		return
	var q := (World.me as Reino).lugar("cemiterio")
	if Vector2(who.global_position.x - q.x, who.global_position.z - q.y).length() > 46:
		return
	honra = World.me
	luto = 3.5
	Sfx.at("rugido", global_position, -4, 1.5)
	Fx.ring(global_position + Vector3.UP * 0.3, Color(0.8, 0.9, 1.0), 5, 1.2)
	if who.hud and not who.remote:
		who.hud.say("O filhote reconheceu os ossos: +25% de dano neste mundo")


func force() -> float:
	return (1.0 + 0.4 * (maxi(who.n("ovo"), 1) - 1)) * (1.25 if honra and honra == World.me else 1.0)


func seek() -> Foe:
	var best: Foe = null
	var bd := NEAR_BARE if bare else NEAR
	for f: Foe in get_tree().get_nodes_in_group("foe"):
		if f.dead or f.spared() or f is Draco and (f as Draco).hush() or f.boss and f.kind == "verme" and (f as Boss).buried(f.mid()):
			continue
		var x := f.closest(who.global_position + Vector3.UP).distance_to(who.global_position)
		if x < bd:
			best = f
			bd = x
	return best


func _process(d: float) -> void:
	d = clampf(d, 0.0005, 0.05)
	if limp:
		limp.step(d)
		limp.pose(self)
		return
	clock += d
	saudade(d)
	if who.ark:
		board(d)
		return
	small = move_toward(small, 1.0, d * 0.8)
	rest -= d
	push_t -= d
	ride_t -= d
	if ride_t <= 0 and who.alive and who.hp <= who.max_hp * 0.10:
		ride_t = RIDE
		heal = who.max_hp * 0.25
	back = ride_t > 0 and who.alive
	if heal > 0 and grab > 0.6:
		# Cura rapida assim que ele se agarra.
		var x := minf(who.max_hp * 0.25 * d / 0.8, heal)
		heal -= x
		who.mend(x)
		if randf() < d * 40:
			Fx.sparks(who.global_position + Vector3(randf_range(-0.5, 0.5), randf_range(0.2, 1.6), randf_range(-0.5, 0.5)), Color(0.45, 1, 0.5), 2, 1.6, 0.06, 0.8, Vector3.UP, 20, 1.0)
	grab = move_toward(grab, 1.0 if back else 0.0, d * 2.2)
	if back and seat <= 0:
		Sfx.at("rugido", global_position, -10, 1.9)
		if who.hud:
			who.hud.say("O filhote subiu nas suas costas: +25% de vida e pulos sem fim")
	seat = 6.0 if back else seat - d
	if not is_instance_valid(prey_) or prey_.dead or rest < -0.6:
		prey_ = seek()
		rest = randf_range(0.0, 0.3)
	var was := global_position
	if grab <= 0 and prey_ == null and who.skit.with("ovo"):
		who.skit.mini(self, d)
		vel = vel.lerp((global_position - was) / d, 1 - exp(-10 * d))
		body(d)
		return
	perch = move_toward(perch, 0.0, d * 3)
	flop = move_toward(flop, 0.0, d * 3)
	squint = move_toward(squint, 0.0, d * 3)
	var aimed := prey_ != null
	if back or grab > 0:
		ride(d)
	elif prey_:
		hunt(d)
	else:
		follow(d)
	if d > 0 and grab < 0.5:
		vel = vel.lerp((global_position - was) / d, 1 - exp(-10 * d))
	shoot(d, aimed)
	body(d)


func board(d: float) -> void:
	## Vai na capsula com o dono: entra voando, dobra as asas e se encolhe num canto.
	var was := global_position
	var q := who.ark.put("mini", was, d)
	if not air:
		lift_off()
	prey_ = null
	back = false
	# No elevador vai agarrado nas costas; na porta da capsula ele solta e entra voando.
	grab = move_toward(grab, 1.0 if who.ark.mode == "junto" else 0.0, d * 2.4)
	if who.ark.mode == "junto":
		q.at = was.lerp(mount().origin, 1 - exp(-(6 + 20 * grab) * d)) if was.distance_to(mount().origin) < 6 else mount().origin
		q.sit = 0.72
		q.yaw = who.facing
	global_position = q.at
	small = q.size
	vel = vel.lerp((q.at - was) / d, 1 - exp(-10 * d)) if q.sit < 1 else Vector3.ZERO
	yaw = lerp_angle(yaw, q.yaw, 1 - exp(-9 * d)) if q.sit < 1 else q.yaw
	fold_w = q.sit
	beat_w = 1.0 - q.sit
	shoot(d, false)
	body(d)


func ride(d: float) -> void:
	var t := mount()
	air = true
	if grab >= 1:
		global_position = t.origin
	else:
		global_position = global_position.lerp(t.origin, 1 - exp(-(5 + 16 * grab) * d)) if back else global_position.move_toward(spot(), d * 9)
	yaw = lerp_angle(yaw, who.facing, 1 - exp(-18 * d))
	vel = who.velocity
	fold_w = 0.0 if push_t > 0 or not who.is_on_floor() else 0.72
	beat_w = 1.0 if push_t > 0 else 0.25


func follow(d: float) -> void:
	var walk := who.is_on_floor() and who.velocity.length() < 9.5 and not World.me.wet_at(who.global_position)
	var to := spot()
	var gap := global_position.distance_to(who.global_position)
	if gap > 45:
		global_position = to
	if walk and air and clock > 2.0 and gap < 5 and who.velocity.length() < 5:
		# Pousa e anda do lado.
		var g := World.me.h(global_position.x, global_position.z)
		to.y = g
		if global_position.y - g < 0.12 and absf(who.global_position.y - g) < 1.5:
			air = false
			clock = 0
			for q in rig.legs:
				q.free = false
			rig.plant()
	elif not air and (not walk or gap > 9 or who.velocity.length() > 9.5 or absf(who.global_position.y - global_position.y) > 1.6):
		lift_off()
	if air:
		global_position = global_position.lerp(to, 1 - exp(-3.2 * d))
		fold_w = 0.0
		beat_w = 1.0 if vel.length() < 9 else 0.7
	else:
		var goal := who.global_position + Basis(Vector3.UP, who.yaw) * Vector3(-1.7 - who.wide, 0, 0.7)
		var v := (goal - global_position) * Vector3(1, 0, 1)
		var step := v.limit_length(1) * minf(v.length() * 2.6, 9.0) if v.length() > 0.45 else Vector3.ZERO
		global_position += step * d
		global_position.y = World.me.h(global_position.x, global_position.z)
		fold_w = 1.0
		beat_w = 0.0
	var look := vel * Vector3(1, 0, 1)
	if look.length() > 0.7:
		yaw = lerp_angle(yaw, atan2(look.x, look.z), 1 - exp(-7 * d))
	else:
		yaw = lerp_angle(yaw, who.yaw + PI, 1 - exp(-2 * d))


func lift_off() -> void:
	air = true
	clock = 0
	flap = 0
	for g in rig.legs:
		rig.grip(g, true)
	Sfx.at("asa", global_position, -10, 1.6)


func hunt(d: float) -> void:
	if not air:
		lift_off()
	var at := prey_.closest(global_position)
	var off := (global_position - at) * Vector3(1, 0, 1)
	off = off.normalized() if off.length() > 0.2 else Vector3.RIGHT
	off = off.rotated(Vector3.UP, d * 0.7)
	var goal := at + off * ((9.0 if bare else 4.2) + prey_.size * 0.8) + Vector3.UP * (1.3 + sin(clock * 2.3) * 0.3)
	# Nunca se afasta demais de quem ele protege.
	var home := goal - who.global_position
	goal = who.global_position + home.limit_length(13.0)
	goal.y = maxf(goal.y, World.me.h(goal.x, goal.z) + 0.9)
	global_position = global_position.lerp(goal, 1 - exp(-3.4 * d))
	var v := at - global_position
	yaw = lerp_angle(yaw, atan2(v.x, v.z), 1 - exp(-9 * d))
	fold_w = 0.0
	beat_w = 1.0


func shoot(d: float, aimed: bool) -> void:
	tick -= d
	var fire := false
	var goal := Vector2.ZERO
	if aimed and is_instance_valid(prey_):
		var at := prey_.closest(global_position)
		var m := maw()
		var v := at - m
		var local := rig.body.global_basis.orthonormalized().inverse() * v.normalized()
		goal = Vector2(clampf(asin(clampf(local.y, -1, 1)), -1.1, 1.3), clampf(atan2(local.x, maxf(local.z, 0.05)), -1.5, 1.5))
		var reach_ := NEAR_BARE + 6 if bare else 9.5
		var wall := World.me.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(m, at, 1))
		fire = v.length() < reach_ and (not wall or wall.position.distance_to(at) < 1.6)
		if fire:
			burn(d, m, at, v)
	gaze_w = goal
	gape = 0.9 if fire else 0.08 + maxf(sin(clock * 1.3), 0) * 0.15
	jet.volume_db = move_toward(jet.volume_db, -6.0 if fire and not bare else -60.0, d * 160)
	if fire and not jet.playing:
		jet.play()
	elif jet.volume_db < -55 and jet.playing:
		jet.stop()
	if not fire and is_instance_valid(ray_):
		ray_.off()


func burn(d: float, m: Vector3, at: Vector3, v: Vector3) -> void:
	var dir := v.normalized()
	if bare:
		# So osso: raio de sangue continuo.
		if not is_instance_valid(ray_):
			ray_ = Raio.new()
			add_child(ray_)
			Sfx.at("raio", m, -8, 1.7)
		ray_.lay(m, at, 0.10 + 0.02 * sin(clock * 47), 0.35)
		ray_.lamp.light_energy = 1.6
		if randf() < d * 26:
			Fx.sparks(at, Color(1, 0.1, 0.05), 2, 5, 0.06, 0.4, -dir, 60)
		if tick <= 0:
			tick = 0.16
			hurt_(prey_, 13.0, at, dir)
		return
	# Lanca-chamas em cone.
	for i in 2:
		if randf() < d * 42:
			var w := (dir + Vfx.around(Vector3.UP, 1.5) * 0.10).normalized()
			Vfx.puff(m, w * randf_range(12, 17) + vel * 0.4, 0.10, randf_range(0.32, 0.6), clampf(v.length() / 14.0, 0.25, 0.62), Color.WHITE, true, 0.6, 1.0)
	if randf() < d * 9:
		Fx.lamp(m + dir * 1.5, Color(1, 0.55, 0.2), 5, 2, 0.15)
	if tick > 0:
		return
	tick = 0.2
	for f: Foe in get_tree().get_nodes_in_group("foe"):
		if f.dead or f.spared():
			continue
		var c := f.closest(m + dir * 4) - m
		var x := c.dot(dir)
		if x > 0 and x < 9.5 and (c - dir * x).length() < 0.5 + x * 0.16 + f.size * 0.6:
			hurt_(f, 7.5, f.closest(m + dir * 4), dir)
			f.burn = maxf(f.burn, 9 * who.power * force() * who.fire_k())


func hurt_(f: Foe, x: float, at: Vector3, dir: Vector3) -> void:
	f.hit_by(who.seat)
	f.take(Pets.full(who, "osso" if bare else "ovo", x) * Achados.bite(who, "ovo", f) * force(), dir * 0.6, at)


func body(d: float) -> void:
	var spin := wrapf(yaw - last_yaw, -PI, PI) / maxf(d, 0.001)
	last_yaw = yaw
	var fast := vel.length()
	var k_ := smoothstep(0, 1, grab)
	lean.x = lerpf(lean.x, clampf(fast * 0.045 - vel.y * 0.05, -0.5, 0.7) if air else 0.0, 1 - exp(-6 * d))
	lean.y = lerpf(lean.y, clampf(spin * -0.18, -0.7, 0.7) if air else 0.0, 1 - exp(-5 * d))
	var free_ := Basis(Vector3.UP, yaw) * Basis.from_euler(Vector3(lean.x, 0, lean.y))
	if perch > 0:
		free_ = free_.slerp(Basis(Vector3.UP, yaw), perch)
	var b := free_.slerp(mount().basis, k_)
	var from := global_position - (b * Vector3(0, TALL * S * (1.0 if grab > 0 else 0.0), 0)) * k_
	if flop > 0:
		# Vira de costas em torno do proprio meio, e o dorso encosta no chao.
		b = Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, PI * smoothstep(0, 1, flop))
		from = global_position + Vector3.UP * lerpf(TALL * S, 0.15, flop) - b * Vector3(0, TALL * S, 0)
	rig.global_transform = Transform3D(b.scaled(Vector3.ONE * S * small), from)
	eyes.scale.y = 1.0 - 0.75 * squint
	rig.look = Vector3.ZERO
	rig.animate(d, vel if not air else Vector3.ZERO, not air)
	if luto > 0:
		gaze_w = Vector2(-1.3, 0)
	gaze = gaze.lerp(gaze_w, 1 - exp(-11 * d))
	var t := rig.time
	# Nas costas o pescoco dobra para a frente por cima do ombro direito.
	var rest_: Array[float] = [-0.55, -0.18, 0.40]
	var over: Array[float] = [-0.35, 0.10, 0.45]
	for i in 3:
		neck[i].rotation = Vector3(lerpf(rest_[i], over[i], k_) - gaze.x * 0.30, gaze.y * 0.33 - k_ * [0.55, 0.2, -0.45][i], sin(t * 1.3 + i) * 0.03)
	rig.head.rotation = Vector3(lerpf(0.36, 0.35, k_) - gaze.x * 0.12 - (rig.body.rotation.x + lean.x) * 0.6 * (1 - k_), gaze.y * 0.2 + k_ * 0.2, sin(t * 0.9) * 0.07)
	rig.jaw = lerpf(rig.jaw, gape, 1 - exp(-14 * d))
	var last := clampf(-spin * 0.12, -0.7, 0.7)
	for i in 5:
		var sway := sin(t * (2.2 + rig.going) - i * 0.8) * (0.10 + 0.04 * i)
		tails[i].rotation = Vector3((0.12 if i < 2 else -0.06) * (1 - k_) - k_ * 0.16 + sin(t * 1.6 - i * 0.6) * 0.05, last * 0.5 + sway, 0)
	if air:
		for g in rig.legs:
			var fr: bool = g.hip.z > 0
			var x: float = g.flip
			g.rate = 10.0 if grab <= 0 else 40.0
			var hang := Vector3(x * 0.95, -1.5 + sin(t * 2.4 + x) * 0.1, 1.2 if fr else -2.7)
			# Garras da frente nos ombros, as de tras na cintura.
			var hold := Vector3(x * 1.15, -1.35, 2.0) if fr else Vector3(x * 1.0, -1.7, -1.3)
			g.goal = hang.lerp(hold, k_)
			if perch > 0:
				g.goal = (g.goal as Vector3).lerp(Vector3(x * 0.72, -1.45, 0.95 if fr else -0.85), perch)
				g.rate = 40.0
			if flop > 0:
				# Patinhas encolhidas para o alto, com um tremor.
				g.goal = (g.goal as Vector3).lerp(Vector3(x * 0.75, -1.55 + sin(t * 9 + x + g.hip.z) * 0.05, 1.3 if fr else -1.5), flop)
	Draco.spread(self, d, SPAN, 1.25, 0.70 if push_t <= 0 else 1.05)


func strip(show := true) -> void:
	## Perde a carne: mesma troca de pecas que o dragao grande sofre.
	bare = true
	var flesh := Lib.parts("alien/filhote")
	var bones := Lib.parts("alien/draco_osso")
	for m in rig.meshes:
		for id: String in flesh:
			if m.mesh == flesh[id] and id in bones:
				m.mesh = bones[id]
				break
	eyes.material_override = Lib.toon(6.0, 0.0)
	mat.set_shader_parameter("whole", 0.0)
	mat.set_shader_parameter("rag", 1.0)
	if jet:
		jet.stop()
	if not show:
		return
	var c := global_position
	Fx.flash(c, Color(1, 0.12, 0.08), 1.2, 0.15)
	Fx.ring(c, Color(1, 0.1, 0.08), 3.0, 0.5)
	Sfx.at("sangue", c, 0, 1.5)
	Sfx.at("osso", c, 0, 1.8)
	Fx.sparks(c, Color(0.85, 0.02, 0.03), 40, 8, 0.10, 1.0)
	for i in 14:
		var o := Vfx.around(Vector3.UP, 1.5)
		Vfx.puff(c + o * 0.3, o * randf_range(2, 6), 0.15, randf_range(0.5, 1.0), 0.8, Color(0.5, 0.02, 0.03), false, 2.0)


func perish() -> void:
	## O dono caiu: o filhote cai mole junto.
	if limp:
		return
	if is_instance_valid(ray_):
		ray_.queue_free()
	jet.stop()
	Sfx.at("lamento", global_position, -8, 1.8)
	ride_t = 0
	heal = 0
	limp = Limp.new(self, who.velocity + who.blow)


func rise() -> void:
	## O dono voltou: o filhote levanta so em osso.
	limp = null
	grab = 0
	air = true
	for g in rig.legs:
		g.free = true
	if bare:
		Fx.ring(global_position, Color(1, 0.1, 0.08), 3.0, 0.5)
		Sfx.at("osso", global_position, 0, 1.8)
	else:
		strip()


class Limp extends RefCounted:
	## Corpo mole: bacia, peito, pescoco, cabeca, cauda, patas e pontas das asas ligados por hastes.
	var p := PackedVector3Array()
	var o := PackedVector3Array()
	var rods: Array = []          # a, b, distancia, folga (1 = corda: so nao estica)
	var age := 0.0

	func _init(m: Mini, v: Vector3) -> void:
		var b := m.rig.body.global_transform
		for q in [Vector3(0, 0, -1.7), Vector3(0, 0, 1.7), Vector3(1.0, 0.2, 1.2), Vector3(-1.0, 0.2, 1.2)]:
			p.append(b * q)
		p.append(m.neck[1].global_position)
		p.append(m.neck[2].global_position)
		p.append(m.rig.head.global_position)
		p.append(m.rig.head.global_transform * Vector3(0, 0, 1.6))
		for i in 4:
			p.append(m.tails[i + 1].global_position)
		p.append(m.tails[4].global_transform * Vector3(0, 0, -2.2))
		for g in m.rig.legs:
			p.append(g.foot)
		for w in m.wings:
			p.append(b * ((w.tip as Vector3) * 0.55))
		for q in [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3], [1, 4], [4, 5], [5, 6], [6, 7], [0, 8], [8, 9], [9, 10], [10, 11], [11, 12]]:
			rods.append([q[0], q[1], p[q[0]].distance_to(p[q[1]]), false])
		var hips := [2, 3, 0, 0]
		for i in 4:
			rods.append([hips[i], 13 + i, 2.6 * Mini.S, true])
		rods.append([2, 17, 5.5 * Mini.S, true])
		rods.append([3, 18, 5.5 * Mini.S, true])
		o = p.duplicate()
		for i in p.size():
			o[i] -= (v * 0.8 + Vector3(randf_range(-2, 2), randf_range(1, 3), randf_range(-2, 2))) / 60.0

	func step(d: float) -> void:
		age += d
		if age > 7:
			return
		d = minf(d, 0.033)
		for i in p.size():
			var v := (p[i] - o[i]) * 0.985
			o[i] = p[i]
			p[i] += v.limit_length(0.6) + Vector3.DOWN * 18 * d * d
		for it in 8:
			for r in rods:
				var e := p[r[1]] - p[r[0]]
				var n := maxf(e.length(), 0.001)
				if r[3] and n < r[2]:
					continue
				e *= (n - r[2]) / n * 0.5
				p[r[0]] += e
				p[r[1]] -= e
		for i in p.size():
			var y := World.me.h(p[i].x, p[i].z) + (0.16 if i < 4 else 0.06)
			if p[i].y < y:
				p[i].y = y
				o[i] = o[i].lerp(p[i], 0.4)

	static func way(n: Node3D, dir: Vector3, up_: Vector3) -> void:
		## Aponta um elo no mundo sem mexer no lugar dele.
		var s := n.scale
		var z := dir.normalized()
		var x := up_.cross(z)
		x = x.normalized() if x.length() > 0.05 else Vector3.RIGHT
		var g := Basis(x, z.cross(x), z)
		n.basis = ((n.get_parent() as Node3D).global_basis.orthonormalized().inverse() * g).scaled(s)

	func pose(m: Mini) -> void:
		var z := (p[1] - p[0]).normalized()
		var x := (p[2] - p[3]).normalized()
		var y := z.cross(x).normalized()
		x = y.cross(z)
		var c := (p[0] + p[1]) / 2
		m.global_position = c
		m.rig.global_transform = Transform3D(Basis(x, y, z).scaled(Vector3.ONE * Mini.S), c - y * Mini.TALL * Mini.S)
		m.rig.body.transform = Transform3D(Basis(), Vector3.UP * Mini.TALL)
		way(m.neck[0], p[4] - p[1], y)
		way(m.neck[1], p[5] - p[4], y)
		way(m.neck[2], p[6] - p[5], y)
		m.rig.head.rotation = Vector3(0.25, 0.2, 0.3)
		m.rig.jaw_n.rotation.x = 0.35
		for i in 5:
			way(m.tails[i], ((p[0] if i == 0 else p[7 + i]) - p[8 + i]), y)
		for i in 4:
			m.rig.legs[i].free = true
			m.rig.legs[i].foot = p[13 + i]
		m.rig.reach(m.rig.global_transform.affine_inverse(), false)
		m.fold_w = 0.42
		m.beat_w = 0.0
		m.glide = -1.6
		Draco.spread(m, 0.016 if age < 3 else 0.0001, Mini.SPAN, 1.25, 0.0)
