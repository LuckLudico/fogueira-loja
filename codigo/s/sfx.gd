extends Node
## Som: vozes 2D e 3D reaproveitadas e troca suave de musica.

const SETS := {step = 4, chirp = 3, croak = 2}
const VOICES := ["grilo0", "grilo1", "folhas", "uivo", "uivo1", "estalo", "sincelo", "areal", "areal1", "sino", "sopro", "borbulha", "crepita", "mare0", "mare1", "gaivota1", "vela"]
var bank := {}
var flat: Array[AudioStreamPlayer] = []
var space: Array[AudioStreamPlayer3D] = []
var distant: Array[AudioStreamPlayer3D] = []
var fi := 0
var si := 0
var songs: Array[AudioStreamPlayer] = []
var now := 0
var song := ""
var wind := AudioStreamPlayer.new()
var last := {}
var loops := {}        # ambientes continuos
var beds := {}         # id -> canal tocando
var want := {}         # id -> volume pedido neste quadro
var echo := AudioEffectReverb.new()
var echo_at := 0
var said := {}         # quantas vezes cada som tocou (testes)


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for id in []:
		bank[id] = [load("res://assets/sfx/%s.wav" % id)]
	for id in SETS:
		bank[id] = []
		for i in SETS[id]:
			bank[id].append(load("res://assets/sfx/%s%d.wav" % [id, i]))
	for id in VOICES:
		bank[id] = [load("res://assets/sfx/%s.ogg" % id)]
	# Sons novos entram por cima dos antigos com o mesmo nome.
	var list: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/som/lista.json"))
	for id: String in list:
		bank[id] = []
		for f in list[id].f:
			bank[id].append(load("res://assets/som/" + f))
		if list[id].l:
			var m: AudioStreamOggVorbis = bank[id][0].duplicate()
			m.loop = true
			loops[id] = m
	bank["beam"] = [loops["beam"]]
	for id in ["menu", "explore", "wind", "b_colosso", "b_soberana", "b_verme", "b_yeti", "b_tubarao", "b_urso", "b_draco", "b_draco2", "b_rei", "b_apex", "adeus", "reino", "b_carrasco", "b_alvorn", "b_alvorn2", "b_alvorn3"]:
		var m: AudioStreamOggVorbis = load("res://assets/music/%s.ogg" % id)
		m.loop = true
		bank["m_" + id] = m
	for i in 24:
		var p := AudioStreamPlayer.new()
		p.bus = "Efeitos"
		add_child(p)
		flat.append(p)
	for i in 28:
		var p := AudioStreamPlayer3D.new()
		p.bus = "Efeitos"
		p.unit_size = 14
		p.max_distance = 120
		p.attenuation_filter_cutoff_hz = 9000
		add_child(p)
		space.append(p)
	for i in 6:
		var p := AudioStreamPlayer3D.new()
		p.bus = "Efeitos"
		p.unit_size = 26
		p.max_distance = 220
		p.attenuation_filter_cutoff_hz = 7000
		add_child(p)
		distant.append(p)
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = "Musica"
		p.volume_db = -60
		add_child(p)
		songs.append(p)
	wind.bus = "Efeitos"
	wind.stream = bank["m_wind"]
	wind.volume_db = -16
	add_child(wind)
	wind.play()
	# Eco de caverna no canal dos efeitos, desligado ao ar livre.
	if AudioServer.get_bus_effect_count(0) == 0:
		# Muita coisa junta nunca estoura a caixa de som.
		var lim := AudioEffectHardLimiter.new()
		lim.ceiling_db = -0.8
		AudioServer.add_bus_effect(0, lim)
	echo.room_size = 0.72
	echo.damping = 0.45
	echo.wet = 0.0
	var b := AudioServer.get_bus_index("Efeitos")
	if b >= 0:
		AudioServer.add_bus_effect(b, echo)
		echo_at = AudioServer.get_bus_effect_count(b) - 1
		AudioServer.set_bus_effect_enabled(b, echo_at, false)


func cave(k: float) -> void:
	## 0 ao ar livre, 1 no fundo da caverna.
	echo.wet = 0.26 * k
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("Efeitos"), echo_at, k > 0.02)


func bed(id: String, db: float) -> void:
	## Som continuo: quem quer ouvir pede a cada quadro; sem pedido, ele some devagar.
	want[id] = maxf(db, want.get(id, -80.0))


func _process(d: float) -> void:
	for id: String in want:
		if id not in beds and want[id] > -50:
			var p := AudioStreamPlayer.new()
			p.bus = "Efeitos"
			p.stream = loops[id]
			p.volume_db = -50
			add_child(p)
			p.play(randf() * loops[id].get_length())
			beds[id] = p
	for id: String in beds.keys():
		var p: AudioStreamPlayer = beds[id]
		var goal: float = want.get(id, -62.0)
		p.volume_db = move_toward(p.volume_db, goal, d * (55 if goal > p.volume_db else 26))
		if p.volume_db < -58:
			p.queue_free()
			beds.erase(id)
	wind.volume_db = move_toward(wind.volume_db, -60.0 if want else -16.0, d * 30)
	want.clear()


func pick(id: String) -> AudioStream:
	## Sorteia sem repetir a mesma gravacao duas vezes seguidas.
	said[id] = said.get(id, 0) + 1
	var l: Array = bank[id]
	if l.size() < 2:
		return l[0]
	var i := randi() % l.size()
	if i == last.get("#" + id, -1):
		i = (i + 1) % l.size()
	last["#" + id] = i
	return l[i]


func busy(id: String) -> bool:
	# Evita dezenas do mesmo som no mesmo instante.
	var t := Time.get_ticks_msec()
	if t - last.get(id, -999) < 28:
		return true
	last[id] = t
	return false


var from: Node3D        # som de um parceiro da rede: sai de onde ele esta


func ui(id: String, db := 0.0, vary := 0.05) -> void:
	if from:
		at(id, from.global_position, db + 5, randf_range(1 - vary, 1 + vary))
		return
	if busy(id):
		return
	fi = (fi + 1) % flat.size()
	var p := flat[fi]
	p.stream = pick(id)
	p.volume_db = db
	p.pitch_scale = randf_range(1 - vary, 1 + vary)
	p.play()


func far(id: String, pos: Vector3, db := 0.0, pitch := 1.0) -> void:
	## Vozes do lugar: canais proprios, para o combate nao cortar um canto no meio.
	for p in distant:
		if not p.playing:
			p.stream = pick(id)
			p.volume_db = db
			p.pitch_scale = pitch
			p.global_position = pos
			p.play()
			return


func at(id: String, pos: Vector3, db := 0.0, pitch := 1.0) -> void:
	if busy(id):
		return
	si = (si + 1) % space.size()
	var p := space[si]
	p.stream = pick(id)
	p.volume_db = db
	p.pitch_scale = pitch * randf_range(0.93, 1.07)
	p.global_position = pos
	p.play()


func _notification(what: int) -> void:
	## Jogador em outra janela: o jogo inteiro fica mudo ate ele voltar.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		AudioServer.set_bus_mute(0, true)
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		AudioServer.set_bus_mute(0, false)


func music(id: String) -> void:
	if id == "explore" and is_instance_valid(World.me) and World.me is Reino:
		id = "reino"                 # o Reino tem tema proprio
	if song == id:
		return
	song = id
	# Ouvir a musica da luta e ter visto o chefe: libera o disco. No Explorador nao conta, como nas conquistas.
	if (id.begins_with("b_") or id == "reino") and Player.squad and is_instance_valid(Player.squad[0]) and Player.squad[0].game and not Player.squad[0].game.calm():
		Conta.meet(id.trim_prefix("b_"))
	var old := songs[now]
	now = 1 - now
	var p := songs[now]
	var t := create_tween().set_parallel()
	t.tween_property(old, "volume_db", -60.0, 2.5)
	if id:
		p.stream = bank["m_" + id]
		p.volume_db = -30
		p.play()
		t.tween_property(p, "volume_db", loud(id), 0.7 if id.begins_with("b_") else 1.6)


func loud(id: String) -> float:
	## Chefes tocam bem acima da exploracao; o limitador do canal geral segura os picos.
	if id == "adeus":
		return 2.0
	if id == "reino":
		return 0.0
	return 6.0 if id.begins_with("b_") else -6.0
