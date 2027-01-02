class_name Cao
extends Node3D
## Cachorro de fogo da Crianca da Lua: imortal, corre junto e morde quem chega perto.

const S := 0.62
var who: Player
var rig := Rig.new()
var rump: Node3D
var vel := Vector3.ZERO
var yaw := 0.0
var air := 0.0
var prey: Foe
var bite := 0.0
var rest := 0.0
var leap := 0.0
var fume := 0.0
var lamp := OmniLight3D.new()


func _init(p: Player) -> void:
	who = p


static func coat() -> ShaderMaterial:
	if "cao" not in Lib.mats:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/cao.gdshader")
		Lib.mats.cao = m
	return Lib.mats.cao


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(rig)
	rig.scale = Vector3.ONE * S
	rig.mat_ = coat()
	rig.start("lobo", 1.0)
	rump = Node3D.new()
	rump.position = Vector3(0, 0, -0.12)
	rig.body.add_child(rump)
	rig.add(rump, "rump")
	for x in [-1, 1]:
		var g := rig.limb(Vector3(x * 0.14, 0.02, -0.24), Vector3(x * 0.18, 0, -0.42), 0.52, 0.5, ["thigh", "shin", "foot"], Vector3(x * 0.12, 0.25, 1), int(x > 0), 0.32)
		g.on = rump
		g.off = 0.0 if x < 0 else 0.1
	for x in [-1, 1]:
		var g := rig.limb(Vector3(x * 0.16, -0.04, 0.42), Vector3(x * 0.18, 0, 0.48), 0.46, 0.46, ["arm", "fore", "paw"], Vector3(x * 0.15, 0.05, -1), int(x < 0), 0.15)
		g.off = 0.52 if x < 0 else 0.64
	rig.head.position = Vector3(0, 0.36, 0.88)
	rig.jaw_n = Node3D.new()
	rig.jaw_n.position = Vector3(0, -0.035, 0.05)
	rig.head.add_child(rig.jaw_n)
	rig.add(rig.jaw_n, "jaw")
	rig.beat = 0.13
	rig.stride = 0.34
	rig.lift = 0.3
	rig.foot_w = 0.12
	rig.gait = 0.34
	rig.gallop = 1.0
	lamp.light_color = Color(1, 0.45, 0.14)
	lamp.omni_range = 5
	lamp.light_energy = 1.6
	add_child(lamp)
	global_position = spot()
	rig.plant()
	Fx.flash(global_position + Vector3.UP, Fx.EMBER, 1.6, 0.3)
	Vfx.flames(global_position, 1.2, 10, 5)


func spot() -> Vector3:
	var p := who.global_position + Basis(Vector3.UP, who.yaw) * Vector3(1.7, 0, 0.8)
	p.y = low(p)
	return p


func low(p: Vector3) -> float:
	var h := who.ray(p + Vector3.UP * 1.6, p + Vector3.DOWN * 3.0, 1) if who.is_inside_tree() else {}
	return h.position.y if h else (World.me.h(p.x, p.z) if not World.me is Estacao else who.global_position.y)


func fierce() -> float:
	## Cresce junto com as fases.
	return 30.0 * (1.0 + 0.35 * (who.game.stage if who.game else 0))


var curled := false


func board(d: float) -> void:
	## Pula para dentro da capsula e se deita aos pes dela.
	var was := global_position
	var q := who.ark.put("cao", was, d)
	global_position = q.at
	rig.scale = Vector3.ONE * S * q.size
	vel = vel.lerp((q.at - was) / d, 1 - exp(-10 * d)) if q.sit < 1 else Vector3.ZERO
	yaw = lerp_angle(yaw, q.yaw, 1 - exp(-9 * d)) if q.sit < 1 else q.yaw
	rotation.y = yaw
	prey = null
	rig.position.y = 0
	rig.jaw = 0.25
	rig.look = Vector3.ZERO
	if q.sit > 0 and not curled:
		curled = true
		for g in rig.legs:
			rig.grip(g, true)
	if curled:
		for g in rig.legs:
			g.goal = g.hip + Vector3(0, -0.34, 0.30)
			g.rate = 30.0
	rig.animate(d, vel)
	lamp.position = Vector3(0, 0.9, 0)


func _process(d: float) -> void:
	if not is_instance_valid(who) or not is_inside_tree():
		queue_free()
		return
	d = clampf(d, 0.0005, 0.05)
	if who.ark:
		board(d)
		return
	if curled:
		curled = false
		for g in rig.legs:
			rig.grip(g, false)
		rig.plant()
	rig.scale = rig.scale.move_toward(Vector3.ONE * S, d * 0.6)
	rest -= d
	var here := global_position
	var calm: bool = who.gear.still()
	if calm or not is_instance_valid(prey) or prey.dead or prey.friend >= 0 or prey.global_position.distance_to(who.global_position) > 22:
		prey = null if calm else who.gear.near(who.global_position, 16.0)
	var to := spot() if not prey else prey.closest(here + Vector3.UP * 0.6)
	var play: bool = not prey and who.skit.with("cao")
	if play:
		to = who.skit.dog_to(self)[0]
	var v := (to - here) * Vector3(1, 0, 1)
	var gap := v.length()
	if here.distance_to(who.global_position) > 34:
		# Ficou para tras: some numa labareda e nasce do lado dela.
		Vfx.flames(here, 1.0, 8, 4)
		global_position = spot()
		rig.plant()
		Vfx.flames(global_position, 1.0, 8, 4)
		return
	var fast := 0.0
	if prey:
		fast = 16.0 if gap > 1.1 + prey.size * 0.5 else 0.0
		if rest <= 0 and here.distance_to(to) < 2.6 + prey.size * 0.4:
			rest = 0.75
			leap = 1.0
			bite = 0.16
			Sfx.at("growl", here, -9, 1.3)
	else:
		fast = clampf(gap * 3.0, 0, 15) if gap > 0.7 else 0.0
		if play:
			fast = clampf(gap * 5.0, 0, who.skit.dog_to(self)[1]) if gap > 0.25 else 0.0
	if bite > 0:
		bite -= d
		if bite <= 0 and is_instance_valid(prey) and not prey.dead:
			var at := prey.closest(here + Vector3.UP * 0.7)
			who.gear.hurt(prey, Pets.raw(who, "cao", fierce()) * Achados.bite(who, "cao", prey), v.normalized() * 6, at, 0.4)
			if is_instance_valid(prey) and not prey.dead:
				prey.burn += 5 * who.power * who.fire_k()
			Fx.sparks(at, Fx.EMBER, 14, 8, 0.06, 0.4)
			Vfx.flames(at, 0.5, 3, 3)
	vel = vel.lerp(v.normalized() * fast, 1 - exp(-9 * d))
	here += vel * d
	var y := low(here)
	leap = maxf(leap - d * 2.6, 0)
	here.y = lerpf(global_position.y, y, 1 - exp(-16 * d)) if absf(y - global_position.y) < 6 else y
	global_position = here
	if vel.length() > 0.6:
		yaw = lerp_angle(yaw, atan2(vel.x, vel.z), 1 - exp(-9 * d))
	elif prey:
		yaw = lerp_angle(yaw, atan2(v.x, v.z), 1 - exp(-9 * d))
	elif play:
		var u := who.global_position - here
		yaw = lerp_angle(yaw, atan2(u.x, u.z), 1 - exp(-7 * d))
	rotation.y = yaw
	rig.position.y = sin(leap * PI) * 0.55
	rig.jaw = move_toward(rig.jaw, 0.9 if leap > 0.2 else 0.25, d * 8)
	rig.swing = sin(leap * PI) * 0.8
	rig.look = prey.head_at() if prey else Vector3.ZERO
	rig.animate(d, vel)
	lamp.position = Vector3(0, 0.9, 0)
	lamp.light_energy = 1.5 + 0.3 * sin(Time.get_ticks_msec() * 0.013)
	fume -= d
	if fume <= 0:
		fume = 0.045
		var b := rig.body.global_transform
		var at := b * Vector3(randf_range(-0.12, 0.12), 0.28, randf_range(-0.5, 0.6))
		Vfx.puff(at, vel * 0.35 + Vector3.UP * randf_range(1.0, 2.0), 0.10, randf_range(0.16, 0.34), randf_range(0.28, 0.5), Color.WHITE, true, 1.2, 1.6)
