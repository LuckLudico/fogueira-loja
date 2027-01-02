class_name Sino
extends Interact
## Um dos tres sinos do Reino. Cada badalada arrebenta uma corrente da Jura.

const BRONZE := Color(0.85, 0.58, 0.28)
var n := 0
var corpo: Node3D
var balanca := 0.0


static func novo(g: Game, qual: int, em: Vector3) -> Sino:
	var s := Sino.new()
	s.game = g
	s.n = qual
	s.type = "sino"
	s.position = em
	s.reach = 4.2
	return s


static func casca() -> Node3D:
	## So o bronze, pendurado pela origem.
	var no := Node3D.new()
	if Titas.tem("sino"):
		Lib.piece(no, Titas.arquivo("sino"), "sino", World.me.ruin())
		return no
	var m := StandardMaterial3D.new()
	m.albedo_color = BRONZE.darkened(0.35)
	m.metallic = 0.85
	m.roughness = 0.38
	for q: Array in [[1.35, 1.0, 1.5, -1.75], [1.0, 0.55, 0.9, -0.6], [1.5, 1.38, 0.25, -2.55]]:
		var b := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.bottom_radius = q[0]
		c.top_radius = q[1]
		c.height = q[2]
		b.mesh = c
		b.material_override = m
		b.position.y = q[3]
		no.add_child(b)
	return no


func _ready() -> void:
	add_to_group("use")
	corpo = casca()
	corpo.position.y = 4.6
	add_child(corpo)
	if not Titas.tem("sino"):
		var pau := StandardMaterial3D.new()
		pau.albedo_color = Color(0.27, 0.19, 0.13)
		for q: Array in [[Vector3(0.4, 5.2, 0.4), Vector3(-2.2, 2.6, 0)], [Vector3(0.4, 5.2, 0.4), Vector3(2.2, 2.6, 0)], [Vector3(5.2, 0.45, 0.5), Vector3(0, 5.0, 0)]]:
			var b := MeshInstance3D.new()
			b.mesh = BoxMesh.new()
			b.mesh.size = q[0]
			b.material_override = pau
			b.position = q[1]
			add_child(b)
			b.create_convex_collision()
			b.get_child(0).set_meta("mat", "madeira")
	lamp = OmniLight3D.new()
	lamp.light_color = BRONZE
	lamp.omni_range = 12
	lamp.light_energy = 1.6
	lamp.position.y = 3
	add_child(lamp)


func prompt(_p: Player = null) -> String:
	return "" if used else "Tocar o sino"


func open_now() -> bool:
	return not used


func spot() -> Vector3:
	return global_position + Vector3.UP * 1.2


func use(_p: Player) -> void:
	if Rede.client():
		Rede.ask(type)
		return
	if used:
		return
	Rede.news("sino", [n])
	toca()


func toca() -> void:
	if used:
		return
	used = true
	balanca = 1.0
	lamp.light_energy = 0.4
	Sfx.at("temple", global_position, 10, 0.6)
	Sfx.far("temple", global_position, 6, 0.45)
	for i in 3:
		Fx.ring(global_position + Vector3.UP * 3, BRONZE, 14 + 10 * i, 0.8 + 0.4 * i)
	if game.temple is Juramento:
		(game.temple as Juramento).badalada(n)


func _process(d: float) -> void:
	clock += d
	balanca = maxf(balanca - d * 0.12, 0)
	corpo.rotation.z = sin(clock * 3.2) * 0.45 * balanca
	if not used and game and fmod(clock, 0.5) < d and clock > 60:
		Fx.sparks(global_position + Vector3.UP * 3, BRONZE, 3, 1.5, 0.08, 2.0, Vector3.UP, 30, 0.6)
