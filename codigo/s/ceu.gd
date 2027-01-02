class_name Ceu
extends Node3D
## Criatura do Ceu: miniatura da Soberana do Veu. Plana ao lado do dono, solta leques de esporos e mergulha.

const S := 0.105                      # tamanho em relacao a mae
const SEGS := 9
const FAR := 24.0
const ROSA := Color(1.0, 0.30, 0.75)
var who: Player
var rig := Node3D.new()
var meshes: Array[MeshInstance3D] = []
var tail: Array[Node3D] = []
var phase := randf() * TAU
var clock := randf() * 6
var yaw := 0.0
var vel := Vector3.ZERO
var bank := 0.0
var nose := 0.0
var prey: Foe
var look_t := 0.0
var fan_t := 1.0
var dive_t := 5.0
var dive := -1.0                      # tempo dentro do mergulho
var struck := false
var spores: Array[Dictionary] = []


var small := 1.0        # encolhe para caber na capsula


func _init(p: Player) -> void:
	who = p


static func add(n: Node3D, part: String, wing := 0.0) -> MeshInstance3D:
	return Lib.piece(n, "alien/soberana", part, Pele.coat("veu", false, wing, 8.0))


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(rig)
	rig.scale = Vector3.ONE * S
	meshes.append(add(rig, "body", 1.9))
	meshes[0].custom_aabb = AABB(Vector3(-9, -5, -7), Vector3(18, 10, 14))
	meshes.append(add(rig, "crest"))
	for i in 4:
		var m := add(rig, "spine")
		m.position = Vector3(0, 0.75 - i * 0.1, 1.4 - i * 1.15)
		meshes.append(m)
	global_position = spot()
	yaw = who.yaw + PI
	for i in SEGS:
		var t := Node3D.new()
		t.top_level = true
		add_child(t)
		meshes.append(add(t, "tail"))
		t.global_position = global_position - Vector3(0, 0, (3 + i * 1.4) * S)
		tail.append(t)
	Fx.ring(global_position, ROSA, 1.6, 0.6)
	Sfx.at("screech", global_position, -12, 2.0)


func spot() -> Vector3:
	var b := Basis(Vector3.UP, who.yaw)
	return who.global_position + b * Vector3(1.9 + who.wide, who.tall + 0.75 + sin(clock * 1.1) * 0.18, 0.7 + sin(clock * 0.6) * 0.35)


func seek() -> Foe:
	var best: Foe = null
	var bd := FAR
	for f: Foe in get_tree().get_nodes_in_group("foe"):
		if f.dead or f.spared() or f.friend >= 0 or f is Draco and (f as Draco).hush() or f.boss and f.kind == "verme" and (f as Boss).buried(f.mid()):
			continue
		var x := f.closest(who.global_position + Vector3.UP).distance_to(who.global_position)
		if x < bd:
			best = f
			bd = x
	return best


func sees(at: Vector3) -> bool:
	var q := World.me.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, at, 1))
	return not q or q.position.distance_to(at) < 1.6


func _process(d: float) -> void:
	d = clampf(d, 0.0005, 0.05)
	clock += d
	if who.ark:
		var at := global_position
		var q := who.ark.put("ceu", at, d)
		dive = -1.0
		prey = null
		global_position = q.at
		small = q.size
		vel = vel.lerp((q.at - at) / d, 1 - exp(-8 * d)) if q.sit < 1 else Vector3.ZERO
		if q.sit >= 1:
			vel = Basis(Vector3.UP, q.yaw) * Vector3.BACK * 0.9
		fly(d)
		return
	small = move_toward(small, 1.0, d * 0.8)
	look_t -= d
	fan_t -= d
	dive_t -= d
	if not is_instance_valid(prey) or prey.dead or look_t <= 0:
		prey = seek() if who.alive else null
		look_t = 0.35
	var was := global_position
	if dive >= 0:
		plunge(d)
	elif prey:
		circle(d)
	else:
		var to := spot()
		if global_position.distance_to(who.global_position) > 45:
			global_position = to
			was = to
		if who.skit.with("ceu"):
			to = who.skit.sky(self)
			global_position = global_position.lerp(to, 1 - exp(-4.6 * d))
		else:
			global_position = global_position.lerp(to, 1 - exp(-2.8 * d))
	global_position.y = maxf(global_position.y, World.me.h(global_position.x, global_position.z) + 0.5)
	if who.skit.with("ceu"):
		small = move_toward(small, who.skit.sky_size(), d * 1.4)
		if who.skit.t > 3.9 and who.skit.t < 7.6:
			# Paira de frente para o dono.
			var v := (who.skit.eyes_() - global_position).normalized()
			vel = vel.lerp(v * 0.9, 1 - exp(-4 * d))
			fly(d)
			rain(d)
			return
	vel = vel.lerp((global_position - was) / d, 1 - exp(-8 * d))
	fly(d)
	rain(d)


func circle(d: float) -> void:
	var at := prey.closest(global_position)
	var off := (global_position - at) * Vector3(1, 0, 1)
	off = (off.normalized() if off.length() > 0.2 else Vector3.RIGHT).rotated(Vector3.UP, d * 0.9)
	var goal := at + off * (5.6 + prey.size) + Vector3.UP * (2.3 + sin(clock * 1.7) * 0.4)
	goal = who.global_position + (goal - who.global_position).limit_length(17.0)
	global_position = global_position.lerp(goal, 1 - exp(-2.6 * d))
	var gap := global_position.distance_to(at)
	if gap > 15 or not sees(at):
		return
	if dive_t <= 0 and gap > 3:
		dive = 0.0
		struck = false
		dive_t = 6.0
		Sfx.at("screech", global_position, -9, 1.8)
	elif fan_t <= 0:
		fan_t = 1.3
		fan(at)


func fan(at: Vector3) -> void:
	## Leque de tres esporos, como a mae fazia com trinta.
	var m := rig.global_transform * Vector3(0, 0, 4.2)
	var dir := (at - m).normalized()
	Fx.flash(m, ROSA, 0.45, 0.1)
	Sfx.at("spit", m, -11, randf_range(1.5, 1.7))
	for i in 3:
		var b := MeshInstance3D.new()
		b.mesh = ball()
		b.material_override = glow()
		b.top_level = true
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(b)
		b.global_position = m
		spores.append({n = b, v = dir.rotated(Vector3.UP, (i - 1) * 0.42) * 17.0, t = 0.0, e = prey})


static var bead: SphereMesh


static func ball() -> SphereMesh:
	if not bead:
		bead = SphereMesh.new()
		bead.radius = 0.075
		bead.height = 0.15
		bead.radial_segments = 14
		bead.rings = 7
	return bead


static func glow() -> StandardMaterial3D:
	if "esporo" not in Lib.mats:
		var m := StandardMaterial3D.new()
		m.albedo_color = ROSA
		m.emission_enabled = true
		m.emission = ROSA
		m.emission_energy_multiplier = 5.0
		Lib.mats.esporo = m
	return Lib.mats.esporo


func rain(d: float) -> void:
	for q in spores.duplicate():
		q.t += d
		var n: MeshInstance3D = q.n
		var e: Foe = q.e if is_instance_valid(q.e) and not q.e.dead else null
		var was := n.global_position
		if e:
			# Abre o leque e depois procura o alvo.
			var to := (e.closest(was) - was).normalized()
			q.v = (q.v as Vector3).slerp(to * 17.0, 1 - exp(-(2.0 + q.t * 14.0) * d))
		n.global_position = was + q.v * d
		Fx.beam(was, n.global_position, ROSA, 0.035, 0.16)
		var gone: bool = q.t > 1.6 or n.global_position.y < World.me.h(was.x, was.z)
		if e and e.closest(n.global_position).distance_to(n.global_position) < 0.45 + e.size * 0.3:
			harm(e, Pets.full(who, "ceu", 11.0) * Achados.bite(who, "ceu", e) * force(), n.global_position, (q.v as Vector3).normalized() * 1.5)
			gone = true
		if gone:
			Fx.sparks(n.global_position, ROSA, 7, 4, 0.04, 0.3)
			n.queue_free()
			spores.erase(q)


func plunge(d: float) -> void:
	## Sobe, fecha as asas e atravessa o alvo.
	dive += d
	if not is_instance_valid(prey) or prey.dead or dive > 1.6:
		dive = -1
		return
	if dive < 0.45:
		global_position += Vector3.UP * 5.5 * d
		return
	var at := prey.closest(global_position)
	var v := at - global_position
	if not struck and v.length() < 0.8 + prey.size * 0.3:
		struck = true
		harm(prey, Pets.full(who, "mergulho", 42.0) * Achados.bite(who, "ceu", prey) * force(), at, v.normalized() * 8 + Vector3.UP * 2)
		Fx.flash(at, ROSA, 0.9, 0.12)
		Fx.ring(at, ROSA, 2.2, 0.35)
		Fx.sparks(at, ROSA, 18, 8, 0.05, 0.5)
		Sfx.at("impacto", at, -6, 1.5)
		dive = 1.25
		vel = v.normalized() * 20
	if struck:
		global_position += (vel.normalized() + Vector3.UP * 0.9) * 13 * d
	else:
		global_position = global_position.move_toward(at, 24 * d)


func force() -> float:
	return 1.0 + 0.4 * (maxi(who.n("ceu"), 1) - 1)


func harm(e: Foe, x: float, at: Vector3, push: Vector3) -> void:
	if who.remote:
		return
	e.hit_by(who.seat)
	e.take(x, push, at)


func fly(d: float) -> void:
	var look := vel if vel.length() > 0.8 else -Vector3(sin(who.yaw), 0, cos(who.yaw))
	if prey and dive < 0:
		look = prey.mid() - global_position
	var was := yaw
	yaw = lerp_angle(yaw, atan2(look.x, look.z), 1 - exp(-6 * d))
	var spin := wrapf(yaw - was, -PI, PI) / d
	bank = lerpf(bank, clampf(spin * 0.35, -0.8, 0.8), 1 - exp(-4 * d))
	nose = lerpf(nose, clampf(-look.normalized().y * 0.9, -1.2, 0.9) if dive >= 0.45 or prey else clampf(-vel.y * 0.12, -0.5, 0.5), 1 - exp(-7 * d))
	rig.basis = Basis.from_euler(Vector3(nose, yaw, bank)).scaled(Vector3.ONE * S * small)
	phase += d * (1.5 if dive >= 0.45 else 4.6 + clampf(vel.length() * 0.35, 0, 5) + (5.0 if dive >= 0 else 0.0))
	for m in meshes:
		m.set_instance_shader_parameter("phase", phase)
	# A cauda arrasta atras, elo por elo.
	var at := rig.global_transform
	var prev := at * Vector3(0, 0.02, -2.5)
	var fwd := at.basis.z.normalized()
	for i in tail.size():
		var t := tail[i]
		var k := 1 - i * 0.085
		var v := (t.global_position - prev).normalized().slerp(-fwd, 1 - exp(-10 * d)) + at.basis.x.normalized() * sin(phase * 0.8 - i * 0.7) * 0.035 * i
		var p := prev + v.normalized() * 1.45 * k * S * small
		var z := (prev - p).normalized()
		var x := Vector3.UP.cross(z).normalized()
		t.global_transform = Transform3D(Basis(x, z.cross(x), z).scaled(Vector3.ONE * k * S * small), (p + prev) * 0.5)
		fwd = z
		prev = p
