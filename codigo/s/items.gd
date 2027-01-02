class_name Items
## Itens originais. Cada copia soma mais efeito.

const TIER := [Color(0.86, 0.88, 0.9), Color(0.35, 0.85, 0.55), Color(0.72, 0.42, 1.0), Color(1.0, 0.36, 0.22), Color(1.0, 0.8, 0.3)]
const TIER_NAME := ["Comum", "Raro", "Épico", "Lendário", "Relíquia"]
const ALL := {
	# Comuns
	municao = {n = "Munição Afiada", t = 0, d = "+5 de dano em cada golpe"},
	cometa = {n = "Pó de Cometa", t = 0, d = "+4% de dano"},
	seiva = {n = "Seiva Densa", t = 0, d = "+4% de vida máxima"},
	planta = {n = "Planta Medicinal", t = 0, d = "+25 de vida máxima"},
	placa = {n = "Placas de Defesa", t = 0, d = "+25 de escudo"},
	colmeia = {n = "Célula de Colmeia", t = 0, d = "+4% de escudo máximo"},
	lente = {n = "Lente Rachada", t = 0, d = "+5% de chance de crítico"},
	bateria = {n = "Bateria Fria", t = 0, d = "+7% de velocidade de ataque"},
	solado = {n = "Solas Magnéticas", t = 0, d = "+7% de velocidade de corrida"},
	musgo = {n = "Cogumelo Curativo", t = 0, d = "Cura 1,6 de vida por segundo"},
	espinho = {n = "Espinho Vivo", t = 0, d = "12% de chance de causar sangramento"},
	ima = {n = "Ímã de Sucata", t = 0, d = "+5% de fragmentos"},
	atlas = {n = "Água de Atlas", t = 0, d = "−10% de dano de fogo recebido (no máximo −70%)"},
	pluma = {n = "Pluma de Vento", t = 0, d = "+4% de altura do pulo"},
	diario = {n = "Diário de Campo", t = 0, d = "+4% de experiência"},
	pavio = {n = "Pavio Curto", t = 0, d = "Habilidades recarregam 2% mais rápido"},
	fivela = {n = "Fivela de Titânio", t = 0, d = "−2% de dano recebido (no máximo −60%)"},
	# Raros
	mira = {n = "Ponta de Obsidiana", t = 1, d = "+10% de dano crítico"},
	bobina = {n = "Bobina Arco", t = 1, d = "22% de chance de soltar um raio em 3 alvos"},
	ions = {n = "Bateria de Íons", t = 1, d = "+15% de dano elétrico"},
	semente = {n = "Semente de Sangue", t = 1, d = "+15% de dano de sangramento"},
	sifao = {n = "Coração Sifão", t = 1, d = "Cura 10 de vida a cada abate"},
	nucleo = {n = "Núcleo Instável", t = 1, d = "10% de chance do inimigo morto explodir"},
	golpe = {n = "Golpe de Misericórdia", t = 1, d = "+60% de dano em inimigos com menos de 10% de vida"},
	carga = {n = "Carga de Equipamento", t = 1, d = "+1 carga na habilidade do botão direito"},
	ampola = {n = "Ampola de Adrenalina", t = 1, d = "Cada abate dá +20% de corrida por 3 s"},
	fenda = {n = "Chave de Fenda", t = 1, d = "+20% de dano dos pets robóticos"},
	manual = {n = "Manual de Animais", t = 1, d = "+10% de dano de todos os pets"},
	bolso = {n = "Relógio de Bolso", t = 1, d = "O portal carrega 20% mais rápido"},
	prisma = {n = "Prisma Partido", t = 1, d = "+12% de dano em alvos a mais de 20 m"},
	# Epicos
	asa = {n = "Asa Reserva", t = 2, d = "+1 pulo no ar"},
	capsula = {n = "Cápsula de Impulso", t = 2, d = "+1 carga de arrancada"},
	bolsa = {n = "Saco de Moedas do Goblin", t = 2, d = "+25% de fragmentos e +25% de experiência dos monstros"},
	parasita = {n = "Parasita Xilvorn", t = 2, d = "+10% de dano, mas ele morde você: 1 de vida por segundo"},
	chave = {n = "Chave Mestra", t = 2, d = "O primeiro baú de cada mundo é de graça"},
	sangue = {n = "Escudo de Sangue", t = 2, d = "Cada abate recupera 7% do escudo"},
	furia = {n = "Máscara da Fúria", t = 2, d = "Quanto menos vida, mais dano: até +50%"},
	eco = {n = "Eco do Vazio", t = 2, d = "8% de chance do golpe acertar duas vezes"},
	racao = {n = "Ração de Passarinho", t = 2, d = "+33% de dano dos pets vivos"},
	machado = {n = "Machado de Lenhador", t = 2, d = "+25% de dano"},
	elixir = {n = "Elixir dos Deuses", t = 2, d = "+75 de vida e +5% de vida máxima"},
	penitencia = {n = "Obelisco da Penitência", t = 2, d = "Nascem 15% menos monstros (no máximo −60%)"},
	# Lendarios
	satelite = {n = "Satélite Guardião", t = 3, d = "Um satélite atira no alvo mais próximo"},
	relogio = {n = "Relógio Quebrado", t = 3, d = "Habilidades recarregam 25% mais rápido"},
	fenix = {n = "Penas da Fênix", t = 3, d = "Renasce uma vez ao morrer (consome)"},
	scanner = {n = "Atlas Scanner", t = 3, d = "Depois do portal e do chefe, um scanner cai do céu e marca os baús que faltam", one = true},
	olho = {n = "Olho da Seiva Carniceira", t = 3, d = "Um olho se abre sobre o inimigo mais forte por 8 s: ele recebe +20% do seu dano"},
	flauta = {n = "Flauta de Osso", t = 3, d = "0,5% de chance do inimigo acertado virar seu aliado até morrer, com a vida cheia e em dobro"},
	r34 = {n = "R34", t = 3, d = "Um robô de guerra cai do céu, soca quem chega perto e, com 10% de vida, segura você vivo até fechar a barreira (a cada 5 min). +100 de escudo", one = true},
	# Reliquias
	coroa = {n = "Lasca do Colosso", t = 4, d = "+30% de dano contra alvos com mais de 80% de vida"},
	veu = {n = "Fio de Seiva", t = 4, d = "Arrancar deixa um rastro que explode. No Rex e no Protetor, uma explosão só, na partida"},
	presa = {n = "Presa do Avô", t = 4, d = "O 5º ataque congela o alvo, que leva dano enquanto está congelado. +200% de dano de gelo"},
	dente = {n = "Dente do Rei", t = 4, d = "+35% de dano contra alvos com menos de 40% de vida"},
	brasa = {n = "Brasa Viva", t = 4, d = "Levar dano solta uma explosão de fogo em volta. +25% de área em todas as suas explosões e +100% de dano de fogo"},
	escama = {n = "Escama da Fornalha", t = 4, d = "Críticos incendeiam o alvo. +100% de dano de fogo"},
	ovo = {n = "Ovo de Dragão", t = 4, d = "Um filhote de dragão luta ao seu lado e vira sua mochila quando você está quase caindo"},
	ceu = {n = "Criatura do Céu", t = 4, d = "Uma miniatura da Soberana do Véu plana ao seu lado, solta leques de esporos e mergulha nos inimigos"},
	gota = {n = "Gota da Luz de Sangue", t = 4, d = "Críticos curam 1,5 de vida e abates curam 3"},
	mutagenico_x = {n = "Mutagênico X", t = 4, d = "+30% de vida, +30% de dano, +30% de escudo e +30% de regeneração"},
	colar = {n = "Colar dos Mares", t = 4, d = "Com 25% de vida, uma onda empurra os inimigos e cura metade da vida (a cada 2 min)"},
	# ---- Atlas 41: Reino do Juramento
	ferradura = {n = "Ferradura da Sorte", t = 0, d = "+3% de chance de um baú dar uma raridade acima"},
	vela = {n = "Vela de Cera Negra", t = 0, d = "+6% de dano à noite e debaixo de um teto"},
	pao = {n = "Pão de Viagem", t = 0, d = "Cura 12 de vida quando uma luta começa (a cada 15 s)"},
	sino = {n = "Sino Rachado", t = 1, d = "8% de chance do golpe badalar: inimigos em 6 m ficam 40% mais lentos por 2 s"},
	incenso = {n = "Incenso", t = 1, d = "Parado por 1,5 s, a fumaça cura 2% da vida por segundo (no máximo 6%)"},
	esgrima = {n = "Luva de Esgrima", t = 1, d = "+60% de dano no primeiro golpe depois do impulso"},
	elmo_vazio = {n = "Elmo do Vazio", t = 2, d = "Bloqueia um golpe inteiro a cada 12 s"},
	caidos = {n = "Lâmina dos Caídos", t = 2, d = "Na luta, a cada 10 s cai uma espada no inimigo mais forte por perto"},
	seringa = {n = "Seringa Instável", t = 2, d = "+15% de força nos seus mutagênicos dos níveis 60 a 100"},
	dente_leite = {n = "Dente de Leite", t = 2, d = "O primeiro golpe de cada pet em um inimigo causa 4×"},
	grimorio = {n = "Grimório da Torre", t = 3, d = "20% de chance da habilidade ou do especial não gastar recarga"},
	helice = {n = "Segunda Hélice", t = 3, d = "Abre um quarto espaço nesta partida, com um mutagênico sorteado entre os seus liberados", one = true},
	pod = {n = "Pod Escarlate", t = 3, d = "Só para a 2B: os drones dos mutagênicos agem 30% mais vezes", one = true},
	obsidiana = {n = "Coração de Obsidiana", t = 3, d = "Só para o Rex: +25% de área e de dano em poças, correntes e explosões de lava", one = true},
	lua_partida = {n = "Lua Partida", t = 3, d = "Só para a Criança da Lua: +30% de cura, e a que passa do máximo vira escudo"},
	reator = {n = "Reator de Bolso", t = 3, d = "Só para o Protetor: voo, soco, mísseis e K-9 recarregam 25% mais rápido", one = true},
	jura = {n = "Lâmina do Juramento", t = 4, d = "+40% de dano. A cada 30 abates, espadas gigantes caem em linha"},
	escama_alva = {n = "Escama de Alvorn", t = 4, d = "−20% de dano recebido, e quem bate em você pega fogo branco"},
	guizo = {n = "Guizo do Carrasco", t = 4, d = "Inimigos comuns com menos de 12% da vida são executados"},
	# ---- Atlas 41: dos outros mundos
	mapa = {n = "Mapa Rabiscado", t = 0, d = "Fora de luta, +10% de corrida e uma seta para a construção gigante mais próxima"},
	agulha = {n = "Agulha de Vitrola", t = 0, d = "A velocidade de ataque sobe 1% por segundo de luta, até 12%"},
	palpebra = {n = "Pálpebra de Pedra", t = 1, d = "+15% de dano em quem mira em você há 3 s"},
	casca = {n = "Casca de Ovo", t = 1, d = "O primeiro golpe recebido em cada luta causa metade"},
	trevo = {n = "Trevo de Bolso", t = 1, d = "10% de chance de um item comum vir em dobro"},
	bigorna = {n = "Bigorna de Bolso", t = 1, d = "+50% de dano em inimigos no ar ou arremessados"},
	mola = {n = "Mola Solta", t = 1, d = "+8% de dano a cada pulo no ar, até pousar"},
	socorro = {n = "Kit de Socorro", t = 1, d = "Levanta parceiros no dobro da velocidade e cura os dois. Sozinho: abaixo de 20% da vida, cura 20% (uma vez por mundo)"},
	ampulheta = {n = "Ampulheta Parada", t = 2, d = "A cada 30 s de luta, tudo em 10 m quase para por 2 s"},
	tubo = {n = "Tubo do Órgão", t = 2, d = "Todo 6º golpe solta uma onda de som que empurra"},
	pomba = {n = "Pomba de Papel", t = 2, d = "Sem atacar por 4 s, os monstros perdem você de vista e o próximo golpe causa o dobro"},
	torto = {n = "Espelho Torto", t = 2, d = "Devolve 25% do dano recebido, multiplicado pela sua força"},
	cronometro = {n = "Cronômetro", t = 2, d = "+40% de dano nos 12 primeiros segundos contra cada chefe ou elite"},
	mochila = {n = "Mochila sem Fundo", t = 3, d = "+1% de dano para cada item diferente que você tem"},
	aurora = {n = "Primeira Luz", t = 3, d = "De dia, +20% de dano. De noite, cura 1% da vida por segundo"},
	laco = {n = "Laço dos Quatro", t = 4, d = "+10% de dano e −5% de dano recebido por parceiro ou pet a até 25 m"},
	# So para quem ja zerou o jogo, um para cada dificuldade.
	galinha = {n = "Galinha Robótica", t = 3, d = "−40% de monstros e −40% de dano recebido. A pedra de sangue nunca aparece: só dá pra chegar ao final 1", one = true},
	cubo = {n = "Cubo de Zaratros", t = 3, d = "+100% de escudo", one = true},
	calice = {n = "Cálice dos Reis", t = 3, d = "+200% de dano, mas você recebe o dobro, e os monstros nascem 2× mais rápido e em dobro", one = true},
	noite = {n = "Espada da Noite", t = 3, d = "+75% de dano base", one = true},
	anel = {n = "Anel do Vácuo", t = 4, d = "Marca inimigos em vermelho e baús em verde a até 50 m", one = true},
}


static func odds(big := false, boss := false, cave := false) -> Array:
	## Chance de cada raridade: comum, raro, epico, lendario, reliquia.
	if boss:
		return [0.0, 0.52, 0.10, 0.03, 0.35]
	if cave:
		return [0.0, 0.50, 0.36, 0.14, 0.0]
	if big:
		return [0.0, 0.76, 0.19, 0.05, 0.0]
	return [0.775, 0.20, 0.02, 0.005, 0.0]


static func fits(id: String, p: Player) -> bool:
	## Item que so aumenta um tipo de dano pede que o jogador ja cause esse dano.
	if not p:
		return true
	match id:
		"semente": return p.n("espinho") > 0
		"fenda": return Pets.robot(p)
		"racao": return Pets.alive(p)
		"manual", "dente_leite": return not Pets.all(p).is_empty()
		"pod": return Elenco.who(p) == "2b" and ["laminas", "gravidade", "drone"].any(func(q: String) -> bool: return p.has(q))
		"obsidiana": return p is Rex
		"lua_partida": return p is Crianca
		"reator": return p is Paz
		"seringa": return p.gear.mais.any_()
		"helice": return Equipa.nivel() >= 10
		"ions": return p.n("bobina") > 0 or not (p is Rex or p is Crianca or p is Paz)      # o arpao da 2B ja e eletrico
	return true


static func roll(big := false, boss := false, cave := false, who: Player = null) -> String:
	var t := 0
	var r := randf()
	for q: float in odds(big, boss, cave):
		if r < q:
			break
		r -= q
		t += 1
	t = mini(t, TIER.size() - 1)
	if who and t < 3 and randf() < minf(0.03 * who.n("ferradura"), 0.3):
		t += 1
	var pool := []
	for i in ALL:
		if ALL[i].t == t and Feats.open(i) and fits(i, who):
			pool.append(i)
	# Nada liberado nessa raridade ainda: cai um raro.
	if pool.is_empty():
		pool = ALL.keys().filter(func(i): return ALL[i].t == 1 and Feats.open(i) and fits(i, who))
	return pool.pick_random()


static func plain(who: Player = null) -> String:
	## Comum ou raro, metade a metade.
	var t := int(randf() < 0.5)
	return ALL.keys().filter(func(i): return ALL[i].t == t and Feats.open(i) and fits(i, who)).pick_random()


static func relic(or_: String) -> String:
	## Uma reliquia liberada qualquer, ou a do proprio chefe se ainda nao ha outra.
	var pool := ALL.keys().filter(func(i): return ALL[i].t == 4 and Feats.open(i) and not ALL[i].get("one", false))
	return pool.pick_random() if pool else or_


static var font: Font


static func bold() -> Font:
	if not font:
		font = load("res://assets/ui/Bold.ttf")
	return font


static func total(id: String, n: int) -> String:
	## Efeito somado de todas as copias.
	match id:
		"municao": return "+%d de dano em cada golpe" % (5 * n)
		"cometa": return "+%d%% de dano" % (4 * n)
		"seiva": return "+%d%% de vida máxima" % (4 * n)
		"planta": return "+%d de vida máxima" % (25 * n)
		"placa": return "+%d de escudo" % (25 * n)
		"colmeia": return "+%d%% de escudo máximo" % (4 * n)
		"lente": return "+%d%% de chance de crítico" % (5 * n)
		"bateria": return "+%d%% de velocidade de ataque" % (7 * n)
		"solado": return "+%d%% de velocidade de corrida" % (7 * n)
		"musgo": return ("cura %.1f de vida por segundo" % (1.6 * n)).replace(".", ",")
		"espinho": return "%d%% de chance de sangramento" % mini(12 * n, 100)
		"bolsa": return "+%d%% de fragmentos e de experiência" % (25 * n)
		"ima": return "+%d%% de fragmentos" % (5 * n)
		"atlas": return "−%d%% de dano de fogo" % roundi((1 - cool_of(n)) * 100)
		"pluma": return "+%d%% de altura do pulo" % (4 * n)
		"diario": return "+%d%% de experiência" % (4 * n)
		"pavio": return "recarga %d%% mais rápida" % roundi((pow(1.02, n) - 1) * 100)
		"fivela": return "−%d%% de dano recebido" % roundi((1 - brace_of(n)) * 100)
		"mira": return "+%d%% de dano crítico" % (10 * n)
		"bobina": return "raio com %d%% do dano do golpe" % (50 + 25 * n)
		"ions": return "+%d%% de dano elétrico" % (15 * n)
		"semente": return "+%d%% de dano de sangramento" % (15 * n)
		"sifao": return "cura %d de vida por abate" % (10 * n)
		"nucleo": return "%d%% de chance de explodir" % mini(10 * n, 100)
		"golpe": return "+%d%% de dano em quem está caindo" % (60 * n)
		"carga": return "+%d %s no botão direito" % [n, "carga" if n == 1 else "cargas"]
		"ampola": return "+%d%% de corrida depois de um abate" % (20 * n)
		"prisma": return "+%d%% de dano de longe" % (12 * n)
		"asa": return "+%d %s no ar" % [n, "pulo" if n == 1 else "pulos"]
		"capsula": return "+%d %s de arrancada" % [n, "carga" if n == 1 else "cargas"]
		"parasita": return "+%d%% de dano, −%d de vida por segundo" % [10 * n, n]
		"chave": return "%d %s de graça por mundo" % [n, "baú" if n == 1 else "baús"]
		"sangue": return "%d%% do escudo por abate" % mini(7 * n, 100)
		"furia": return "até +%d%% de dano" % (50 * n)
		"eco": return "%d%% de chance de acertar duas vezes" % mini(8 * n, 100)
		"satelite": return ("um tiro a cada %.2f s" % (0.7 / n)).replace(".", ",")
		"relogio": return "recarga %d%% mais rápida" % roundi((pow(1.25, n) - 1) * 100)
		"fenix": return "%d %s" % [n, "renascimento" if n == 1 else "renascimentos"]
		"scanner": return "marca os baús no fim de cada mundo"
		"olho": return "+%d%% de dano no alvo marcado" % (20 * n)
		"flauta": return ("%.1f%% de chance de encantar" % (0.5 * n)).replace(".", ",")
		"r34": return "o R34 está com você"
		"coroa": return "+%d%% de dano em alvos quase cheios" % (30 * n)
		"veu": return "rastro de %d de dano base; Rex e Protetor: explosão de %d%%" % [22 * n, 150 * n]
		"presa": return ("congela por %.1f s, " % (0.8 + 0.5 * n)).replace(".", ",") + "+%d%% de dano de gelo" % (200 * n)
		"dente": return "+%d%% de dano em alvos quase caídos" % (35 * n)
		"brasa": return "explosão de %d de dano base, +%d%% de área e +%d%% de fogo" % [40 * n, mini(25 * n, 100), 100 * n]
		"gota": return ("Crítico cura %.1f, abate cura %d" % [1.5 * n, 3 * n]).replace(".", ",")
		"ovo": return "um filhote com %d%% de força" % (100 + 40 * (n - 1))
		"ceu": return "uma criatura com %d%% de força" % (100 + 40 * (n - 1))
		"fenda": return "+%d%% de dano dos pets robóticos" % (20 * n)
		"manual": return "+%d%% de dano de todos os pets" % (10 * n)
		"racao": return "+%d%% de dano dos pets vivos" % (33 * n)
		"escama": return "%d de dano de fogo por crítico, +%d%% de dano de fogo" % [10 * n, 100 * n]
		"colar": return "onda a cada %d s" % roundi(120 * pow(0.85, n - 1))
		"mutagenico_x": return "+%d%% de vida, dano, escudo e regeneração" % (30 * n)
		"anel": return "50 m à sua volta"
		"galinha": return "−40% de monstros e de dano recebido"
		"cubo": return "escudo em dobro"
		"calice": return "+200% de dano, dobro de dano recebido"
		"noite": return "+75% de dano"
		"machado": return "+%d%% de dano" % (25 * n)
		"elixir": return "+%d de vida e +%d%% de vida máxima" % [75 * n, roundi((pow(1.05, n) - 1) * 100)]
		"bolso": return "portal %d%% mais rápido" % (20 * n)
		"ferradura": return "%d%% de chance de subir a raridade" % mini(3 * n, 30)
		"vela": return "+%d%% de dano no escuro" % (6 * n)
		"pao": return "cura %d de vida por luta" % (12 * n)
		"sino": return "%d%% de chance de badalar" % mini(8 * n, 100)
		"incenso": return "cura %d%% da vida por segundo" % mini(2 * n, 6)
		"esgrima": return "+%d%% de dano depois do impulso" % (60 * n)
		"elmo_vazio": return ("um bloqueio a cada %.1f s" % maxf(12.0 - 1.5 * (n - 1), 4.0)).replace(".", ",")
		"caidos": return "espada de %d de dano base" % (130 * n)
		"seringa": return "+%d%% de força nos mutagênicos" % (15 * n)
		"dente_leite": return "primeiro golpe de cada pet: %d×" % (3 + n)
		"grimorio": return "%d%% de chance de não gastar" % roundi((1 - pow(0.8, n)) * 100)
		"helice": return "um mutagênico a mais"
		"pod": return "drones 30% mais rápidos"
		"obsidiana": return "+25% de área e dano de lava"
		"lua_partida": return "+%d%% de cura" % (30 * n)
		"reator": return "recarga 25% mais rápida"
		"jura": return "+%d%% de dano" % (40 * n)
		"escama_alva": return "−%d%% de dano recebido" % roundi((1 - maxf(pow(0.8, n), 0.4)) * 100)
		"guizo": return "executa abaixo de %d%%" % mini(12 + 4 * (n - 1), 28)
		"mapa": return "+%d%% de corrida fora de luta" % (10 * n)
		"agulha": return "até +%d%% de velocidade de ataque" % (12 + 6 * (n - 1))
		"palpebra": return "+%d%% de dano em quem encara você" % (15 * n)
		"casca": return "−%d%% no primeiro golpe da luta" % roundi((1 - pow(0.5, n)) * 100)
		"trevo": return "%d%% de chance de vir em dobro" % mini(10 * n, 100)
		"bigorna": return "+%d%% de dano em quem está no ar" % (50 * n)
		"mola": return "+%d%% de dano por pulo no ar" % (8 * n)
		"socorro": return "cura %d%% da vida" % (20 * n)
		"ampulheta": return "para tudo a cada %d s de luta" % roundi(30 / (1 + 0.25 * (n - 1)))
		"tubo": return "onda de %d de dano base" % (12 * n)
		"pomba": return "+100% no golpe de surpresa"
		"torto": return "devolve %d%% do dano" % (25 * n)
		"cronometro": return "+%d%% de dano nos primeiros 12 s" % (40 * n)
		"mochila": return "+%d%% de dano por item diferente" % n
		"aurora": return "+%d%% de dano de dia, %d%% de cura à noite" % [20 * n, n]
		"laco": return "+%d%% de dano por companheiro" % (10 * n)
		"penitencia": return "−%d%% de monstros" % roundi((1 - hush_of(n)) * 100)
	return ""


static func cool_of(n: int) -> float:
	## Quanto do fogo passa pela Agua de Atlas: nunca menos de 30%.
	return maxf(1.0 - 0.1 * n, 0.3)


static func hush_of(n: int) -> float:
	## Quantos monstros ainda nascem com os obeliscos do grupo: nunca menos de 40%.
	return maxf(pow(0.85, n), 0.4)


static func brace_of(n: int) -> float:
	## Quanto do dano passa pelas fivelas: nunca menos de 40%.
	return maxf(pow(0.98, n), 0.4)
