class_name Player
extends CharacterBody3D
## 2B, e base do Rex: controle, camera, habilidades, atributos e itens.

signal died
signal got(id: String)

const RUN := 8.4
const SPRINT := 12.4
const GRAVITY := 27.0
const JUMP := 11.0

static var squad: Array[Player] = []     # quem esta na partida
static var allies: Array[Player] = []    # robos que lutam junto
var slot := 0
# Rede: este boneco e de outro PC e so repete o que chega de la.
var remote := false
var ally := false            # robo do grupo: ninguem o controla
var seat := 0               # lugar na sala; define a cor
var taps := {}
var net_p := Vector3.ZERO
var net_v := Vector3.ZERO
var net_t := 9.0
var net_yaw := 0.0
var net_pitch := 0.0
var might := 1.0            # forca do dono, so para o cenario
var hud: Hud
var near: Interact
var land := Vector3.ZERO
var ember_t := 0.0
var rescue := 0.0           # 0 a 1: parceiro reanimando
var aboard: Node3D          # dentro da capsula
var foley := Foley.new(self, false)
var skit := Brinca.new(self)   # brincadeiras com os companheiros
var top_v := 0.0               # velocidade de um instante atras
var brake_t := 9.0
var swivel_v := 0.0
var sinking := false       # descendo pelo portal: o chao nao empurra de volta
var stroll := 0.0          # passo lento da cena final (m/s); 0 = normal
var walk_to := Vector3.INF  # passos guiados ao entrar e sair da capsula
var before := {}
var yaw := 0.0
var pitch := -0.1
var hp := 130.0
var max_hp := 130.0
var shown := 130.0
var level := 1
var xp := 0.0
var gold := 0.0
var power := 1.0
var items := {}
var alive := true
var bot := false
var violet := false          # a cratera refez o ataque
var vio: Violeta
var frozen := false
var game: Node
var cmd := {move = Vector2.ZERO, fire = false, lance = false, dash = false, star = false, jump = false, use = false, hop = false, up = false}
var cool := {lance = 0.0, star = 0.0, dash = 0.0}
var waits := {lance = 4.0, star = 30.0, dash = 3.5}
var charges := 2
var shots := 0
var primed := 0
var hitmark := 0.0
var critmark := 0.0
var hurt := 0.0
var fire_t := 0.0
var aim_t := 0.0
var dash_t := 0.0
var dash_dir := Vector3.ZERO
var trail_t := 0.0
var coyote := 0.0
var jump_buf := 0.0
var air_jumps := 1
var fall_v := 0.0
var sprinting := false
var safe_t := 0.0
var foot := 0.0
var kick := 0.0
var dip_v := 0.0
var facing := 0.0
var blend := Vector2.ZERO
var last_v := Vector3.ZERO
var sat_t := 0.0
var sat_a := 0.0
var refilled := false       # a Estrela atual devolveu o escudo quebrado
var star_t := -1.0          # tempo dentro da Estrela Cadente
var aim_at := Vector3.ZERO
var blow := Vector3.ZERO    # empurrao do ultimo golpe
var motes := 0.0
var thud := -1.0
const STAR_FIRE := 3.0
const STAR_PACK := 3.55
const STAR_END := 4.2
const STAR_RATE := STAR_END / 2.4      # a cena inteira passa em 2,4 s
var shield := 20.0          # escudo: aguenta o golpe inteiro antes da vida, mesmo o que quebra
var base_shield := 20.0
var shield_seen := 20.0
var guard: Escudo
var dons: Dons
var loot: Achados            # o que os itens da 41 fazem
var spare := 1              # cargas da habilidade do botao direito
var keys := 0               # baus de graca que ainda faltam neste mundo
var rush_t := 0.0           # folego da ampola
var healed := 0.0           # vida recuperada na partida (conquista)
var by := ""                # de qual habilidade vem o golpe de agora
var base_hit := 26.0        # dano base do ataque principal
var brace_ := 0.15          # quanto do dano passa durante a habilidade R
var hero: Hero
# Medidas do corpo; o Rex troca por outras.
var label := "2B"
var tag := ""        # P1 ou P2 em dupla
var wide := 0.42
var tall := 1.85
var bust := 1.4
var eye := 1.75
var over := 0.75
var zooms := [4.5, 3.6, 5.0]   # solta, mirando, especial
var orbit := 1.3
# Diferencas entre os corpos.
var stride := 1.2           # a 2B corre 20% mais que os outros
var bat := 0.084            # quanto cada item de velocidade de ataque rende: nela, 20% a mais
var item_k := 1.0           # quanto a vida dos itens rende
var tough := 1.0            # quanto do dano recebido passa
var life_k := 1.0           # equipamentos que mudam a vida inteira
var first_hp := 0.0         # vida maxima quando a partida comecou
var born_hp := 0.0          # vida de fabrica
var gear: Arsenal
var fireproof := false
var low_life := false          # ficou com menos de 35% da vida e ninguem acertou desde entao
var pivot := Node3D.new()
var arm := SpringArm3D.new()
var cam := Camera3D.new()
var sat: MeshInstance3D
var sting := 0.0
var wake_t := 0.0
var peril := 0.0            # segundos fora da area segura
var outside := 0.0          # Pesadelo: segundos fora da redoma com o portal abrindo
var falling := 0.0          # queda para fora do mapa raro
var held_u := -1              # elo da corrente onde pisou por ultimo
var last_safe := Vector3.INF
var safe_n := 0.0
var ark: Arca                # companheiros indo junto na capsula
var pet: Mini               # filhote de dragao
var ceu: Ceu                # miniatura da Soberana do Veu
var r34: R34                # robo que protege
var lent := ""               # pet emprestado para consertar o satelite: fica fora da luta
var r34_t := 0.0            # espera ate a proxima barreira
var boarded := -1           # escotilha da estacao em que esta de pe
var pet_bare := false       # o filhote ja morreu uma vez: volta so em osso
var carried: Foe            # criatura que esta segurando o jogador


func _init() -> void:
	hero = body()
	gear = Arsenal.new(self)


func body() -> Hero:
	return Hero.new()


func _ready() -> void:
	add_to_group("hero")
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 0.5
	floor_max_angle = deg_to_rad(52)
	var cs := CollisionShape3D.new()
	cs.shape = CapsuleShape3D.new()
	cs.shape.radius = wide
	cs.shape.height = tall
	cs.position.y = tall / 2 + 0.005
	add_child(cs)
	add_child(hero)
	pivot.top_level = true
	pivot.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(pivot)
	arm.collision_mask = 1
	arm.shape = SphereShape3D.new()
	arm.shape.radius = 0.22
	arm.spring_length = 4.3
	arm.position = Vector3(over, 0, 0)
	pivot.add_child(arm)
	arm.add_child(cam)
	cam.far = 2600 if World.me.stage_only else (14000 if World.me.rare or World.me is Estacao else 3600)
	cam.near = 0.08
	if remote or ally:
		cam.current = false
	else:
		cam.make_current()
		Lib.ink(cam, slot)
	sat = Lib.item(self, "satelite")
	sat.top_level = true
	sat.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	sat.scale = Vector3.ONE * 1.6 * orbit / 1.3
	sat.visible = false
	guard = Escudo.new(self)
	add_child(guard)
	dons = Dons.new(self)
	add_child(dons)
	loot = Achados.new(self)
	add_child(loot)
	add_child(gear)
	if not remote and not ally:
		outfit(Equipa.pacote(Elenco.who(self)))


func n(id: String) -> int:
	return items.get(id, 0)


func add_item(id: String) -> void:
	if Items.ALL[id].get("one", false) and n(id):
		# So existe um efeito: a copia vira experiencia.
		xp += need() * 0.6
		grow()
		if hud:
			hud.say(Items.ALL[id].n + " repetido virou experiência")
		Sfx.ui("item", -3, 0)
		return
	var full := max_shield()
	items[id] = n(id) + 1
	tell_("item", id)
	shield += max_shield() - full
	match id:
		"planta":
			var x := 25.0 * item_k * life_k
			max_hp += x
			hp += x
		"elixir":
			var x := 75.0 * item_k * life_k + max_hp * 0.05 * item_k
			max_hp += x
			hp += x
		"seiva":
			max_hp *= 1 + 0.04 * item_k
			hp *= 1 + 0.04 * item_k
		"mutagenico_x":
			max_hp *= 1.3
			hp *= 1.3
		"capsula":
			charges += 1
		"carga":
			spare += 1
		"chave":
			keys += 1
		"parasita":
			if real() and not (game and game.calm()) and Registro.open(Registro.GUEST, [Elenco.who(self)]) and hud:
				hud.say("Novo registro no LOG")
	if id == "helice":
		loot.twist()
	if id == "ovo":
		hatch()
	if id == "r34":
		call_r34()
	if id == "ceu":
		call_ceu()
	swell()
	Pets.check(self)
	sat.visible = n("satelite") > 0
	hero.wear(id, items[id])
	Sfx.ui("item", -3, 0)
	Fx.ring(global_position + Vector3.UP * 0.4, Items.TIER[Items.ALL[id].t], 3, 0.7)
	Fx.sparks(global_position + Vector3.UP, Items.TIER[Items.ALL[id].t], 24, 7, 0.09, 0.8)
	got.emit(id)
	if Proezas.me and not remote:
		Proezas.me.gained(self)


func has(id: String) -> bool:
	## Esta com este equipamento?
	return id in gear.on


func outfit(a: Variant) -> void:
	## Veste pontos e equipamentos. Pode ser chamado de novo: troca so a diferenca.
	if not remote and loot.extra and a is Dictionary and a.get("eq") is Dictionary:
		a = a.duplicate(true)
		a.eq["mais"] = loot.extra
	gear.wear(Equipa.limpo(Elenco.who(self), a))
	if is_inside_tree():
		Pets.check(self)


func hatch() -> void:
	## Choca o ovo (ou chama o filhote de volta em um mapa novo).
	if is_instance_valid(pet) or not n("ovo") or not is_inside_tree():
		return
	pet = Mini.new(self)
	pet.bare = pet_bare
	get_parent().add_child(pet)


func call_ceu() -> void:
	if is_instance_valid(ceu) or not n("ceu") or not is_inside_tree():
		return
	ceu = Ceu.new(self)
	get_parent().add_child(ceu)


func spared_() -> bool:
	## O R34 ainda tem a barreira pronta: o dono nao cai antes de ela fechar.
	return is_instance_valid(r34) and n("r34") > 0 and r34.saves()


func call_r34() -> void:
	if is_instance_valid(r34) or not n("r34") or not is_inside_tree():
		return
	r34 = R34.new(self)
	get_parent().add_child(r34)


func endless() -> bool:
	## Pulos sem fim: com o filhote nas costas ou no Modo Explorador.
	return is_instance_valid(pet) and pet.back or game != null and game.calm() and Painel.jumps


func max_charges() -> int:
	return 2 + n("capsula")


func cool_rate() -> float:
	return pow(1.25, n("relogio")) * pow(1.02, n("pavio")) * (1.25 if self is Paz and n("reator") else 1.0)


func quick() -> float:
	## Velocidade de ataque.
	return 1 + bat * n("bateria") + gear.haste + gear.mais.rush() + loot.quick()


func leap_v() -> float:
	return sqrt(JUMP * JUMP * (1 + 0.04 * n("pluma")) + 2 * GRAVITY * gear.hop)


func max_shield() -> float:
	var x := (base_shield + gear.guard + 25 * n("placa") + 100 * mini(n("r34"), 1)) * (1 + 0.04 * n("colmeia")) * (1 + 0.3 * n("mutagenico_x")) * gear.guard_k
	return x * 2 if n("cubo") else x


func max_spare() -> int:
	return 1 + n("carga")


func lance_ready() -> bool:
	return cool.lance <= 0 or spare > 0


func spend_lance(t: float) -> void:
	if loot.spare_cast():
		return
	spare = maxi(spare - 1, 0)
	if cool.lance <= 0:
		cool.lance = t


func mend(x: float) -> void:
	## Toda cura passa por aqui.
	if remote or x <= 0:
		return
	var was := hp
	x *= gear.mais.heal_k() * loot.heal_k()
	hp = minf(hp + x, max_hp)
	healed += maxf(hp - was, 0)
	loot.spill(x - (hp - was))
	if healed >= 1500 and real():
		Feats.win("parasita")


func might_now() -> float:
	## Quanto os itens somam ao dano, em qualquer golpe.
	var k := 1 + 0.04 * n("cometa") + 0.1 * n("parasita") + 0.75 * n("noite") + 0.25 * n("machado") + 2.0 * n("calice") + 0.3 * n("mutagenico_x")
	if n("furia"):
		k += 0.5 * n("furia") * (1 - clampf(hp / max_hp, 0, 1))
	return k


func speed_mul() -> float:
	return gear.pace_k + 0.07 * n("solado") + (0.2 * n("ampola") if rush_t > 0 else 0.0) + gear.mais.pace() + loot.pace()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and (alive or watched):
		turn(e.relative * 0.0022 * Cfg.v.sens)


func turn(v: Vector2) -> void:
	yaw -= v.x
	pitch = clampf(pitch - v.y * (-1 if Cfg.v.invert else 1), -1.3, 1.25)


func brawn() -> float:
	return might if remote else power


func steer(d: float) -> void:
	## Comandos que chegaram do dono deste boneco.
	for a in ["dash", "star", "jump"]:
		cmd[a] = taps.get(a, false)
	taps.clear()
	if cmd.dash:
		charges = maxi(charges, 1)
	if cmd.star:
		cool.star = 0.0
	yaw = lerp_angle(yaw, net_yaw, 1 - exp(-25 * d))
	pitch = lerpf(pitch, net_pitch, 1 - exp(-25 * d))


func settle_net(d: float) -> void:
	## Puxa o boneco para onde ele esta de verdade.
	net_t += d
	if net_t > 5 or frozen or aboard:
		return
	var err := net_p + net_v * minf(net_t, 0.15) - global_position
	if err.length() > 5:
		global_position += err
		velocity = net_v
		reset_physics_interpolation()
	else:
		global_position += err * (1 - exp(-12 * d))


func tell_(what: String, a: Variant = null) -> void:
	## Avisa os outros PCs do que houve com este boneco.
	if not ally:
		Rede.tell(what, a)
	elif Rede.lead():
		Rede.news("paz_diz", [what, a])


func mirror(what: String, a: Variant) -> void:
	## O dono avisou que algo mudou.
	Sfx.from = self
	match what:
		"premio" when a is Array and a.size() == 2 and a[0] is String and a[0] in Items.ALL and a[1] is Vector3:
			# O item do chefe que e so dele: aqui da pra ver, mas nao pegar.
			game.drop(a[0], a[1], seat)
		"item" when a is String and a in Items.ALL:
			for o: Interact in get_tree().get_nodes_in_group("use"):
				if o.whose == seat and o.item == a and not o.used:
					o.used = true
					o.queue_free()
					break
			items[a] = n(a) + 1
			if a == "capsula":
				charges += 1
			if a == "ovo":
				hatch()
			if a == "r34":
				call_r34()
			if a == "ceu":
				call_ceu()
			sat.visible = n("satelite") > 0
			hero.wear(a, items[a])
		"fenix":
			items.fenix = maxi(n("fenix") - 1, 0)
			hero.wear("fenix", items.fenix)
			Fx.boom(global_position + Vector3.UP, Fx.EMBER, 9)
			Sfx.at("boom", global_position, 0)
			if is_instance_valid(pet):
				pet_bare = true
				pet.rise()
		"favo" when a is Vector3:
			guard.hit(a)
		"quebra":
			shield = 0
			guard.shatter()
		"escudo":
			shield = max_shield()
		"encanta" when a is int and Rede.lead():
			var f: Foe = Rede.ids[a] if is_instance_valid(Rede.ids.get(a)) else null
			if f and not f.boss and f.tame():
				f.friend = seat
		"apara" when a is Vector3 and is_instance_valid(r34):
			r34.parry(a)
		"barreira" when is_instance_valid(r34):
			r34.cage()
		"escotilha" when a is int and World.me is Estacao:
			(World.me as Estacao).board(self, a)
		"cratera" when game and is_instance_valid(game.pit_):
			game.pit_.begin(self)
		"teleporte" when game:
			game.warp_ok = true
			if World.me is Estacao and (World.me as Estacao).tele:
				(World.me as Estacao).tele.welcome()
		"cofre" when game:
			game.lua_ok = true
			if World.me is Estacao and (World.me as Estacao).sign2:
				(World.me as Estacao).relic_label()
		"dobra" when a is int and Rede.lead() and World.me is Estacao:
			(World.me as Estacao).tele.order(a)
		"espada" when World.me is Estacao:
			(World.me as Estacao).relic.take(self)
		"mutar" when a is bool and World.me is Estacao and (World.me as Estacao).mut:
			if a:
				(World.me as Estacao).mut.take(self)
			elif (World.me as Estacao).mut.who == self:
				(World.me as Estacao).mut.leave()
		"brinca" when a is String:
			skit.begin(a)
		"onda":
			dons.wave()
		"seca" when a is int and a >= 0 and a < World.me.lakes.size():
			World.me.dry(a, false)
		"costela" when a is int and a >= 0 and a < World.me.bones.size():
			if is_instance_valid(World.me.bones[a]) and World.me.bones[a].hp > 0:
				World.me.bones[a].fall()
		"equipa":
			outfit(a)
		"mut" when a is Array and a.size() == 2 and a[0] is String:
			gear.mais.echo(a[0], a[1])
		"achado" when a is Array and a.size() == 3 and a[0] is String and a[1] is Vector3 and (a[2] is float or a[2] is int):
			loot.show_(a[0], a[1], a[2])
		"caiu" when alive:
			hp = 0
			drop_dead()
		"voltou" when not alive:
			revive(0.4)
		"costas" when is_instance_valid(pet) and a is bool:
			pet_bare = a
	Sfx.from = null


func read_input(d: float) -> void:
	if remote:
		steer(d)
		return
	if Rede.playing and game and game.main.menu.here:
		# O jogo da rede nao para: com o menu aberto o boneco so fica quieto.
		cmd = {move = Vector2.ZERO, fire = false, lance = false, dash = false, star = false, jump = false, use = false, hop = false, up = false}
		return
	listen(d)
	if game and game.phase == "lobby":
		# Dentro da estacao ninguem atira.
		for a in ["fire", "lance", "dash", "star", "hop"]:
			cmd[a] = false
	if Rede.playing:
		Rede.press(self)


func listen(d: float) -> void:
	if bot:
		return
	if Cfg.duo:
		cmd.move = Cfg.stick(slot, "left", "right", "forward", "back")
		cmd.fire = Cfg.force("fire", slot) > 0.3
		cmd.lance = Cfg.force("lance", slot) > 0.3
		cmd.hop = Cfg.force("dash", slot) > 0.3
		cmd.up = Cfg.force("jump", slot) > 0.3
		for a in ["dash", "star", "jump", "use"]:
			var on := Cfg.force(a, slot) > 0.3
			cmd[a] = on and not before.get(a, false)
			before[a] = on
		pad_look(Cfg.stick(slot, "look_left", "look_right", "look_up", "look_down"), d)
		return
	cmd.move = Input.get_vector("left", "right", "forward", "back")
	cmd.fire = Input.is_action_pressed("fire")
	cmd.lance = Input.is_action_pressed("lance")
	cmd.dash = Input.is_action_just_pressed("dash")
	cmd.hop = Input.is_action_pressed("dash")
	cmd.up = Input.is_action_pressed("jump")
	cmd.star = Input.is_action_just_pressed("star")
	cmd.jump = Input.is_action_just_pressed("jump")
	cmd.use = Input.is_action_just_pressed("use")
	var l := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	pad_look(l, d)


func pad_look(l: Vector2, d: float) -> void:
	## Analogico: curva suave e um freio leve quando a mira passa por um inimigo.
	if l == Vector2.ZERO:
		return
	var k := 1.0
	var dir := -Basis.from_euler(Vector3(pitch, yaw, 0)).z
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e is Mutante and (e as Mutante).unseen_by(self):
			continue
		var v := e.mid() - cam.global_position
		var far := v.length()
		if far < 70 and far > 1 and v.normalized().dot(dir) > cos(atan(1.3 * e.size / far) + 0.02):
			k = 0.5
			break
	turn(Vector2(l.x * absf(l.x) * 4, l.y * absf(l.y) * 2.8) * d * Cfg.v.sens2 / Cfg.v.sens * k * Cfg.v.sens)


func held(a: String) -> bool:
	return Cfg.force(a, slot) > 0.3 if Cfg.duo else Input.is_action_pressed(a)


func rumble(weak: float, strong: float, t: float) -> void:
	if not bot and Cfg.on_pad(slot):
		Input.start_joy_vibration(Cfg.dev2 if slot == 1 else Cfg.last, weak, strong, t)


func _physics_process(d: float) -> void:
	if remote or ally:
		Sfx.from = self
		step(d)
		if remote:
			settle_net(d)
		Sfx.from = null
	else:
		step(d)


func step(d: float) -> void:
	if not alive:
		velocity = Vector3(move_toward(velocity.x, 0, 20 * d), velocity.y - GRAVITY * d, move_toward(velocity.z, 0, 20 * d))
		move_and_slide()
		return
	if frozen:
		if sinking:
			velocity = Vector3.ZERO
			return
		if aboard:
			velocity = Vector3.ZERO
			global_position = aboard.global_transform * Vector3(0, 0.5, 0)
		elif walk_to != Vector3.INF:
			var v := (walk_to - global_position) * Vector3(1, 0, 1)
			velocity = v.normalized() * minf(stroll if stroll > 0 else 4.2, v.length() * 8) + Vector3.UP * (velocity.y - GRAVITY * d)
			move_and_slide()
		return
	stroll = 0      # o passeio e so das cenas; solto, volta ao passo normal
	if World.me is Estacao:
		# Acima da altura dos moveis vale a forma exata da sala: nada de atravessar teto e parede voando.
		collision_mask = 1 | (Estacao.EYE if global_position.y > 1.7 else 0)
	read_input(d)
	timers(d)
	loot.tick(d)
	bounds(d)
	if not alive:
		return
	if boarded >= 0 and World.me is Estacao:
		var to := Vector3(Estacao.SEATS[boarded], global_position.y, Estacao.HATCH)
		velocity = ((to - global_position) * 6).limit_length(5) * Vector3(1, 0, 1) + Vector3.UP * (velocity.y - GRAVITY * d)
		facing = lerp_angle(facing, PI, 1 - exp(-5 * d))
		move_and_slide()
		return
	if is_instance_valid(r34) and r34.holds():
		# Trancado na barreira do R34.
		if star_t >= 0:
			star_off()
		carried = null
		sprinting = false
		velocity = Vector3(0, velocity.y - GRAVITY * d, 0)
		move_and_slide()
		return
	if carried and held_fast(d):
		return
	if star_t >= 0:
		star_step(d)
		if star_t >= 0:
			return
	var wish := Basis(Vector3.UP, yaw) * Vector3(cmd.move.x, 0, cmd.move.y)
	if skit.walk != Vector3.ZERO:
		wish = skit.walk * 1.7 / maxf(pace() * speed_mul(), 1.0)
	sprinting = aim_t <= 0 and cmd.move.y < -0.3
	if cmd.jump:
		jump_buf = 0.12
	if cmd.dash and charges > 0 and dash_t <= 0:
		start_dash(wish)
	if glide(d):
		pass
	elif gear.gliding(d):
		pass
	elif dash_t > 0:
		velocity = dash_dir * lerpf(13, 33, dash_t / 0.28) + Vector3.UP * maxf(velocity.y, 0) * 0.1
		trail_t -= d
		if trail_t <= 0:
			trail_t = 0.035
			var c := global_position + Vector3.UP
			Fx.beam(c, c - dash_dir * 1.6, Fx.EMBER, 0.2, 0.25)
			if n("veu"):
				var at := global_position + Vector3.UP * 0.6
				get_tree().create_timer(0.35, false).timeout.connect(func():
					Fx.boom(at, Color(1, 0.3, 0.75), 2.4)
					splash(at, 3, 22 * n("veu"), 3, 0.2))
	else:
		var flat := Vector3(velocity.x, 0, velocity.z)
		var rate := (80.0 if wish.length() > 0.1 else 60.0) if is_on_floor() else 30.0
		flat = flat.move_toward(wish * (pace() + (gear.run if pace() > 6 else 0.0)) * speed_mul(), rate * d)
		velocity.x = flat.x
		velocity.z = flat.z
		if not is_on_floor():
			velocity.y -= GRAVITY * (1.3 if velocity.y < 0 else 1.0) * d
			gear.drift(d)
	if is_on_floor() and not (self is Paz and (self as Paz).flying):
		coyote = 0.1
		air_jumps = 1 + n("asa")
	if jump_buf > 0 and (coyote > 0 or air_jumps > 0 or endless()):
		if coyote <= 0:
			air_jumps -= 1
			loot.hop()
			if is_instance_valid(pet) and pet.back:
				pet.beat_now()
			Fx.ring(global_position, Fx.EMBER, 1.5, 0.3)
			Fx.sparks(global_position + Vector3.UP * 0.8, Fx.EMBER, 16, 8, 0.09, 0.35, Vector3.DOWN, 35)
			if not self is Paz:
				Sfx.ui("djump", -9)
			foley.jump(true)
			jet(0.25)
		else:
			if not self is Paz:
				Sfx.ui("jump", -15)
			foley.jump(false)
		velocity.y = leap_v()
		jump_buf = 0
		coyote = 0
		dip_v = -1.4
	if not is_on_floor():
		fall_v = minf(velocity.y, 0)
	var air := not is_on_floor()
	move_and_slide()
	if air and is_on_floor() and fall_v < -5:
		landed()
	touch()
	elbow_room(d)
	unstick(d)
	act_now()
	soak(d)
	satellite(d)


var jam := 0.0
var jam_at := Vector3.ZERO


func unstick(d: float) -> void:
	## Quer andar e nao sai do lugar: procura uma folga em volta e escorrega para ela.
	var want := Vector2(cmd.move.x, cmd.move.y).length() > 0.4 and not carried and hp > 0 and Vector2(velocity.x, velocity.z).length() < 1.2
	if not want or global_position.distance_to(jam_at) > 0.25:
		jam = 0
		jam_at = global_position
		return
	jam += d
	if jam < 0.45:
		return
	jam = 0.2
	var wish := (Basis(Vector3.UP, yaw) * Vector3(cmd.move.x, 0, cmd.move.y)).normalized()
	for up_: float in [0.45, 0.9]:
		for a: float in [0.0, 0.7, -0.7, 1.4, -1.4]:
			var go := wish.rotated(Vector3.UP, a) * 0.45
			var t := global_transform
			if test_move(t, Vector3.UP * up_):
				break
			t.origin += Vector3.UP * up_
			if not test_move(t, go):
				global_position += Vector3.UP * up_ + go
				velocity = go * 6
				jam_at = global_position
				return


func bounds(d: float) -> void:
	## Beiradas do mundo: buracos, clima extremo la fora e a queda do mapa raro.
	if remote:
		return
	var w := World.me
	var p := global_position
	var low := w.h(p.x, p.z)
	var flat := Vector2(p.x, p.z).length()
	safe_n -= d
	if safe_n <= 0 and is_on_floor():
		safe_n = 0.2
		if w is Topo:
			var u := (w as Topo).link_at(p)
			if u >= 0 or (w as Topo).firm(p, low):
				held_u = u
				last_safe = p
		elif flat < World.PLAY and w.pits.all(func(q: Vector3) -> bool: return Vector2(p.x - q.x, p.z - q.y).length() > q.z + 3.0) and absf(p.y - low) < 6:
			last_safe = p
	if w is Topo:
		abyss(d, p, low)
		return
	if w.pit_at(p.x, p.z):
		if p.y < low - 13:
			swallowed()
		return
	if w.rare and (flat > World.RIM - 3 or p.y < low - 6):
		if p.y < -16:
			if falling == 0:
				Sfx.ui("areal", 2, 0)
				if hud:
					hud.title("Você caiu do deserto" if w.giant else "Você caiu da ilha", "Algo enorme está olhando" if w.giant else "As nuvens estão se mexendo")
			falling += d
			if falling > 4.0:
				caught_up()
		return
	if p.y < low - 2:
		global_position.y = low + 1
		velocity.y = 0
	if flat > 1500:
		var r := Vector2(p.x, p.z) * (1500 / flat)
		global_position = Vector3(r.x, p.y, r.y)
	swelter(d, not w.rare and w.out_of(p) and not (game and game.safe()))


func abyss(d: float, p: Vector3, low: float) -> void:
	## Topo do Mundo: embaixo so ha nuvem, e ela devolve quem cai no ultimo chao firme.
	if p.y < Topo.VOID:
		if falling == 0:
			Sfx.ui("sopro", 2, 0)
			if hud:
				hud.title("Você caiu", "Não há chão lá embaixo")
		falling += d
		if falling > 2.2:
			caught_up()
	elif p.y < low - 2:
		global_position.y = low + 1
		velocity.y = 0


func swelter(d: float, out: bool) -> void:
	## Fora do mapa: dez segundos para voltar, depois a vida vai embora.
	out = out and not (gear.mais.warm() and World.me.biome.peril in ["frio", "calor"])
	peril = peril + d if out else 0.0
	if peril <= 10:
		return
	safe_t = 0
	low_life = false
	hp -= (max_hp * 0.03 + regen()) * d
	hurt = maxf(hurt, 0.45 + 0.25 * sin(peril * 7))
	if randf() < d * 14:
		var c: Color = {frio = Color(0.85, 0.95, 1), veneno = Color(0.55, 0.85, 0.3), calor = Color(1, 0.75, 0.5)}[World.me.biome.peril]
		Vfx.puff(chest() + Vfx.around(Vector3.UP, 1.5) * 0.5, Vector3.UP * 0.8, 0.1, 0.45, 1.0, c, false, 1.0, 0.5)
	perish()


func scorched(k: float) -> void:
	## Uma queimadura de fora da redoma: fracao da vida, primeiro no escudo.
	if remote or not alive or frozen or game and game.safe():
		return
	safe_t = 0
	low_life = false
	var x := max_hp * k
	var s := minf(shield, x)
	shield -= s
	hp -= x - s
	hurt = maxf(hurt, 0.7)
	Sfx.ui("hurt", -9)
	Vfx.puff(chest() + Vfx.around(Vector3.UP, 1.5) * 0.4, Vector3.UP * 1.2, 0.12, 0.6, 0.7, Color(0.8, 0.4, 1), true, 1.0, 0.6)
	perish()


func swallowed() -> void:
	## O buraco sem fundo nao devolve ninguem.
	if game and game.calm():
		stand_back()
		return
	Sfx.ui("hurt", 0)
	if n("fenix") or Player.squad.size() > 1 or spared_():
		# O parceiro pode reanimar na beirada.
		stand_back()
	hp = 0
	perish()


func stand_back() -> void:
	velocity = Vector3.ZERO
	fall_v = 0
	star_off()
	dash_t = 0
	if held_u >= 0 and World.me is Topo:
		last_safe = (World.me as Topo).link_top(held_u)
	if last_safe != Vector3.INF:
		global_position = last_safe + Vector3.UP * 0.15
	pivot.global_position = global_position + Vector3.UP * eye
	if hero.cape:
		hero.cape.fresh = true
	reset_physics_interpolation()


func caught_up() -> void:
	## O gigante devolve quem caiu, com metade da vida.
	falling = 0
	stand_back()
	hp = minf(hp, max_hp * 0.5)
	safe_t = 0
	if hud:
		hud.blink = 1.0
		hud.title("Ele devolveu você" if World.me.giant else "As nuvens devolveram você", "")
	Sfx.ui("rumble", 0, 0)
	Fx.jolt(1.0)
	Vfx.burst(World.me.biome.soil, global_position, 2.5, 24, 16)


func held_fast(d: float) -> bool:
	## Preso por uma criatura: o corpo vai junto com ela.
	if not is_instance_valid(carried) or carried.dead or not carried.holds(self):
		carried = null
		velocity = Vector3.UP * 2
		return false
	velocity = Vector3.ZERO
	fall_v = 0
	global_position = global_position.lerp(carried.hold_at(self), 1 - exp(-26 * d))
	if star_t >= 0:
		star_off()
	if not carried.pins():
		act_now()
	satellite(d)
	return true


func glide(_d: float) -> bool:
	## Movimento proprio do personagem, no lugar da corrida.
	return false


func pace() -> float:
	return (SPRINT if sprinting else RUN) * stride


func act_now() -> void:
	if cmd.fire and fire_t <= 0 and dash_t <= 0 and not gear.fire():
		fire()
	if cmd.lance and lance_ready() and dash_t <= 0:
		lance()
	if cmd.star and cool.star <= 0:
		star()


func soak(_d: float) -> void:
	## O que o lago faz com quem esta dentro dele.
	if Vfx.burn_t <= 0 and (World.me.biome.lake == "magma" and World.me.wet_at(global_position) or Titas.todas and Titas.queima(global_position)):
		Vfx.burn_t = 0.45
		hit(max_hp * 0.05, global_position + Vector3.UP, 0.0)
		Vfx.flames(global_position, 0.8, 4, 4)


func elbow_room(d: float) -> void:
	## Mirando encostada em algo, recua para o canhao nao atravessar.
	if aim_t <= 0 and star_t < 0:
		return
	var f := Basis(Vector3.UP, yaw) * Vector3.FORWARD
	var need := 0.95 if star_t < 0 else 2.0
	var h := ray(chest() - Vector3.UP * 0.1, chest() - Vector3.UP * 0.1 + f * need, 1)
	if h and h.normal.y < 0.7:
		var gap: float = need - chest().distance_to(h.position)
		var back: Vector3 = (h.normal * Vector3(1, 0, 1)).normalized()
		move_and_collide(back * minf(gap, 3.5 * d))


func touch() -> void:
	## O que o corpo encostou: cacto que fura.
	sting -= get_physics_process_delta_time()
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var s := c.get_collider_shape()
		if not s is Node:
			continue
		if s.has_meta("cacto") and sting <= 0 and dash_t <= 0:
			sting = 0.7
			hit(max_hp * 0.07, c.get_position(), 9)
			Fx.sparks(c.get_position(), Color(0.95, 0.95, 0.7), 14, 6, 0.05, 0.4, c.get_normal(), 50)
			Vfx.impact("madeira", c.get_position(), c.get_normal(), 0.4)
	wake_t -= get_physics_process_delta_time()
	var sp := Vector2(velocity.x, velocity.z).length()
	if wake_t <= 0 and World.me.wet_at(global_position):
		wake_t = 0.1 if sp > 2 else 0.8
		World.me.ripple(global_position, clampf(0.35 + sp * 0.06, 0.35, 1.2))
		if sp > 5:
			World.me.splash(global_position, 0.35)
	elif sp > 10 and is_on_floor() and wake_t <= 0:
		# Correndo rapido, as folhas do chao sobem atras dela.
		wake_t = 0.16
		if "air" in World.me.biome and World.me.biome.soil == "terra":
			Vfx.leaves(global_position + Vector3.UP * 0.15, 0.4, 1, World.me.tone(""), 1.6)


func bruise() -> void:
	## Queda alta machuca, mas nunca mata sozinha. A agua rasa amortece metade.
	var v := -fall_v - 25
	if remote or v <= 0 or game and game.safe() or has("jato") or has("botas"):
		return
	var x := max_hp * clampf(0.06 + v * 0.018, 0, 0.75) * (0.5 if World.me.wet_at(global_position) else 1.0)
	hp = maxf(hp - x, minf(hp, 1.0))
	safe_t = 0
	hurt = 1
	hero.pose.flinch = 1
	Sfx.ui("hurt", -4)
	rumble(0.5, 1.0, 0.3)


func landed() -> void:
	bruise()
	var hard := clampf(-fall_v / 30, 0, 1)
	dip_v = 1.6 + hard * 5
	Fx.jolt(hard * 0.5)
	foley.land(hard)
	Vfx.burst(World.me.biome.soil, World.me.on(global_position.x, global_position.z), 0.7 + hard * 2.2, int(3 + hard * 18), 7 + int(hard * 9))
	World.me.step(global_position, facing, 0.28 + hard, 0.36 + hard)
	if hard > 0.4 or Vector2(velocity.x, velocity.z).length() < 2:
		hero.tree.set("parameters/land/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	fall_v = 0


func timers(d: float) -> void:
	fire_t -= d
	if aim_t > 0 or star_t >= 0:
		track()
	aim_t -= d
	dash_t -= d
	coyote -= d
	jump_buf -= d
	safe_t += d
	ember_t -= d
	var r := d * cool_rate()
	if Painel.zero and game and game.calm():
		r = 999
	cool.lance = maxf(cool.lance - r * gear.mais.cool("lance"), 0)
	cool.star = maxf(cool.star - r, 0)
	if cool.lance <= 0 and spare < max_spare():
		spare += 1
		if spare < max_spare():
			cool.lance = waits.lance
	rush_t -= d
	if safe_t > 10 and shield < max_shield() and not remote:
		if shield <= 0:
			tell_("escudo")
			guard.wake()
		shield = minf(shield + 2.5 * d, max_shield())
	if charges < max_charges():
		cool.dash -= r * gear.mais.cool("dash")
		if cool.dash <= 0:
			charges += 1
			cool.dash = waits.dash if charges < max_charges() else 0.0
	mend(regen() * d)
	if n("parasita") and not (game and game.safe()):
		# Ele morde sem parar, mas nao mata quem o carrega.
		hp = maxf(hp - n("parasita") * d, minf(hp, 1.0))
	if hp < max_hp * 0.35:
		low_life = true
	elif low_life and hp >= max_hp - 0.01:
		low_life = false
		if real():
			Feats.win("musgo")


func regen() -> float:
	return gear.regen_k() * (1 + 0.3 * n("mutagenico_x")) * (1.0 + gear.cure + 0.2 * level + 1.6 * n("musgo") + (max_hp * 0.05 if safe_t > 6 else 0.0))


func real() -> bool:
	## Partida de verdade: conquistas nao contam na galeria nem no Explorador.
	return slot == 0 and game != null and not game.calm()


func ray(a: Vector3, b: Vector3, mask: int) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, mask, [get_rid(), carried.get_rid()] if is_instance_valid(carried) else [get_rid()]))


func track() -> void:
	aim_at = aim_point()


func aim_point() -> Vector3:
	var b := Basis.from_euler(Vector3(pitch, yaw, 0))
	var from := cam.global_position - b.z * (arm.get_hit_length() + 0.2)
	var h := ray(from, from - b.z * 220, 1 | 4)
	return h.position if h else from - b.z * 220


func chest() -> Vector3:
	return global_position + Vector3.UP * bust


func imbue() -> void:
	## A cratera refaz o ataque ate o fim da partida.
	violet = true
	if not is_instance_valid(vio):
		vio = Violeta.new(self)
		add_child(vio)
	vio.dress()


func ignite(e: Foe, b: float) -> void:
	## Fogo do Rex. O roxo morde a metade, mas nunca se apaga.
	if has("negra"):
		if not remote:
			e.blacken(seat, 5.0)
		return
	if not violet:
		e.burn += b * fire_k()
		return
	e.roxo = maxf(e.roxo, 0.5 * maxf(b * 0.2, 3 * power) * fire_k())
	e.brand()


func fire() -> void:
	if violet:
		vio.shot()
		return
	aim_t = 0.9
	track()
	fire_t = 0.15 / quick()
	shots += 1
	var heavy := shots % 5 == 0 or primed > 0
	primed = maxi(primed - 1, 0)
	var dir := (aim_point() - chest()).normalized()
	dir = (dir + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.006).normalized()
	var h := ray(chest(), chest() + dir * 220, 1 | 4)
	var skull := head_on(chest(), dir, chest().distance_to(h.position) if h else 220.0)
	if skull and (not h or h.collider != skull):
		h = {collider = skull, position = skull.head_at() - dir * skull.head_r() * 0.6, normal = -dir}
	if real():
		Feats.shot(skull != null)
	var end: Vector3 = h.position if h else chest() + dir * 220
	if is_instance_valid(Critters.me):
		Critters.me.harm_line(chest(), end)
	var c := Fx.EMBER if heavy else Color(1, 0.75, 0.4)
	hero.pose.aim = 1.0
	# Sai no mesmo quadro, depois que o braco ja esta apontado.
	hero.queue.append(func():
		var m := hero.muzzle_at()
		Fx.beam(m, end, c, 0.075 if heavy else 0.035, 0.16 if heavy else 0.1)
		Fx.flash(m, c, 0.34 if heavy else 0.2, 0.07)
		Fx.lamp(m, c, 5, 2.5, 0.08)
		hero.shot(1.5 if heavy else 0.8))
	hero.pose.recoil = 1.7 if heavy else 1.0
	kick += 0.011 if heavy else 0.0045
	Fx.jolt(0.16 if heavy else 0.07)
	Sfx.ui("heavy" if heavy else "shot", -9.0 if heavy else -10.0)
	if h:
		Fx.sparks(end, c, 5, 6, 0.06, 0.28, h.normal, 55)
		if heavy:
			Fx.boom(end, Fx.EMBER, 2.2)
			splash(end, 3.2, 26, 5, 1.0)
		if not h.collider is Foe:
			Vfx.impact(surface(h), end, h.normal, 1.7 if heavy else 0.8)
			World.me.thaw(end, 1.6 if heavy else 0.75)
			World.me.chop(h, (26.0 if heavy else 12.0) * brawn(), dir)
		elif heavy:
			if n("presa") and shots % 5 == 0:
				if not remote:
					h.collider.chill(self, 0.8 + 0.5 * n("presa"))
		if h.collider is Foe and not heavy:
			strike(h.collider, 12, dir * 1.5, end, 1.0)


func head_on(a: Vector3, dir: Vector3, far: float, ease_ := 1.0) -> Foe:
	## Quem esta com a cabeca na linha do tiro.
	var best: Foe = null
	var near := far + 0.7
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e == carried:
			continue
		var v := e.head_at() - a
		var x := v.dot(dir)
		var r := e.head_r() * ease_
		if x > 0 and x < near + r and (v - dir * x).length() < r:
			best = e
			near = x
	return best


func surface(h: Dictionary) -> String:
	# Encosta ingreme do terreno e pedra; o resto e o solo do planeta.
	var kind: String = Vfx.kind_of(h.collider)
	return "pedra" if kind == World.me.biome.soil and h.normal.y < 0.76 else kind


func strike(e: Foe, dmg: float, push: Vector3, at: Vector3, proc: float) -> void:
	if e.dead or remote or e.friend >= 0:
		return
	hitmark = 1
	var weak := e.weak(at)
	var crit := weak or randf() < 0.02 + 0.05 * n("lente")
	var x := (dmg + (5 * n("municao") + gear.edge) * minf(proc, 1.0)) * power * (might_now() + loot.might(e) - 1.0) * gear.blow(e)
	if crit:
		x *= (e.soft(at) if weak else 2.0) * (1 + 0.1 * n("mira"))
	if e.hp > e.full * 0.8:
		x *= 1 + 0.3 * n("coroa")
	elif e.hp < e.full * 0.4:
		x *= 1 + 0.35 * n("dente")
	if e.hp < e.full * 0.1:
		x *= 1 + 0.6 * n("golpe")
	if n("prisma") and e.mid().distance_to(global_position) > 20:
		x *= 1 + 0.12 * n("prisma")
	if e == dons.prey:
		x *= 1 + 0.2 * n("olho")
	if crit:
		if n("gota") and alive:
			mend(1.5 * n("gota"))
		if n("escama") and e.kind != "rasgador":
			e.burn += 10 * n("escama") * power * fire_k()
			Vfx.flames(at, 0.5, 3, 3)
		critmark = 1
		Sfx.ui("crit", -13)
	Sfx.ui("hit", -13)
	e.last_by = by
	e.hit_by(seat)
	if proc > 0:
		if randf() < 0.12 * n("espinho") * proc:
			e.bleed += 16 * power * (1 + 0.15 * n("semente"))
		if n("bobina") and randf() < 0.22 * proc:
			arc_from(e, dmg * power * (0.5 + 0.25 * n("bobina")) * volt())
		if n("flauta") and randf() < 0.005 * n("flauta") * proc:
			dons.charm(e)
		if n("eco") and randf() < 0.08 * n("eco") * proc:
			dons.echo(e, x, at)
	gear.dealt(e, minf(x, maxf(e.hp, 0.0)))
	loot.landed(e, x, at, proc)
	e.take(x, push, at, crit)


func volt() -> float:
	return 1 + 0.15 * n("ions")


func fire_k() -> float:
	## Dano de fogo: queimaduras e a explosao da brasa.
	return 1.0 + n("escama") + n("brasa")


func ice_k() -> float:
	return 1.0 + 2.0 * n("presa")


func wide_k() -> float:
	## Area das explosoes.
	return (1.0 + minf(0.25 * n("brasa"), 1.0)) * gear.boom_area


func arc_from(e: Foe, dmg: float) -> void:
	var from := e.mid()
	var seen := [e]
	for i in 3:
		var best: Foe = null
		for f: Foe in get_tree().get_nodes_in_group("foe"):
			if f not in seen and f.mid().distance_to(from) < 15 and (best == null or f.mid().distance_to(from) < best.mid().distance_to(from)):
				best = f
		if not best:
			return
		Fx.bolt(from, best.mid(), Fx.LIGHT)
		seen.append(best)
		from = best.mid()
		best.hit_by(seat)
		best.take(dmg, Vector3.ZERO, from)


func splash(at: Vector3, radius: float, dmg: float, push: float, proc: float) -> void:
	radius *= wide_k()
	dmg *= gear.boom
	World.me.chip(at, radius, dmg * brawn())
	if radius > 3.5:
		World.me.raze(at, radius, dmg * brawn())
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		var m := e.closest(at)
		var dist := maxf(m.distance_to(at) - e.size * 0.9, 0)
		if dist < radius:
			strike(e, dmg * lerpf(1, 0.6, dist / radius), ((m - at).normalized() + Vector3.UP * 0.4) * push, m if not e.boss else at, proc)


func lance() -> void:
	aim_t = 0.9
	spend_lance(waits.lance)
	fire_t = 0.25
	var a := chest()
	var dir := (aim_point() - a).normalized()
	Apex.heed(self, a, dir)
	var h := ray(a, a + dir * 100, 1)
	var end: Vector3 = h.position if h else a + dir * 100
	if is_instance_valid(Critters.me):
		Critters.me.harm_line(a, end)
	track()
	hero.pose.aim = 1.0
	hero.queue.append(func():
		var m := hero.muzzle_at()
		Fx.beam(m, end, Fx.LIGHT, 0.3, 0.45)
		Fx.beam(m, end, Color.WHITE, 0.1, 0.3)
		Fx.lamp(m, Fx.LIGHT, 14, 7, 0.3)
		Fx.flash(m, Fx.LIGHT, 0.6, 0.12)
		hero.shot(3.0))
	for i in 3:
		Fx.flash(a + dir * (2 + i * 3), Fx.LIGHT, 0.7 - i * 0.15, 0.25)
	if h:
		Fx.boom(end, Fx.LIGHT, 2)
		Vfx.impact(surface(h), end, h.normal, 3.0)
		World.me.thaw(end, 2.0)
		World.me.chop(h, 78 * brawn(), dir)
	Sfx.ui("lance", -4)
	hero.pose.recoil = 3.4
	kick += 0.035
	Fx.jolt(0.45)
	if not is_on_floor():
		velocity -= dir * 8
	var any := false
	by = "lance"
	for e: Foe in get_tree().get_nodes_in_group("foe"):
		if e == carried:
			continue
		var c := e.closest(Geometry3D.get_closest_point_to_segment(e.mid(), a, end))
		if e.boss:
			for i in 12:
				var w := a.lerp(end, i / 11.0)
				if e.closest(w).distance_to(w) < c.distance_to(Geometry3D.get_closest_point_to_segment(c, a, end)):
					c = e.closest(w)
		var q := Geometry3D.get_closest_point_to_segment(c, a, end)
		if q.distance_to(c) < 0.7 + e.size * 0.9:
			strike(e, 78 * volt(), dir * 12 + Vector3.UP * 3, q, 1.0)
			any = true
	by = ""
	gear.lanced(end)
	if any:
		Fx.hitstop(55)


func sap_boom() -> void:
	## Fio de Seiva em quem decola: uma explosao unica no ponto de partida.
	var at := global_position + Vector3.UP * 0.6
	Fx.boom(at, Color(1, 0.3, 0.75), 5.0)
	Sfx.at("boom", at, -4, 1.3)
	splash(at, 5.0, base_hit * 1.5 * n("veu"), 9, 0.3)


func start_dash(wish: Vector3) -> void:
	gear.mais.decoy(global_position, facing)
	if gear.dash():
		return
	# Para onde a jogadora olha; com o jetpack novo, para onde ela anda.
	dash_dir = Basis(Vector3.UP, yaw) * Vector3.FORWARD
	if has("jato") and wish.length() > 0.2:
		dash_dir = wish.normalized()
	dash_t = 0.28
	charges -= 1
	if cool.dash <= 0:
		cool.dash = waits.dash
	primed = 3
	jet(0.32)
	Sfx.ui("dash", -5)
	Fx.sparks(global_position + Vector3.UP * 0.8, Fx.EMBER, 18, 9, 0.1, 0.45, -dash_dir, 28)
	if has("omega"):
		gear.phase()


func jet(t: float) -> void:
	for j in hero.jets:
		j.emitting = true
	get_tree().create_timer(t, false).timeout.connect(func():
		for j in hero.jets:
			j.emitting = false)


func star() -> void:
	## Estrela Cadente: finca os pes, monta o canhao grande e dispara.
	cool.star = waits.star
	star_t = 0.0
	motes = 0
	refilled = shield <= 0
	if refilled:
		shield = max_shield()
		guard.wake()
		tell_("escudo")
	hero.big.reset()
	hero.stuck_at.clear()
	dash_t = 0
	Sfx.ui("charge", -12)


func star_off() -> void:
	star_t = -1.0
	hero.big.reset()
	hero.grab = 0
	hero.stuck_at.clear()


func star_step(d: float) -> void:
	if cmd.dash and charges > 0 and star_t < STAR_FIRE:
		# Impulso cancela a montagem e devolve parte da recarga.
		star_off()
		if not refilled:
			cool.star = 3.0
		return
	aim_t = 0.9
	velocity = Vector3(move_toward(velocity.x, 0, 50 * d), velocity.y - GRAVITY * d, move_toward(velocity.z, 0, 50 * d))
	move_and_slide()
	elbow_room(d)
	satellite(d)
	if not is_on_floor() and star_t < 0.3:
		star_t = minf(star_t + d, 0.05)
		return
	var was := star_t
	star_t += d * STAR_RATE
	if was < 0.62 and star_t >= 0.62:
		for t: Transform3D in hero.stuck_at:
			Vfx.burst(World.me.biome.soil, t.origin, 0.7, 9, 5)
			Fx.sparks(t.origin + Vector3.UP * 0.1, Color(1, 0.8, 0.4), 10, 5, 0.04, 0.35)
		Sfx.at("stomp", global_position, -4, 1.3)
		Fx.jolt(0.3)
	if was < 1.55 and star_t >= 1.55:
		Sfx.ui("starup", -4, 0)
	if was < STAR_FIRE and star_t >= STAR_FIRE:
		star_fire()
	if was < STAR_PACK and star_t >= STAR_PACK:
		Sfx.ui("vent", -7)
	if star_t >= STAR_END:
		star_off()


func star_fire() -> void:
	var g := hero.big.global_transform
	var from := g * Vector3(0, 0, Cannon.LONG)
	var dir := (aim_point() - from).normalized()
	# Encostado em uma parede, sai do peito para nao atravessar.
	if ray(chest(), from, 1):
		from = chest()
	var s := Star.new()
	s.who = self
	get_parent().add_child(s)
	s.global_position = from
	s.vel = dir * 62
	hero.pose.kick = 1.0
	hero.red = 1.0
	kick += 0.075
	Fx.jolt(1.0)
	Fx.hitstop(60)
	Fx.flash(from, Color(1, 0.8, 0.5), 1.0, 0.14)
	Fx.lamp(from, Fx.EMBER, 22, 7, 0.45)
	Sfx.ui("starfire", 0, 0.03)
	if has("gemea"):
		gear.twin(from, dir)
	var b := g.basis.orthonormalized()
	for i in 3:
		var r := Fx.take("ring", Fx.EMBER if i else Color(1, 0.85, 0.6), 0.32 + i * 0.09, Vector3.ONE * 0.3, Vector3.ONE * (1.5 + i * 0.9))
		Fx.live[-1].b = b * Basis(Vector3.RIGHT, PI / 2)
		r.global_position = from + dir * (0.3 + i * 0.9)
	Fx.sparks(from, Color(1, 0.7, 0.3), 46, 20, 0.07, 0.6, dir, 24)
	# Sopro para tras e poeira em volta.
	var rear := g * Vector3(0, 0, -0.45)
	for i in 14:
		Vfx.puff(rear, (-b.z + Vfx.around(Vector3.UP, 0.8) * 0.35) * randf_range(3, 9), 0.08, randf_range(0.35, 0.8), randf_range(0.5, 1.1), Color(0.75, 0.74, 0.74), i < 5, 3.0)
	for i in 16:
		var a := i * TAU / 16
		Vfx.puff(global_position + Vector3.UP * 0.12, Vector3(cos(a), 0.12, sin(a)) * randf_range(5, 8), 0.12, 0.6, 0.8, Vfx.MAT[World.me.biome.soil].dust, false, 3.5)


func star_show(d: float) -> void:
	## Parte visual, quadro a quadro.
	var p := hero.pose
	var t := star_t
	if t < 0:
		p.brace = lerpf(p.brace, 0, 1 - exp(-12 * d))
		if p.brace < 0.002:
			p.brace = 0
			hero.big.visible = false
		return
	hero.big.visible = true
	p.brace = maxf(p.brace, smoothstep(0, 0.4, t)) if t < STAR_PACK else 1 - smoothstep(STAR_PACK + 0.25, STAR_END, t)
	hero.grab = smoothstep(0.12, 0.7, t) * (1 - smoothstep(STAR_PACK + 0.1, STAR_END - 0.1, t))
	var hand := hero.big.global_transform.affine_inverse() * hero.muzzle_at()
	if t < STAR_PACK:
		hero.big.build(t, hand)
	else:
		hero.big.pack((t - STAR_PACK) / (STAR_END - STAR_PACK), hand)
	if t < STAR_FIRE:
		var k := clampf((t - 1.7) / (STAR_FIRE - 1.7), 0, 1)
		hero.big.spin(d, k)
		if k > 0:
			var c := hero.big.core.global_position
			motes -= d
			if motes <= 0:
				motes = lerpf(0.05, 0.016, k)
				var o := c + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized() * randf_range(0.8, 1.6)
				Fx.beam(o, o.lerp(c, 0.35), Fx.EMBER.lerp(Fx.GOLD, randf()), 0.018 + 0.02 * k, 0.12)
				if randf() < 0.25:
					Fx.lamp(c, Fx.EMBER, 5 + 7 * k, 2 + 5 * k, 0.12)
			Fx.shake = maxf(Fx.shake, 0.32 * k * k)
	else:
		hero.big.spin(d, 0.0)
		if t < STAR_PACK + 0.3 and randf() < 0.5:
			var m := hero.big.global_transform * Vector3(randf_range(-0.2, 0.2), 0.15, randf_range(-0.3, 1.5))
			Vfx.puff(m, Vector3(randf_range(-0.6, 0.6), 1.4, randf_range(-0.6, 0.6)), 0.05, 0.3, 0.9, Color(0.85, 0.85, 0.87))


func satellite(d: float) -> void:
	if not n("satelite") or lent == "satelite":
		return
	sat_t -= d
	if sat_t > 0:
		return
	sat_t = 0.7 / n("satelite")
	var best: Foe = null
	for f: Foe in get_tree().get_nodes_in_group("foe"):
		if f.spared():
			continue
		if f.boss and f.kind == "verme" and (f as Boss).buried(f.mid()):
			continue
		var x := f.mid().distance_to(global_position)
		if x < 32 and (best == null or x < best.mid().distance_to(global_position)):
			best = f
	if best:
		Fx.beam(sat.global_position, best.mid(), Fx.GOLD, 0.05, 0.2)
		strike(best, Pets.raw(self, "satelite", 16) * Achados.bite(self, "satelite", best), Vector3.ZERO, best.mid(), 0.3)


static func hot(c: Color) -> bool:
	## Cor de fogo ou lava: laranja quente, nao vermelho de sangue.
	return c.r > 0.85 and c.g > 0.25 and c.g < 0.56 and c.b < 0.3


func hit(dmg: float, from: Vector3, shove := 4.0, fire_ := false) -> void:
	if remote or not alive or frozen:
		return
	if dash_t > -0.06:
		if not (game and game.safe()):
			gear.mais.dodged(from)
		return
	if game and game.safe():
		var out := (global_position - from) * Vector3(1, 0, 1)
		velocity += out.normalized() * shove
		return
	if gear.mais.shrug(from) or loot.shrug(from):
		return
	if fire_:
		dmg *= Items.cool_of(n("atlas"))
	if star_t >= 0:
		dmg *= brace_
		shove = 0
	dmg *= loot.soften() * tough * gear.soften() * gear.brace() * (2.0 if n("calice") else 1.0) * (0.6 if n("galinha") else 1.0)
	if dons.locked():
		guard.hit(from)
		return
	if is_instance_valid(r34) and r34.block(from):
		return
	safe_t = 0
	loot.struck(dmg, from)
	if shield > 0:
		# O escudo leva o golpe inteiro, ate aquele que o quebra.
		shield = maxf(shield - dmg, 0)
		low_life = false
		rumble(0.3, 0.2, 0.12)
		Fx.jolt(0.2)
		velocity += ((global_position - from) * Vector3(1, 0, 1)).normalized() * shove * 0.5
		if shield <= 0:
			guard.shatter()
			tell_("quebra")
			gear.cracked()
		else:
			guard.hit(from)
			tell_("favo", from)
		return
	var had := hp
	hp -= dmg
	if hp < max_hp * R34.LAST and spared_():
		# Nem um golpe fatal passa dos 10% enquanto a barreira nao vem.
		hp = maxf(hp, minf(had, max_hp * R34.LAST))
	hurt = 1
	gear.struck()
	gear.mais.struck(maxf(had - hp, 0))
	rumble(0.35, clampf(dmg / 40, 0.25, 1), 0.2)
	hero.pose.flinch = 1
	Fx.jolt(0.45)
	if n("brasa") and ember_t <= 0:
		ember_t = 3.0
		var c := global_position + Vector3.UP
		Fx.boom(c, Color(1, 0.5, 0.15), 6 * wide_k())
		Vfx.flames(global_position, 2.0, 12, 5)
		splash(c, 6, 40 * n("brasa") * fire_k(), 8, 0.2)
	var away := global_position - from
	away.y = 0
	blow = away.normalized() * clampf(4 + shove * 0.4, 4, 9)
	velocity += away.normalized() * shove + Vector3.UP * (4.0 if shove > 8 else 0.0)
	Sfx.ui("hurt", -5)
	foley.pain()
	low_life = false
	if n("colar") and hp > 0 and hp <= max_hp * 0.25:
		dons.tide()
	perish()


func perish() -> void:
	if hp > 0 or remote:
		return
	if spared_():
		hp = max_hp * R34.LAST
		return
	if gear.mais.saves():
		return
	if n("fenix"):
		tell_("fenix")
		items.fenix -= 1
		hero.wear("fenix", items.fenix)
		hp = max_hp
		Fx.boom(global_position + Vector3.UP, Fx.EMBER, 9)
		Sfx.ui("boom", 0)
		splash(global_position, 9, 120, 16, 0)
		if is_instance_valid(pet):
			pet_bare = true
			pet.rise()
		return
	tell_("caiu")
	drop_dead()


func drop_dead() -> void:
	hp = 0
	alive = false
	peril = 0
	carried = null
	if real():
		Feats.win("fenix")
	rescue = 0
	gear.fall()
	if is_instance_valid(pet):
		pet.perish()
	died.emit()


func wire() -> void:
	pass


func revive(k := 0.4) -> void:
	## Volta de pe com um corpo novo e os mesmos itens.
	if alive:
		return
	if not remote:
		tell_("voltou")
	hero.queue_free()
	hero = body()
	add_child(hero)
	wire()
	for id in items:
		if items[id] > 0:
			hero.wear(id, items[id])
	hp = max_hp * k
	shield = 0
	star_t = -1
	dash_t = 0
	velocity = Vector3.ZERO
	alive = true
	if violet:
		vio.dress()
	gear.dress()
	if is_instance_valid(pet):
		pet_bare = true
		pet.rise()
	thud = -1.0
	rescue = 0
	safe_t = 0
	hurt = 0
	Fx.ring(global_position + Vector3.UP * 0.3, Fx.GOLD, 4, 0.8)
	Fx.sparks(global_position + Vector3.UP, Fx.GOLD, 40, 8, 0.1, 1.0)
	Sfx.ui("level", -2, 0)


func kill_reward(f: Foe) -> void:
	if remote:
		return
	if real():
		if f.flies():
			Feats.add("satelite")
		if f is Goblin:
			Feats.add("bolsa")
		Feats.add("flauta")
		Feats.add("sangue")
		if f.last_by == "lance":
			Feats.add("carga")
		if f.boss:
			Feats.boss(f, self)
	gear.mais.slain(f)
	loot.slain(f)
	pay(f)
	var gain: float = f.k.xp * (3 if f.elite else 1)
	xp += gain * (1 + 0.04 * n("diario") + 0.25 * n("bolsa")) * gear.luck
	if real():
		# No Pesadelo todos sao de elite: a conta recebe o dobro do normal, nao o dobro do triplo.
		var lv := Equipa.nivel()
		Conta.earn((f.k.xp if game.hard() else gain) * game.rules().get("xp", 1.0) * gear.luck)
		if Equipa.nivel() >= 60:
			Feats.win("seringa")
		if Equipa.nivel() > lv:
			unlocked(lv, Equipa.nivel())
	mend(3 * n("gota") + 10 * n("sifao"))
	if n("ampola"):
		rush_t = 3.0
	if n("sangue") and shield < max_shield():
		if shield <= 0:
			tell_("escudo")
			guard.wake()
		shield = minf(shield + max_shield() * 0.07 * n("sangue"), max_shield())
	if randf() < 0.1 * n("nucleo") and not f.boss:
		var at := f.mid()
		get_tree().create_timer(0.12, false).timeout.connect(func():
			Fx.boom(at, Fx.EMBER, 3.6)
			Sfx.at("boom", at, -8, 1.3)
			splash(at, 4.4, base_hit, 6, 0.0))
	grow()


func pay(f: Foe) -> void:
	## Cada um so recebe pelo que ajudou a derrubar. Dois no mesmo monstro: metade pra cada.
	var part := f.share(seat)
	if part <= 0:
		return
	gold += f.gold * part * (1 + 0.05 * n("ima") + 0.25 * n("bolsa")) * gear.luck
	Sfx.ui("coin", -17)


func grow() -> void:
	while xp >= need():
		xp -= need()
		level += 1
		power *= 1.11
		max_hp += 16 * life_k
		mend(max_hp * 0.3)
		swell()
		Sfx.ui("level", -4, 0)
		Fx.ring(global_position + Vector3.UP * 0.3, Fx.GOLD, 4.5, 0.9)
		Fx.sparks(global_position + Vector3.UP, Fx.GOLD, 40, 9, 0.1, 1.0)


func swell() -> void:
	if real() and first_hp > 0 and not (game and game.calm()):
		Feats.swell(int(max_hp - first_hp))


func need() -> float:
	return 50.0 * pow(1.28, level - 1)


func _process(d: float) -> void:
	Sfx.from = self if remote or ally else null
	show_all(d)
	Sfx.from = null


func show_all(d: float) -> void:
	if not ally:
		RenderingServer.global_shader_parameter_set("hero_pos" if slot == 0 else "hero_pos2", global_position)
	skit.tick(d)
	animate(d)
	if skit.on():
		hero.position = skit.lift
	if close_by():
		indoors.call_deferred()
	elif arm.collision_mask != 1:
		arm.collision_mask = 1
	if not spectate(d):
		camera(d, (get_global_transform_interpolated().origin + skit.lift * 0.85) if not hero.pose.doll else hero.pose.doll.p[2] - Vector3.UP * 0.9)
	hurt = maxf(hurt - d * 2.5, 0)
	hitmark = maxf(hitmark - d * 6, 0)
	critmark = maxf(critmark - d * 4, 0)
	shown = lerpf(shown, hp, 1 - exp(-5 * d))
	shield_seen = lerpf(shield_seen, shield, 1 - exp(-9 * d))
	sat_a += d * 1.7
	if ark:
		if sat.visible:
			var q := ark.put("sat", sat.global_position, d)
			sat.global_position = q.at
			sat.scale = Vector3.ONE * q.size
	elif skit.with("satelite"):
		skit.sat_(sat, d)
		return
	elif lent != "satelite":
		sat.rotation.x = lerp_angle(sat.rotation.x, 0, 1 - exp(-4 * d))
		sat.rotation.z = lerp_angle(sat.rotation.z, 0, 1 - exp(-4 * d))
		sat.scale = sat.scale.move_toward(Vector3.ONE, d * 1.5)
		sat.global_position = sat.global_position.lerp(get_global_transform_interpolated().origin + Vector3(cos(sat_a) * orbit, 0.55 + eye + sin(sat_a * 2) * 0.12, sin(sat_a) * orbit), 1 - exp(-9 * d))
	if lent == "satelite" and Antena.me:
		# Trabalhando: voa em volta do satelite grande.
		var o := Antena.me.global_position
		var a_ := sat_a * 0.35
		sat.global_position = sat.global_position.lerp(o + Vector3(cos(a_) * Antena.me.fly.x, Antena.me.fly.y + sin(sat_a * 0.8) * Antena.me.fly.y * 0.26, sin(a_) * Antena.me.fly.x), 1 - exp(-3 * d))
	sat.rotation.y += d * 3


func animate(d: float) -> void:
	d = clampf(d, 0.0005, 0.033)
	var aiming := aim_t > 0 and alive
	var flat := Vector3(velocity.x, 0, velocity.z)
	if alive:
		if aiming:
			facing = lerp_angle(facing, yaw + PI, 1 - exp(-32 * d))
		elif flat.length() > 0.6 and stroll <= 0:
			facing = lerp_angle(facing, atan2(flat.x, flat.z), 1 - exp(-10 * d))
	hero.rotation.y = facing
	hero.drift = velocity
	if not alive:
		fall_apart(d)
		return
	momentum(d, flat)
	star_show(d)
	var local := hero.basis.orthonormalized().inverse() * flat
	blend = blend.lerp((Vector2(-local.x, local.z) / RUN).limit_length(1), 1 - exp(-12 * d))
	var t := hero.tree
	var sp := flat.length()
	t.set("parameters/strafe/blend_position", blend)
	t.set("parameters/run/blend_position", clampf(sp / 6, 0, 1))
	t.set("parameters/pace/scale", clampf(sp / (6.2 if aiming else 8.6), 0.9, 1.75) if sp > 1 else 1.0)
	if stroll > 0:
		t.set("parameters/run/blend_position", 0.32 * smoothstep(0.0, 0.55, sp))
		t.set("parameters/pace/scale", clampf(sp / 1.45, 0.25, 1.0))
	hero.ease_to("mode", 1.0 if aiming else 0.0, 12, d)
	var air := not is_on_floor() or dash_t > 0
	if aboard or frozen and velocity.length() < 0.6:
		air = false      # parado numa capsula nao e queda
	hero.ease_to("air", 1.0 if air else 0.0, 14, d)
	hero.ease_to("fall", 1.0 if velocity.y < 0 else 0.0, 7, d)
	var p := hero.pose
	p.run = lerpf(p.run, smoothstep(1.2, RUN, sp) * (1.0 if not air else 0.35), 1 - exp(-9 * d))
	var acc := hero.basis.orthonormalized().inverse() * ((flat - last_v) / maxf(d, 0.001))
	last_v = flat
	var fwd := clampf(local.z / SPRINT, -1, 1) * (0.06 if aiming else 0.16)
	var goal := Vector2(clampf(-acc.x * 0.003 - local.x * 0.007, -0.28, 0.28), fwd + clampf(acc.z * 0.0015, -0.14, 0.14))
	if dash_t > 0:
		goal = Vector2(-local.x, local.z) / 33 * 0.75
		goal.x = -goal.x * -1
	p.lean = p.lean.lerp(goal, 1 - exp(-(16 if dash_t > 0 else 8) * d))
	dip_v += (-p.dip * 190 - dip_v * 17) * d
	p.dip = clampf(p.dip + dip_v * d, -0.1, 0.42)
	p.recoil = lerpf(p.recoil, 0, 1 - exp(-16 * d))
	p.flinch = lerpf(p.flinch, 0, 1 - exp(-8 * d))
	p.kick = lerpf(p.kick, 0, 1 - exp(-5.5 * d))
	p.aim = lerpf(p.aim, 1.0 if aiming and dash_t <= 0 else 0.0, 1 - exp(-18 * d))
	var look := -Basis.from_euler(Vector3(pitch, yaw, 0)).z
	if aim_t > 0 and aim_at.distance_to(chest()) > 1.6:
		look = (aim_at - chest()).normalized()
	p.aim_dir = p.aim_dir.lerp(look, 1 - exp(-40 * d)).normalized() if p.aim_dir.dot(look) > -0.9 and fire_t < 0 else look
	foley.tick(d)
	p.gest = foley.gest
	p.gest_t = foley.gest_t
	p.gest_k = lerpf(p.gest_k, foley.weight(), 1 - exp(-14 * d))
	hero.flash(hurt * 0.6)
	if stroll > 0 and is_on_floor() and sp > 0.2:
		foot += sp * d
		if foot > 0.72:
			foot = 0
			foley.step(Vector3.INF, sp)
			World.me.splash(global_position + Basis(Vector3.UP, facing) * Vector3(0, 0, 0.25), 0.35)
	if is_on_floor() and sp > 2 and dash_t <= 0 and alive:
		foot += sp * d
		if foot > 3.1:
			foot = 0
			foley.step(Vector3.INF, sp)
			if World.me.biome.soil != "neve":
				Vfx.puff(global_position + Vector3.UP * 0.08, Vector3(randf_range(-1, 1), 0.6, randf_range(-1, 1)), 0.05, 0.22, 0.4, Vfx.MAT[World.me.biome.soil].dust)


func momentum(d: float, flat: Vector3) -> void:
	## Peso da corrida: o tronco vira antes do corpo na mudanca de rumo, e parar de correr tem freada.
	var p := hero.pose
	var sp := flat.length()
	var want := 0.0
	if sp > 1.2 and aim_t <= 0 and dash_t <= 0 and stroll <= 0:
		want = clampf(angle_difference(facing, atan2(flat.x, flat.z)) * 1.25, -1.15, 1.15)
	swivel_v += ((want - p.swivel) * 210.0 - swivel_v * 19.0) * d
	p.swivel = clampf(p.swivel + swivel_v * d, -1.2, 1.2)
	var floor_ := is_on_floor() and dash_t <= 0 and star_t < 0 and not frozen and not aboard and stroll <= 0 and skit.walk == Vector3.ZERO
	if self is Paz and (self as Paz).flying:
		floor_ = false
	# Vinha correndo e largou: freia. So vale perto do chao e uma vez por parada.
	if floor_ and sp < 1.0 and top_v > 6.0 and brake_t > 0.5:
		brake_t = 0.0
		p.brake_s = 1.0 if p.stride >= 0 else -1.0
		foley.skid(top_v)
	top_v = maxf(sp, top_v - d * 42.0) if floor_ else 0.0
	brake_t += d
	if sp > 2.0 or not floor_:
		brake_t = maxf(brake_t, 0.45)
	var k := smoothstep(0.0, 0.07, brake_t) * (1 - smoothstep(0.20, 0.62, brake_t)) if brake_t < 0.7 else 0.0
	p.brake = lerpf(p.brake, k, 1 - exp(-30 * d))


func close_by() -> bool:
	## Estacao ou base militar por dentro: a camera encosta na forma exata das paredes.
	return World.me is Estacao or World.me.fort != null and World.me.fort.inside(global_position)


func indoors() -> void:
	## Dentro da estacao a camera nunca sai da nave: encosta na forma exata das paredes, portas e moveis.
	if World.me is Estacao:
		cam.fov = minf(cam.fov, 70.0)
	arm.collision_mask = 1 | Estacao.EYE | Estacao.NEST
	# O braco sai do ombro; perto de uma parede ele encolhe para nao nascer do outro lado dela.
	var side := pivot.global_basis.x
	var from := pivot.global_position
	var ball := PhysicsShapeQueryParameters3D.new()
	ball.shape = arm.shape
	ball.collision_mask = arm.collision_mask
	ball.exclude = [get_rid()]
	ball.transform = Transform3D(Basis(), from)
	ball.motion = side * over
	var hit := get_world_3d().direct_space_state.cast_motion(ball)
	var room := maxf(over * hit[0] - 0.02, 0.0)
	arm.position.x = room if room < arm.position.x else lerpf(arm.position.x, room, 0.08)
	# Quina fina que a bola nao pegou: o que esta entre a cabeca e a camera manda.
	var ray := PhysicsRayQueryParameters3D.create(from, cam.global_position, arm.collision_mask, [get_rid()])
	var wall := get_world_3d().direct_space_state.intersect_ray(ray)
	if wall:
		arm.position.x = 0.0
		arm.spring_length = maxf(from.distance_to(wall.position) - 0.35, 0.2)
	# Encosta na hora e volta devagar.
	arm.spring_length = minf(arm.spring_length, arm.get_hit_length() + 0.25)


func fall_apart(d: float) -> void:
	## Morte: o corpo fica mole e perde pecas da armadura.
	if not hero.pose.doll:
		thud = -1.0
		star_off()
		hero.pose.brace = 0
		hero.big.visible = false
		hero.tree.active = false
		for j in hero.jets:
			j.emitting = false
		hero.flash(0)
		Doll.new().fall(hero.pose, hero.skel, velocity, blow + Vector3.UP * 2.5)
		hero.shed(velocity, get_parent())
		for m in hero.skins:
			if is_instance_valid(m):
				m.extra_cull_margin = 12
		Sfx.at("mech" if self is Paz else "mil_pulo", global_position, 2, 0.7)
		Fx.sparks(chest(), Color(1, 0.7, 0.3), 30, 8, 0.06, 0.8)
	var k := hero.pose.doll
	k.step(d)
	if k.knock > 0.045 and k.age - thud > 0.35:
		thud = k.age
		Sfx.at("land", k.p[0], -4, 0.8)
		Vfx.burst(World.me.biome.soil, World.me.on(k.p[2].x, k.p[2].z), 0.3, 2, 3)
	k.knock = 0
	# Faiscas no braco partido.
	if k.age < 5 and randf() < d * 5:
		Fx.sparks(k.p[9], Color(1, 0.8, 0.45), 6, 4, 0.035, 0.35)


var watched: Player            # quem a camera segue enquanto esta caido
var fallen_t := 0.0


func mates_up() -> Array:
	## Quem ainda esta de pe; os jogadores vem antes do Protetor que ajuda.
	if not game:
		return []
	return (game.squad + Player.allies).filter(func(p: Variant) -> bool: return is_instance_valid(p) and p != self and p.alive and p.visible)


func spectate(d: float) -> bool:
	## Caido, com parceiro vivo: a camera larga o corpo e acompanha quem ainda luta.
	if remote or ally or demo_cam():
		return false
	fallen_t = fallen_t + d if not alive else 0.0
	var l := mates_up() if fallen_t > 2.2 else []
	if l.is_empty() or game.phase in ["dead", "fim", "win"]:
		if watched:
			follow(null)
			pivot.global_position = global_position + Vector3.UP * eye
			cam.reset_physics_interpolation()
		return false
	if watched not in l:
		follow(l[0])
	elif flip_watch():
		follow(l[(l.find(watched) + 1) % l.size()])
	pad_look(Cfg.stick(slot, "look_left", "look_right", "look_up", "look_down") if Cfg.duo else Input.get_vector("look_left", "look_right", "look_up", "look_down"), d)
	var at := watched.get_global_transform_interpolated().origin + Vector3.UP * watched.eye
	pivot.global_position = at if at.distance_to(pivot.global_position) > 12 else pivot.global_position.lerp(at, 1 - exp(-16 * d))
	pivot.rotation = Vector3(pitch, yaw, 0)
	cam.rotation = Vector3.ZERO
	cam.fov = lerpf(cam.fov, Cfg.v.fov, 1 - exp(-6 * d))
	arm.spring_length = lerpf(arm.spring_length, watched.zooms[0] + 0.8, 1 - exp(-4 * d))
	return true


func demo_cam() -> bool:
	return not game or not cam or not cam.is_inside_tree() or frozen or aboard != null


func follow(p: Player) -> void:
	if is_instance_valid(watched):
		arm.remove_excluded_object(watched.get_rid())
	watched = p
	if p:
		arm.add_excluded_object(p.get_rid())
		yaw = p.yaw
		pitch = -0.18
		Sfx.ui("ui_move", -10)


func flip_watch() -> bool:
	## Trocar de parceiro: pular ou atirar.
	var now := held("jump") or held("fire")
	var hit: bool = now and not before.get("troca", true)
	before["troca"] = now
	return hit


func camera(d: float, at: Vector3) -> void:
	kick = lerpf(kick, 0, 1 - exp(-10 * d))
	var goal := at + Vector3.UP * eye
	pivot.global_position = Vector3(goal.x, lerpf(pivot.global_position.y, goal.y, 1 - exp(-17 * d)), goal.z)
	pivot.rotation = Vector3(pitch + kick, yaw, 0)
	var t := Time.get_ticks_msec() * 0.001
	var s: float = Fx.shake * Fx.shake * Cfg.v.shake
	cam.rotation = Vector3(sin(t * 47) * 0.03, sin(t * 39 + 2) * 0.03, sin(t * 53 + 4) * 0.035) * s
	cam.rotation.z -= hero.pose.lean.x * 0.04
	var fov: float = Cfg.v.fov + (6.0 if sprinting and velocity.length() > 9 else 0.0) + (13.0 if dash_t > 0 else 0.0)
	cam.fov = lerpf(cam.fov, fov, 1 - exp(-9 * d))
	arm.spring_length = lerpf(arm.spring_length, zooms[2] if star_t >= 0 else (zooms[1] if aim_t > 0 else zooms[0]), 1 - exp(-5 * d))


func unlocked(a: int, b: int) -> void:
	## A conta subiu de nivel no meio da partida.
	hud.say("Conta nível %d: +%d %s na estação" % [b, b - a, "ponto molecular" if b - a == 1 else "pontos moleculares"])
	var l := Equipa.novos(a, b).filter(func(q: Array) -> bool: return Elenco.open(q[0]))
	if l:
		Sfx.ui("item", -2)
		hud.title("Equipamento liberado", ", ".join(l.map(func(q: Array) -> String: return "%s (%s)" % [q[1][3], Elenco.NAMES[q[0]]])))
