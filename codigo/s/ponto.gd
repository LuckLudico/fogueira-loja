class_name Ponto
extends Foe
## Alvo preso a um chefe do Reino: as quatro cordas da carruagem e as espadas que chamam o raio de Alvorn.

const LONGA := 5.5              # segundos ate o raio descer
var n := 0
var chao := Vector3.ZERO
var dono: Gigas
var malha: MeshInstance3D
var luz: OmniLight3D


func setup(quem: String, boost: float, p: Player, rich := 1.0) -> void:
	super(quem, boost, p, rich)
	elite = false
	size = 1.0


func acha() -> Gigas:
	if not is_instance_valid(dono):
		for f: Foe in get_tree().get_nodes_in_group("foe"):
			if f is Gigas and f.kind == ("carrasco" if kind == "corda" else "alvorn"):
				dono = f
	return dono if is_instance_valid(dono) and not dono.dead else null


func mid() -> Vector3:
	return global_position + Vector3.UP * k.tall * 0.5


func closest(p: Vector3) -> Vector3:
	return global_position + Vector3.UP * clampf(p.y - global_position.y, 0.2, k.tall)


func head_at() -> Vector3:
	return mid()


func build() -> void:
	collision_mask = 0
	rig = Rig.new()
	add_child(rig)
	var cs := CollisionShape3D.new()
	var c := CapsuleShape3D.new()
	c.radius = k.rad
	c.height = k.tall
	cs.shape = c
	cs.position.y = k.tall / 2
	add_child(cs)
	malha = MeshInstance3D.new()
	var m := StandardMaterial3D.new()
	if kind == "corda":
		var y := CylinderMesh.new()
		y.top_radius = 0.16
		y.bottom_radius = 0.16
		y.height = k.tall
		malha.mesh = y
		m.albedo_color = Color(0.45, 0.33, 0.20)
	else:
		var b := BoxMesh.new()
		b.size = Vector3(0.45, k.tall, 0.12)
		malha.mesh = b
		m.albedo_color = Color(0.6, 0.62, 0.66)
		m.metallic = 0.8
		m.emission_enabled = true
		m.emission = Color(0.7, 0.85, 1.0)
		m.emission_energy_multiplier = 1.5
		luz = OmniLight3D.new()
		luz.light_color = Color(0.7, 0.85, 1.0)
		luz.omni_range = 12
		luz.light_energy = 3
		luz.position.y = k.tall
		add_child(luz)
	malha.material_override = m
	malha.position.y = k.tall / 2
	rig.body.add_child(malha)
	if not rig.body.is_inside_tree():
		rig.add_child(rig.body)
	rig.meshes.append(malha)
	if kind == "para_raio":
		position = chao + Vector3.UP * 26
		Fx.zone(chao, 7.0, LONGA, Color(0.6, 0.8, 1.0))


func paint() -> void:
	pass


func _physics_process(d: float) -> void:
	if dead:
		return
	clock += d
	smolder(d)
	if dead:
		return
	var b := acha()
	if kind == "corda":
		if not b:
			some()
			return
		var c := b as Carrasco
		global_position = c.corda(n)
		return
	global_position.y = maxf(global_position.y - 60 * d, chao.y - 0.6)
	if fmod(clock, 0.16) < d:
		Fx.bolt(mid() + Vector3.UP * k.tall * 0.5, mid() + Vfx.around(Vector3.UP, 1.5) * 2.5, Color(0.7, 0.85, 1.0))
	if clock > LONGA:
		# Ninguem bateu nela a tempo: o raio desce aqui.
		Fx.bolt(chao + Vector3.UP * 90, chao, Color(0.8, 0.9, 1.0))
		Fx.boom(chao, Color(0.7, 0.85, 1.0), 6)
		Fx.jolt(0.7, chao)
		Sfx.at("thunder" if "thunder" in Sfx.bank else "boom", chao, 4)
		if b:
			for p: Player in b.prey():
				if p.global_position.distance_to(chao) < 7.0:
					p.hit(b.dmg * 1.3, chao, 14)
		some()


func some() -> void:
	dead = true
	remove_from_group("foe")
	collision_layer = 0
	queue_free()


func _process(d: float) -> void:
	flash = maxf(flash - d * 8, 0)
	if malha:
		malha.scale = Vector3.ONE * (1 + flash * 0.25)


func take(amount: float, _impulse: Vector3, at: Vector3, crit := false) -> void:
	if not dead and amount > 0 and clock > 0.5:
		hurt(amount, at, 1 if crit else 0)


func die() -> void:
	remove_from_group("foe")
	collision_layer = 0
	var b := acha()
	Fx.sparks(mid(), k.glow, 24, 9, 0.1, 0.7)
	if kind == "corda":
		Sfx.at("crack", mid(), 4, 1.4)
		if b:
			(b as Carrasco).cortou(n)
	elif b:
		(b as Alvorn).devolve(mid())
	killed.emit(self)
	queue_free()
