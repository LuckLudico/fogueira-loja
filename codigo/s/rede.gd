extends Node
## Multijogador em rede local. Quem cria a sala comanda monstros, fases e clima.
## Cada PC roda a propria copia do mundo, cuida do proprio boneco, dos proprios itens e da propria conta.

signal changed                 # a sala mudou
signal failed(why: String)     # nao deu para entrar, ou a sala fechou
signal step_                   # mapa novo, ou todo mundo chegou

const V := "ATLAS" + Menu.VERSION   # so entra quem esta na mesma versao; muda sozinho com a do menu
const LETTERS := "ABCDEFGHJKMNPQRSTUVWXYZ23456789"   # sem O, 0, I, 1 e L, que se confundem
const ASK := 47811             # portas de procura (UDP)
const GAME := 47821            # portas da partida (UDP)
const MOST := 4

var on := false                # dentro de uma sala
var host := false
var playing := false           # partida em andamento
var code := ""
var folk := {}                 # id na rede -> {nick, who, seat, p}
var note := ""                 # o que esta acontecendo, para o menu
var main: Node
var udp: PacketPeerUDP
var seek := ""                 # codigo procurado
var seek_t := 0.0
var ask_t := 0.0
var nick := ""


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	multiplayer.peer_disconnected.connect(gone)
	multiplayer.connected_to_server.connect(func(): hello.rpc_id(1, V, code, nick, Cfg.v.who))
	multiplayer.connection_failed.connect(func(): fail("Achei a sala, mas não consegui conectar"))
	multiplayer.server_disconnected.connect(func(): fail("A sala fechou"))


func client() -> bool:
	return playing and not host


func lead() -> bool:
	return playing and host


func me() -> int:
	return multiplayer.get_unique_id()


func crowd(n: int) -> float:
	## Vida dos chefes: uma vez a normal por jogador.
	return float(maxi(n, 1))


static func tidy(s: String, most: int) -> String:
	var out := ""
	for c in s.strip_edges():
		if c.unicode_at(0) >= 32 and c.unicode_at(0) != 127 and out.length() < most:
			out += c
	return out


# ------------------------------------------------------------------ Sala
func open_room(name_: String, with := "") -> bool:
	## "with" e o codigo que a Fogueira ja mandou no convite.
	close()
	var e := ENetMultiplayerPeer.new()
	var port := 0
	for i in 8:
		if e.create_server(GAME + i, MOST - 1) == OK:
			port = GAME + i
			break
	if not port:
		note = "Não consegui abrir a sala neste PC"
		changed.emit()
		return false
	udp = PacketPeerUDP.new()
	var open_ := false
	for i in 4:
		if udp.bind(ASK + i) == OK:
			open_ = true
			break
	if not open_:
		e.close()
		udp = null
		note = "Não consegui abrir a sala neste PC"
		changed.emit()
		return false
	udp.set_broadcast_enabled(true)
	udp.set_meta("port", port)
	multiplayer.multiplayer_peer = e
	code = with if good_code(with) else ""
	var r := RandomNumberGenerator.new()
	r.randomize()
	for i in 5 - code.length():
		code += LETTERS[r.randi() % LETTERS.length()]
	on = true
	host = true
	nick = tidy(name_, 14)
	folk = {1: {nick = nick, who = Cfg.v.who, seat = 0}}
	note = ""
	changed.emit()
	return true


static func good_code(c: String) -> bool:
	return c.length() == 5 and Array(c.split("")).all(func(q: String) -> bool: return q in LETTERS)


var straight := ""             # endereco que veio no convite: pergunta direto a ele tambem
var host_name := ""


func find_room(c: String, name_: String, ip := "", of := "") -> void:
	close()
	straight = ip if ip.is_valid_ip_address() else ""
	host_name = tidy(of, 24)
	code = tidy(c, 5).to_upper()
	nick = tidy(name_, 14)
	if code.length() != 5:
		note = "O código tem 5 letras e números"
		changed.emit()
		return
	seek = code
	seek_t = 9.0 if host_name == "" else 150.0
	ask_t = 0
	udp = PacketPeerUDP.new()
	udp.bind(0)
	udp.set_broadcast_enabled(true)
	note = "Procurando a sala %s…" % code if host_name == "" else "Esperando a sala de %s abrir…" % host_name
	changed.emit()


func close() -> void:
	if udp:
		udp.close()
	udp = null
	seek = ""
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	on = false
	host = false
	playing = false
	folk = {}
	ids = {}
	code = ""
	note = ""
	step_.emit()


func fail(why: String) -> void:
	var was := playing
	close()
	note = why
	changed.emit()
	failed.emit(why)
	if was and main:
		main.lost(why)


func _process(d: float) -> void:
	if not udp:
		return
	if host:
		while udp.get_available_packet_count() > 0:
			var s := udp.get_packet().get_string_from_utf8()
			if s == "%s?%s" % [V, code] and not playing and folk.size() < MOST:
				udp.set_dest_address(udp.get_packet_ip(), udp.get_packet_port())
				udp.put_packet(("%s!%s!%d" % [V, code, udp.get_meta("port")]).to_utf8_buffer())
			elif s.begins_with("ATLAS") and s.get_slice("?", 1) == code and s.get_slice("?", 0) != V:
				# Codigo certo, jogo de outra versao: conta qual e a daqui, em vez de sumir.
				udp.set_dest_address(udp.get_packet_ip(), udp.get_packet_port())
				udp.put_packet(("OUTRA!%s!%s" % [code, Menu.VERSION]).to_utf8_buffer())
		return
	if seek == "":
		return
	while udp.get_available_packet_count() > 0:
		var q := udp.get_packet().get_string_from_utf8().split("!")
		if q.size() == 3 and q[0] == "OUTRA" and q[1] == seek and q[2].is_valid_int() and q[2] != Menu.VERSION:
			fail(unlike(q[2]))
			return
		if q.size() == 3 and q[0] == V and q[1] == seek and q[2].is_valid_int():
			var port := int(q[2])
			if port < GAME or port >= GAME + 8:
				continue
			var e := ENetMultiplayerPeer.new()
			var ip := udp.get_packet_ip()
			udp.close()
			udp = null
			seek = ""
			if e.create_client(ip, port) != OK:
				fail("Achei a sala, mas não consegui conectar")
				return
			multiplayer.multiplayer_peer = e
			note = "Entrando…"
			changed.emit()
			return
	seek_t -= d
	ask_t -= d
	if seek_t <= 0:
		fail("Não achei a sala %s nesta rede.\nTodos precisam estar na versão %s" % [seek, Menu.VERSION])
		return
	if ask_t <= 0:
		ask_t = 0.6
		var to := {"255.255.255.255": 1, "127.0.0.1": 1}
		if straight:
			to[straight] = 1
		for ip in IP.get_local_addresses():
			var p := ip.split(".")
			if p.size() == 4 and p[0] != "127":
				to["%s.%s.%s.255" % [p[0], p[1], p[2]]] = 1
		for ip: String in to:
			for i in 4:
				udp.set_dest_address(ip, ASK + i)
				udp.put_packet(("%s?%s" % [V, seek]).to_utf8_buffer())


static func unlike(room: String, mine := Menu.VERSION) -> String:
	return "A sala está na versão %d e você na %d.\nAtualizem o jogo pela Fogueira" % [int(room), int(mine)]


@rpc("any_peer", "reliable")
func hello(v: String, c: String, n: String, who: String) -> void:
	if not host:
		return
	var id := multiplayer.get_remote_sender_id()
	if v != V or c != code or playing or folk.size() >= MOST or id in folk:
		refuse.rpc_id(id, unlike(Menu.VERSION, v.trim_prefix("ATLAS")) if v != V else "A partida já começou" if playing else ("A sala está cheia" if folk.size() >= MOST else "Não consegui entrar nesta sala"))
		get_tree().create_timer(0.5).timeout.connect(func():
			if on and host and id in multiplayer.get_peers():
				multiplayer.multiplayer_peer.disconnect_peer(id))
		return
	var seat := 0
	while folk.values().any(func(q): return q.seat == seat):
		seat += 1
	folk[id] = {nick = tidy(n, 14), who = who if who in Elenco.NAMES else "2b", seat = seat}
	calm_link(id)
	share()


func calm_link(id: int) -> void:
	## Carregar um mapa pode travar um instante; a conexao espera.
	var p: ENetPacketPeer = (multiplayer.multiplayer_peer as ENetMultiplayerPeer).get_peer(id)
	if p:
		p.set_timeout(0, 25000, 45000)


@rpc("authority", "reliable")
func refuse(why: String) -> void:
	fail.call_deferred(why)


func share() -> void:
	var a := {}
	for id in folk:
		a[id] = [folk[id].nick, folk[id].who, folk[id].seat]
	roster.rpc(a)
	changed.emit()


@rpc("authority", "reliable")
func roster(a: Dictionary) -> void:
	if not on:
		calm_link(1)
	on = true
	note = ""
	folk = {}
	for id in a:
		folk[id] = {nick = a[id][0], who = a[id][1] if a[id][1] in Elenco.NAMES else "2b", seat = a[id][2]}
	changed.emit()


func pick(who: String) -> void:
	## Troca de personagem na sala.
	if host:
		folk[1].who = who
		share()
	elif on:
		picked.rpc_id(1, who)


@rpc("any_peer", "reliable")
func picked(who: String) -> void:
	var id := multiplayer.get_remote_sender_id()
	if host and id in folk and not playing:
		folk[id].who = who if who in Elenco.NAMES else "2b"
		share()


func gone(id: int) -> void:
	if id not in folk:
		return
	var q: Dictionary = folk[id]
	folk.erase(id)
	if host:
		share()
	if playing and main and main.game:
		main.game.parted(q.get("p"), q.nick)
	changed.emit()
	step_.emit()


func start(diff: int, planet: int) -> void:
	if host:
		begin.rpc(diff, planet, Feats.have.keys())


## Itens que o dono da sala ja liberou: valem para os baus de todos.
var loot := []


@rpc("authority", "call_local", "reliable")
func begin(diff: int, planet: int, open_: Array) -> void:
	loot = open_
	playing = true
	trip = 0
	maps = {}
	here = {}
	all_in = 0
	ids = {}
	main.diff = diff
	main.planet = planet
	main.play_now()


# ------------------------------------------------------------------ Viagem
var trip := 0                  # quantos mapas ja foram
var maps := {}
var here := {}                 # viagem -> quem ja carregou
var all_in := 0


func deal(q: Dictionary) -> void:
	## Quem comanda escolhe o mapa e avisa.
	trip += 1
	if lead():
		set_map.rpc(trip, q)


func map() -> Dictionary:
	trip += 1
	while playing and trip not in maps:
		await step_
	return maps.get(trip, {n = 0, seed = 1, wall = false, rare = false, hour = 0.2, king = ""})


@rpc("authority", "reliable")
func set_map(n: int, q: Dictionary) -> void:
	maps[n] = q
	step_.emit()


func gather() -> void:
	## Espera todo mundo terminar de carregar.
	if not playing:
		return
	ids = {}
	var n := trip
	if host:
		here.get_or_add(n, {})[1] = true
		while playing and folk.keys().any(func(id): return id not in here[n]):
			await step_
		if playing:
			ready_all.rpc(n)
	else:
		loaded.rpc_id(1, n)
		while playing and all_in < n:
			await step_


@rpc("any_peer", "reliable")
func loaded(n: int) -> void:
	if host:
		here.get_or_add(n, {})[multiplayer.get_remote_sender_id()] = true
		step_.emit()


@rpc("authority", "reliable")
func ready_all(n: int) -> void:
	all_in = n
	step_.emit()


# ------------------------------------------------------------------ Acontecimentos do mundo
func ask(what: String) -> void:
	## Um convidado apertou E em algo que e de todos.
	asked.rpc_id(1, what)


@rpc("any_peer", "reliable")
func asked(what: String) -> void:
	if not lead() or not main.game or what not in ["temple", "monolito", "saida", "pedra", "desafio", "ganancia", "cratera", "antena", "cargueiro", "sino", "carruagem", "jura_leva", "jura_poupa", "mimico"]:
		return
	var q: Dictionary = folk.get(multiplayer.get_remote_sender_id(), {})
	if what == "mimico":
		for o: Interact in get_tree().get_nodes_in_group("use"):
			if o is Disfarce and o.open_now() and is_instance_valid(q.get("p")) and q.p.global_position.distance_to(o.spot()) < o.reach + 4:
				(o as Disfarce).morde(q.p)
				return
		return
	for o: Interact in get_tree().get_nodes_in_group("use"):
		if o.type == what and o.open_now() and is_instance_valid(q.get("p")) and q.p.global_position.distance_to(o.spot()) < o.reach + 8:
			o.use(q.p if o is Escolha else main.game.player)
			return


func news(what: String, a := []) -> void:
	if lead():
		heard.rpc(what, a)


@rpc("authority", "reliable")
func heard(what: String, a: Array) -> void:
	if client() and main.game:
		main.game.echo(what, a)


var sky := {rain = 0.0, storm = "", charge = 0.0}
var beat := 0


@rpc("authority", "unreliable_ordered")
func pulse(time: float, hour: float, charge: float, rain: float, storm: String, still: bool) -> void:
	if not client() or not main.game:
		return
	main.game.time = time
	if absf(World.hour - hour) > 0.004:
		World.hour = hour
	Painel.still = still
	sky = {rain = rain, storm = storm, charge = charge}


# ------------------------------------------------------------------ Jogadores
var once_ := {}                # o que apertei desde o ultimo envio


func press(p: Player) -> void:
	## Manda os meus comandos. Toque unico vai garantido; o resto vai o tempo todo.
	for a in ["dash", "star", "jump"]:
		if p.cmd[a]:
			tap.rpc(a)


@rpc("any_peer", "reliable")
func tap(a: String) -> void:
	var p := who()
	if p and a in p.cmd:
		p.taps[a] = true


func who() -> Player:
	var q: Dictionary = folk.get(multiplayer.get_remote_sender_id(), {})
	return q.p if is_instance_valid(q.get("p")) else null


func tell(what: String, a: Variant = null) -> void:
	## Algo aconteceu com o meu boneco: item, queda, volta.
	if playing:
		did.rpc(what, a)


@rpc("any_peer", "reliable")
func did(what: String, a: Variant) -> void:
	var p := who()
	if p:
		p.mirror(what, a)


@rpc("any_peer", "unreliable_ordered")
func body(v: PackedFloat32Array) -> void:
	var p := who()
	if not p or v.size() != 14:
		return
	p.net_p = Vector3(v[0], v[1], v[2])
	p.net_v = Vector3(v[3], v[4], v[5])
	p.net_t = 0
	p.net_yaw = v[6]
	p.net_pitch = v[7]
	p.cmd.move = Vector2(v[8], v[9])
	var b := int(v[10])
	p.cmd.fire = b & 1 > 0
	p.cmd.lance = b & 2 > 0
	p.cmd.hop = b & 4 > 0
	p.cmd.up = b & 8 > 0
	if p.alive and v[11] > 0:
		p.hp = v[11]
	p.max_hp = maxf(v[12], 1)
	p.might = v[13]


# ------------------------------------------------------------------ Criaturas
const SKIP := ["hitters", "mech", "last_by", "ghost", "net_id", "net_p", "net_v", "net_t", "net_yaw", "net_off", "net_seen", "queued", "demo", "turn", "beat_", "idle_d", "lit", "shades", "alone", "flash", "seen", "hp", "dead", "boss", "raged", "bare", "big", "gore_t", "bleed", "burn", "bleed_t", "burn_t", "roxo", "roxo_t", "negro", "negro_t", "lag", "lag_k", "cold", "held_hurt", "kind", "title", "sub", "blood_t", "ground_y", "hunt_t"]
const EASY := [TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING, TYPE_VECTOR2, TYPE_VECTOR3]
const KEY := {verme = "head_p", larva = "tip", verme_neve = "tip"}
var ids := {}                  # numero -> criatura
var last_id := 0
var fields := {}               # roteiro -> nomes das variaveis simples


func names_of(f: Foe) -> Array:
	var s: Script = f.get_script()
	if s not in fields:
		var a := []
		for q in f.get_property_list():
			if q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and (q.type in EASY or q.name == "queue") and q.name not in SKIP and q.name not in a:
				a.append(q.name)
		fields[s] = a
	return fields[s]


func facts(f: Foe) -> Array:
	return names_of(f).map(func(n): return f.get(n))


func seat_of(p: Player) -> int:
	return p.seat if is_instance_valid(p) else 0


func by_seat(n: int) -> Player:
	if n == Paz.SEAT:
		return Paz.pal if is_instance_valid(Paz.pal) else main.game.player
	if n <= -10 and Antena.me and Antena.me.baits.size() > -10 - n:
		return Antena.me.baits[-10 - n]
	for p in Player.squad:
		if p.seat == n:
			return p
	return main.game.player


func born(f: Foe) -> void:
	## Nasceu uma criatura no PC que comanda.
	if not lead() or not is_instance_valid(f) or not f.is_inside_tree() or f.dead or f.net_id:
		return
	last_id += 1
	f.net_id = last_id
	ids[last_id] = f
	hatch.rpc(last_id, f.kind, f.boss, f.position, f.hp, seat_of(f.target), facts(f))


@rpc("authority", "reliable")
func hatch(id: int, kind: String, boss: bool, at: Vector3, hp: float, seat: int, v: Array) -> void:
	if not client() or not main.game or not main.game.world or id in ids and is_instance_valid(ids[id]):
		return
	if boss and kind not in Boss.INFO or not boss and kind not in Foe.KINDS:
		return
	var g: Game = main.game
	var f: Foe = Boss.born(kind) if boss else Foe.born(kind)
	f.ghost = true
	f.net_id = id
	var p := by_seat(seat)
	if boss:
		(f as Boss).rise(kind, 1.0, p, g.temple.global_position if g.temple else g.world.temple_at, 1.0)
	else:
		f.setup(kind, 1.0, p)
	var names := names_of(f)
	if names.size() != v.size():
		return
	for i in names.size():
		f.set(names[i], v[i])
	f.position = at
	f.net_p = at
	g.adopt(f)
	for i in names.size():
		f.set(names[i], v[i])
	f.hp = hp
	f.net_seen = Time.get_ticks_msec()
	ids[id] = f


func mark(f: Foe) -> void:
	## Mudou de ideia: manda o estado inteiro no fim do quadro.
	if f.net_id > 0 and not f.ghost and not f.queued and lead():
		f.queued = true
		flush.call_deferred(f)


func flush(f: Foe) -> void:
	if is_instance_valid(f) and lead():
		f.queued = false
		if not f.dead:
			mind.rpc(f.net_id, seat_of(f.target), facts(f))


@rpc("authority", "reliable")
func mind(id: int, seat: int, v: Array) -> void:
	var f: Foe = ids[id] if is_instance_valid(ids.get(id)) else null
	if not client() or not f or f.dead or f.caged():
		return
	var names := names_of(f)
	if names.size() != v.size():
		return
	var q := {}
	for i in names.size():
		q[names[i]] = v[i]
	if f.friend < 0:
		f.target = by_seat(seat)
	# Ja estava fazendo isto: nao repete o golpe.
	if f.state == q.state and f.clock < 0.35 and q.get("move_id", "") == f.get("move_id") and q.get("act") == f.get("act") and q.clock < 0.2:
		return
	f.follow(q)


@rpc("authority", "unreliable_ordered")
func herd(v: PackedFloat32Array) -> void:
	if not client():
		return
	var now := Time.get_ticks_msec()
	for i in range(0, v.size() - 9, 10):
		var f: Foe = ids[int(v[i])] if is_instance_valid(ids.get(int(v[i]))) else null
		if not f:
			if int(v[i]) not in ids and all_in == trip:
				ids[int(v[i])] = null
				remind.rpc_id(1, int(v[i]))
			continue
		f.net_seen = now
		f.net_p = Vector3(v[i + 1], v[i + 2], v[i + 3])
		f.net_v = Vector3(v[i + 4], v[i + 5], v[i + 6])
		f.net_t = 0
		f.net_yaw = v[i + 7]
		f.hp = v[i + 8]
		if int(v[i + 9]) != mood(f):
			f.net_off += 1
			if f.net_off > 9 and not f.caged():
				f.net_off = 0
				remind.rpc_id(1, f.net_id)
		else:
			f.net_off = 0


static func mood(f: Foe) -> int:
	return f.state.hash() % 30000


@rpc("any_peer", "reliable")
func remind(id: int) -> void:
	## Um convidado se perdeu nesta criatura.
	var f: Foe = ids[id] if is_instance_valid(ids.get(id)) else null
	if not lead() or not f or f.dead:
		return
	var to := multiplayer.get_remote_sender_id()
	hatch.rpc_id(to, id, f.kind, f.boss, f.position, f.hp, seat_of(f.target), facts(f))
	mind.rpc_id(to, id, seat_of(f.target), facts(f))


func slain(f: Foe) -> void:
	if f.net_id > 0 and lead():
		if f.hitters == 0:
			for p in Player.squad:
				if f.share(p.seat) > 0:
					f.hit_by(p.seat)
					break
		fell.rpc(f.net_id, f.hitters)


@rpc("authority", "reliable")
func fell(id: int, hitters: int) -> void:
	var f: Foe = ids[id] if is_instance_valid(ids.get(id)) else null
	if client() and f and not f.dead:
		f.hp = 0
		f.hitters = hitters
		f.dead = true
		f.die()


func harm(f: Foe, amount: float, at: Vector3, style: int) -> void:
	wound.rpc_id(1, f.net_id, amount, at, style)


@rpc("any_peer", "reliable")
func wound(id: int, amount: float, at: Vector3, style: int) -> void:
	var f: Foe = ids[id] if is_instance_valid(ids.get(id)) else null
	if not lead() or not f or f.dead or not is_finite(amount) or amount <= 0 or multiplayer.get_remote_sender_id() not in folk:
		return
	f.hit_by(folk[multiplayer.get_remote_sender_id()].seat)
	Fx.quiet = true
	f.wounded(amount, at, style)
	Fx.quiet = false


var deaf := false


func chill(f: Foe, t: float) -> void:
	if not deaf and f.net_id > 0 and playing:
		if host:
			chilled.rpc(f.net_id, t)
		else:
			chilled.rpc_id(1, f.net_id, t)


@rpc("any_peer", "reliable")
func chilled(id: int, t: float) -> void:
	var f: Foe = ids[id] if is_instance_valid(ids.get(id)) else null
	if f and not f.dead and (host or multiplayer.get_remote_sender_id() == 1) and f.cold < t - 0.1:
		deaf = not host
		f.freeze(clampf(t, 0, 8))
		deaf = false


# ------------------------------------------------------------------ Ritmo
func _physics_process(d: float) -> void:
	if not playing or not main or not main.game or not main.game.world:
		return
	var g: Game = main.game
	beat += 1
	var p: Player = g.player
	if beat % 2 == 0 and is_instance_valid(p) and p.is_inside_tree() and all_in == trip or beat % 2 == 0 and host and is_instance_valid(p) and p.is_inside_tree():
		var b := int(p.cmd.fire) | int(p.cmd.lance) << 1 | int(p.cmd.hop) << 2 | int(p.cmd.get("up", false)) << 3
		var x := p.global_position
		body.rpc(PackedFloat32Array([x.x, x.y, x.z, p.velocity.x, p.velocity.y, p.velocity.z, p.yaw, p.pitch, p.cmd.move.x, p.cmd.move.y, b, p.hp, p.max_hp, p.power]))
	if host:
		if beat % 4 == 0:
			var v := PackedFloat32Array()
			for id in ids.keys():
				var f = ids[id]
				if not is_instance_valid(f):
					ids.erase(id)
					continue
				if f.dead:
					continue
				var x: Vector3 = f.get(KEY.get(f.kind, "global_position"))
				v.append_array([id, x.x, x.y, x.z, f.velocity.x, f.velocity.y, f.velocity.z, f.yaw, f.hp, mood(f)])
				if v.size() >= 300:
					herd.rpc(v)
					v = PackedFloat32Array()
			if v.size():
				herd.rpc(v)
		if beat % 15 == 0:
			var c := Clima.me
			var s := Tormenta.me
			pulse.rpc(g.time, World.hour, g.temple.charge if is_instance_valid(g.temple) else 0.0, c.goal if is_instance_valid(c) else 0.0, s.kind if is_instance_valid(s) and s.on_ else "", Painel.still)
		return
	var now := Time.get_ticks_msec()
	for id in ids.keys():
		var f = ids[id]
		if not is_instance_valid(f):
			continue
		if f.dead or f.caged():
			continue
		if now - f.net_seen > 4000:
			f.dead = true
			f.queue_free()
			continue
		f.net_t += d
		if f.cold > 0:
			continue
		var key: String = KEY.get(f.kind, "global_position")
		var x: Vector3 = f.get(key)
		var err: Vector3 = f.net_p + f.net_v * minf(f.net_t, 0.2) - x
		if err.length() > 9:
			f.set(key, x + err)
			f.reset_physics_interpolation()
		else:
			f.set(key, x + err * (1 - exp(-9 * d)))
		f.yaw = lerp_angle(f.yaw, f.net_yaw, 1 - exp(-9 * d))
