class_name Alvorn
extends Gigas
## Alvorn, o ultimo juramento. Dragao branco que guarda o mundo da Jura.
## Chao ate 60% da vida, ceu ate 30%, e no fim a espada fala por ele. Com zero de vida, ele se rende.

const ALTO := 34.0             # altura do voo em volta da espada
const RAIO := 54.0
const GELO := Color(0.86, 0.93, 1.0)
var fase := 1
var volta := 0                 # o que faz no ceu agora
var ang := 0.0
var alvo_ := Vector3.ZERO
var de_ := Vector3.ZERO
var gira_ := 0.0
var turno := 0.0               # quanto tempo luta no chao antes de subir de novo
var rendido := false
var poupado := false           # ja foi poupado por alguem deste grupo
var passou := {}               # quem esteve embaixo da rasante: vida antes
var veias: Array[StandardMaterial3D] = []
var marcas: Array[Dictionary] = []     # espinhos de nevoa


func tamanho() -> Array:
	return [["peito", 4.4], ["cabeca", 2.0], ["pescoco", 1.8], ["pescoco2", 1.8], ["quadril", 3.8], ["mao.E", 1.5], ["mao.D", 1.5], ["cauda3", 2.0], ["cauda5", 1.6], ["cauda7", 1.3]]


func solo() -> Vector3:
	return World.me.on(home.x, home.z)


func nasce() -> void:
	poupado = target.game != null and "guardiao" in Conta.finals
	if demo:
		go("chase")
		return
	if Campo.me:
		Campo.me.bicho = self
	var w := World.me as Reino
	if w:
		w.luta = true
	global_position = w.ninho.origin if w and w.espada else solo() + Vector3.UP * (w.punho if w else 60.0)
	yaw = 0
	clareia()
	corpo.soft = 0.55
	act = "desce"
	go("desce")
	corpo.play("desce", 0.0, 1.0, 0.0, true)
	Sfx.far("r41_rugido", global_position, 12, 0.85)
	Fx.jolt(0.9)


func weak(at: Vector3) -> bool:
	return state == "caido" or fase == 3 and at.distance_to(head_at()) < 2.6


func soft(_at: Vector3) -> float:
	return 3.0 if state == "caido" else 1.6


func hurt(amount: float, at: Vector3, style: int) -> void:
	if rendido or state == "desce":
		return
	super(amount, at, style)
	if corpo.olhos:
		corpo.olhos.dor(0.6)


func devolve(de: Vector3) -> void:
	## Bateram numa espada acesa: o raio volta para quem chamou.
	Fx.bolt(de, mid(), Color(0.8, 0.9, 1.0))
	Fx.beam(de, mid(), Color(0.7, 0.85, 1.0), 0.7, 0.35)
	Fx.boom(mid(), GELO, 9)
	Sfx.at("boom", mid(), 10, 0.9)
	if not target.game.calm():
		Feats.win("caidos")
	if ghost or state in ["cai", "caido", "levanta"] or rendido:
		return
	hurt(full * 0.03, mid(), 1)
	if rendido or dead:
		return
	for p: Foe in get_tree().get_nodes_in_group("foe"):
		if p is Ponto and p.kind == "para_raio":
			(p as Ponto).some()
	act = "cai"
	go("cai")
	corpo.play("cai", 0.15)
	target.game.tell("Ele caiu", "Ataque agora: dano triplo")


func longe_(p: Vector3) -> float:
	return Vector2(p.x - global_position.x, p.z - global_position.z).length()


func voa_para(p: Vector3, vel: float, d: float) -> bool:
	## Vai em linha curva; verdadeiro quando chega.
	var v := p - global_position
	velocity = velocity.lerp(v.limit_length(1.0) * vel, 1 - exp(-3.0 * d))
	global_position += velocity * d
	if Vector2(velocity.x, velocity.z).length() > 2:
		yaw = lerp_angle(yaw, atan2(velocity.x, velocity.z), 1 - exp(-3.5 * d))
	return v.length() < maxf(vel * 0.12, 2.5)


func pensa(d: float) -> void:
	espinhos(d)
	if manequim():
		global_position.y = World.me.h(global_position.x, global_position.z)
		return
	if state not in ["desce", "ceu", "rasante", "cai", "decola", "raio", "mergulho", "pousa", "chega"]:
		global_position.y = lerpf(global_position.y, World.me.h(global_position.x, global_position.z), 1 - exp(-8 * d))
	if not ghost and not dead:
		vira_fase()
	var to := target.global_position - global_position
	var gap := Vector2(to.x, to.z).length()
	var dir := Vector3(to.x, 0, to.z).normalized()
	match state:
		"desce":
			velocity = Vector3.ZERO
			# Comeca deitado na inclinacao da espada e se endireita ao soltar.
			var w := World.me as Reino
			if w and w.espada:
				corpo.quaternion = w.ninho.basis.get_rotation_quaternion().slerp(Quaternion.IDENTITY, smoothstep(0.6, 2.0, clock))
			if clock > corpo.dur("desce"):
				corpo.quaternion = Quaternion.IDENTITY
				# A animacao terminou adiante: o corpo assume o lugar no mesmo quadro.
				global_position += Basis(Vector3.UP, yaw) * corpo.fim("desce")
				alvo_ = solo() + Vector3(0, 14, 44)
				go("chega")
				corpo.play("plana", 0.0)
		"chega":
			if voa_para(alvo_, 62, d):
				pousa_()
		"pousa":
			pouso(d)
		"chase":
			no_chao(d, to, gap, dir)
		"golpe":
			golpe_(d, dir)
		"decola":
			velocity = Vector3.ZERO
			if clock > corpo.dur("decola"):
				global_position += Basis(Vector3.UP, yaw) * corpo.fim("decola")
				var v := global_position - solo()
				ang = atan2(v.z, v.x)
				go("ceu")
				corpo.play("voa", 0.0)
		"ceu":
			ang += d * 0.42
			voa_para(solo() + Vector3(cos(ang) * RAIO, ALTO + sin(clock * 0.9) * 3, sin(ang) * RAIO), 27, d)
			if clock > 4.5 and not ghost:
				volta += 1
				if volta % 3 == 0:
					chama_raio()
				else:
					prepara_rasante()
		"rasante":
			rasante_(d)
		"raio":
			face(dir, d, 1.5)
			velocity = Vector3.UP * sin(clock * 3) * 2
			global_position += velocity * d
			if clock > 1.0 and not struck:
				struck = true
				espadas()
			if clock > corpo.dur("ruge") + 3.0 and not ghost:
				go("ceu")
				corpo.play("voa", 0.3)
			elif clock > corpo.dur("ruge"):
				corpo.play("voa", 0.3)
		"cai":
			velocity.y -= 34 * d
			velocity.x = lerpf(velocity.x, 0, d)
			velocity.z = lerpf(velocity.z, 0, d)
			global_position += velocity * d
			var v := global_position - solo()
			if Vector2(v.x, v.z).length() > 60:
				global_position = solo() + v.limit_length(60) * Vector3(1, 0, 1) + Vector3.UP * v.y
			var y := World.me.h(global_position.x, global_position.z)
			if global_position.y <= y:
				global_position.y = y
				velocity = Vector3.ZERO
				quake(global_position, 9, 1.8)
				Sfx.at("boom", global_position, 10, 0.6)
				go("caido")
				corpo.play("caido", 0.1)
		"caido":
			velocity = Vector3.ZERO
			if clock > 6:
				act = "levanta"
				go("levanta")
				corpo.play("levanta", 0.2)
		"levanta":
			if clock > corpo.dur("levanta"):
				turno = 16.0
				wait(0.3, 0.6)
				corpo.play("parado", 0.2)
		"mergulho":
			mergulho_(d)


func vira_fase() -> void:
	if state in ["desce", "chega", "cai", "caido", "levanta", "pousa", "rasante", "golpe", "decola"] or rendido:
		return
	if fase == 1 and hp < full * 0.6:
		fase = 2
		target.game.fase_alvorn(2)
		Rede.news("alvorn", [2])
		sobe()
	elif fase <= 2 and hp < full * 0.3:
		fase = 3
		raged = true
		target.game.fase_alvorn(3)
		Rede.news("alvorn", [3])
		if state in ["ceu", "raio"]:
			go("cai")
			corpo.play("cai", 0.2)
		else:
			act = "ruge"
			go("golpe")
			corpo.play("ruge", 0.2, 1.0, 0.0, true)


func sangra() -> void:
	## Ultima fase: as veias da espada acendem por baixo das escamas, asas e cabeca.
	for m in corpo.meshes:
		if m.name.begins_with("olho") or not m.mesh:
			continue
		for i in m.mesh.get_surface_count():
			var pele := m.get_surface_override_material(i) as BaseMaterial3D
			var nome_ := m.mesh.surface_get_material(i).resource_name if m.mesh.surface_get_material(i) else ""
			var tex := "res://assets/world/reino41/alvorn_veia%s.png" % {"asa": "_asa", "cranio": "_cranio"}.get(nome_, "")
			if not pele or nome_ not in ["corpo", "asa", "cranio"] or not ResourceLoader.exists(tex):
				continue
			var v := StandardMaterial3D.new()
			v.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			v.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			v.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			v.cull_mode = pele.cull_mode
			v.albedo_color = Color(2.3, 0.20, 0.09, 0.0)
			v.albedo_texture = load(tex)
			pele.next_pass = v
			veias.append(v)
			create_tween().tween_property(v, "albedo_color:a", 1.0, 2.0)


func sobe() -> void:
	act = "decola"
	volta = 0
	go("decola")
	corpo.play("decola", 0.25, 1.0, 0.0, true)


func pousa_() -> void:
	global_position.y = World.me.h(global_position.x, global_position.z)
	velocity = Vector3.ZERO
	act = "pousa"
	go("pousa")
	corpo.play("pousa", 0.0, 1.0, 0.0, true)
	Fx.zone(global_position, 13, 1.38, Color(1, 0.4, 0.3))


func pouso(_d: float) -> void:
	if clock > 1.42 and not struck:
		struck = true
		quake(global_position, 13, 2.0)
		if Campo.me:
			Campo.me.onda(global_position, 62, 2.6, 7.0)
	if clock > corpo.dur("pousa"):
		turno = 18.0 if fase > 1 else INF
		wait(0.5, 0.9)
		corpo.play("parado", 0.2)


# ------------------------------------------------------------------ No chao
func no_chao(d: float, to: Vector3, gap: float, dir: Vector3) -> void:
	turno -= d
	var fora := wrapf(atan2(dir.x, dir.z) - yaw, -PI, PI)
	var ritmo := 1.25 if fase == 3 else 1.0
	yaw += clampf(fora, -0.85 * ritmo * d, 0.85 * ritmo * d)
	velocity = Vector3.ZERO
	if gap > 15 and absf(fora) < 1.2:
		velocity = rumo() * 4.28 * ritmo * 1.5
		var p := global_position + velocity * d
		if p.distance_to(solo()) < 78 or p.distance_to(solo()) < global_position.distance_to(solo()):
			global_position = p
		corpo.play("anda", 0.3, ritmo * 1.5)
	elif absf(fora) > 0.25:
		corpo.play("anda", 0.3, 0.8 * ritmo)
	else:
		corpo.play("parado", 0.4)
	if rest > 0 or ghost or not target.alive:
		return
	if fase == 2 and turno <= 0:
		sobe()
		return
	var o: Array[String] = []
	if absf(fora) > 1.9 and gap < 30:
		o.append_array(["rabada", "rabada", "empurra"])
	elif gap < 15:
		o.append_array(["mordida", "pata_e" if fora > 0 else "pata_d", "empurra", "rabada"])
	elif gap < 22:
		o.append_array(["mordida", "pata_e" if fora > 0 else "pata_d", "sopro"])
	if gap >= 15:
		o.append_array(["sopro", "sopro"])
	if fase == 3:
		o.append_array(["giro", "espinhos", "mergulho"])
	if to.y > 8:
		o.assign(["sopro", "empurra"])
	# Com o alcance medido no modelo, so entram os golpes que chegam la.
	var bons: Array[String] = []
	for x in o:
		var al := alcance(x)
		if al <= 0 or absf(gap - al) < 6.5:
			bons.append(x)
	if not bons.is_empty():
		o = bons
	var qual: String = o.filter(func(x: String) -> bool: return x != act or o.size() < 3).pick_random()
	match qual:
		"espinhos":
			act = "espinhos"
			go("golpe")
			corpo.play("ruge", 0.2, 1.2, 0.0, true)
		"mergulho":
			act = "mergulho"
			go("mergulho")
			corpo.play("decola", 0.2, 1.3, 0.0, true)
		_:
			bate(qual, ritmo)


func golpe_(d: float, dir: Vector3) -> void:
	velocity = Vector3.ZERO
	var ritmo := corpo.ritmo
	var t := corpo.t
	if act == "ruge" or act == "espinhos":
		if t > 1.0 and t - d * ritmo <= 1.0:
			Sfx.at("r41_rugido", head_at(), 14, 0.95)
			Fx.jolt(0.8)
			Fx.ring(head_at(), Jurado.NEVOA if fase == 3 else GELO, 30, 0.8)
			if Campo.me:
				var b_ := head_at()
				Campo.me.onda(World.me.on(b_.x, b_.z), 48, 1.6)
		if act == "espinhos" and t > 1.0 and reps < 3 and t > 1.0 + reps * 0.8:
			reps += 1
			for p: Player in prey():
				if p.alive:
					var q := p.global_position + p.velocity * 0.35
					marcas.append({p = World.me.on(q.x, q.z), t = 0.0, foi = false})
					Fx.zone(marcas[-1].p, 3.2, 0.85, Jurado.NEVOA)
		if t > corpo.dur("ruge"):
			reps = 0
			wait(0.6, 1.1)
		return
	var g := corpo.golpe(act)
	if t < g.de:
		if act not in ["rabada", "empurra"]:
			yaw = rotate_toward(yaw, atan2(dir.x, dir.z), 1.5 * d)
		ponto_ = corpo.osso(g.osso)
	elif t < g.ate:
		match act:
			"sopro":
				yaw = rotate_toward(yaw, atan2(dir.x, dir.z), 0.42 * d)
				fogo(d)
			"giro":
				yaw += TAU * d * ritmo / maxf(g.ate - g.de, 0.1)
				fogo(d)
			"empurra":
				if not struck:
					struck = true
					vento()
			"rabada":
				varre_(g, 1.1, 18, 1.6)
			_:
				varre_(g, 1.25, 13)
	elif not struck:
		struck = true
		if act in ["pata_e", "pata_d"]:
			quake(corpo.osso(g.osso), 5, 1.0)
			if Campo.me:
				Campo.me.onda(corpo.osso(g.osso), 15, 1.9, 2.4)
	if t > corpo.dur(act):
		wait(0.7, 1.4) if fase < 3 else wait(0.3, 0.8)


func alcance(a: String) -> float:
	## Metros da origem ate onde o golpe acerta; 0 quando a ficha nao diz.
	return float(corpo.ficha.get("anim", {}).get(a, {}).get("alcance", 0.0))


func heavy_step(p: Vector3) -> void:
	super(p)
	Sfx.at("r41_passo", p, 0, 1.15)


func vento() -> void:
	Sfx.at("r41_asa", mid(), 9, 0.9)
	if Campo.me:
		Campo.me.onda(global_position, 46, 2.9, 3.0)
	Fx.ring(global_position + Vector3.UP, GELO, 18, 0.5)
	for i in 24:
		var a := i * TAU / 24
		Vfx.puff(global_position + Vector3(cos(a) * 6, 0.6, sin(a) * 6), Vector3(cos(a), 0.1, sin(a)) * 18, 0.6, 3.2, 0.9, Color(0.85, 0.86, 0.9))
	for p: Player in prey():
		var v := (p.global_position - global_position) * Vector3(1, 0, 1)
		if v.length() < 16:
			p.hit(dmg * 0.55, global_position, 26)


func fogo(d: float) -> void:
	## Chama branca em cone. Na ultima fase ela vem vermelha.
	var boca := corpo.osso("mandibula")
	var fr := rumo()
	# Mira o chao onde o alvo esta; no giro, perto o bastante para ninguem passar por baixo.
	var longe := 12.0 if act == "giro" else clampf(Vector2(target.global_position.x - boca.x, target.global_position.z - boca.z).length(), 7.0, 30.0)
	var chao := World.me.on(boca.x + fr.x * longe, boca.z + fr.z * longe)
	var v := (chao - boca).normalized()
	var cor := Color(1.0, 0.25, 0.12) if fase == 3 else GELO
	jorra(boca, v, boca.distance_to(chao) + 9.0)
	# O que bate no chao corre rente, branco ou vermelho como a chama.
	var brasa := Color(2.3, 0.42, 0.16) if fase == 3 else Color(1.45, 1.75, 2.35)
	for i in 2:
		Vfx.puff(chao + Vector3.UP * 0.5, (fr + Vfx.around(Vector3.UP, 1.2) * 0.3) * randf_range(14, 24), 0.4, 1.5, 0.42, brasa, false, 1.2, 0.8)
	Fx.sparks(boca + v * 3, brasa, 3, 24, 0.10, 0.7, v, 16, 0.5)
	Fx.lamp(boca + v * 8, cor, 26, 4, 0.12)
	if fmod(clock, 0.14) < d and Campo.me:
		Campo.me.queima(chao, 3.4)
	if fmod(clock, 0.14) < d:
		World.me.soot(chao, 3.0, 2)
	if not hum.playing:
		hum.stream = Sfx.loops["lanca_chamas"]
		hum.pitch_scale = 0.62
		hum.play()
		Sfx.at("r41_sopro", boca, 12, 0.95)
	for p: Player in prey():
		var c := p.global_position + Vector3.UP
		var q := c - boca
		var f := q.dot(v)
		# A chama desce em linha reta, bate no chao e segue rente a ele. Embaixo do queixo nao queima.
		var anda := Vector2(q.x, q.z).dot(Vector2(fr.x, fr.z))
		var lado_ := absf(Vector2(q.x, q.z).cross(Vector2(fr.x, fr.z)))
		var alto := p.global_position.y - World.me.h(p.global_position.x, p.global_position.z)
		var rente := anda > longe * 0.35 and anda < longe + 14 and alto < 4.0 and lado_ < 1.8 + anda * 0.12
		if (rente or f > 0 and f < 40 and (q - v * f).length() < 1.6 + f * 0.15) and queima.get(p, 0.0) < clock_all:
			queima[p] = clock_all + 0.35
			p.hit(dmg * 0.42, boca, 4, true)


# O sopro: um cone de chama com volume, preso na boca.
var jato: MeshInstance3D
var jato_mat: ShaderMaterial
var jato_em := -9.0            # ultimo instante em que saiu fogo
var jato_de := -9.0            # quando este sopro comecou


func jorra(boca: Vector3, v: Vector3, longo: float) -> void:
	if not jato:
		jato = MeshInstance3D.new()
		jato.mesh = BoxMesh.new()
		jato_mat = ShaderMaterial.new()
		jato_mat.shader = load("res://shaders/sopro.gdshader")
		jato_mat.set_shader_parameter("blot", load("res://assets/world/noise.png"))
		jato.material_override = jato_mat
		jato.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		jato.top_level = true
		jato.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(jato)
	if clock_all - jato_em > 0.3:
		jato_de = clock_all
	jato_em = clock_all
	var raio := 1.7 + longo * 0.13
	var c := jato.mesh as BoxMesh
	c.size = Vector3(raio * 2.7, raio * 2.7, longo)
	jato.global_transform = Transform3D(Basis.looking_at(-v, Vector3.UP if absf(v.y) < 0.95 else Vector3.RIGHT), boca)
	jato.custom_aabb = AABB(Vector3(-raio, -raio, -1) * 1.35, Vector3(raio * 2.7, raio * 2.7, longo + 3))
	jato_mat.set_shader_parameter("longo", longo)
	jato_mat.set_shader_parameter("raio", raio)
	if fase == 3:
		jato_mat.set_shader_parameter("nucleo", Vector3(3.0, 1.75, 0.95))
		jato_mat.set_shader_parameter("meio", Vector3(2.3, 0.30, 0.08))
		jato_mat.set_shader_parameter("borda", Vector3(0.55, 0.02, 0.015))


func apaga_jato() -> void:
	## A chama corre ate a ponta e, quando a boca fecha, o resto vai embora com ela.
	if not jato:
		return
	var fim_ := clock_all - jato_em
	if fim_ > 0.25 and hum.playing:
		hum.stop()
	jato.visible = fim_ < 0.45
	jato_mat.set_shader_parameter("anda", clampf((clock_all - jato_de) / 0.35, 0.0, 1.0) * 1.16)
	jato_mat.set_shader_parameter("solta", 0.0 if fim_ < 0.06 else fim_ / 0.40 * 1.2)


func clareia() -> void:
	## Branco de verdade: no ceu vermelho as escamas ainda guardam um resto de luz fria.
	for m in corpo.meshes:
		if m.name.begins_with("olho") or not m.mesh:
			continue
		for i in m.mesh.get_surface_count():
			var de := m.mesh.surface_get_material(i) as BaseMaterial3D
			if not de:
				continue
			var q := de.duplicate() as BaseMaterial3D
			q.emission_enabled = true
			q.emission = Color(0.80, 0.90, 1.0)
			q.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
			q.emission_texture = de.albedo_texture
			q.emission_energy_multiplier = 0.14
			m.set_surface_override_material(i, q)


func afasta() -> void:
	## Rendido ele vira cenario: ninguem fica dentro do corpo.
	for p: Player in target.game.squad if target and target.game else []:
		if p.remote or p.frozen or not p.is_inside_tree():
			continue
		var u := clampf((p.global_position - global_position).dot(rumo()), -9.0, 13.0)
		var fora := (p.global_position - global_position - rumo() * u) * Vector3(1, 0, 1)
		var r := 3.6 if u < 5.0 else 2.0
		if fora.length() < r and p.global_position.y - global_position.y < 7.0:
			p.global_position += (fora.normalized() if fora.length() > 0.05 else rumo().cross(Vector3.UP)) * minf(r - fora.length(), 0.25)


var queima := {}


func espinhos(d: float) -> void:
	for i in range(marcas.size() - 1, -1, -1):
		var m := marcas[i]
		m.t += d
		if m.t > 0.85 and not m.foi:
			m.foi = true
			for j in 5:
				var q: Vector3 = m.p + Vector3(randf_range(-1.8, 1.8), -0.5, randf_range(-1.8, 1.8))
				Fx.beam(q, q + Vector3(randf_range(-0.8, 0.8), randf_range(4, 7), randf_range(-0.8, 0.8)), Jurado.NEVOA, 0.8, 0.5)
			Vfx.burst(World.me.biome.soil, m.p, 1.6, 12, 8)
			Sfx.at("r41_espinho", m.p, 4)
			for p: Player in prey():
				if p.global_position.distance_to(m.p) < 3.3:
					p.hit(dmg * 1.1, m.p, 9)
		if m.t > 1.4:
			marcas.remove_at(i)


# ------------------------------------------------------------------ No ceu
func prepara_rasante() -> void:
	var p := target.global_position
	var v := (p - global_position) * Vector3(1, 0, 1)
	v = v.normalized() if v.length() > 1 else rumo()
	de_ = p - v * 62
	alvo_ = p + v * 70
	de_.y = World.me.h(p.x, p.z) + 16
	alvo_.y = World.me.h(p.x, p.z) + 24
	act = "rasante"
	step_i = 0
	passou.clear()
	levou.clear()
	go("rasante")
	corpo.play("plana", 0.3)


func rasante_(d: float) -> void:
	if step_i == 0:
		if voa_para(de_, 44, d) or clock > 6:
			step_i = 1
			clock = 0
			corpo.play("rasante", 0.2)
			Sfx.at("r41_rugido", mid(), 12, 1.1)
			for i in 9:
				var q := de_.lerp(alvo_, 0.18 + i * 0.08)
				Fx.zone(World.me.on(q.x, q.z), 4.6, 0.9 + i * 0.1, Color(1, 0.4, 0.3))
		return
	var v := (alvo_ - global_position) * Vector3(1, 0, 1)
	var rest_ := v.length()
	var fr := v.normalized() if rest_ > 1 else rumo()
	yaw = lerp_angle(yaw, atan2(fr.x, fr.z), 1 - exp(-6 * d))
	var chao := World.me.h(global_position.x, global_position.z)
	var quer := chao + (3.5 if rest_ > 45 else 3.5 + (45 - rest_) * 0.6)
	velocity = fr * 46
	global_position += velocity * d
	global_position.y = lerpf(global_position.y, quer, 1 - exp(-3.2 * d))
	var boca := corpo.osso("mandibula")
	var bate_ := World.me.on(boca.x + fr.x * 7, boca.z + fr.z * 7)
	if rest_ > 24:
		for i in 4:
			Vfx.puff(boca, (bate_ - boca).normalized() * 24 + Vfx.around(Vector3.UP, 1.5) * 3, 0.8, 3.6, 0.7, GELO if fase < 3 else Color(1, 0.25, 0.12), true, 0.5, 0.8)
		if fmod(clock, 0.09) < d and Campo.me:
			Campo.me.queima(bate_, 3.6)
		for p: Player in prey():
			var o := p.global_position - bate_
			if Vector2(o.x, o.z).length() < 4.6 and o.y < 6:
				if p not in passou and p.real():
					passou[p] = p.hp + p.shield
				if p not in levou:
					levou.append(p)
					p.hit(dmg * 1.25, global_position, 15, true)
	if rest_ < 4 or clock > 5:
		for p: Player in passou:
			if is_instance_valid(p) and p.alive and p.hp + p.shield >= passou[p] - 0.01 and not target.game.calm():
				Feats.win("esgrima")
		passou.clear()
		if ghost:
			corpo.play("voa", 0.3)
			return
		go("ceu")
		corpo.play("voa", 0.3)


func chama_raio() -> void:
	act = "ruge"
	go("raio")
	corpo.play("ruge", 0.3, 1.0, 0.0, true)
	target.game.shout("Bata na espada acesa antes do raio descer")


func espadas() -> void:
	Sfx.at("r41_rugido", head_at(), 14)
	Fx.jolt(0.7)
	if ghost:
		return
	var g: Game = target.game
	var n := 3 + mini(g.up().size(), 4)
	for i in n:
		var p: Player = g.up()[i % maxi(g.up().size(), 1)] if g.up() else target
		var a := randf() * TAU
		var q := p.global_position + Vector3(cos(a), 0, sin(a)) * randf_range(5, 16)
		var e := Foe.born("para_raio") as Ponto
		e.setup("para_raio", 1.0, p)
		e.full = full * 0.006
		e.hp = e.full
		e.chao = World.me.on(q.x, q.z)
		e.dono = self
		g.add_child(e)


func mergulho_(d: float) -> void:
	## Ultima fase: some no alto e cai em cima de alguem.
	if step_i == 0:
		velocity = Vector3.ZERO
		if corpo.t > corpo.dur("decola"):
			global_position += Basis(Vector3.UP, yaw) * corpo.fim("decola")
			step_i = 1
			clock = 0
			corpo.play("voa", 0.0, 1.5)
		return
	var p := target.global_position
	if voa_para(Vector3(p.x, World.me.h(p.x, p.z) + 14, p.z), 40, d) or clock > 2.6:
		step_i = 0
		pousa_()


# ------------------------------------------------------------------ Rende-se
func die() -> void:
	## Nao morre: abaixa a cabeca e espera a escolha de quem venceu.
	rendido = true
	remove_from_group("foe")
	collision_layer = 0
	hum.stop()
	marcas.clear()
	killed.emit(self)
	corpo.show_flash(0)
	for v in veias:
		create_tween().tween_property(v, "albedo_color:a", 0.0, 3.0)
	Fx.hitstop(260)
	Fx.jolt(1.0)
	Sfx.at("r41_rugido", mid(), 12, 0.7)
	var y := World.me.h(global_position.x, global_position.z)
	var t := create_tween()
	if global_position.y > y + 1:
		corpo.play("cai", 0.1)
		t.tween_property(self, "global_position:y", y, clampf(sqrt((global_position.y - y) / 14.0), 0.3, 2.0)).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		t.tween_callback(func():
			Vfx.burst(World.me.biome.soil, global_position, 7, 40, 26)
			if Campo.me:
				Campo.me.onda(global_position, 55, 2.4, 6.0))
	t.tween_callback(func(): corpo.play("rende", 0.3, 1.0, 0.0, true))


func _process(d: float) -> void:
	super(d)
	apaga_jato()
	if rendido:
		afasta()
	if rendido and corpo.nome == "rende" and corpo.t > corpo.dur("rende") - 0.05:
		corpo.play("rende", 0.4, 1.0, 3.0, true)
