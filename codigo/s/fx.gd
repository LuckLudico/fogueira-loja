extends Node3D
## Efeitos em lotes criados uma unica vez: nada e alocado durante o combate.

const EMBER := Color(1.0, 0.42, 0.1)
const LIGHT := Color(0.35, 0.9, 1.0)
const GOLD := Color(1.0, 0.72, 0.3)

var glow := ShaderMaterial.new()
var soft := ShaderMaterial.new()
var zone_mat := ShaderMaterial.new()
var pools := {}
var live: Array[Dictionary] = []
var stop_until := 0
var shake := 0.0
var bank: Array[CPUParticles3D] = []
var bi := 0
var lamps: Array[OmniLight3D] = []
var li := 0
var texts: Array[Label3D] = []
var ti := 0


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	glow.shader = load("res://shaders/glow.gdshader")
	soft.shader = glow.shader
	soft.set_shader_parameter("soft", 1.0)
	zone_mat.shader = load("res://shaders/zone.gdshader")
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1
	cyl.bottom_radius = 0.4
	cyl.height = 1
	cyl.radial_segments = 8
	cyl.rings = 1
	var ball := SphereMesh.new()
	ball.radius = 1
	ball.height = 2
	ball.radial_segments = 24
	ball.rings = 12
	var tor := TorusMesh.new()
	tor.inner_radius = 0.93
	tor.outer_radius = 1.0
	tor.rings = 48
	tor.ring_segments = 6
	var disc := BoxMesh.new()
	disc.size = Vector3(2, 2, 2)
	var tube := CylinderMesh.new()
	tube.height = 1
	tube.cap_top = false
	tube.cap_bottom = false
	tube.top_radius = 1.04
	tube.bottom_radius = 0.98
	tube.radial_segments = 48
	var wall := ShaderMaterial.new()
	wall.shader = load("res://shaders/wall.gdshader")
	for m: ShaderMaterial in [wall, zone_mat]:
		m.set_shader_parameter("blot", load("res://assets/world/noise.png"))
	fill("beam", cyl, glow, 60)
	fill("ball", ball, soft, 40)
	fill("ring", tor, glow, 40)
	fill("zone", disc, zone_mat, 30)
	fill("wall", tube, wall, 30)
	var bit := BoxMesh.new()
	bit.size = Vector3(0.28, 0.28, 1.0)
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.vertex_color_use_as_albedo = true
	bit.material = pm
	var curve := Curve.new()
	curve.add_point(Vector2(0, 1))
	curve.add_point(Vector2(1, 0))
	for i in 48:
		var p := CPUParticles3D.new()
		p.mesh = bit
		p.one_shot = true
		p.explosiveness = 1
		p.emitting = false
		p.scale_amount_curve = curve
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(p)
		bank.append(p)
	for i in 6:
		var l := OmniLight3D.new()
		l.light_energy = 0
		l.visible = false
		add_child(l)
		lamps.append(l)
	for i in 40:
		var l := Label3D.new()
		l.font = load("res://assets/ui/Bold.ttf")
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.fixed_size = true
		l.pixel_size = 0.0011
		l.outline_size = 10
		l.visible = false
		add_child(l)
		texts.append(l)


func fill(id: String, mesh: Mesh, mat: Material, n: int) -> void:
	pools[id] = []
	for i in n:
		var m := MeshInstance3D.new()
		m.mesh = mesh
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visible = false
		add_child(m)
		pools[id].append(m)


var hue := 0            # cor do fogo de quem esta agindo agora: 0 laranja, 1 azul, 2 verde, 3 branco
const HUES := [Color.WHITE, Color(0.16, 0.48, 1.0), Color(0.22, 1.0, 0.28), Color(0.82, 0.90, 1.0), Color(0.40, 0.12, 0.66)]


func dye(c: Color) -> Color:
	## Efeito cor de fogo segue a cor das chamas do dono.
	if hue == 0 or c.r < c.b + 0.12 or c.r < c.g:
		return c
	var v := maxf(c.r, maxf(c.g, c.b))
	var to: Color = HUES[hue].lerp(Color(1, 1, 1), smoothstep(0.55, 1.0, c.g / v) * 0.55)
	return Color(to.r * v, to.g * v, to.b * v, c.a)


func take(id: String, c: Color, life: float, s0: Vector3, s1: Vector3, hold := 0.0) -> MeshInstance3D:
	c = dye(c)
	var p: Array = pools[id]
	var m: MeshInstance3D = p.pop_front()
	p.append(m)
	for i in range(live.size() - 1, -1, -1):
		if live[i].m == m:
			live.remove_at(i)
	m.visible = true
	m.basis = Basis.from_scale(s0)
	m.set_instance_shader_parameter("ink", c)
	live.append({m = m, t = 0.0, life = life, s0 = s0, s1 = s1, c = c, b = Basis(), hold = hold})
	return m


func _process(d: float) -> void:
	if stop_until and Time.get_ticks_msec() >= stop_until:
		stop_until = 0
		Engine.time_scale = Painel.speed
	shake = maxf(shake - d * 1.7, 0)
	for i in range(live.size() - 1, -1, -1):
		var e := live[i]
		e.t += d
		var k: float = e.t / e.life
		if k >= 1:
			e.m.visible = false
			live.remove_at(i)
			continue
		var q := 1 - pow(1 - k, 4)
		e.m.basis = e.b * Basis.from_scale((e.s0 as Vector3).lerp(e.s1, q).max(Vector3.ONE * 0.001))
		var c: Color = e.c
		c.a *= 1 - smoothstep(e.hold, 1.0, k)
		e.m.set_instance_shader_parameter("ink", c)


func clear() -> void:
	for e in live:
		e.m.visible = false
	live.clear()


var quiet := false       # dano vindo de outro PC nao mostra numero aqui


func hitstop(ms: int) -> void:
	if Sfx.from or Rede.playing and ms < 100:
		return
	stop_until = Time.get_ticks_msec() + ms
	Engine.time_scale = 0.08


func eye(pos := Vector3.INF) -> Camera3D:
	## Camera em uso; com a tela dividida, a mais perto do ponto pedido.
	var c := get_viewport().get_camera_3d()
	if c or not Cfg.duo:
		return c
	for p in Player.squad:
		if is_instance_valid(p) and p.is_inside_tree() and (not c or pos != Vector3.INF and p.cam.global_position.distance_to(pos) < c.global_position.distance_to(pos)):
			c = p.cam
	return c


func jolt(amount: float, pos := Vector3.INF) -> void:
	if Sfx.from and pos == Vector3.INF:
		pos = Sfx.from.global_position
	if pos != Vector3.INF:
		var c := eye(pos)
		if c:
			amount *= clampf(1.3 - c.global_position.distance_to(pos) / 45, 0, 1)
	shake = minf(maxf(shake, amount), 1)


func beam(a: Vector3, b: Vector3, c: Color, w: float, life: float) -> void:
	var l := a.distance_to(b)
	if l < 0.2:
		return
	var m := take("beam", c, life, Vector3(w, l, w), Vector3(w * 0.05, l, w * 0.05))
	var y := (b - a) / l
	var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	live[-1].b = Basis(x, y, x.cross(y))
	m.global_position = (a + b) / 2
	m.basis = live[-1].b * Basis.from_scale(live[-1].s0)
	if Campo.me:
		Campo.me.rastro(a, b)


func bolt(a: Vector3, b: Vector3, c: Color) -> void:
	# Raio quebrado entre dois pontos.
	var p := a
	for i in 5:
		var q := a.lerp(b, (i + 1) / 5.0)
		if i < 4:
			q += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * a.distance_to(b) * 0.08
		beam(p, q, c, 0.05, 0.22)
		p = q


func flash(pos: Vector3, c: Color, r: float, life := 0.14) -> void:
	take("ball", c, life, Vector3.ONE * r * 0.4, Vector3.ONE * r).global_position = pos


func ring(pos: Vector3, c: Color, r: float, life := 0.45) -> void:
	take("ring", c, life, Vector3.ONE * r * 0.1, Vector3(r, 0.6, r)).global_position = pos


func zone(pos: Vector3, r: float, life: float, c := Color(1, 0.25, 0.08), low := 0.0) -> void:
	## Aviso de ataque no chao. O estilo muda com a cor do inimigo.
	# low: teto do aviso, para nao pintar o corpo de quem esta em cima dele.
	var deep := low if low > 0 else 0.9 + r * 0.55
	var m := take("zone", c, life, Vector3(r, deep, r), Vector3(r, deep, r), 0.96)
	m.global_position = pos
	m.set_instance_shader_parameter("spot", Vector4(pos.x, pos.y, pos.z, r))
	m.set_instance_shader_parameter("style", 1.0 if c.b > c.r and c.b >= c.g * 0.95 else (2.0 if c.g > c.r else 0.0))
	var high := 0.9 + r * 0.22
	var w := take("wall", c, life, Vector3(r, high, r), Vector3(r, high, r), 0.9)
	w.global_position = pos + Vector3.UP * (high / 2 - 0.25)
	var t := m.create_tween()
	t.tween_method(func(x: float):
		m.set_instance_shader_parameter("fill", x)
		w.set_instance_shader_parameter("fill", x), 0.0, 1.0, life)
	# Fagulhas sobem da borda enquanto carrega.
	for i in int(life / 0.22):
		t = m.create_tween()
		t.tween_interval(i * 0.22)
		t.tween_callback(func():
			var a := randf() * TAU
			var p := pos + Vector3(cos(a), 0, sin(a)) * r * randf_range(0.3, 1.0)
			sparks(p, c, 5, 3.0 + r * 0.3, 0.07, 0.6, Vector3.UP, 16, 2.0))


func sparks(pos: Vector3, c: Color, n := 10, speed := 7.0, size := 0.08, life := 0.5, dir := Vector3.UP, spread := 180.0, fall := -14.0) -> void:
	c = dye(c)
	bi = (bi + 1) % bank.size()
	var p := bank[bi]
	p.amount = n
	p.lifetime = life
	var top := maxf(maxf(c.r, c.g), maxf(c.b, 1.0))
	p.color = Color(c.r / top, c.g / top, c.b / top)
	p.direction = dir
	p.spread = spread
	p.gravity = Vector3(0, fall, 0)
	p.initial_velocity_min = speed * 0.3
	p.initial_velocity_max = speed
	p.scale_amount_min = size * 0.5
	p.scale_amount_max = size
	p.global_position = pos
	p.restart()


func lamp(pos: Vector3, c: Color, r: float, e := 5.0, life := 0.35) -> void:
	c = dye(c)
	li = (li + 1) % lamps.size()
	var l := lamps[li]
	l.visible = true
	l.light_color = c
	l.omni_range = r
	l.light_energy = e
	l.global_position = pos
	var t := l.create_tween()
	t.tween_property(l, "light_energy", 0.0, life)
	t.tween_callback(func(): l.visible = l.light_energy > 0.01)


func boom(pos: Vector3, c: Color, r: float) -> void:
	if World.me and is_instance_valid(World.me):
		World.me.splash(pos, r * 0.6)
		if is_instance_valid(Critters.me):
			Critters.me.harm(pos, r)
		if c == LIGHT or c.r > 0.5 or c.b < 0.8:
			World.me.thaw(pos, r * 0.8)
	flash(pos, c, r * 0.55, 0.28)
	flash(pos, Color(1, 0.95, 0.85), r * 0.25, 0.12)
	ring(pos, c, r, 0.5)
	sparks(pos, c, int(8 + r * 5), r * 3.6, 0.1 + r * 0.015, 0.8)
	for i in int(3 + r):
		Vfx.puff(pos, Vfx.around(Vector3.UP, 1.1) * r * 1.6, r * 0.08, r * randf_range(0.16, 0.3), randf_range(0.5, 1.0), Color(0.3, 0.27, 0.28))
	lamp(pos + Vector3.UP, c, r * 3)


func number(pos: Vector3, amount: float, kind := 0) -> void:
	if quiet:
		return
	ti = (ti + 1) % texts.size()
	var l := texts[ti]
	l.visible = true
	l.text = str(maxi(roundi(amount), 1))
	l.font_size = [28, 40, 28][kind]
	l.modulate = [Color(1, 0.97, 0.9), Color(1, 0.62, 0.2), Color(0.5, 1, 0.5)][kind]
	l.outline_modulate = Color(0.05, 0.03, 0.06, 0.9)
	l.global_position = pos + Vector3(randf_range(-0.6, 0.6), randf_range(0, 0.4), randf_range(-0.6, 0.6))
	if l.has_meta("t") and l.get_meta("t").is_valid():
		l.get_meta("t").kill()
	var t := l.create_tween().set_parallel()
	l.set_meta("t", t)
	t.tween_property(l, "position:y", l.position.y + 1.3, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(l, "modulate:a", 0.0, 0.25).set_delay(0.4)
	t.tween_property(l, "outline_modulate:a", 0.0, 0.25).set_delay(0.4)
	t.chain().tween_callback(l.hide)


func word(pos: Vector3, t: String) -> void:
	## Uma palavra que sobe no lugar do numero.
	number(pos, 1.0, 1)
	texts[ti].text = t
	texts[ti].modulate = Color(0.92, 0.95, 1.0)


func warm() -> void:
	# Desenha um de cada efeito atras da tela de carregamento para compilar os shaders.
	var c := eye()
	if not c:
		return
	var p := c.global_position - c.global_basis.z * 6
	boom(p, EMBER, 1)
	beam(p, p + Vector3.UP, LIGHT, 0.1, 0.3)
	zone(p, 1, 0.3)
	number(p, 1)
