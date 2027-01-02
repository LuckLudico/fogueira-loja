class_name FogoAzul
extends Node3D
## Fogo azul vivo, preso num ponto do corpo: linguas que sobem, deitam para tras na corrida, faiscas e luz tremendo.

static var malha: ArrayMesh
var mat := ShaderMaterial.new()
var luz := OmniLight3D.new()
var porte := 1.0
var forca := 1.0
var vento := Vector3.ZERO
var vento_v := Vector3.ZERO
var t := randf() * 9.0
var apagando := false


static func novo(tam: float) -> FogoAzul:
	var f := FogoAzul.new()
	f.porte = tam
	return f


static func fitas() -> ArrayMesh:
	if malha:
		return malha
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 0
	for i in 7:
		for h in 13:
			for x in 2:
				st.set_uv(Vector2(x, h / 12.0))
				st.set_uv2(Vector2(i, 0))
				st.add_vertex(Vector3.ZERO)
		for h in 12:
			var a := n + h * 2
			for q: int in [a, a + 1, a + 2, a + 1, a + 3, a + 2]:
				st.add_index(q)
		n += 26
	malha = st.commit()
	return malha


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	mat.shader = load("res://shaders/fogo_azul.gdshader")
	mat.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	mat.set_shader_parameter("porte", porte)
	var m := MeshInstance3D.new()
	m.mesh = fitas()
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(Vector3.ONE * -2.5 * porte, Vector3.ONE * 5.0 * porte)
	add_child(m)
	luz.light_color = Color(0.25, 0.55, 1.0)
	luz.omni_range = 5.5 * porte
	luz.position.y = porte * 0.45
	luz.distance_fade_enabled = true
	luz.distance_fade_begin = 38
	luz.distance_fade_length = 12
	add_child(luz)


func segue(p: Vector3, vel: Vector3, d: float) -> void:
	## O vento empurra para tras e a chama responde com atraso, como mola leve.
	t += d
	global_position = p
	d = minf(d, 0.033)
	var quer := (-vel * 0.13 + Vector3(sin(t * 1.3), 0, cos(t * 0.9)) * 0.06).limit_length(1.5)
	vento_v += ((quer - vento) * 70.0 - vento_v * 11.0) * d
	vento += vento_v * d
	if apagando:
		forca = move_toward(forca, 0.0, d / 1.3)
	visible = forca > 0.01
	mat.set_shader_parameter("vento", vento)
	mat.set_shader_parameter("forca", forca)
	luz.light_energy = forca * (2.1 + sin(t * 17.0) * 0.35 + sin(t * 29.0 + 1.7) * 0.28 + sin(t * 7.3) * 0.3)
	if visible and randf() < d * 9.0 * forca:
		Fx.sparks(p + Vector3.UP * porte * 0.35, Color(0.35, 0.65, 1.0), 1, 1.6, 0.035, 0.9, Vector3.UP + vento * 0.8, 35, -1.5)


func apaga() -> void:
	apagando = true
