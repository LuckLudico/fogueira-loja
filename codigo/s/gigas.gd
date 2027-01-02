class_name Gigas
extends Boss
## Base dos dois colossos do Reino: corpo com esqueleto, golpes pela janela da animacao e formas que seguem os ossos.

var corpo: Corpo
var act := ""                  # animacao do golpe de agora (vai pela rede)
var levou := []
var ponto_ := Vector3.ZERO
var partes: Array[Dictionary] = []     # {osso, r, forma}


func tamanho() -> Array:
	## [osso, raio] das partes que levam tiro e empurram.
	return []


func build() -> void:
	collision_mask = 0
	add_child(hum)
	hum.stream = Sfx.bank["beam"][0]
	hum.bus = "Efeitos"
	hum.unit_size = 25
	corpo = Corpo.novo(kind)
	rig = corpo
	add_child(corpo)
	if corpo.olhos:
		corpo.olhos.alvo = target
	for q: Array in tamanho():
		if not corpo.tem_osso(q[0]):
			continue
		var cs := CollisionShape3D.new()
		cs.shape = SphereShape3D.new()
		cs.shape.radius = q[1]
		add_child(cs)
		partes.append({osso = q[0], r = q[1], forma = cs})
	rest = 2.0
	nasce()


func nasce() -> void:
	pass


func mid() -> Vector3:
	return corpo.osso("peito") if corpo else global_position


func closest(p: Vector3) -> Vector3:
	var best := mid()
	for q in partes:
		var c := (q.forma as CollisionShape3D).global_position
		var x := c + (p - c).limit_length(q.r)
		if x.distance_to(p) < best.distance_to(p):
			best = x
	return best


func head_at() -> Vector3:
	return corpo.osso("cabeca")


func head_r() -> float:
	return 2.2


func brute() -> bool:
	return false


func _physics_process(d: float) -> void:
	if dead:
		return
	clock += d
	clock_all += d
	rest -= d
	hunt(d)
	smolder(d)
	if dead:
		return
	if bleed > 0:
		bleed_t -= d
		if bleed_t <= 0:
			bleed_t = 0.35
			var b := minf(bleed, maxf(bleed * 0.25, 4 * maxf(target.power, 1)))
			bleed -= b
			hurt(b, mid(), 0)
			if dead:
				return
	pull = Vector3.ZERO
	push = Vector3.ZERO
	shock(d)
	pensa(d)


func pensa(_d: float) -> void:
	pass


func rumo() -> Vector3:
	return Vector3(sin(yaw), 0, cos(yaw))


func bate(a: String, vel := 1.0) -> void:
	## Comeca um golpe.
	act = a
	levou.clear()
	go("golpe")
	corpo.play(a, 0.15, vel, 0.0, true)
	ponto_ = corpo.osso(corpo.golpe(a).osso)


func varre_(g: Dictionary, k_dano: float, empurra: float, teto := INF) -> void:
	## Machuca quem o osso atravessar. "teto": quem estiver mais alto que isso do chao escapa.
	var at := corpo.osso(g.osso)
	for p: Player in prey():
		if p in levou:
			continue
		var c := p.global_position + Vector3.UP * 0.9
		var alto := p.global_position.y - World.me.h(p.global_position.x, p.global_position.z)
		if alto < teto and Geometry3D.get_closest_point_to_segment(c, ponto_, at).distance_to(c) < g.raio + 0.5:
			levou.append(p)
			p.hit(dmg * k_dano, global_position, empurra, Player.hot(k.glow))
	World.me.wreck(at, g.raio, 200)
	ponto_ = at


func follow(q: Dictionary) -> void:
	super(q)
	if corpo and state in ["golpe", "vira"]:
		levou.clear()
		corpo.play(act, 0.15, 1.0, clock, true)


func manequim() -> bool:
	## Galeria: so repete a animacao pedida.
	if not demo:
		return false
	var a := demo if demo not in ["idle", "run"] else "parado" if demo == "idle" else "andar" if kind == "carrasco" else "anda"
	if corpo.nome != a or not corpo.laco(a) and corpo.t > corpo.dur(a) + 0.8:
		corpo.play(a, 0.2, 1.0, 0.0, true)
	velocity = Vector3.ZERO
	return true


func _process(d: float) -> void:
	if not corpo:
		return
	flash = maxf(flash - d * 8, 0)
	if flash != lit:
		lit = flash
		rig.show_flash(flash * 0.6)
	rig.rotation.y = yaw
	corpo.animate(d, velocity)
	for q in partes:
		(q.forma as CollisionShape3D).global_position = corpo.osso(q.osso)
	if corpo.olhos and not dead:
		corpo.olhos.alvo = target
		corpo.olhos.peso_cabeca = 0.0 if state == "golpe" else 1.0
