class_name Veu
extends MeshInstance3D
## Nevoa dos soldados do Reino: fios finos que saem das juntas e correm rente ao chao atras deles.

const LIGADO := false          # desligado: em foto parecia mancha. Mudar para true liga em todos os soldados
const LONGE := 42.0
const JUNTAS := ["peito", "mao.E", "mao.D", "pe.E", "pe.D", "canela.E", "canela.D", "quadril", "cabeca", "tpe.E", "tpe.D"]
static var malha: ArrayMesh
var mat := ShaderMaterial.new()
var ossos: Array[int] = []
var corpo: Corpo
var porte := 1.0
var forca := 0.0
var fim := false
var arrasto := Vector3.ZERO


static func novo(c: Corpo, tam: float) -> Veu:
	if not LIGADO or not c.esq:
		return null
	var v := Veu.new()
	v.corpo = c
	v.porte = tam
	for o: String in JUNTAS:
		var i := c.esq.find_bone(o)
		if i >= 0 and v.ossos.size() < 9:
			v.ossos.append(i)
	return v if v.ossos.size() > 2 else null


static func fitas() -> ArrayMesh:
	if malha:
		return malha
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 0
	for i in 9:
		for h in 17:
			for x in 2:
				st.set_uv(Vector2(x, h / 16.0))
				st.set_uv2(Vector2(i, 0))
				st.add_vertex(Vector3.ZERO)
		for h in 16:
			var a := n + h * 2
			for q: int in [a, a + 1, a + 2, a + 1, a + 3, a + 2]:
				st.add_index(q)
		n += 34
	malha = st.commit()
	return malha


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	mesh = fitas()
	mat.shader = load("res://shaders/veu.gdshader")
	mat.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	mat.set_shader_parameter("porte", porte)
	material_override = mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-3, -1, -3) * porte, Vector3(6, 4, 6) * porte)


func segue(p: Vector3, vel: Vector3, d: float) -> void:
	var cam := get_viewport().get_camera_3d()
	var longe := cam != null and cam.global_position.distance_squared_to(p) > LONGE * LONGE
	forca = move_toward(forca, 0.0 if fim or longe else 1.0, d * 0.9)
	visible = forca > 0.01
	if not visible:
		return
	global_position = p
	arrasto = arrasto.lerp((-vel * Vector3(1, 0, 1) * 0.22).limit_length(2.4), 1 - exp(-2.6 * d))
	var l := PackedVector3Array()
	for i in 9:
		l.append(corpo.esq.global_transform * corpo.esq.get_bone_global_pose(ossos[i % ossos.size()]).origin)
	mat.set_shader_parameter("junta", l)
	mat.set_shader_parameter("arrasto", arrasto)
	mat.set_shader_parameter("chao", World.me.h(p.x, p.z) if World.me else 0.0)
	mat.set_shader_parameter("forca", forca)
