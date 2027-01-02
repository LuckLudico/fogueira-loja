class_name Planeta
extends Node3D
## Um dos seis mundos visto do espaco. Raio 1: quem usa escolhe o tamanho.

const NAMES := ["Cleta-526", "Nulo-11", "Burclementapotamina 2", "Xargaz-120", "Claventorm-881", "Nero-019", "Zênite-000", "Sol-003", "Jura-210"]
const OF := [0, 2, 1, 3, 4, 5, 6, 7, 8]     # bioma do jogo -> mundo desta lista
# ar, luz propria, nuvem, quanto de nuvem, relevo, aneis
const LOOK := [
	[Color(0.35, 0.85, 0.80), Color(0.95, 0.35, 0.85), Color(1, 1, 1), 0.85, 6.0, false],
	[Color(1.0, 0.66, 0.34), Color(0.4, 0.9, 0.8), Color(1.0, 0.86, 0.66), 0.30, 7.0, true],
	[Color(0.55, 0.80, 1.0), Color(0.30, 0.75, 1.0), Color(0.95, 0.98, 1), 0.55, 6.0, false],
	[Color(1.0, 0.46, 0.24), Color(1.0, 0.40, 0.08), Color(0.92, 0.66, 0.52), 0.28, 9.0, false],
	[Color(0.30, 0.68, 1.0), Color(0.3, 1.0, 0.9), Color(1, 1, 1), 1.0, 5.0, false],
	[Color(1.0, 0.13, 0.10), Color(1.0, 0.06, 0.04), Color(0.42, 0.10, 0.10), 0.62, 7.0, true],
	[Color(0.55, 0.72, 1.0), Color(0.12, 0.42, 1.0), Color(0.96, 0.98, 1.0), 0.0, 9.0, false],
	[Color(1.0, 0.34, 0.12), Color(1.0, 0.36, 0.06), Color(0.30, 0.14, 0.11), 0.45, 8.0, false],
	[Color(0.82, 0.86, 0.95), Color(1.0, 0.16, 0.10), Color(1, 1, 1), 0.45, 7.0, false],
]
var id := 0
var ball := MeshInstance3D.new()
var mat := ShaderMaterial.new()
var haze := ShaderMaterial.new()
var sun := Vector3(0.6, 0.35, 0.7)


static func title(biome: int) -> String:
	return NAMES[OF[clampi(biome, 0, 8)]]


func _init(i := 0, sun_ := Vector3(0.6, 0.35, 0.7)) -> void:
	id = clampi(i, 0, 8)
	sun = sun_


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if id == 7:
		add_child(Partida.new(sun))
		rotation.x = 0.12
		return
	var q: Array = LOOK[id]
	var m := SphereMesh.new()
	m.radius = 1
	m.height = 2
	m.radial_segments = 192
	m.rings = 96
	ball.mesh = m
	mat.shader = load("res://shaders/planeta%s.gdshader" % ("_topo" if id == 6 else ""))
	mat.set_shader_parameter("face", load("res://assets/world/planeta_%d.webp" % id))
	mat.set_shader_parameter("data", load("res://assets/world/planeta_%d_d.webp" % id))
	mat.set_shader_parameter("grain", load("res://assets/world/noise.png"))
	mat.set_shader_parameter("cloud", load("res://assets/world/planeta_nuvens.webp"))
	mat.set_shader_parameter("sun", sun)
	mat.set_shader_parameter("air", q[0])
	mat.set_shader_parameter("glow", q[1])
	mat.set_shader_parameter("mist", q[2])
	mat.set_shader_parameter("clouds", q[3])
	mat.set_shader_parameter("bump", q[4])
	mat.set_shader_parameter("turn", id * 0.17)
	ball.material_override = mat
	ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ball)
	var a := MeshInstance3D.new()
	a.mesh = m
	a.scale = Vector3.ONE * 1.035
	haze.shader = load("res://shaders/ar.gdshader")
	haze.set_shader_parameter("sun", sun)
	haze.set_shader_parameter("air", q[0])
	a.material_override = haze
	a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(a)
	if q[5]:
		var r := MeshInstance3D.new()
		var p := QuadMesh.new()
		p.size = Vector2.ONE * 5.2
		p.orientation = PlaneMesh.FACE_Y
		r.mesh = p
		r.rotation = Vector3(0.32, 0, 0.22)
		var g := ShaderMaterial.new()
		g.shader = load("res://shaders/anel_planeta.gdshader")
		g.set_shader_parameter("sun", sun)
		g.set_shader_parameter("ink", (q[0] as Color).lerp(Color(0.9, 0.85, 0.8), 0.5))
		r.material_override = g
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(r)
	rotation.x = 0.22


func land(dir: Vector3) -> void:
	## So a Terra partida: vira o rasgo para "dir" (no mundo), e a capsula cai em terra firme.
	for c in get_children():
		if c is Partida:
			(c as Partida).turn_to(global_basis.orthonormalized().inverse() * dir)


func _process(d: float) -> void:
	ball.rotate_y(d * 0.004)
