class_name Corda41 extends MeshInstance3D
## Corda ou corrente entre dois nos, com peso e balanco. Uso: var c := Corda41.nova(mundo, no_a, no_b, folga); c.corta()
const N := 15
const LADOS := 6
var a: Node3D; var b: Node3D; var da := Vector3.ZERO; var db := Vector3.ZERO; var raio := 0.085; var folga := 1.06; var cortada := false; var onde := 7; var idade := 0.0; var chao := Callable()   ## chao: func(Vector3) -> float, altura do chao
var _p := PackedVector3Array(); var _v := PackedVector3Array(); var _l := 1.0; var _am: ArrayMesh
static func nova(pai: Node, no_a: Node3D, no_b: Node3D, folga_ := 1.06, raio_ := 0.085) -> Corda41:
	var c := Corda41.new(); c.a = no_a; c.b = no_b; c.folga = folga_; c.raio = raio_; c.top_level = true; pai.add_child(c); return c
func _ready() -> void:
	_am = ArrayMesh.new(); mesh = _am; var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/world/reino41/corda.png"); m.normal_enabled = true; m.normal_texture = load("res://assets/world/reino41/corda_normal.png"); m.roughness = 0.95; material_override = m; extra_cull_margin = 40.0; arruma()
func arruma() -> void:
	_p.resize(N); _v.resize(N); var x := a.global_transform * da; var y := b.global_transform * db; _l = x.distance_to(y) * folga / float(N - 1)
	for i: int in N: _p[i] = x.lerp(y, float(i) / float(N - 1)) - Vector3.UP * sin(PI * float(i) / float(N - 1)) * 0.6; _v[i] = _p[i]
## Arrebenta no ponto i (0 a 14); as duas metades caem e somem em 12 s.
func corta(i := -1) -> void:
	if cortada: return
	cortada = true; idade = 0.0; onde = clampi(i if i >= 0 else N / 2, 1, N - 2)
	for k: int in N: _v[k] = _p[k] - Vector3(randf_range(-1, 1), randf_range(0.4, 1.4), randf_range(-1, 1)) * 0.07
func _physics_process(dt: float) -> void:
	if not is_instance_valid(a) or not is_instance_valid(b): queue_free(); return
	if cortada:
		idade += dt
		if idade > 12.0: queue_free(); return
	var x := a.global_transform * da; var y := b.global_transform * db
	if not cortada:
		var d := x.distance_to(y)
		if d > _l * float(N - 1) * 3.0: arruma()
		elif d > _l * float(N - 1): _l = d / float(N - 1)
	for i: int in N:
		var q := _p[i]; _p[i] += (_p[i] - _v[i]) * 0.985 + Vector3.DOWN * 9.8 * dt * dt; _v[i] = q
	for it: int in 10:
		_p[0] = x; _p[N - 1] = y
		for i: int in N - 1:
			if cortada and i == onde: continue
			var d := _p[i + 1] - _p[i]; var l := maxf(d.length(), 0.0001); var k := d * ((l - _l) / l * 0.5)
			if l < _l and not cortada and it < 5: continue
			_p[i] += k; _p[i + 1] -= k
	_p[0] = x; _p[N - 1] = y
	for i: int in N:
		var h: float = float(chao.call(_p[i])) if chao.is_valid() else 0.0
		if _p[i].y < h + raio: _p[i].y = h + raio; _v[i] = _v[i].lerp(_p[i], 0.35)
func _process(_dt: float) -> void:
	if _p.size() < N: return
	var V := PackedVector3Array(); var NN := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var up := Vector3(0.3, 1, 0.1).normalized(); var s := 0.0; var T := PackedFloat32Array()
	for i: int in N:
		var t := (_p[mini(i + 1, N - 1)] - _p[maxi(i - 1, 0)]).normalized(); var u := up.cross(t).normalized(); var w := t.cross(u)
		if i > 0: s += _p[i].distance_to(_p[i - 1])
		for j: int in LADOS + 1: var g := TAU * float(j) / float(LADOS); var n := u * cos(g) + w * sin(g); V.append(_p[i] + n * raio); NN.append(n); U.append(Vector2(float(j) / float(LADOS), s / (raio * 14.0))); T.append_array([t.x, t.y, t.z, 1.0])
	for i: int in N - 1:
		if cortada and i == onde: continue
		for j: int in LADOS: var k := i * (LADOS + 1) + j; I.append_array([k, k + LADOS + 1, k + 1, k + 1, k + LADOS + 1, k + LADOS + 2])
	var q := []; q.resize(Mesh.ARRAY_MAX); q[Mesh.ARRAY_VERTEX] = V; q[Mesh.ARRAY_NORMAL] = NN; q[Mesh.ARRAY_TEX_UV] = U; q[Mesh.ARRAY_TANGENT] = T; q[Mesh.ARRAY_INDEX] = I; _am.clear_surfaces(); _am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q)
