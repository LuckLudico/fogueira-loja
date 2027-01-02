class_name Equipa
## Estacao de Mutagenicos: pontos na estrutura molecular e equipamentos que a conta libera.

const TIPOS := ["aditiva", "pratica", "extra"]
const TIPO_NOME := {aditiva = "Mudança aditiva", pratica = "Mudança prática", extra = "Equipamento extra"}
const TIPO_DIZ := {aditiva = "Melhora o que você já tem", pratica = "Troca um equipamento por outro", extra = "Algo novo, sem trocar nada"}

# id, nivel da conta, tipo, nome, texto
const LISTA := {
	"2b": [
		["jato", 5, "aditiva", "Jetpack Atualizado", "Nunca mais recebe dano de queda: perto do chão o propulsor segura você. O impulso vai para o lado que você estiver andando."],
		["botas", 10, "pratica", "Botas de Propulsão", "Troca o impulso por um super salto, com queda suave."],
		["plasma", 15, "pratica", "Canhão de Plasma", "Troca o tiro por plasma azul: ao acertar, a bala salta para o inimigo mais próximo. Mesmo dano, bala 10% mais lenta."],
		["scanner", 20, "extra", "Scanner Neural", "Antena no ombro. A cada 30 s mostra por 5 s as cápsulas que você ainda não abriu (não mostra baús nem cápsulas raras)."],
		["chamas", 25, "pratica", "Canhão de Fogo", "Troca o tiro por um lança-chamas azul: alcance curto, área grande na frente, 75% do dano base e nunca para."],
		["omega", 30, "aditiva", "Dash Ômega", "O impulso vai 35% mais longe e atravessa paredes. O corpo se desfaz e volta na frente com uma explosão de 150% do dano base."],
		["drone", 35, "extra", "Drone Sentinela", "Um drone voa ao seu lado e atira sozinho em quem chega perto."],
		["corrente", 40, "aditiva", "Arpão em Cadeia", "O Arpão salta do alvo para até 3 inimigos por perto com metade do dano."],
		["misseis", 45, "pratica", "Lança-Mísseis", "Troca o tiro por mísseis que perseguem o alvo e explodem em área."],
		["campo", 50, "extra", "Campo de Força", "A cada 12 s, se houver inimigo colado em você, uma onda empurra todos e recupera 20 de escudo."],
		["gemea", 55, "aditiva", "Estrela Gêmea", "A Estrela Cadente dispara um segundo cometa com 60% da força."],
		["esquiva", 60, "aditiva", "Esquiva Perfeita", "Impulso no instante em que o golpe ia acertar: os inimigos em 15 m ficam lentos por 1,5 s e o seu próximo golpe causa o triplo."],
		["laminas", 65, "extra", "Drone Lâmina", "Depois do Arpão, quatro lâminas de luz giram em volta de você por 6 s e cortam quem encostar."],
		["katana", 70, "pratica", "Katana de Fótons", "Troca o tiro por uma lâmina de luz que sai do canhão: três cortes rápidos, e o quarto solta uma onda cortante."],
		["miragem", 75, "aditiva", "Miragem", "O impulso deixa um holograma seu no lugar. Ele atrai os inimigos por 3 s e explode."],
		["gravidade", 80, "extra", "Drone Gravitacional", "A cada 14 s, com 2 inimigos ou mais por perto, um drone abre um ponto de gravidade que junta todos no mesmo lugar."],
		["satelite2", 85, "pratica", "Canhão Orbital", "Troca o tiro por um feixe: segure para carregar e solte. Atravessa todos na linha e, com a carga cheia, chama um disparo do céu."],
		["planar", 90, "extra", "Asas de Voo", "Segure o pulo no ar para planar com asas de luz. Planando, mísseis leves saem sozinhos."],
		["protocolo", 95, "aditiva", "Protocolo B", "Com menos de 30% da vida, 10 s com +50% de velocidade de ataque e sem recarga no Arpão e no impulso (1 vez por minuto)."],
		["celeste", 100, "extra", "Forma Celeste", "Forma final. A cada 40 abates, 12 s de armadura branca: o dobro de tiros, impulso livre e metade do dano recebido."],
	],
	"rex": [
		["sol", 5, "extra", "Coração do Sol", "Um mini sol gira em volta dele, conta como pet e queima quem chega perto. A Super Nova explode no dobro do raio, com 150% do dano."],
		["tapa", 10, "pratica", "Tapa Estelar", "Troca a Pedrada por um tapa rápido que joga uma onda de chamas para a frente."],
		["azul", 15, "pratica", "Chama Azul", "Chamas e rachaduras azuis. As correntes ficam trancadas: sem soco e sem pedra, mas o fogo queima tudo em volta sem parar com 40% do ataque base em 15 m, +1 m por nível na partida."],
		["verde", 20, "pratica", "Chamas Verdes", "Chamas e rachaduras verdes. Vida em 150%, 20% menos dano e salto 20% mais curto. Uma vez por mundo ele se levanta sozinho ao cair (1 min se houver parceiro)."],
		["sismo", 25, "aditiva", "Punhos Sísmicos", "O soco martelo abre uma onda no chão que derruba quem está em volta."],
		["casca", 30, "aditiva", "Carapaça de Obsidiana", "+150 de escudo e 10% menos dano recebido (o corte total ainda para em 60%). Quando o escudo quebra, a casca explode."],
		["chuva", 35, "extra", "Chuva de Magma", "Em combate, a cada 8 s caem 5 pedras de magma nos inimigos por perto."],
		["meteoro", 40, "aditiva", "Salto Meteoro", "O salto carrega mais rápido e a queda acerta uma área 40% maior com mais dano."],
		["branca", 45, "pratica", "Chamas Brancas", "O fogo mais quente: 120% mais dano e salto 20% mais longo, mas você recebe o dobro de dano."],
		["vulcao", 50, "extra", "Vulcão Vivo", "+100% de dano em todas as suas explosões. Ao levar dano, as costas cospem 6 bombas de lava em volta (a cada 4 s)."],
		["novas", 55, "aditiva", "Supernova Gêmea", "A Super Nova explode de novo um segundo depois, com metade da força."],
		["ira", 60, "aditiva", "Ira Crescente", "Bater e apanhar enchem a ira: até +60% de dano. Longe da luta ela esfria."],
		["correntes", 65, "extra", "Correntes Vivas", "A cada 3 s as correntes dos braços chicoteiam sozinhas quem estiver a até 8 m."],
		["lanca", 70, "pratica", "Lança de Obsidiana", "Troca a Pedrada por uma lança que prende o alvo no chão e explode logo depois."],
		["carga2", 75, "aditiva", "Soco Carregado", "Segure o soco para carregar até 3 níveis. O terceiro causa 4 vezes o dano e abre uma fenda de fogo no chão. Toques rápidos seguem no combo normal."],
		["solo", 80, "extra", "Solo Fundido", "Onde ele pisa fica lava por 3 s, que queima quem passar por cima."],
		["negra", 85, "pratica", "Chama Negra", "Fogo preto: 25% menos dano, mas queima 2% da vida máxima do inimigo por segundo (chefes 0,3%). Quando ele morre, o fogo passa para quem está perto."],
		["caldeira", 90, "aditiva", "Caldeira", "Cada abate adianta a Super Nova em 1 s."],
		["cinzas", 95, "extra", "Cinzas Teimosas", "Ao cair, ele vira brasa por 5 s. Se 3 inimigos morrerem nesse tempo, volta com 40% da vida (1 vez por mundo)."],
		["tita", 100, "extra", "Titã Desperto", "Forma final. A cada 40 abates, 12 s com o dobro do tamanho: as correntes se partem, +60% de dano, golpes mais largos e lava a cada passo."],
	],
	"lua": [
		["lamparina", 5, "extra", "Lamparina de Sangue", "Brilha vermelha o tempo todo e cura 5 de vida por segundo de quem estiver a até 10 m."],
		["dourada", 10, "pratica", "Armadura Dourada", "Troca a armadura por uma de ouro: 80% do dano, mas +33% de dinheiro e de experiência."],
		["cao", 15, "extra", "Cão de Fogo", "Um cachorro de fogo imortal segue você e ataca quem chega perto. Fica mais forte a cada fase. Você perde o Raio."],
		["sangria", 20, "aditiva", "Espada Sangrenta", "+20% de vida base. A espada sangra sem parar: 35% menos dano, mas cada golpe de espada cura tudo o que causar."],
		["nevoa", 25, "aditiva", "Passos de Névoa", "Correndo, você recebe 30% menos dano e deixa uma névoa que prende os inimigos."],
		["prata", 30, "pratica", "Armadura da Lua Cheia", "Troca a armadura por uma de prata: +40 de escudo e a vida volta duas vezes mais rápido, mas corre 8% mais devagar."],
		["corvos", 35, "extra", "Corvos de Sangue", "Três corvos voam em volta e bicam o inimigo mais próximo."],
		["crescente", 40, "aditiva", "Lua Crescente", "Todo terceiro golpe de espada solta uma lua que corta tudo no caminho."],
		["carrasco", 45, "pratica", "Armadura do Carrasco", "Troca a armadura por ferro negro: dobro do dano em quem tem menos de 30% da vida, mas 15% menos vida base."],
		["eclipse", 50, "extra", "Eclipse", "A cada 20 s, com 3 inimigos ou mais por perto, a luz some e todos congelam por um instante."],
		["eterno", 55, "aditiva", "Domínio Eterno", "O Domínio dura 12 s a mais e volta 10 s antes."],
		["revide", 60, "aditiva", "Revide", "Por 3 s depois de apanhar, cada golpe devolve um pouco da vida perdida, até 60% dela."],
		["caveiras", 65, "extra", "Caveiras Famintas", "A cada 4 abates, três caveiras em chamas saem atrás dos inimigos."],
		["foice", 70, "pratica", "Foice Lunar", "Troca a espada por uma foice: golpes 20% mais lentos, +40% de dano, área bem maior, e quem é cortado vem para perto."],
		["visceral", 75, "aditiva", "Golpe Visceral", "Acertar um inimigo congelado, derrubado ou de costas vira uma estocada de 5 vezes o dano que cura 15 de vida (chefes: 2,5 vezes)."],
		["fases", 80, "extra", "Fases da Lua", "A cada 15 s a lua muda. Nova: 30% menos dano recebido. Crescente: +20% de corrida. Cheia: +35% de dano. Minguante: cura 4 de vida por segundo."],
		["alva", 85, "pratica", "Armadura Alva", "Troca a armadura por escamas de dragão branco: 20% menos dano recebido, frio e calor não machucam, e segurar o pulo no ar plana. Corre 10% menos."],
		["tres_raios", 90, "aditiva", "Raio Trino", "O Raio de Sangue sai em três, e cada ponta salta para mais um inimigo."],
		["sombra", 95, "extra", "Sombra Gêmea", "Uma sombra luta ao seu lado e repete os seus golpes de espada com 40% do dano."],
		["rainha", 100, "extra", "Rainha da Lua Vermelha", "Forma final. A cada 40 abates, 12 s com asas de sangue: todo golpe de espada solta uma lâmina que voa, e toda cura dobra."],
	],
	"paz": [
		["tanque", 5, "aditiva", "Tanque Duplo", "O voo dura 50% mais e enche em 2 s."],
		["perfura", 10, "pratica", "Canhão Perfurante", "Troca o estouro do tiro por uma lança de luz que atravessa todos na linha."],
		["torreta", 15, "extra", "Torreta de Ombro", "Um canhãozinho no ombro conta como pet e atira sozinho, 2 vezes por segundo, em quem está perto."],
		["punho", 20, "aditiva", "Punho Sísmico", "O soco também abre uma onda no chão: o dobro do alcance."],
		["rajada", 25, "pratica", "Rajada Tripla", "Troca o tiro único por três seguidos, cada um com 45% do dano."],
		["reparo", 30, "extra", "Nanorreparo", "Fora de combate por 3 s, recupera 8% da vida por segundo."],
		["blindagem", 35, "aditiva", "Blindagem Reativa", "+50 de escudo e +25% de escudo total. Quando o escudo quebra, ele solta uma onda que empurra todos."],
		["magneto", 40, "pratica", "Soco Magnético", "Troca o empurrão do soco por um puxão: os inimigos vêm até o punho."],
		["bombas", 45, "extra", "Bombas de Voo", "+70% de dano e +30% de área em todas as suas explosões. Voando, solta uma bomba a cada segundo no chão embaixo."],
		["sentinela", 50, "aditiva", "Sentinela", "O Defensor K-9 dura 20 s a mais, tem 50% mais vida e ganha uma mochila a jato."],
		["arsenal", 55, "aditiva", "Arsenal K-9", "A cápsula do Defensor K-9 cai ao seu lado em todo mundo, e ele dura até ser destruído. Dá para sair e entrar. O sniper recarrega em 3 s e a explosão final dobra."],
		["vortice", 60, "aditiva", "Punho Vórtice", "O Soco-foguete apanha os projéteis inimigos no ar e devolve com o dobro do dano."],
		["minas", 65, "extra", "Minas de Luz", "Andando, solta uma mina a cada 5 s. Até três ficam no chão esperando alguém chegar perto."],
		["rotativo", 70, "pratica", "Canhão Rotativo", "Troca o tiro por uma metralhadora: leva 0,6 s para girar e depois não para."],
		["terminal", 75, "aditiva", "Armadura Terminal", "Um golpe que ia derrubar você deixa 1 de vida e 5 s de blindagem total (1 vez por mundo)."],
		["enxame", 80, "extra", "Enxame", "A cada 8 s, seis mísseis saem atrás dos inimigos mais próximos."],
		["plasma2", 85, "pratica", "Lâmina de Plasma", "Troca o soco por uma espada de energia: avança 12 m cortando todos no caminho."],
		["assalto", 90, "aditiva", "Propulsor de Assalto", "Voando rápido, atropela quem estiver na frente com 200% do dano base."],
		["domo", 95, "extra", "Domo de Apoio", "A cada 45 s, com inimigo por perto, abre um domo de 8 m que segura projéteis por 6 s e protege o grupo também."],
		["colosso2", 100, "extra", "Protocolo Colosso", "Forma final. A cada 40 abates, 12 s de blindagem pesada (metade do dano recebido) e dois canhões de ombro. Funciona em cima do Defensor K-9."],
	],
}

# Estrutura molecular: nome, unidade, casas depois da virgula.
const ATRIB := {
	vida = ["Vida", "", 0],
	dano = ["Dano por golpe", "", 0],
	escudo = ["Escudo", "", 0],
	corrida = ["Velocidade", " m/s", 2],
	golpes = ["Velocidade de ataque", " golpes/s", 2],
	habil = ["Recarga da habilidade", " s", 2],
	especial = ["Recarga do especial", " s", 0],
	cura = ["Regeneração", " por s", 1],
	salto = ["Altura do pulo", " m", 2],
}
const TETO := {vida = 20, dano = 12, escudo = 16, corrida = 12, golpes = 12, habil = 16, especial = 10, cura = 12, salto = 8}


static func soma(who: String, a: String) -> float:
	## Quanto cada ponto vale, em numero absoluto.
	return {vida = 15.0, dano = 3.0, escudo = 6.0, corrida = 0.18, golpes = 0.18 if who == "2b" else 0.06, habil = -0.06, especial = -12.0 if who == "paz" else -1.0, cura = 0.3, salto = 0.18}[a]


static func teto(who: String, a: String) -> int:
	# A 2B acerta quase sete vezes por segundo: cada ponto de dano vale muito mais nela.
	return 6 if a == "dano" and who == "2b" else TETO[a]


static func base(who: String) -> Dictionary:
	## Numeros de fabrica de cada um.
	return {
		"2b": {vida = 130.0, dano = 12.0, escudo = 20.0, corrida = 10.1, golpes = 6.7, habil = 4.0, especial = 30.0, cura = 1.2, salto = 2.2},
		"rex": {vida = 250.0, dano = 42.0, escudo = 20.0, corrida = 8.4, golpes = 2.4, habil = 1.5, especial = 30.0, cura = 1.2, salto = 2.2},
		"lua": {vida = 170.0, dano = 52.0, escudo = 20.0, corrida = 7.4, golpes = 1.9, habil = 5.0, especial = 45.0, cura = 1.2, salto = 2.2},
		"paz": {vida = 180.0, dano = 90.0, escudo = 20.0, corrida = 8.4, golpes = 1.0, habil = 5.0, especial = 300.0, cura = 1.2, salto = 2.2},
	}[who]


static func nivel() -> int:
	return Conta.rank(Conta.xp)[0]


static func ficha(who: String, id: String) -> Array:
	for q: Array in LISTA.get(who, []):
		if q[0] == id:
			return q
	return []


static func forma(who: String) -> String:
	## A forma final de cada um, no nivel 100.
	return {"2b": "celeste", "rex": "tita", "lua": "rainha", "paz": "colosso2"}.get(who, "")


static func do_tipo(who: String, tipo: String) -> Array:
	return LISTA[who].filter(func(q: Array) -> bool: return q[2] == tipo)


static func pontos(who: String) -> Dictionary:
	return (Conta.mol.get(who, {}) as Dictionary)


static func livres(who: String) -> int:
	var x := nivel()
	for a in pontos(who).values():
		x -= int(a)
	return maxi(x, 0)


static func gastar(who: String, a: String, n: int) -> bool:
	## Poe ou tira um ponto. Falso quando nao da.
	var p := pontos(who).duplicate()
	var x := int(p.get(a, 0)) + n
	if x < 0 or x > teto(who, a) or n > 0 and livres(who) < n:
		return false
	p[a] = x
	Conta.mol[who] = p
	Conta.save()
	return true


static func zerar(who: String) -> void:
	Conta.mol.erase(who)
	Conta.save()


static func posto(who: String) -> Dictionary:
	## Equipamento que esta em cada quadrado.
	return (Conta.eqp.get(who, {}) as Dictionary)


static func por(who: String, tipo: String, id: String) -> void:
	var e := posto(who).duplicate()
	if id == "" or e.get(tipo, "") == id:
		e.erase(tipo)
	else:
		e[tipo] = id
	Conta.eqp[who] = e
	Conta.save()


static func pacote(who: String) -> Dictionary:
	return {pts = pontos(who).duplicate(), eq = posto(who).duplicate(), nv = nivel()}


static func limpo(who: String, a: Variant) -> Dictionary:
	## So passa o que existe e cabe no nivel: vale para o arquivo salvo e para o que chega da rede.
	var out := {pts = {}, eq = {}}
	if not a is Dictionary:
		return out
	var nv := clampi(int(a.get("nv", 1)), 1, 9999)
	var left := nv
	var p: Variant = a.get("pts", {})
	if p is Dictionary:
		for k in ATRIB:
			var x: Variant = p.get(k, 0)
			if x is int or x is float:
				var v := clampi(int(x), 0, mini(teto(who, k), left))
				left -= v
				if v > 0:
					out.pts[k] = v
	var e: Variant = a.get("eq", {})
	if e is Dictionary:
		for t in TIPOS:
			var id: Variant = e.get(t, "")
			if id is String:
				var f := ficha(who, id)
				if f and f[2] == t and f[1] <= nv:
					out.eq[t] = id
		# Segunda Helice: um quarto espaco, so nesta partida.
		var id4: Variant = e.get("mais", "")
		if id4 is String and id4 not in out.eq.values():
			var f4 := ficha(who, id4)
			if f4 and f4[1] <= nv:
				out.eq["mais"] = id4
	return out


static func novos(de: int, ate: int) -> Array:
	## Equipamentos liberados ao subir de um nivel a outro: [personagem, ficha].
	var out := []
	for w in LISTA:
		for q: Array in LISTA[w]:
			if q[1] > de and q[1] <= ate:
				out.append([w, q])
	return out


# Onde cada peca fica no corpo: osso, ponto na pose de repouso, giro e escala.
const VESTE := {
	"2b": {
		eq_jato = [["chest", Vector3(0.0, 1.36, -0.20), Vector3(0, 180, 0), 1.0]],
		eq_botas = [["shin.L", Vector3(0.155, 0.30, -0.01), Vector3(0, 0, 0), 1.0], ["shin.R", Vector3(-0.155, 0.30, -0.01), Vector3(0, 0, 0), -1.0]],
		eq_scanner = [["chest", Vector3(0.185, 1.60, -0.03), Vector3(0, 0, -8), 1.0]],
		eq_omega = [["chest", Vector3(0.0, 1.30, -0.18), Vector3(0, 180, 0), 1.0]],
		eq_corrente = [["forearm.L", Vector3(0.300, 1.10, 0.05), Vector3(0, 0, 0), 1.0]],
		eq_campo = [["hips", Vector3(0.0, 0.98, 0.0), Vector3(0, 0, 0), 1.0]],
		eq_gemea = [["thigh.L", Vector3(0.20, 0.78, 0.0), Vector3(0, 90, 0), 1.0]],
	},
	"rex": {
		eq_sismo = [["hand.L", Vector3(1.015, 1.128, -0.034), Vector3(-14.2, 0, 9.9), 1.16], ["hand.R", Vector3(-1.015, 1.128, -0.034), Vector3(-14.2, 0, -9.9), -1.16]],
		eq_casca = [["uarm.L", Vector3(0.715, 2.067, -0.080), Vector3(-42.0, 88.6, -0.6), 1.15], ["uarm.R", Vector3(-0.712, 2.113, -0.087), Vector3(-37.2, -85.3, 0.7), -1.15]],
		eq_meteoro = [["shin.L", Vector3(0.38, 0.52, -0.04), Vector3(0, 0, 0), 1.0], ["shin.R", Vector3(-0.38, 0.52, -0.04), Vector3(0, 0, 0), -1.0]],
		eq_vulcao = [["chest", Vector3(-0.056, 1.894, -0.458), Vector3(8.0, -0.0, -6.0), 1.35]],
		eq_novas = [["chest", Vector3(0.075, 1.951, 0.434), Vector3(-6.5, -1.4, 1.4), 1.5]],
	},
	"lua": {
		eq_lamparina = [["Hips", Vector3(-0.21, 0.98, 0.10), Vector3(0, 0, 0), 1.0]],
		eq_nevoa = [["LeftLeg", Vector3(0.155, 0.38, -0.02), Vector3(0, 8, 0), 0.8], ["RightLeg", Vector3(-0.155, 0.38, -0.02), Vector3(0, -8, 0), -0.8]],
		eq_crescente = [["Spine2", Vector3(0.0, 1.50, -0.17), Vector3(0, 180, 0), 1.0]],
		eq_eterno = [["Hips", Vector3(0.0, 1.10, 0.13), Vector3(0, 0, 0), 1.0]],
		eq_carrasco = [["Head", Vector3(0.0, 1.70, 0.02), Vector3(0, 0, 0), 1.0]],
	},
	"paz": {
		eq_torreta = [["chest", Vector3(-0.19, 1.56, -0.07), Vector3.ZERO, 1.0]],
		eq_reparo = [["chest", Vector3.ZERO, Vector3.ZERO, 1.0]],
		eq_tanque = [["chest", Vector3(0.0, 1.46, -0.235), Vector3(0, 180, 0), 0.85]],
		eq_punho = [["forearm.L", Vector3(0.274, 1.10, -0.050), Vector3(-15, 0, 3), 0.62]],
	},
}


static func veste(id: String) -> Array:
	for w in VESTE:
		if id in VESTE[w]:
			return VESTE[w][id]
	return []
