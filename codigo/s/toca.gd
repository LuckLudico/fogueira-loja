class_name Toca
extends Node3D
## Toca-discos da galeria: escolheu a musica, o disco sai da capa, desce no prato, e o braco vai ate o sulco e toca.

const LIST := {
	menu = ["Atlas", "Tema do menu."],
	explore = ["Exploração", "Toca em todos os biomas enquanto você anda pelo mundo."],
	b_colosso = ["", "Chefe da Mata do Sussurro."],
	b_soberana = ["", "Chefe da Mata do Sussurro."],
	b_yeti = ["", "Chefe do Ermo Branco."],
	b_verme = ["", "Chefe do Mar de Areia."],
	b_urso = ["", "Chefe do Planalto Rubro."],
	b_tubarao = ["", "Chefe do Mar das Mil Ilhas."],
	b_draco = ["", "Chefe do Deserto de Sangue. Primeira parte da luta."],
	b_draco2 = ["", "Chefe do Deserto de Sangue. Segunda parte da luta."],
	b_apex = ["", "Chefe da Terra."],
	b_rei = ["", "A última luta."],
	reino = ["Reino do Juramento", "Toca enquanto você anda pelo Reino."],
	b_carrasco = ["", "O gigante do Reino do Juramento."],
	b_alvorn = ["", "Chefe do Reino do Juramento. Primeira parte da luta."],
	b_alvorn2 = ["", "Chefe do Reino do Juramento. Ele sobe, e o raio vem junto."],
	b_alvorn3 = ["", "Chefe do Reino do Juramento. A espada fala por ele."],
	adeus = ["Adeus", "Toca nos finais."]}
const TOP := 1.255                         # tampo da caixa
const DISH := Vector3(-0.62, TOP, 0)       # centro do prato
const PIVOT := Vector3(1.72, TOP + 0.64, -1.02)
const ON := TOP + 0.262                    # meio do disco deitado no prato
const REST := -3.5                         # graus do braco parado, na beirada e no fim do disco
const EDGE := -31.0
const INNER := -57.5
const UP := 0.05                           # inclinacao do braco no ar e com a agulha no sulco
const DOWN := -0.061
const RPM := 3.49                          # 33 rotacoes por minuto
const SLEEVE := Vector3(0, 1.82, -2.52)

var want := ""
var now := ""                 # disco que esta no prato
var busy := false
var playing := false
var turn := 0.0               # velocidade do prato
var run_ := false
var dish := Node3D.new()
var arm := Node3D.new()
var disc := MeshInstance3D.new()
var sleeve := MeshInstance3D.new()
var tune := AudioStreamPlayer.new()
var hiss := AudioStreamPlayer.new()
var knock := AudioStreamPlayer.new()
var wob := 0.0


static func title(id: String) -> String:
	if id.begins_with("b_"):
		var quem := id.substr(2).rstrip("23")
		return Boss.INFO[quem].t + ("  ·  a Jura" if id.ends_with("3") else "" if not id.ends_with("2") else "  ·  o raio" if quem == "alvorn" else "  ·  fúria")
	return LIST[id][0]


static func open() -> Array:
	## O disco de um chefe so aparece na estante depois de encontrar esse chefe.
	return LIST.keys().filter(func(k): return k != "reino" and not k.begins_with("b_") or Conta.knows(k.trim_prefix("b_")))


static func art(id: String) -> Texture2D:
	var p := "res://assets/discos/%s.jpg" % id
	return load(p) if ResourceLoader.exists(p) else null


func _ready() -> void:
	var wood := ShaderMaterial.new()
	wood.shader = load("res://shaders/nogueira.gdshader")
	wood.set_shader_parameter("detail", load("res://assets/world/detalhe.png"))
	part("caixa", self).material_override = wood
	part("ebano", self).material_override = wood
	part("ferragem", self)
	var rack := Node3D.new()
	add_child(rack)
	rack.position = Vector3(0, 0, -2.62)
	part("suporte", rack).material_override = wood
	part("suporte_latao", rack)
	add_child(dish)
	dish.position = DISH
	part("prato", dish)
	var post := Node3D.new()
	add_child(post)
	post.position = Vector3(PIVOT.x, TOP, PIVOT.z)
	part("base_braco", post)
	add_child(arm)
	arm.position = PIVOT
	part("braco", arm)
	arm.rotation = Vector3(-UP, deg_to_rad(REST), 0)
	var c := CylinderMesh.new()
	c.top_radius = 1.5
	c.bottom_radius = 1.5
	c.height = 0.03
	c.radial_segments = 128
	c.rings = 1
	disc.mesh = c
	disc.material_override = ShaderMaterial.new()
	disc.material_override.shader = load("res://shaders/disco.gdshader")
	disc.visible = false
	add_child(disc)
	var b := BoxMesh.new()
	b.size = Vector3(3.06, 3.06, 0.05)
	sleeve.mesh = b
	sleeve.material_override = ShaderMaterial.new()
	sleeve.material_override.shader = load("res://shaders/capa.gdshader")
	sleeve.rotation.x = -0.10
	sleeve.visible = false
	add_child(sleeve)
	var warm := OmniLight3D.new()
	warm.light_color = Color(1, 0.80, 0.56)
	warm.light_energy = 1.5
	warm.omni_range = 9
	warm.position = Vector3(-2.6, 4.6, 3.0)
	warm.shadow_enabled = true
	add_child(warm)
	for p in [tune, hiss, knock]:
		p.bus = "Musica"
		add_child(p)
	knock.bus = "Efeitos"
	hiss.stream = crackle()
	knock.stream = thump()
	tune.finished.connect(again)
	Sfx.music("")


func _exit_tree() -> void:
	Sfx.music("menu")


func part(id: String, on: Node3D) -> MeshInstance3D:
	return Lib.crafted(on, "world/toca", id, 0.55, 1.1, 2.6, 0.25)


func put(id: String) -> void:
	## Pede um disco ("" guarda o que estiver tocando).
	want = id
	if not busy:
		work()


func work() -> void:
	busy = true
	while now != want and is_inside_tree():
		if now:
			await away()
		if want:
			await bring(want)
	busy = false


func go(s: float) -> Tween:
	## Animacoes presas a este no: se a galeria fechar, somem junto.
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.set_speed_scale(1.0 / maxf(s, 0.01))
	return t


func aim(deg: float, tilt: float, s: float) -> void:
	var t := go(s).set_parallel()
	t.tween_property(arm, "rotation:y", deg_to_rad(deg), 1.0)
	t.tween_property(arm, "rotation:x", -tilt, 1.0)
	await t.finished


func bring(id: String) -> void:
	now = id
	var a := art(id)
	disc.material_override.set_shader_parameter("art", a)
	sleeve.material_override.set_shader_parameter("art", a)
	# A capa chega ao suporte com o disco dentro.
	sleeve.visible = true
	sleeve.position = SLEEVE + Vector3(0, 0.35, 0.5)
	sleeve.transparency = 1.0
	disc.visible = false
	var t := go(0.45).set_parallel()
	t.tween_property(sleeve, "position", SLEEVE, 1.0)
	t.tween_property(sleeve, "transparency", 0.0, 0.8)
	await t.finished
	hit(-8, 1.3)
	# O disco sobe de dentro da capa, deita no ar e desce no pino.
	disc.visible = true
	slide(0.0)
	t = go(1.9)
	t.tween_method(slide, 0.0, 1.0, 1.0)
	await t.finished
	hit(0, 0.9)
	disc.reparent(dish)
	disc.position = Vector3(0, ON - TOP, 0)
	run_ = true
	# O braco levanta do descanso, anda ate a beirada e desce.
	await aim(REST, UP, 0.35)
	await aim(EDGE, UP, 1.25)
	await drop()


func drop() -> void:
	await aim(EDGE, DOWN, 0.75)
	hit(-5, 1.6)
	hiss.volume_db = -20
	hiss.play()
	var s: AudioStream = Sfx.bank["m_" + now].duplicate()
	s.loop = false
	tune.stream = s
	tune.volume_db = clampf(Sfx.loud(now), -4, 2)
	await get_tree().create_timer(0.5).timeout
	tune.play()
	playing = true


func again() -> void:
	## Fim do lado: o braco volta para o comeco do disco.
	if not playing:
		return
	playing = false
	Feats.listened(now)
	if busy:
		return
	busy = true
	hiss.stop()
	await aim(INNER, UP, 0.5)
	if want == now:
		await aim(EDGE, UP, 1.3)
		await drop()
	busy = false
	if want != now:
		work()


func away() -> void:
	playing = false
	var t := go(0.3).set_parallel()
	t.tween_property(tune, "volume_db", -50.0, 1.0)
	t.tween_property(hiss, "volume_db", -60.0, 1.0)
	aim(rad_to_deg(arm.rotation.y), UP, 0.3)
	await t.finished
	tune.stop()
	hiss.stop()
	run_ = false
	await aim(REST, UP, 0.8)
	aim(REST, 0.0, 0.3)
	disc.reparent(self)
	t = go(1.2)
	t.tween_method(slide, 1.0, 0.0, 1.0)
	await t.finished
	disc.visible = false
	t = go(0.35).set_parallel()
	t.tween_property(sleeve, "position", SLEEVE + Vector3(0, 0.35, 0.5), 1.0)
	t.tween_property(sleeve, "transparency", 1.0, 1.0)
	await t.finished
	sleeve.visible = false
	now = ""


func slide(k: float) -> void:
	## Caminho do disco: 0 dentro da capa, 1 no prato.
	var lean := Basis(Vector3.RIGHT, sleeve.rotation.x)
	var up_ := lean.y
	var out_ := smoothstep(0.0, 0.38, k) * 3.15
	var a := SLEEVE + up_ * out_
	var over := Vector3(DISH.x, ON + 1.05, DISH.z)
	var q := smoothstep(0.34, 0.80, k)
	var p := a.lerp(over, q) + Vector3.UP * sin(q * PI) * 0.35
	p.y -= 1.05 * smoothstep(0.80, 1.0, k)
	disc.position = p
	# Em pe na capa, deitado no prato.
	disc.basis = Basis(Vector3.RIGHT, lerpf(PI / 2 + sleeve.rotation.x, 0.0, q)).orthonormalized()


func _process(d: float) -> void:
	turn = lerpf(turn, RPM if run_ else 0.0, 1 - exp(-(2.2 if run_ else 3.0) * d))
	dish.rotate_y(-turn * d)
	if playing:
		# A agulha caminha para o centro no mesmo passo da musica, balancando um tico com o disco.
		wob += turn * d
		var k := clampf(tune.get_playback_position() / maxf(tune.stream.get_length(), 1.0), 0, 1)
		arm.rotation.y = deg_to_rad(lerpf(EDGE, INNER, k)) + sin(wob) * 0.0016
		arm.rotation.x = -DOWN + sin(wob * 1.0 + 1.0) * 0.0012


func hit(db: float, pitch: float) -> void:
	knock.volume_db = db - 6
	knock.pitch_scale = pitch
	knock.play()


static func wave(f: PackedFloat32Array) -> AudioStreamWAV:
	var b := PackedByteArray()
	b.resize(f.size() * 2)
	for i in f.size():
		b.encode_s16(i * 2, int(clampf(f[i], -1, 1) * 32000))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.data = b
	return w


static func crackle() -> AudioStreamWAV:
	## Chiado de agulha: sopro baixinho e estalos espalhados, fechando o ciclo em duas voltas do disco.
	var r := RandomNumberGenerator.new()
	r.seed = 33
	var n := int(22050 * 3.6)
	var f := PackedFloat32Array()
	f.resize(n)
	var lo := 0.0
	for i in n:
		lo = lerpf(lo, r.randf_range(-1, 1), 0.18)
		f[i] = lo * 0.10
	for j in 46:
		var at := r.randi() % (n - 400)
		var amp := r.randf_range(0.08, 0.55) * r.randf()
		for i in r.randi_range(20, 130):
			f[at + i] += r.randf_range(-1, 1) * amp * exp(-i / 14.0)
	var w := wave(f)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = n
	return w


static func thump() -> AudioStreamWAV:
	## Toque de disco no feltro.
	var r := RandomNumberGenerator.new()
	r.seed = 8
	var f := PackedFloat32Array()
	f.resize(5200)
	var lo := 0.0
	for i in f.size():
		var s := i / 22050.0
		lo = lerpf(lo, r.randf_range(-1, 1), 0.10)
		f[i] = sin(TAU * (88 - 60 * s) * s) * exp(-s * 26) * 0.7 + lo * exp(-s * 60) * 0.9
	return wave(f)
