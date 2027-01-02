class_name Lamina
extends Node3D
## Espada arremessada pelo Cavaleiro das Mil Espadas: voa, finca no chao e volta quando ele chama.

var dono: Jurado
var dano := 10.0
var vel := Vector3.ZERO
var modo := "voa"
var t := 0.0
var levou := []


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var m: MeshInstance3D = dono.corpo.peca("espada") if dono and dono.corpo else null
	if m:
		var c := MeshInstance3D.new()
		c.mesh = m.mesh
		c.material_override = m.material_override
		add_child(c)
	else:
		var b := BoxMesh.new()
		b.size = Vector3(0.12, 0.04, 1.8)
		var c := MeshInstance3D.new()
		c.mesh = b
		c.position.z = 0.9
		var mt := StandardMaterial3D.new()
		mt.albedo_color = Color(0.5, 0.48, 0.46)
		mt.metallic = 0.8
		mt.roughness = 0.5
		c.material_override = mt
		add_child(c)


func lanca(de: Vector3, ate: Vector3) -> void:
	global_position = de
	vel = (ate - de).normalized() * 42
	aponta(vel)
	Sfx.at("dash", de, 0, 0.8)


func aponta(v: Vector3) -> void:
	if v.length() > 0.01:
		look_at(global_position + v, Vector3.UP if absf(v.normalized().y) < 0.97 else Vector3.RIGHT, true)


func volta() -> void:
	modo = "volta"
	t = 0
	levou.clear()
	Vfx.burst("pedra", global_position, 0.6, 6, 5)


func some() -> void:
	if modo == "some":
		return
	modo = "some"
	t = 0


func _physics_process(d: float) -> void:
	t += d
	match modo:
		"voa":
			vel.y -= 6 * d
			var novo := global_position + vel * d
			corta(global_position, novo)
			var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, novo + vel.normalized() * 1.4, 1))
			if h:
				global_position = h.position - vel.normalized() * 1.25
				aponta(vel)
				modo = "fincada"
				t = 0
				add_to_group("lamina_fincada")
				Vfx.burst("pedra", h.position, 0.7, 8, 6)
				Sfx.at("crack", h.position, -4, 1.5)
			else:
				Fx.beam(global_position, novo, Color(Jurado.NEVOA, 0.5), 0.12, 0.15)
				global_position = novo
				aponta(vel)
			if t > 4:
				queue_free()
		"fincada":
			rotation.z = sin(t * 40) * 0.06 * exp(-t * 4)
			if t > 40 or not is_instance_valid(dono) or dono.dead:
				some()
		"volta":
			if not is_instance_valid(dono) or dono.dead:
				some()
				return
			if t < 0.45:
				global_position.y += d * 3
				rotate_y(d * 22)
				return
			var v := dono.mid() - global_position
			var novo := global_position + v.normalized() * minf(34 * d, v.length())
			corta(global_position, novo)
			Fx.beam(global_position, novo, Jurado.NEVOA, 0.16, 0.18)
			aponta(v)
			global_position = novo
			if v.length() < 1.2:
				dono.recebe()
				Sfx.at("crack", global_position, -8, 2.0)
				queue_free()
		"some":
			scale = Vector3.ONE * maxf(1 - t / 0.6, 0.01)
			if t > 0.6:
				queue_free()


func corta(a: Vector3, b: Vector3) -> void:
	if not is_instance_valid(dono):
		return
	for p: Player in dono.prey():
		var c := p.global_position + Vector3.UP * 0.9
		if p not in levou and Geometry3D.get_closest_point_to_segment(c, a, b).distance_to(c) < 1.1:
			levou.append(p)
			p.hit(dano, a, 8)
			Fx.sparks(c, Jurado.NEVOA, 10, 7, 0.07, 0.4)
