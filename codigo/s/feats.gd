extends CanvasLayer
## Conquistas: certas acoes liberam itens para as proximas partidas.

const FILE := "user://conquistas.cfg"
const LIST := {
	fenix = {n = "Primeira queda", d = "Morra uma vez."},
	lente = {n = "Olho clínico", d = "Acerte a cabeça 10 vezes seguidas.", max = 10},
	musgo = {n = "Fôlego de volta", d = "Fique com menos de 35% da vida e cure\ntudo sem levar dano."},
	satelite = {n = "Céu limpo", d = "Derrote 25 inimigos voadores.", max = 25},
	relogio = {n = "Contra o relógio", d = "Desperte um templo em até 6 minutos de fase."},
	coroa = {n = "Quebra-colosso", d = "Derrote o Colosso Oco."},
	veu = {n = "Flor podada", d = "Derrote a Seiva Carniceira."},
	bolsa = {n = "Ladrão que rouba ladrão", d = "Derrote 10 Goblins da Neve,\nsomando todas as partidas.", max = 10},
	presa = {n = "Avô derretido", d = "Derrote Urgan, o Avô do Gelo."},
	dente = {n = "Maré baixa", d = "Derrote o Rei Tubarão."},
	brasa = {n = "Cinzas de urso", d = "Derrote Brasnar, o Urso Pira."},
	escama = {n = "Fornalha apagada", d = "Derrote a Fornalha."},
	atlas = {n = "Quem carrega o mundo", d = "No deserto raro, olhe pela beirada\ne encare o gigante."},
	ovo = {n = "Guardião caído", d = "Derrote o Dragão de Sangue."},
	mutagenico_x = {n = "Fim da evolução", d = "Derrote o Mutante Apex."},
	carga = {n = "Mão direita", d = "Derrote 100 inimigos com a habilidade\ndo botão direito.", max = 100},
	flauta = {n = "Caçada longa", d = "Derrote 500 inimigos.", max = 500},
	sangue = {n = "Banho de sangue", d = "Derrote 2000 inimigos.", max = 2000},
	parasita = {n = "Hospedeiro ideal", d = "Recupere 1500 de vida em uma partida."},
	furia = {n = "Por um fio", d = "Derrote um chefe com menos de 15% da vida."},
	olho = {n = "Mal pela raiz", d = "Derrote a Seiva Carniceira 5 vezes.", max = 5},
	ceu = {n = "Herdeira do Véu", d = "Derrote a Seiva Carniceira 10 vezes.", max = 10},
	colar = {n = "Dono da maré", d = "Derrote o Rei Tubarão 5 vezes.", max = 5},
	gota = {n = "Ossos do ofício", d = "Derrote o Dragão de Sangue com um\nfilhote esqueleto ao seu lado."},
	anel = {n = "Encarado de volta", d = "Veja o céu abrir os olhos no\nDeserto de Sangue."},
	scanner = {n = "Nada para trás", d = "Abra todos os baús de um mundo."},
	galinha = {n = "Zerou na Brisa", d = "Chegue a qualquer final na\ndificuldade Brisa."},
	cubo = {n = "Zerou na Tempestade", d = "Chegue a qualquer final na\ndificuldade Tempestade."},
	calice = {n = "Zerou no Cataclismo", d = "Chegue a qualquer final na\ndificuldade Cataclismo."},
	noite = {n = "Zerou no Pesadelo", d = "Chegue a qualquer final na\ndificuldade Pesadelo."},
	cometa = {n = "Céu caindo", d = "Presencie uma chuva de meteoros."},
	machado = {n = "Lenhador", d = "Derrube 100 árvores em um só mundo.", max = 100},
	bolso = {n = "Pontualidade", d = "Vença um mundo em até 3 minutos."},
	penitencia = {n = "Dívida quitada", d = "Chegue a qualquer final em\nmenos de 30 minutos."},
	elixir = {n = "Sangue divino", d = "Chegue a 1000 de vida máxima a mais\ndo que tinha no começo da partida.", max = 1000},
	r34 = {n = "Boa companhia", d = "Tenha dois pets diferentes\nao mesmo tempo."},
	# Reino do Juramento
	ferradura = {n = "Carona estranha", d = "Abra uma Carruagem Perdida."},
	sino = {n = "Três badaladas", d = "Toque os três sinos do Reino."},
	guizo = {n = "O carrasco do carrasco", d = "Derrote o Carrasco cortando\nas quatro cordas."},
	elmo_vazio = {n = "Ninguém em casa", d = "Derrote 100 Cavaleiros Vazios.", max = 100},
	incenso = {n = "Missa interrompida", d = "Derrote 4 Padres antes que um\ndeles cure alguém.", max = 4},
	caidos = {n = "Para-raios", d = "Derrube Alvorn com o próprio raio, ou\nderrote 10 Cavaleiros das Mil Espadas.", max = 10},
	grimorio = {n = "Aprendiz de mago", d = "Chegue ao topo da Torre do Mago."},
	jura = {n = "Juramento quebrado", d = "Leve a espada do Reino: Final 5."},
	escama_alva = {n = "O novo guardião", d = "Poupe Alvorn: Final 6."},
	esgrima = {n = "Por um triz", d = "Passe por baixo da rasante de\nAlvorn sem levar dano."},
	vela = {n = "Sopro no escuro", d = "Apague as 13 velas da catedral\nem 60 segundos."},
	pao = {n = "Água benta", d = "Beba da fonte da Árvore Branca com\nmenos de 15% da vida."},
	dente_leite = {n = "Irmãos de osso", d = "Toque os 7 crânios do Cemitério\nde Dragões."},
	pod = {n = "Lâmina contra lâmina", d = "Vença o Reino com a 2B."},
	obsidiana = {n = "Fogo branco, fogo vermelho", d = "Vença o Reino com o Rex."},
	lua_partida = {n = "Lua sobre Alvorada", d = "Vença o Reino com a Criança da Lua."},
	reator = {n = "Paz armada", d = "Vença o Reino com o Protetor da Paz."},
	# Desafios dos outros mundos
	ampulheta = {n = "Doze badaladas", d = "Esteja ao pé de um relógio gigante\nquando der meia-noite."},
	palpebra = {n = "Quem pisca primeiro", d = "Encare o olho gigante por\n30 segundos sem desviar."},
	tubo = {n = "Concerto de basalto", d = "Ouça o órgão de pedra e repita\na música batendo nos tubos."},
	casca = {n = "Ovo quente", d = "Leve um ovo da dragoneira até o\ntemplo sem levar dano."},
	trevo = {n = "Mãos vazias", d = "Vença dois mundos seguidos sem\npegar nenhum item."},
	pomba = {n = "Em paz", d = "Vença um mundo derrotando\nsó o chefe."},
	bigorna = {n = "Olha o degrau", d = "Derrote 15 inimigos jogando-os\nde um penhasco.", max = 15},
	torto = {n = "Fogo amigo", d = "Faça 20 monstros caírem pelo golpe\nde outro monstro.", max = 20},
	cronometro = {n = "Nem viu o que foi", d = "Derrote um chefe de mundo em até\n30 segundos."},
	mola = {n = "Nas nuvens", d = "Fique 45 segundos sem tocar\nno chão."},
	mapa = {n = "Turista", d = "Visite todas as construções gigantes\nde um mundo."},
	agulha = {n = "DJ da estação", d = "Ouça até o fim todos os discos\nque você tem."},
	mochila = {n = "Colecionador", d = "Tenha 30 itens diferentes na\nmesma partida.", max = 30},
	aurora = {n = "Noite em claro", d = "Sobreviva do pôr ao nascer do sol\nno mesmo mundo, sem cair."},
	socorro = {n = "Ninguém fica para trás", d = "Levante parceiros 10 vezes.", max = 10},
	laco = {n = "Quarteto", d = "Vença um mundo com os quatro\npersonagens juntos."},
	seringa = {n = "Cobaia exemplar", d = "Chegue ao nível 60 da conta."},
	helice = {n = "Forma final", d = "Use uma forma final do nível 100."},
}
var have := {}        # conquistas feitas
var when := {}        # hora em que cada uma foi feita
var count := {}       # progresso guardado
var pool := {}        # itens liberados quando a partida comecou
var discs := {}       # discos ouvidos ate o fim
var streak := 0       # acertos seguidos na cabeca
var streak_t := 0.0
var line: Array[String] = []
var show_t := 0.0
var box := Control.new()


func _ready() -> void:
	layer = 20
	process_mode = PROCESS_MODE_ALWAYS
	var f := ConfigFile.new()
	if f.load(FILE) == OK:
		for id in f.get_section_keys("discos") if f.has_section("discos") else []:
			discs[id] = true
		for id in LIST:
			if f.get_value("feitas", id, false):
				have[id] = true
			count[id] = int(f.get_value("contagem", id, 0))
			when[id] = int(f.get_value("quando", id, 0))
	if f.get_value("feitas", "gota", false):
		have["ovo"] = true      # quem ja venceu o Dragao na versao antiga ganha o ovo
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.draw.connect(paint)
	add_child(box)
	begin()


func save() -> void:
	var f := ConfigFile.new()
	for id in LIST:
		f.set_value("feitas", id, id in have)
		f.set_value("contagem", id, count.get(id, 0))
		f.set_value("quando", id, when.get(id, 0))
	for id in discs:
		f.set_value("discos", id, true)
	f.save(FILE)


func begin() -> void:
	## O que foi liberado nesta partida so aparece na proxima.
	pool = have.duplicate()
	if Rede.client():
		# Na sala dos outros, os baus seguem as conquistas do dono.
		pool = {}
		for id in Rede.loot:
			if id in LIST:
				pool[id] = true
	streak = 0


func open(id: String) -> bool:
	return id not in LIST or id in pool


func win(id: String) -> void:
	if id in have or id not in LIST:
		return
	have[id] = true
	when[id] = int(Time.get_unix_time_from_system())
	count[id] = LIST[id].get("max", 1)
	save()
	line.append(id)


func ended(diff: int, time: float) -> void:
	## Zerou o jogo: cada dificuldade guarda um lendario, e a pressa guarda o obelisco.
	if time < 1800 and diff != 3:
		win("penitencia")
	var id: String = {0: "galinha", 1: "cubo", 2: "calice", 4: "noite"}.get(diff, "")
	if id:
		win(id)


func add(id: String) -> void:
	if id in have:
		return
	count[id] = count.get(id, 0) + 1
	if count[id] >= LIST[id].max:
		win(id)
	elif count[id] % 5 == 0 or LIST[id].max <= 5:
		save()


func listened(id: String) -> void:
	## Um disco tocou ate o fim na vitrola da estacao.
	if id == "" or id in discs:
		return
	discs[id] = true
	save()
	if Toca.open().all(func(k: String) -> bool: return k in discs):
		win("agulha")


func best(id: String, n: int) -> void:
	## Marca que vale a melhor, nao a soma.
	if id in have or n <= count.get(id, 0):
		return
	count[id] = mini(n, LIST[id].max)
	if n >= LIST[id].max:
		win(id)


func felled(n: int) -> void:
	## Arvores derrubadas neste mundo: vale a melhor marca, nao a soma.
	if "machado" in have:
		return
	if n > count.get("machado", 0):
		count.machado = mini(n, 100)
		if n % 10 == 0:
			save()
	if n >= 100:
		win("machado")


func swell(n: int) -> void:
	## Vida maxima ganha nesta partida: vale a melhor marca.
	if "elixir" in have or n <= count.get("elixir", 0):
		return
	if n / 100 > count.get("elixir", 0) / 100:
		save.call_deferred()
	count.elixir = mini(n, 1000)
	if n >= 1000:
		win("elixir")


func boss(f: Foe, p: Player) -> void:
	match f.kind:
		"soberana":
			add("olho")
			add("ceu")
		"tubarao": add("colar")
		"draco":
			if is_instance_valid(p.pet) and p.pet.bare:
				win("gota")
	if p.hp < p.max_hp * 0.15:
		win("furia")


func shot(head: bool) -> void:
	## Um tiro ou soco dado: na cabeca soma, fora dela zera.
	streak = streak + 1 if head else 0
	if head:
		streak_t = 1.6
		if streak > 1:
			Sfx.ui("ui_move", -12, 0.02)
	if "lente" not in have:
		count.lente = maxi(count.get("lente", 0), mini(streak, 10))
		if streak >= 10:
			win("lente")


func _process(d: float) -> void:
	streak_t -= d
	if line.is_empty():
		return
	if show_t <= 0:
		show_t = 5.0
		Sfx.ui("done", -6, 0)
	show_t -= d
	if show_t <= 0:
		line.pop_front()
	box.queue_redraw()


func paint() -> void:
	if line.is_empty() or show_t <= 0:
		return
	var id: String = line[0]
	var c: Color = Items.TIER[Items.ALL[id].t]
	var k := smoothstep(5.0, 4.6, show_t) * smoothstep(0, 0.4, show_t)
	var r := Rect2(box.size.x / 2 - 270, box.size.y - 330 + (1 - k) * 40, 540, 104)
	box.draw_rect(r, Color(0.025, 0.035, 0.05, 0.94 * k))
	box.draw_rect(Rect2(r.position, Vector2(5, r.size.y)), Color(c, k))
	if k > 0.3:
		Shelf.draw(box, Rect2(r.position + Vector2(14, 6), Vector2(92, 92)), id, k)
	var f: Font = Items.bold()
	box.draw_string(f, r.position + Vector2(122, 30), "CONQUISTA", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(Fx.GOLD, k))
	box.draw_string(f, r.position + Vector2(122, 60), LIST[id].n, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(0.95, 0.95, 0.91, k))
	box.draw_string(f, r.position + Vector2(122, 86), Items.ALL[id].n + " liberado para a próxima partida", HORIZONTAL_ALIGNMENT_LEFT, 408, 17, Color(c, k))
