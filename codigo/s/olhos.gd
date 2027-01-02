class_name Olhos
extends SkeletonModifier3D
## Olhos vivos: seguem o jogador, piscam, apertam de dor e fecham ao morrer.
## Uso: var o := Olhos.liga(corpo, "alvorn"); o.alvo = jogador
## Ossos: olho.E/D (o osso aponta para onde o olho olha), palp.E/D e palpb.E/D (girar + em volta do proprio osso fecha).
## Roda depois da animacao e nao mexe nela. So visual: nao vai pela rede.

const FICHAS := "res://assets/world/reino41/bichos.json"
static var fichas: Dictionary = {}

var alvo: Node3D                    ## quem ele olha. Vazio: olha em volta
var altura := 1.5                   ## ponto do alvo acima do chao
var peso_cabeca := 1.0              ## 0 durante um golpe: so os olhos seguem
var aperta := 0.0                   ## 0 a 1: olho meio fechado (raiva, dor, sono)
var fechado := false                ## fecha devagar e fica (morte, sono)
var vira := 30.0                    ## graus que o olho gira
var cabeca := 12.0                  ## graus que a cabeca acompanha
var fecha := Vector2(40.0, 18.0)    ## graus de cada palpebra
var pisca := Vector2(2.5, 7.0)      ## segundos entre piscadas
var lento := 1.0                    ## gigante pisca devagar
var alcance := 160.0                ## alem disso nao calcula

var _olho: Array[int] = []
var _palp: Array[int] = []
var _palpb: Array[int] = []
var _cab := -1
var _gaze: Array[Vector3] = [Vector3.UP, Vector3.UP]
var _quer: Array[Vector3] = [Vector3.UP, Vector3.UP]
var _giro := Quaternion.IDENTITY
var _espera := 1.5
var _t := -1.0
var _salto := 0.0
var _treme := Vector3.ZERO
var _solto := Vector3.ZERO
var _f := 0.0
var _dor := 0.0

static func liga(corpo: Node, id := "") -> Olhos:
	var sk: Skeleton3D = corpo if corpo is Skeleton3D else null
	if not sk:
		for n: Node in corpo.find_children("*", "Skeleton3D", true, false):
			if (n as Skeleton3D).find_bone("olho.E") >= 0: sk = n; break
	if not sk or sk.find_bone("olho.E") < 0: return null
	var o := Olhos.new(); o.name = "Olhos"; var c: Dictionary = ficha(id).get("olhos", {})
	o.vira = c.get("vira", o.vira); o.cabeca = c.get("cabeca", o.cabeca); o.lento = c.get("lento", o.lento); o.alcance = c.get("alcance", o.alcance)
	if c.has("fecha"): o.fecha = Vector2(c.fecha[0], c.fecha[1])
	if c.has("pisca"): o.pisca = Vector2(c.pisca[0], c.pisca[1])
	sk.add_child(o); return o

static func ficha(id: String) -> Dictionary:
	if fichas.is_empty() and FileAccess.file_exists(FICHAS):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(FICHAS))
		if j is Dictionary: fichas = j
	return fichas.get(id, {})

func _ready() -> void:
	_acha(); _espera = randf_range(0.4, pisca.y)

func _acha() -> void:
	var sk := get_skeleton()
	if not sk: return
	_olho.clear(); _palp.clear(); _palpb.clear(); _cab = sk.find_bone("cabeca")
	for l: String in [".E", ".D"]: _olho.append(sk.find_bone("olho" + l)); _palp.append(sk.find_bone("palp" + l)); _palpb.append(sk.find_bone("palpb" + l))

## Levou dano: aperta os olhos por um instante.
func dor(forca := 1.0) -> void: _dor = maxf(_dor, clampf(forca, 0.0, 1.0))
func piscar() -> void: if _t < 0.0: _t = 0.0
func morre() -> void: fechado = true; alvo = null
func acorda() -> void: fechado = false; aperta = 0.0

func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if not sk or _olho.is_empty() or _olho[0] < 0: return
	var cam := sk.get_viewport().get_camera_3d() if sk.is_inside_tree() else null
	if cam and cam.global_position.distance_squared_to(sk.global_position) > alcance * alcance: return
	_tempo(delta)
	var inv := sk.global_transform.affine_inverse(); var tem := is_instance_valid(alvo) and alvo.is_inside_tree() and not fechado
	var ponto := inv * (alvo.global_position + Vector3.UP * altura) if tem else Vector3.ZERO
	# a cabeca acompanha um pouco
	if _cab >= 0 and cabeca > 0.0:
		var g := sk.get_bone_global_pose(_cab); var quer := Quaternion.IDENTITY
		if tem and peso_cabeca > 0.0:
			var a := g.basis.y.normalized(); var b := (ponto - g.origin).normalized(); var ang := a.angle_to(b)
			if ang > 0.01 and ang < 2.3: quer = Quaternion(a.cross(b).normalized(), minf(ang, deg_to_rad(cabeca)) * peso_cabeca * clampf((2.3 - ang) / 0.5, 0.0, 1.0))
		_giro = _giro.slerp(quer, 1.0 - exp(-delta * 3.2 / lento)).normalized()
		if _giro.get_angle() > 0.002: sk.set_bone_global_pose(_cab, Transform3D(Basis(_giro) * g.basis, g.origin))
	# olhos e palpebras
	for i: int in 2:
		if _olho[i] < 0: continue
		var r := sk.get_bone_rest(_olho[i]); var pai := sk.get_bone_global_pose(sk.get_bone_parent(_olho[i])); var base := (pai * r).orthonormalized(); var d := Vector3.UP
		if tem:
			var l := (base.basis.inverse() * (ponto - base.origin)).normalized(); var ang := Vector3.UP.angle_to(l)
			if ang > 0.001 and ang < 2.2: d = Vector3.UP.rotated(Vector3.UP.cross(l).normalized(), minf(ang, deg_to_rad(vira)))
		else: d = (Vector3.UP + _solto).normalized()
		d = (d + _treme).normalized()
		if d.angle_to(_quer[i]) > 0.045 or _salto <= 0.0: _quer[i] = d      # olho de verdade anda aos saltos
		_gaze[i] = _gaze[i].slerp(_quer[i], 1.0 - exp(-delta * 24.0 / lento)).normalized()
		var eixo := Vector3.UP.cross(_gaze[i])
		var q := Quaternion(eixo.normalized(), Vector3.UP.angle_to(_gaze[i])) if eixo.length_squared() > 1e-8 else Quaternion.IDENTITY
		sk.set_bone_pose_rotation(_olho[i], r.basis.get_rotation_quaternion() * q)
		var sobe := (base.basis * _gaze[i] - base.basis.y).dot(Vector3.UP)
		var f := clampf(_f - sobe * 0.35, -0.15, 1.0)
		if _palp[i] >= 0: sk.set_bone_pose_rotation(_palp[i], sk.get_bone_rest(_palp[i]).basis.get_rotation_quaternion() * Quaternion(Vector3.UP, deg_to_rad(fecha.x * f)))
		if _palpb[i] >= 0: sk.set_bone_pose_rotation(_palpb[i], sk.get_bone_rest(_palpb[i]).basis.get_rotation_quaternion() * Quaternion(Vector3.UP, deg_to_rad(fecha.y * clampf(_f, 0.0, 1.0))))

func _tempo(delta: float) -> void:
	_salto -= delta; _dor = maxf(_dor - delta * 1.6, 0.0)
	if _salto < -0.05: _salto = randf_range(0.35, 1.7); _treme = Vector3(randf_range(-0.035, 0.035), 0.0, randf_range(-0.035, 0.035)); _solto = Vector3(randf_range(-0.35, 0.35), 0.0, randf_range(-0.35, 0.35))
	var p := 0.0
	if _t >= 0.0:
		_t += delta / lento
		p = clampf(_t / 0.07, 0.0, 1.0) if _t < 0.10 else 1.0 - clampf((_t - 0.10) / 0.16, 0.0, 1.0)
		if _t > 0.26: _t = -1.0; _espera = 0.12 if randf() < 0.14 else randf_range(pisca.x, pisca.y)
	else:
		_espera -= delta
		if _espera <= 0.0 and not fechado: _t = 0.0
	var fim := 1.0 if fechado else maxf(p, maxf(aperta * 0.75, _dor * 0.8))
	_f = move_toward(_f, fim, delta * 0.9) if fechado else (fim if p > 0.0 else move_toward(_f, fim, delta * 7.0))
