class_name Gallery
extends Node3D
## Galeria: cartoes 2D, modelo grande em 3D e animacoes reais do jogo.

const TABS := [["criaturas", "Criaturas"], ["bosses", "Bosses"], ["itens", "Itens"], ["natureza", "Natureza"], ["estruturas", "Estruturas"], ["musicas", "Músicas"]]
const HERO := [["idle", "Parada"], ["run", "Correr"], ["aimrun", "Correr mirando"], ["side", "Andar de lado"], ["back", "Recuar mirando"], ["jump", "Pular"], ["djump", "Pulo duplo"], ["land", "Cair e aterrissar"], ["dash", "Impulso"], ["fire", "Atirar (Faísca)"], ["lance", "Arpão de Luz"], ["star", "Estrela Cadente"], ["hurt", "Levar dano"], ["dead", "Morrer"], ["dress", "Vestir todos os itens"]]
const LUA := [["idle", "Parada"], ["walk", "Andar"], ["run", "Correr"], ["rush", "Disparar (Shift)"], ["fire", "Combo da espada"], ["djump", "Mergulho com a espada"], ["ray", "Raio de Sangue"], ["star", "Domínio de Sangue"], ["jump", "Pular"], ["land", "Cair e aterrissar"], ["hurt", "Levar dano"], ["dead", "Morrer"], ["dress", "Vestir todos os itens"]]
const REX := [["idle", "Parado"], ["walk", "Andar"], ["run", "Galopar"], ["fire", "Combo de socos"], ["leap", "Salto do Titã"], ["jump", "Pular"], ["land", "Cair e aterrissar"], ["stone", "Pedrada"], ["star", "Super Nova"], ["hurt", "Levar dano"], ["dead", "Morrer"], ["dress", "Vestir todos os itens"]]
const PAZ := [["idle", "Parado"], ["run", "Correr"], ["aimrun", "Correr mirando"], ["fire", "Canhão Pacificador"], ["lance", "Soco-foguete"], ["fly", "Voar"], ["jump", "Pular"], ["land", "Cair e aterrissar"], ["hurt", "Levar dano"], ["dead", "Morrer"], ["dress", "Vestir todos os itens"]]
const K9_ := [["mech", "Transformação"], ["mechwalk", "Andar"], ["mechfire", "Canhão"], ["mechsnipe", "Sniper gigante"], ["mechboom", "Explosão final"]]
const FOE := [["idle", "Parado"], ["run", "Correr"], ["spawn", "Surgir"], ["wind", "Atacar"], ["stagger", "Levar dano"], ["freeze", "Congelado"], ["dead", "Morrer"]]
const MOVES := {
	carrasco = [["golpe_pisa", "Pisão", 0], ["golpe_corrente", "Varrida de corrente", 0], ["golpe_carruagem", "Giro da carruagem", 0], ["golpe_clava", "Clava no chão", 0], ["golpe_lado", "Varrida de clava", 0], ["golpe_roda", "Arremessar roda", 0], ["ajoelha", "Cair de joelhos", 0], ["ajoelhado", "Pescoço exposto", 0]],
	alvorn = [["mordida", "Mordida", 0], ["pata_e", "Patada", 0], ["rabada", "Rabada", 0], ["sopro", "Sopro branco", 0], ["empurra", "Bater as asas", 0], ["giro", "Giro de fogo", 1], ["ruge", "Rugido", 0], ["voa", "Voar", 0], ["rasante", "Rasante", 0], ["caido", "Caído", 0], ["enrolado", "Dormir na espada", 0], ["rende", "Render-se", 0], ["encara", "Encarar", 0], ["vira_e", "Virar à esquerda", 0], ["vira_d", "Virar à direita", 0], ["vira_costas", "Virar de costas", 0], ["salto", "Salto", 0], ["chicote", "Chicote de pescoço", 0], ["asa", "Golpe de asa", 0], ["recua", "Recuar", 0], ["morre", "Cair", 0]],
	colosso = [["stomp", "Pisão", 0], ["beam", "Raio do núcleo", 0], ["rain", "Chuva de rochas", 0], ["leap", "Salto", 1], ["spin", "Giro de raios", 1]],
	soberana = [["chicote", "Chicotada", 0], ["varrida", "Varrida rasteira", 0], ["cuspe", "Cuspe de veneno", 0], ["raizes", "Raízes", 0], ["estilingue", "Estilingue", 0], ["acoite", "Açoite", 1], ["enxurrada", "Enxurrada de veneno", 1], ["mordida", "Mordida", 1]],
	yeti = [["swipe", "Patada", 0], ["slam", "Soco no chão", 0], ["throw", "Arremessar gelo", 0], ["leap", "Salto", 0], ["spikes", "Estacas de gelo", 1], ["breath", "Sopro gelado", 1], ["rush", "Investida", 1], ["frenzy", "Frenesi", 1]],
	tubarao = [["swipe", "Patada", 0], ["bite", "Bocada", 0], ["slam", "Soco no chão", 0], ["tide", "Paredes de água", 0], ["leap", "Salto", 0], ["dive", "Mergulho da barbatana", 0], ["geysers", "Gêiseres", 1], ["rush", "Investida", 1], ["frenzy", "Frenesi", 1]],
	urso = [["swipe", "Patada", 0], ["slam", "Soco no chão", 0], ["breath", "Sopro de fogo", 0], ["spikes", "Pilares de fogo", 0], ["leap", "Salto", 0], ["skip", "Pulo com leque de fogo", 0], ["rush", "Investida", 0], ["whirl", "Redemoinho", 0], ["meteor", "Chuva de brasas", 1], ["frenzy", "Frenesi", 1]],
	draco = [["bite", "Bocada", 0], ["claw", "Patada dupla", 0], ["tail", "Giro da cauda", 0], ["charge", "Investida", 0], ["breath", "Jato de sangue", 0], ["globs", "Cuspir sangue", 0], ["rain", "Chuva de sangue", 1]],
	rei = [["corte", "Corte", 0], ["volta", "Corte de volta", 0], ["martelo", "Golpe de cima", 0], ["estocada", "Estocada", 0], ["subida", "Corte de baixo para cima", 0], ["queda", "Espada caindo", 0], ["xis", "Corte em X", 0], ["giro", "Giro duplo", 0], ["salto", "Salto com a espada", 0], ["recuo", "Recuo cortando", 0], ["kirito", "Postura do primeiro golpe", 0], ["saque", "Trocar a pegada", 0], ["raio", "Raio de sangue", 0], ["ceu", "Colunas do céu", 0], ["capa", "Arrancar a capa", 0], ["joelho", "Ajoelhar", 0], ["erguer", "Levantar", 0]],
	apex = [["combo", "Direto, cruzado, gancho e ascendente", 0], ["gancho", "Esquiva e gancho", 0], ["voadora", "Joelhada voadora", 0], ["giro", "Costas da mão", 0], ["arranco", "Soco em disparada", 0], ["salto", "Soco do alto", 0], ["esquiva", "Desviar do tiro", 0], ["chute", "Chute frontal", 1], ["varrida", "Chute rodado", 1], ["martelo", "Martelo", 1], ["pisao", "Pisões", 1], ["rajada", "Rajada de socos", 1]],
	verme = [["breath", "Sopro de fogo", 0], ["erupt", "Erupção", 0], ["spew", "Cuspir magma", 0], ["fissure", "Fissura", 1], ["ring", "Anel de fogo", 1]],
}
const FAR := {paz = 4.4, k9 = 21.0, carniceiro = 4.8, farejador = 6.6, beta = 5.4, apex = 13.0, goblin = 4.4, verme_neve = 36.0, rei = 28.0, hero = 3.9, lua = 5.0, rex = 7.0, rasgador = 4.6, cuspidor = 4.2, planador = 4.6, bruto = 10.5, colosso = 25.0, soberana = 23.0, yeti = 21.0, tubarao = 25.0, urso = 22.0, leviata = 24.0, ermitao = 9.0, tubarinho = 6.6, tamarutaca = 6.4, verme = 23.0, crocodilo = 7.4, hipopotamo = 10.2, javali = 5.0, escorpiao = 7.6, gaviao = 5.2, larva = 19.0, lobo = 4.8, carneiro = 6.4, medusa = 5.2, caranguejo = 8.8, louva = 6.2, arraia = 7.4, queimado = 4.6, vespa = 5.6, sorriso = 20.0, draco = 34.0, carrasco = 54.0, alvorn = 42.0, gargula = 9.0, ginete = 8.0, padre = 7.0, ogro = 11.0, espadachim = 7.6, vazio = 4.8, mimico = 5.6}
# id, nome, arquivo, parte, planeta das cores
const NATURE := [
	["tree_a", "Copada do Sussurro", 0], ["tree_b", "Copada alta", 0], ["tree_c", "Pinheiro alienígena", 1], ["tree_e", "Árvore seca", 0],
	["tree_f", "Salgueiro de luz", 0], ["tree_g", "Bétula dourada", 1], ["tree_h", "Árvore de cristal", 1], ["tree_i", "Palmeira torta", 2], ["tree_j", "Árvore garrafa", 2], ["tree_k", "Acácia chata", 2], ["tree_l", "Árvore lanterna", 3], ["tree_m", "Bambu rubro", 3],
	["giga_a", "Colosso Rubro", 3], ["giga_b", "Agulha Rubra", 3], ["giga_c", "Guarda-céu", 3], ["tree_d", "Cogumelo gigante", 0],
	["natureza/cacto", "Cacto", 2], ["natureza/toco", "Toco", 0], ["log", "Tronco oco", 0], ["natureza/costela", "Costela antiga", 2], ["natureza/cranio", "Crânio antigo", 2], ["natureza/gelo", "Cristal de gelo", 1],
	["rocks/cliff0", "Paredão", 0], ["rocks/cliff1", "Mesa de pedra", 3], ["rocks/spire", "Agulha de pedra", 1], ["rocks/r2", "Rocha", 2], ["arch/arch", "Arco de pedra", 3],
	["bush", "Arbusto", 0], ["fern", "Samambaia", 0], ["flower", "Flores", 0], ["shroom", "Cogumelos", 0], ["tall", "Capim alto", 0], ["reeds", "Juncos", 0], ["drybush", "Arbusto seco", 2], ["drygrass", "Capim seco", 2],
	["taioba", "Folha gigante", 0], ["sino", "Flor sino", 0], ["trevo", "Trevo", 0], ["baga", "Arbusto de bagas", 1], ["geada", "Planta de geada", 1], ["cristais", "Cristais do chão", 1], ["aloe", "Babosa", 2], ["pera", "Cacto pera", 2], ["rolante", "Planta rolante", 2], ["espiral", "Espiral", 3], ["urna", "Planta urna", 3], ["tree_p", "Árvore queimada", 3], ["tree_q", "Árvore em chamas", 3], ["tree_r", "Árvore de lava", 3], ["tree_s", "Tronco branco", 3], ["rochas9/laje", "Laje", 0], ["rochas9/feixe", "Feixe de pedra", 1], ["rochas9/chamine", "Chaminé", 2], ["rochas9/mesa", "Mesa baixa", 5], ["rochas9/rachada", "Pedra rachada", 0], ["rochas9/basalto", "Basalto", 3], ["rochas9/presa", "Presa de pedra", 1], ["rochas9/furada", "Pedra furada", 4], ["rochas9/matacao", "Matacão", 2], ["tree_n", "Mangue", 4], ["tree_o", "Árvore coral", 4], ["alga", "Alga", 4], ["anemona", "Anêmona", 4], ["estrela", "Estrela-do-mar", 4], ["coral", "Coral de terra", 3], ["brasinha", "Brasinha", 3]]
const BUILD := [["reino/jura", "A Jura", "Cem metros de lâmina fincados no alto do monte, presos por quatro correntes. Alguém dorme enrolado nela. Reino do Juramento."], ["reino/castelo", "Castelo de Alvorada", "O castelo do rei que jurou primeiro. Guarda o primeiro sino. Reino do Juramento."], ["reino/catedral", "Catedral das Treze Velas", "Os padres ainda rezam. Guarda o segundo sino. Reino do Juramento."], ["reino/arvore", "Árvore Branca", "Na fonte aos pés dela a água cura. Reino do Juramento."], ["reino/torre", "Torre do Mago", "Ninguém desce de lá há muito tempo. Reino do Juramento."], ["reino/cemiterio", "Cemitério de dragões", "Sete crânios. Todos irmãos do último. Reino do Juramento."], ["reino/vila", "Vila abandonada", "As mesas ainda estão postas. Reino do Juramento."], ["reino/portao", "Portão do Reino", "A primeira coisa que se vê ao chegar. Reino do Juramento."], ["reino/ponte", "Ponte do desfiladeiro", "Aguenta até o Carrasco. Reino do Juramento."], ["reino/sino", "Campanário", "Três badaladas abrem a névoa. Reino do Juramento."], ["reino/carruagem", "Carruagem Perdida", "Aparece em outros mundos depois do primeiro final. Guarda uma Lasca da Jura."], ["reino/carrosino", "Carruagem do sino", "O Carrasco arrasta esta. O terceiro sino vai nela. Reino do Juramento."], ["reino/arca", "Arca", "Todo baú do Reino é assim. Algumas respiram."], ["reino/reicaido", "Rei caído", "Reino do Juramento."], ["reino/ajoelhado", "Cavaleiro ajoelhado", "Morreu esperando a ordem de levantar. Reino do Juramento."], ["reino/carroca", "Carroça quebrada", "Reino do Juramento."], ["reino/gaiola", "Gaiola", "Reino do Juramento."], ["reino/estandarte", "Estandarte", "Reino do Juramento."], ["reino/poste", "Poste de runas", "Acende quando alguém passa. Reino do Juramento."], ["reino/muroq", "Muro quebrado", "Reino do Juramento."], ["reino/cova", "Cova aberta", "Reino do Juramento."], ["reino/espada", "Uma das mil espadas", "Cada guerreiro que jurou deixou a sua. Caem do céu quando Alvorn ruge."], ["antena", "Satélite da Atlas", "Aparece caído em alguns mundos. O pet Satélite ou o R34 consertam em um minuto e meio, com hordas atacando. Pronto, mostra todos os baús do mapa."], ["sucata", "Protetor quebrado", "10% de chance de aparecer em cada mundo, menos no último. O pet Satélite ou o R34 consertam em 2 minutos. De pé, ele luta por você e libera o Protetor da Paz e a Terra."], ["capsula", "Cápsula do K-9", "É o próprio K-9 dobrado: cada placa da casca vira uma parte dele. Cai do céu quando o Protetor chama."], ["terra/eiffel", "Torre de ferro", "Ainda de pé. Ninguém sabe como. Construção gigante da Terra."], ["terra/liberdade", "A mulher da tocha", "Metade dela ficou no chão. Construção gigante da Terra."], ["terra/cristo", "Os braços abertos", "Um braço caiu. O outro continua chamando. Construção gigante da Terra."], ["terra/quarteirao", "Quarteirão partido", "Prédios abertos ao meio, com os andares à mostra. Construção gigante da Terra."], ["terra/tombado", "Prédio tombado", "Caiu inteiro, sem quebrar as janelas de um lado. Construção gigante da Terra."], ["terra/torre_relogio", "Torre do relógio", "Parou na mesma hora em todas as faces. Construção gigante da Terra."], ["terra/viaduto", "Viaduto", "Leva até onde a rua acaba. Construção gigante da Terra."], ["portal", "Teleporte da Atlas", "Fica na estação e abre depois de cinco finais. Leva a estação inteira para outro planeta. A conta vai para você."], ["totem_desafio", "Totem do Desafio", "Aparece em alguns mundos. Quem aceita enfrenta o chefe em dobro e leva dois itens."], ["totem_ganancia", "Totem da Ganância", "Aparece em alguns mundos. Chama dez das feras mais fortes. Vença todas e ele quebra e paga um lendário."], ["pod", "Cápsula de suprimentos", "Igual em todos os mundos. Guarda um item."], ["bigpod", "Cápsula dourada", "Mais cara, com itens melhores."], ["nave_negra", "Cápsula negra", "Para agentes maiores. A Criança da Lua desce nela."], ["maos/mao_vila", "Mão da vila", "Construção gigante. Achada em Mar das Mil Ilhas."], ["maos/mao_rachada", "Mão rachada", "Construção gigante. Achada em Mar de Areia."], ["titas/acorrentado", "Mão acorrentada", "Construção gigante. Achada em Mata do Sussurro."], ["titas/toco_mae", "Toco mãe", "Construção gigante. Achada em Mata do Sussurro."], ["titas/aneis", "Anéis de runas", "Construção gigante. Achada em Mata do Sussurro."], ["titas/anfiteatro", "Anfiteatro afundado", "Construção gigante. Achada em Mata do Sussurro."], ["titas/fetal", "Gigante adormecido", "Construção gigante. Achada em Mar de Areia."], ["titas/rei", "Rei morto na montanha", "Construção gigante. Achada em Ermo Branco."], ["titas/espada", "Espada do rei", "Construção gigante. Achada em Ermo Branco."], ["titas/fortaleza", "Fortaleza", "Construção gigante. Achada em Ermo Branco."], ["titas/ossada", "Ossada", "Construção gigante. Achada em Ermo Branco."], ["titas/agulhas", "Agulhas de pedra", "Construção gigante. Achada em Mar das Mil Ilhas."], ["titas/relogio", "Relógio de sol", "Construção gigante. Achada em Mar de Areia."], ["titas/rosto", "Rosto soterrado", "Construção gigante. Achada em Mar de Areia."], ["titas/piramide", "Pirâmide", "Construção gigante. Achada em Mar de Areia."], ["titas/orgao", "Órgão de basalto", "Construção gigante. Achada em Planalto Rubro."], ["titas/portal", "Portal", "Construção gigante. Achada em Planalto Rubro."], ["titas/aqueduto", "Aqueduto", "Construção gigante. Achada em Planalto Rubro."], ["titas/ancora", "Âncora", "Construção gigante. Achada em Mar das Mil Ilhas."], ["titas/arcoes", "Montanha dos arcos", "Construção gigante. Achada em Mata do Sussurro."], ["titas/elmo", "Elmo do rei", "Construção gigante. Achada em Ermo Branco."], ["titas/olho", "Templo do olho", "Construção gigante. Achada em Mar de Areia."], ["titas/dragoneira", "Dragoneira", "Construção gigante. Achada em Planalto Rubro."], ["titas/forja", "Forja", "Construção gigante. Achada em Planalto Rubro."], ["titas/raizes", "Raízes de pedra", "Construção gigante. Achada em Mar das Mil Ilhas."], ["titas/tridente", "Tridente", "Construção gigante. Achada em Mar das Mil Ilhas."], ["titas/zigurate", "Zigurate", "Construção gigante. Achada em Deserto de Sangue."], ["titas/torreira", "Torres da ponte", "Construção gigante. Achada em Deserto de Sangue."], ["titas/ponte_rubra", "Ponte rubra", "Construção gigante. Achada em Deserto de Sangue."], ["titas/lascas", "Lascas inclinadas", "Construção gigante. Achada em Deserto de Sangue."], ["titas/redoma", "Redoma da Atlas", "Construção gigante. Achada em Deserto de Sangue."], ["maravilhas/cabana0", "Cabana de palha 1", "Vila do Mar de Areia."], ["maravilhas/cabana1", "Cabana de palha 2", "Vila do Mar de Areia."], ["maravilhas/cabana2", "Cabana de palha 3", "Vila do Mar de Areia."], ["maravilhas/cabana3", "Cabana de palha 4", "Vila do Mar de Areia."], ["maravilhas/varal", "Varal de cabaças", "Vila do Mar de Areia."], ["maravilhas/pote", "Pote de barro", "Vila do Mar de Areia."], ["maravilhas/portalq0", "Portal inclinado", "Ruína dentro da água, no Mar das Mil Ilhas."], ["maravilhas/portalq1", "Portal quebrado", "Ruína dentro da água, no Mar das Mil Ilhas."], ["maravilhas/poco0", "Buraco sem fundo", "Quem cai não volta. Existe em todos os planetas."], ["colonia/predio0", "Prédio inclinado", "Colônia soterrada da Atlas, no Deserto de Sangue."], ["colonia/domo", "Domo rachado", "Colônia soterrada da Atlas, no Deserto de Sangue."], ["colonia/modulos", "Módulos", "Colônia soterrada da Atlas, no Deserto de Sangue."], ["colonia/corredor", "Corredor", "Colônia soterrada da Atlas, no Deserto de Sangue."], ["colonia/antena", "Torre de antena", "Colônia soterrada da Atlas, no Deserto de Sangue."], ["colonia/prato", "Prato de sinal", "Colônia soterrada da Atlas, no Deserto de Sangue."], ["colonia/pontas", "Pontas soterradas", "Colônia soterrada da Atlas, no Deserto de Sangue."], ["colonia/painel", "Painel caído", "Colônia soterrada da Atlas, no Deserto de Sangue."], ["corpos/corpo00", "Cremado 1", "Eles brincaram até tarde da noite."], ["corpos/corpo01", "Cremado 2", "Eles brincaram até tarde da noite."], ["corpos/corpo02", "Cremado 3", "Eles brincaram até tarde da noite."], ["corpos/corpo03", "Cremado 4", "Eles brincaram até tarde da noite."], ["corpos/corpo04", "Cremado 5", "Eles brincaram até tarde da noite."], ["corpos/corpo05", "Cremado 6", "Eles brincaram até tarde da noite."], ["corpos/corpo06", "Cremado 7", "Eles brincaram até tarde da noite."], ["corpos/corpo07", "Cremado 8", "Eles brincaram até tarde da noite."], ["corpos/corpo08", "Cremado 9", "Eles brincaram até tarde da noite."], ["corpos/corpo09", "Cremado 10", "Eles brincaram até tarde da noite."], ["corpos/corpo10", "Cremado 11", "Eles brincaram até tarde da noite."], ["corpos/corpo11", "Cremado 12", "Eles brincaram até tarde da noite."], ["corpos/corpo12", "Cremado 13", "Eles brincaram até tarde da noite."], ["corpos/corpo13", "Cremado 14", "Eles brincaram até tarde da noite."], ["corpos/corpo14", "Cremado 15", "Eles brincaram até tarde da noite."], ["corpos/corpo15", "Cremado 16", "Eles brincaram até tarde da noite."], ["corpos/corpo16", "Cremado 17", "Eles brincaram até tarde da noite."], ["corpos/corpo17", "Cremado 18", "Eles brincaram até tarde da noite."], ["corpos/corpo18", "Cremado 19", "Eles brincaram até tarde da noite."], ["corpos/corpo19", "Cremado 20", "Eles brincaram até tarde da noite."], ["berco", "Cápsula do Protetor", "Traz o Protetor da estação. Abre em quatro pétalas, e o visor dele acende antes do primeiro passo."], ["nave", "Cápsula da 2B", "Leva a 2B da estação até o chão. O Rex vai na queda livre mesmo."], ["pod0", "Baú: Mata", "Só nas cavernas de Mata do Sussurro."], ["bigpod0", "Baú ancestral: Mata", "Mais caro, com itens melhores."], ["pod1", "Baú: Gelo", "Só nas cavernas de Ermo Branco."], ["bigpod1", "Baú ancestral: Gelo", "Mais caro, com itens melhores."], ["pod2", "Baú: Areia", "Só nas cavernas de Mar de Areia."], ["bigpod2", "Baú ancestral: Areia", "Mais caro, com itens melhores."], ["pod3", "Baú: Magma", "Só nas cavernas de Planalto Rubro."], ["bigpod3", "Baú ancestral: Magma", "Mais caro, com itens melhores."], ["pod4", "Baú: Mar", "Só nas cavernas de Mar das Mil Ilhas."], ["bigpod4", "Baú ancestral: Mar", "Mais caro, com itens melhores."], ["pod5", "Baú: Sangue", "Só nas cavernas de Deserto de Sangue."], ["bigpod5", "Baú ancestral: Sangue", "Mais caro, com itens melhores."], ["obelisk", "Obelisco", "Aceita três oferendas e depois se parte."], ["temple0", "Portal 1", "Portal de Mata do Sussurro. Desperta o boss."], ["temple1", "Portal 2", "Portal de Ermo Branco. Desperta o boss."], ["temple2", "Portal 3", "Portal de Mar de Areia. Desperta o boss."], ["temple3", "Portal 4", "Portal de Planalto Rubro. Desperta o boss."], ["temple4", "Portal 5", "Portal de Mar das Mil Ilhas. Desperta o boss."], ["temple5", "Portal 6", "Portal de Deserto de Sangue. Desperta o boss."], ["rib", "Costela de templo", "Resto de outra ruína. Pode ser destruída, mas cada uma que cai avança a fase do tempo em 1."]]

var world := World.new(0, 5)
var cam := Camera3D.new()
var id := ""
var cat := ""
var anim := ""
var thing: Node3D
var foe: Foe
var hero: Player
var doll: Player          # alvo invisivel dos inimigos
var t := 0.0
var last := -1.0
var turn_ := 0.6
var tilt := 0.18
var zoom := 1.0
var reach := 4.0
var focus := Vector3.UP
var spin := true
var shift := 0.081
var ui: Menu
var info: VBoxContainer
var phase2 := false


func _ready() -> void:
	process_mode = PROCESS_MODE_PAUSABLE
	add_child(world)
	world.studio()
	cam.fov = 40
	cam.far = 2600
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(cam)
	Lib.ink(cam)
	doll = person()
	doll.process_mode = PROCESS_MODE_DISABLED
	doll.visible = false
	doll.collision_layer = 0
	doll.frozen = true
	cam.make_current()
	pick("hero")


func person(who := "2b") -> Player:
	var p := Elenco.born(who)
	p.bot = true
	add_child(p)
	return p


static func list(tab: String) -> Array:
	match tab:
		"criaturas": return [["hero", "2B"], ["rex", "Rex"]] + ([["lua", "Criança da Lua"]] if Elenco.open("lua") else []) + ([["paz", "Protetor da Paz"], ["k9", "Defensor K-9"]] if Elenco.open("paz") else []) + Foe.KINDS.keys().filter(func(k): return k not in ["corda", "para_raio"]).map(func(k): return [k, Foe.KINDS[k].nome]) + Critters.NAMES.keys().map(func(k): return ["vida_" + k, Critters.NAMES[k]])
		"bosses": return Boss.INFO.keys().filter(func(k): return k not in ["rei", "alvorn", "carrasco"] or Conta.knows(k)).map(func(k): return [k, Boss.INFO[k].t])
		"itens": return Items.ALL.keys().map(func(k): return ["item_" + k, Items.ALL[k].n])
		"musicas": return Toca.open().map(func(k): return ["disco_" + k, Toca.title(k)])
		"natureza": return NATURE.map(func(q): return [q[0], q[1]])
	return BUILD.map(func(q): return [q[0], q[1]])


func about() -> Array:
	## Nome, texto e animacoes do que esta em cena.
	if id == "hero":
		return ["2B", "Sucateira do vazio. Tiro rápido, arpão de luz e um impulso invencível.", HERO]
	if id == "rex":
		return ["Rex", "Titã de magma. Combo de socos, pedrada, salto carregado e um sol particular.", REX]
	if id == "paz":
		return ["Protetor da Paz", "Robô de escolta da Atlas. Tiro pesado, soco com foguete, voo e um mecha que cai do céu.", PAZ]
	if id.begins_with("disco"):
		var k := id.trim_prefix("disco").trim_prefix("_")
		if k == "":
			return ["Toca-discos", "Escolha um disco. Ele sai da capa, desce no prato e a agulha faz o resto.", []]
		return [Toca.title(k), Toca.LIST[k][1], [["toca", "Tocar"], ["para", "Guardar o disco"]]]
	if id == "k9":
		return ["Defensor K-9", "O mecha do Protetor da Paz. Canhão, sniper gigante e um minuto de estrago.", K9_]
	if id == "lua":
		return ["Criança da Lua", "Ninguém sabe de onde veio. Carrega a espada do Rei de Sangue nas costas e um céu inteiro dentro do peito.", LUA]
	if id in Foe.KINDS:
		var k: Dictionary = Foe.KINDS[id]
		var a := FOE.duplicate()
		if id == "bruto":
			a = [FOE[0], FOE[1], ["spawn", "Bater no peito"], ["slam", "Soco no chão"], ["charge", "Investida"], FOE[4], FOE[5], FOE[6]]
		if id == "planador" or "fly" in k:
			a[0] = ["idle", "Pairar"]
			a[1] = ["run", "Voar"]
		if "moves" in k:
			a = a.filter(func(q): return q[0] != "wind")
			for i in k.moves.size():
				a.insert(3 + i, [k.moves[i][0], k.moves[i][3]])
		if id == "verme_neve":
			a = [["idle", "Correndo"], ["leap", "Salto"], ["bite", "Mordidas em série"], ["freeze", "Congelado"], ["dead", "Morrer"]]
		if id == "larva":
			a = [["idle", "Erguida"], ["leap", "Salto da areia"], ["spew", "Cuspir pedras"], ["freeze", "Congelada"], ["dead", "Morrer"]]
		return [k.nome, "Vida %d   ·   Dano %d   ·   Velocidade %.1f" % [k.hp, k.dmg, k.speed], a]
	if id in Boss.INFO:
		var a := [["idle", {verme = "Nadar sob a areia"}.get(id, "Parado")]]
		if id in ["colosso", "yeti", "tubarao", "urso", "draco", "soberana", "apex", "carrasco", "alvorn"]:
			a.append(["run", "Andar"])
		for q in MOVES[id]:
			if id == "alvorn" and q[0] in Alvorn.NOVOS and q[0] not in Olhos.ficha(id).get("anim", {}):
				continue
			a.append([q[0], q[1] + ("  (fúria)" if q[2] else "")])
		return [Boss.INFO[id].t, Boss.INFO[id].s, a + ([["rage", "Entrar em fúria"], ["dead", "Morrer"]] if id != "rei" else [["dead", "Morrer"]])]
	if id.begins_with("vida_"):
		return [Critters.NAMES[id.substr(5)], "Vive a vida dela no cenário e não ataca ninguém. Qualquer dano e ela some numa nuvenzinha.", {vida_ave = [["idle", "Pousado"], ["fly", "Voar"]], vida_sapo = [["idle", "Parado"], ["fly", "Pular"]]}.get(id, [["idle", "Andar"]]) + [["pop", "Sumir"]]]
	if id.begins_with("item_"):
		var it: Dictionary = Items.ALL[id.substr(5)]
		return [it.n, "%s\n%s." % [Items.TIER_NAME[it.t], it.d], []]
	for q in NATURE:
		if q[0] == id:
			var falls: bool = id.begins_with("tree") or id.begins_with("giga") or id.ends_with("cacto")
			return [q[1], World.BIOMES[q[2]].name, [["idle", "Em pé"], ["fall", "Cair"]] if falls else []]
	for q in BUILD:
		if q[0] == id:
			return [q[1], q[2], [["idle", "Fechada"], ["open", "Abrir"]] if id == "reino/arca" else {antena = [["idle", "Desligado"], ["open", "Abrir as pétalas"]], portal = [["idle", "Desligado"], ["open", "Ligado"]], pod = [["idle", "Fechado"], ["open", "Abrir"]], capsula = [["idle", "Fechada"], ["open", "Abrir"]], berco = [["idle", "Fechada"], ["open", "Abrir"]], nave = [["idle", "Fechada"], ["open", "Abrir"]], nave_negra = [["idle", "Fechada"], ["open", "Abrir"]], bigpod = [["idle", "Fechado"], ["open", "Abrir"]], obelisk = [["idle", "Inteiro"], ["break", "Quebrar"]], temple0 = [["idle", "Adormecido"], ["charge", "Carregar"], ["done", "Portal aberto"]], temple1 = [["idle", "Adormecido"], ["charge", "Carregar"], ["done", "Portal aberto"]], temple2 = [["idle", "Adormecido"], ["charge", "Carregar"], ["done", "Portal aberto"]], temple3 = [["idle", "Adormecido"], ["charge", "Carregar"], ["done", "Portal aberto"]], temple4 = [["idle", "Adormecido"], ["charge", "Carregar"], ["done", "Portal aberto"]], temple5 = [["idle", "Adormecido"], ["charge", "Carregar"], ["done", "Portal aberto"]]}.get(id.rstrip("01234"), [])]
	return [id, "", []]


func pick(who: String) -> void:
	var same := who.begins_with("disco") and deck() != null      # o toca-discos fica onde esta
	id = who
	if not same:
		zoom = 1.0
		turn_ = 0.6
		tilt = 0.18
	if who.begins_with("disco") and not same:
		turn_ = 0.34
		tilt = 0.46
	var a: Array = about()[2]
	play({verme = "breath", portal = "open"}.get(id, a[0][0] if a else "idle"))
	focus = aim()
	if ui:
		detail()


func deck() -> Toca:
	if thing and is_instance_valid(thing) and thing.get_child_count() and thing.get_child(0) is Toca:
		return thing.get_child(0)
	return null


func wipe() -> void:
	for n in [thing, foe, hero]:
		if n and is_instance_valid(n):
			n.queue_free()
	thing = null
	foe = null
	hero = null
	for n in get_children():
		if n is Orb or n is Shard or n is Fall or n is Star:
			n.queue_free()
	for n in world.get_children():
		if n is Fall:
			n.queue_free()
	Fx.clear()
	Vfx.clear()


func play(a: String) -> void:
	anim = a
	t = 0.0
	last = -1.0
	phase2 = false
	if id.begins_with("disco") and deck():
		deck().put(id.trim_prefix("disco").trim_prefix("_") if a != "para" else "")
		return
	for q in MOVES.get(id, []):
		if q[0] == a and q[2]:
			phase2 = true
	if id != "rei" and foe and is_instance_valid(foe) and not foe.dead and foe.kind == id and a != "dead" and (not foe is Boss or a != "rage" and (phase2 or not (foe as Boss).raged)):
		begin()
		return
	if hero and is_instance_valid(hero) and hero.alive and Elenco.who(hero) == cast() and (id == "k9") == (hero is Paz and (hero as Paz).giant()) and id in ["hero", "rex", "lua", "paz", "k9"] and a not in ["dead", "idle"]:
		return
	build()


func cast() -> String:
	return {hero = "2b", k9 = "paz"}.get(id, id)


func build() -> void:
	wipe()
	spin = true
	if id in ["hero", "rex", "lua", "paz", "k9"]:
		hero = person(cast())
		if id == "k9":
			(hero as Paz).mount()
		cam.make_current()
		reach = FAR[id]
		spin = false
	elif id in Foe.KINDS or id in Boss.INFO:
		if id in Boss.INFO:
			var b := Boss.born(id)
			b.rise(id, 1.0, doll, Vector3.ZERO, 1.0)
			foe = b
		else:
			foe = Foe.born(id)
			foe.setup(id, 1.0, doll)
		doll.global_position = Vector3(0, 0, 9)
		add_child(foe)
		reach = FAR.get(id, 4.4 * foe.size)
		spin = false
		begin()
	else:
		thing = Node3D.new()
		add_child(thing)
		still()
	focus = aim()


func begin() -> void:
	if foe is Rei:
		(foe as Rei).on_show(anim)
		return
	foe.demo = anim if not foe.boss else (anim if anim not in ["idle", "run", "rage", "dead"] else "")
	if not foe.boss and foe.state in ["wind", "hit"]:
		foe.go("chase")
	if foe is Sangue and anim == "spawn":
		foe.demo = ""
		(foe as Sangue).birth()
	if foe.boss and foe.state not in ["spawn", "rage", "chase"]:
		var b: Boss = foe
		b.hum.stop()
		b.waves.clear()
		b.rig.raise_leg = -1
		b.go("chase" if foe.kind != "verme" else "sink")
	if foe.boss and (phase2 or anim == "rage") and not (foe as Boss).raged:
		foe.hp = foe.full * 0.45


func still() -> void:
	var box := AABB()
	if id.begins_with("item_"):
		var m := Lib.item(thing, id.substr(5), 1.0, 2.2)
		box = m.mesh.get_aabb()
		m.position.y = box.size.length() * 0.8 - box.get_center().y
		box.position += m.position
	elif id.rstrip("012345") in ["pod", "bigpod", "obelisk", "temple"]:
		var o := Interact.new()
		o.type = id.rstrip("012345")
		o.look = int(id.right(1)) if ("pod" in id or "temple" in id) and id.right(1).is_valid_int() else -1
		thing.add_child(o)
		box = {pod = AABB(Vector3(-1, 0, -1), Vector3(2, 1.6, 2)), bigpod = AABB(Vector3(-1.5, 0, -1.5), Vector3(3, 2.4, 3)), obelisk = AABB(Vector3(-1, 0, -1), Vector3(2, 3, 2)), temple = AABB(Vector3(-7, 0, -7), Vector3(14, 11, 14))}[o.type]
		if anim == "charge":
			o.phase = "charge"
		elif anim == "done":
			o.phase = "done"
		elif anim == "open":
			later(0.6, o.open_lid.bind(["lente", "nucleo", "coroa", "relogio"].pick_random()))
		elif anim == "break":
			later(0.6, o.shatter)
	elif id.begins_with("disco"):
		var o := Toca.new()
		thing.add_child(o)
		box = AABB(Vector3(-1.9, 0.1, -1.6), Vector3(3.8, 2.7, 3.2))
		spin = false
		o.put(id.trim_prefix("disco").trim_prefix("_"))
	elif id == "antena":
		var o := Antena.new()
		o.stage_ = true
		thing.add_child(o)
		box = AABB(Vector3(-5, 0, -5), Vector3(10, 12.5, 10)) if anim == "open" else AABB(Vector3(-3.8, 0, -3.8), Vector3(7.6, 8.4, 7.6))
		if anim == "open":
			var w := o.create_tween()
			w.tween_method(o.open_up, 0.0, 1.0, 7.0)
			w.parallel().tween_property(o.lamp, "light_energy", 3.0, 7.0)
	elif id == "sucata":
		var o := Sucata.new()
		o.stage_ = true
		thing.add_child(o)
		box = AABB(Vector3(-0.9, 0, -0.8), Vector3(1.8, 1.5, 1.8))
	elif id == "capsula":
		var o := Casulo.new()
		o.stage_ = true
		o.shut_ = anim != "open"
		thing.add_child(o)
		box = AABB(Vector3(-2.3, 0, -2.3), Vector3(4.6, 5.0, 4.6))
	elif id == "portal":
		Teleporte.model(thing, anim == "open")
		box = AABB(Vector3(-5, 0, -5), Vector3(10, 7.1, 10))
	elif id.begins_with("totem_"):
		for q in ["base", "meio", "topo"]:
			Lib.crafted(thing, "world/totens", id.substr(6) + "_" + q, 0.55, 2.0, 2.4)
		box = AABB(Vector3(-1.5, 0, -1.5), Vector3(3.0, 4.2, 3.0))
	elif id == "berco":
		var o := Berco.new()
		thing.add_child(o)
		box = AABB(Vector3(-1.6, 0, -1.6), Vector3(3.2, 3.5, 3.2))
		if anim == "open":
			later(0.6, o.swing.bind(true))
	elif id in ["nave", "nave_negra"]:
		var o := Nave.new()
		o.black = id == "nave_negra"
		thing.add_child(o)
		box = AABB(Vector3(-1.4, 0, -1.4), Vector3(2.8, 3.4, 2.8)) if not o.black else AABB(Vector3(-2.0, 0, -2.0), Vector3(4.0, 5.4, 4.0))
		if anim == "open":
			later(0.6, o.swing.bind(true))
	elif id.begins_with("vida_"):
		pet = Critters.make(id.substr(5), thing)
		if pet.ms.size() > 1:
			pet.ms[0].visible = anim == "fly"
			pet.ms[1].visible = anim != "fly"
		var up_ := 0.5 if anim == "fly" or id == "vida_borboleta" else 0.0
		pet.n.position.y = up_
		pet.p = Vector3.UP * up_
		box = AABB(Vector3(-0.22, up_, -0.22), Vector3(0.44, 0.3, 0.44))
		if anim == "pop":
			var c := Critters.new()
			later(0.7, func():
				c.pop(pet)
				c.free())
	elif id == "nave":
		thing.add_child(Nave.new())
		box = Lib.parts("world/nave")["casco"].get_aabb()
	elif id.begins_with("maravilhas/") and id.get_slice("/", 1) in Lib.parts("world/obras"):
		box = Lib.crafted(thing, "world/obras", id.get_slice("/", 1), 0.2, 0.9 if "cabana" in id else 2.2, 2.4, 0.5).mesh.get_aabb()
	elif id in ["reino/jura", "reino/arca", "reino/espada", "reino/carruagem", "reino/carrosino"]:
		box = do_reino(id.get_slice("/", 1))
	elif id == "rib":
		box = Lib.crafted(thing, "world/obras", "costela", 0.25, 0.8, 2.4, 0.5).mesh.get_aabb()
	elif "/" in id and Titas.tem(Titas.nome(id)):
		var quem := Titas.nome(id)
		var b := 5 if quem.begins_with("col_") else 7 if id.begins_with("reino/") else 0
		for i in World.BIOMES.size():
			if quem in World.TITANS[World.BIOMES[i].name]:
				b = i
				break
		var w := World.new(b)
		var m := Lib.piece(thing, Titas.arquivo(quem), quem, w.ruin())
		box = m.mesh.get_aabb()
		if quem.begins_with("col_"):
			Maravilha.red(w, m.material_override)
			box = box.merge(Lib.parts(Titas.arquivo(quem))[quem + "__f"].get_aabb())
		elif quem.begins_with("poco"):
			# Visto de fora, em corte: a parede some do lado de ca e aparece o fundo.
			for q in ["__saia", "__raiz"]:
				Lib.piece(thing, Titas.arquivo(quem), quem + q, w.stone_mat() if q == "__saia" else w.ruin())
			for q: Node3D in thing.get_children():
				q.scale = Vector3.ONE * 0.4
				q.position.y = 14.5
			box = AABB(Vector3(-4, 0, -4), Vector3(8, 15, 8))
		Titas.vivo(thing, quem, w, true)
		if not quem.begins_with("poco"):
			for q: MeshInstance3D in thing.find_children("*", "MeshInstance3D", true, false):
				box = box.merge((thing.global_transform.affine_inverse() * q.global_transform) * q.get_aabb())
		if quem == "sino":
			# Pendurado na torre: a origem dele fica la em cima.
			for q: Node3D in thing.get_children():
				q.position.y += 3.3
			box.position.y += 3.3
		w.prints.free()
		w.sun.free()
		w.free()
	else:
		var b := 0
		for q in NATURE:
			if q[0] == id:
				b = q[2]
		if id.begins_with("titas/") or id.begins_with("maos/") or id.begins_with("terra/"):
			for i in World.BIOMES.size():
				if id.get_slice("/", 1) in World.TITANS[World.BIOMES[i].name]:
					b = i
					break
		elif id.begins_with("colonia/") or id.begins_with("corpos/"):
			b = 5
		elif id.begins_with("maravilhas/"):
			b = 4 if "portalq" in id else (0 if "poco" in id else 2)
		var w := World.new(b)
		for q in dress(w):
			var m := MeshInstance3D.new()
			m.mesh = q[0]
			m.material_override = q[1]
			thing.add_child(m)
			box = box.merge(q[0].get_aabb()) if box.has_volume() else q[0].get_aabb()
		if anim == "fall":
			var k: Dictionary = World.TREE.get(id.get_slice("/", 1) if "/" in id else id, World.TREE.padrao)
			var parts := looks_
			later(0.5, func():
				thing.visible = false
				var f := Fall.new()
				f.who = {t = Transform3D()}
				f.dir = Vector3.RIGHT.rotated(Vector3.UP, turn_ - 0.4)
				f.parts = parts
				f.tall = k.tall
				f.rad = k.rad
				f.leaf = Color(0.6, 0.5, 0.25) if id != "tree_d" else Color(0.95, 0.5, 0.68)
				world.add_child(f))
		w.prints.free()
		w.sun.free()
		w.free()
	reach = clampf(box.size.length() * (1.35 if not id.begins_with("item_") else 1.75), 0.35, 260)
	var eixo := box.get_center() * Vector3(1, 0, 1)
	if not id.begins_with("item_") and eixo.length() < box.size.length() * 0.10:
		eixo = Vector3.ZERO          # quase no meio: gira em volta da propria base
	focus_at = eixo + Vector3.UP * (box.get_center().y if box.position.y >= -0.3 else box.end.y * 0.5)


func do_reino(q: String) -> AABB:
	## As pecas do Reino que tem modelo proprio, com o tamanho de verdade.
	match q:
		"jura":
			thing.add_child(Jura.new())
		"arca":
			var o := Interact.new()
			o.type = "bigpod"
			o.look = 7
			thing.add_child(o)
			if anim == "open":
				later(0.6, o.open_lid.bind(["jura", "guizo", "aurora", "grimorio"].pick_random()))
			return AABB(Vector3(-1.1, 0, -0.9), Vector3(2.2, 1.7, 1.8))
		"espada":
			var e := (load("res://assets/world/reino41/espada_mil.glb") as PackedScene).instantiate() as Node3D
			e.rotation.x = PI / 2      # de pe, com a ponta no chao
			e.position.y = 1.83
			thing.add_child(e)
		_:
			thing.add_child((load("res://assets/world/reino41/%s.glb" % {carruagem = "carruagem_jaula", carrosino = "carruagem_sino"}[q]) as PackedScene).instantiate())
	var b := AABB()
	for m: MeshInstance3D in thing.find_children("*", "MeshInstance3D", true, false):
		var c := (thing.global_transform.affine_inverse() * m.global_transform) * m.get_aabb()
		b = b.merge(c) if b.has_volume() else c
	return b


var focus_at := Vector3.UP
var pet := {}


func alive() -> void:
	## Pequeno movimento dos bichinhos na vitrine.
	if not id.begins_with("vida_") or not is_instance_valid(thing) or not pet or pet.out:
		return
	var n: Node3D = pet.n
	if anim == "fly" or id == "vida_borboleta":
		pet.ms[0].set_instance_shader_parameter("phase", t * (24 if id == "vida_borboleta" else 17))
	if id == "vida_sapo" and anim == "fly":
		var k := fmod(t * 0.9, 1.0)
		pet.ms[0].visible = k < 0.5
		pet.ms[1].visible = k >= 0.5
		n.position.y = sin(minf(k * 2, 1) * PI) * 0.35
		n.rotation.x = lerpf(-0.6, 0.55, k * 2) if k < 0.5 else 0.0
	elif id in ["vida_lesma", "vida_caracol"]:
		n.scale = Vector3(1, 1 - sin(t * 3) * 0.06, 1 + sin(t * 3) * 0.12)
	elif id in ["vida_formiga", "vida_tatu"]:
		n.rotation.z = sin(t * 18) * 0.06


var looks_ := []


func later(s: float, f: Callable) -> void:
	var n := thing.create_tween()
	n.tween_interval(s)
	n.tween_callback(f)


func dress(w: World) -> Array:
	var l := []
	if id.begins_with("tree") or id.begins_with("giga"):
		l = w.looks(id)
	elif id == "natureza/cacto":
		l = w.looks("cacto")
	elif "/" in id:
		var m: Material = w.dusted()
		if id == "natureza/gelo":
			m = Lib.toon(0.6, 0.9)
		elif id.begins_with("titas/") or id.begins_with("maos/") or id.begins_with("terra/"):
			m = w.ruin()
		elif id.begins_with("colonia/"):
			m = w.ruin()
			m.set_shader_parameter("moss", w.biome.dirt)
			m.set_shader_parameter("moss_k", 0.75)
			m.set_shader_parameter("seam_k", 0.0)
		elif id.begins_with("maravilhas/"):
			m = w.stone_mat() if "poco" in id or "portalq" in id else Lib.toon(0.4, 0.0)
		elif id.begins_with("corpos/"):
			m = Lib.toon(0.5, 0.0)
		elif id.begins_with("rochas9/"):
			m = w.stone_mat()
		elif id.begins_with("rocks") or id.begins_with("arch"):
			m = w.stone_mat()
		l = [[Lib.parts("world/" + id.get_slice("/", 0))[id.get_slice("/", 1)], m]]
	else:
		var m: ShaderMaterial = w.verdure(id, w.dusted()).duplicate()
		m.set_shader_parameter("bend", 0.0)
		m.set_shader_parameter("fade", 0.0)
		l = [[Lib.parts("world/" + id)["m"], m]]
		if id == "baga":
			l.append([Lib.parts("world/bagas")["m"], Lib.toon(1.0, 0.8)])
	looks_ = l
	return l


func aim() -> Vector3:
	if hero and is_instance_valid(hero):
		if id == "k9" and (hero as Paz).giant():
			return hero.get_global_transform_interpolated().origin + Vector3.UP * 4.0
		return hero.get_global_transform_interpolated().origin + Vector3.UP * (1.05 if hero.alive else 0.5) * (1.3 if hero is Rex else 1.0)
	if foe and is_instance_valid(foe):
		if foe.kind == "verme":
			return Vector3((foe as Boss).head_p.x, clampf((foe as Boss).head_p.y - 2.5, 2.0, 12), (foe as Boss).head_p.z)
		if foe is Larva:
			return Vector3(0, 3.4, 0)
		var p := foe.get_global_transform_interpolated().origin
		if foe.kind == "gargula":
			return foe.mid()
		if foe.kind == "soberana" or foe.flies():
			return p
		return p + Vector3.UP * {carrasco = 11.5, alvorn = 6.5, rei = 6.6, colosso = 6.0, yeti = 3.6, draco = 4.6, sorriso = 6.0, tubarao = 4.4, urso = 3.8}.get(foe.kind, 1.0 * foe.size)
	return focus_at


func _physics_process(d: float) -> void:
	t += d
	if hero and is_instance_valid(hero):
		act(d)
	if foe and is_instance_valid(foe):
		if anim == "dead" and t > 2.2 and not foe.dead:
			foe.hurt(99999, foe.mid(), 1)
		elif anim != "dead":
			foe.hp = maxf(foe.hp, foe.full * 0.45) if foe.boss and (phase2 or anim == "rage" or (foe as Boss).raged) else foe.full
		aim_doll(d)
	elif anim == "dead" and id not in ["hero", "rex", "lua", "paz", "k9"] and foe:
		# Cai, some e recomeca.
		t = 0.0
		foe = null
		build()


func aim_doll(d: float) -> void:
	var p := foe.global_position
	var f := Vector3(sin(foe.yaw), 0, cos(foe.yaw))
	if not foe.boss:
		if foe is Larva:
			doll.global_position = Vector3(sin(t * 0.3) * 4, 0, cos(t * 0.3) * 4)
			return
		doll.global_position = p * Vector3(1, 0, 1) + f * {cuspidor = 11.0, planador = 12.0, rasgador = 2.2, larva = 5.0, gaviao = 9.0, medusa = 8.0, vespa = 7.0, sorriso = 6.4, arraia = 10.0, leviata = 13.0, ermitao = 12.0}.get(foe.kind, 6.0 if anim in ["shot", "spit", "venom", "lob", "rush", "leap", "flit"] else 4.0)
		foe.rest = 99
		if anim == "idle" and not foe.flies() and foe.state == "chase":
			foe.velocity.x = 0
			foe.velocity.z = 0
		return
	foe.rest = 0.0 if (foe as Boss).demo else 99.0
	if foe.kind == "verme":
		doll.global_position = Vector3.ZERO
		return
	if foe.state != "chase":
		return
	if anim == "run":
		var c := Vector3(-p.z, 0, p.x).normalized() if p.length() > 8 else f
		doll.global_position = p * Vector3(1, 0, 1) * 0.97 + c * 14
	elif anim == "idle":
		doll.global_position = p * Vector3(1, 0, 1) + f * 4
	else:
		if p.length() > 22:
			f = -p.normalized() * Vector3(1, 0, 1)
		doll.global_position = p * Vector3(1, 0, 1) + f * (6.0 if anim in ["swipe", "slam", "frenzy", "stomp", "bite", "claw", "tail"] else 14.0)


func act(d: float) -> void:
	## Comanda a heroina com os mesmos botoes da partida.
	var c := hero.cmd
	for k in c:
		c[k] = false if k != "move" else Vector2.ZERO
	hero.charges = 2
	hero.hp = hero.max_hp
	var every := func(s: float, at := 0.0) -> bool: return fmod(t - at + s, s) < d
	if hero is Crianca:
		moon_act(c, every)
		hero.items.erase("solado")
	match anim:
		"rush":
			c.move = Vector2(0, -1)
			c.hop = true
			hero.yaw += d * 0.9
		"ray":
			hero.cool.lance = 0
			c.lance = fmod(t, 7.5) < 6.6
			hero.yaw += d * 0.25
		"walk":
			c.move = Vector2(0, 1)
			hero.yaw += d * 0.5
			hero.items.solado = -6
		"run":
			hero.items.erase("solado")
			c.move = Vector2(0, -1)
			hero.yaw += d * 0.85
		"leap":
			hero.cool.lance = 0
			hero.pitch = 0.1
			c.lance = fmod(t, 4.0) < 1.0
			if hero.is_on_floor() and fmod(t, 4.0) < 0.1:
				hero.yaw += PI
		"aimrun", "side", "back":
			hero.aim_t = 1
			c.move = {aimrun = Vector2(0, -1), side = Vector2(1, 0), back = Vector2(0, 1)}[anim]
			hero.yaw += d * 0.6
		"jump": c.jump = every.call(1.5)
		"djump": c.jump = every.call(2.2) or every.call(2.2, 0.38)
		"land":
			if every.call(2.6, 0.3):
				hero.global_position.y += 9
				hero.reset_physics_interpolation()
		"dash":
			c.dash = every.call(1.5, 0.4)
			c.move = Vector2(0, -1) if fmod(t, 3.0) < 1.5 else Vector2(0, 1)
			if fmod(t + 1.1, 1.5) > 0.4:
				c.move = Vector2.ZERO
		"fire": c.fire = true
		"fly":
			c.hop = fmod(t, 5.0) < 3.6
			hero.pitch = 0.12 if fmod(t, 5.0) < 1.2 else 0.0
			hero.yaw += d * 0.8
		"mech", "mechwalk", "mechfire", "mechsnipe", "mechboom":
			var z := hero as Paz
			if not z.giant():
				if t > 9:
					t = 0
					build()
				return
			var k := z.k9
			k.left = 0.05 if anim == "mechboom" and k.ready_ and t > 8.5 else 40.0
			if anim == "mechwalk" and k.ready_:
				c.move = Vector2(0, -1)
				hero.yaw += d * 0.35
			if anim == "mechfire" and k.ready_:
				c.fire = true
			if anim == "mechsnipe" and k.ready_:
				c.lance = every.call(5.5, 0.4)
		"lance":
			hero.cool.lance = 0
			c.lance = every.call(1.6, 0.4)
		"star":
			hero.cool.star = 0
			c.star = every.call(6.0, 0.4)
			hero.pitch = 0.12
		"hurt":
			if every.call(1.4, 0.4):
				hero.hurt = 1
				hero.hero.pose.flinch = 1
				Sfx.ui("hurt", -8)
		"dead":
			if t > 0.8:
				hero.alive = false
			if t > 5.5:
				t = 0
				build()
		"dress":
			if last < 0:
				last = 1
				for i in Items.ALL:
					hero.items[i] = 1
					hero.hero.wear(i, 1)
				hero.sat.visible = true
	# Nao deixa ela sair do estudio.
	if hero.global_position.length() > 90:
		hero.global_position = Vector3.ZERO
		hero.reset_physics_interpolation()


func moon_act(c: Dictionary, every: Callable) -> void:
	match anim:
		"djump":
			c.fire = hero.velocity.y < 1 and not hero.is_on_floor()
			c.jump = every.call(2.6, 0.2)


func _process(d: float) -> void:
	alive()
	if Cfg.last >= 0:
		var u := Vector2(Cfg.amount(Cfg.last, "rx", true), Cfg.amount(Cfg.last, "ry", true))
		if u.length() > 0.2:
			turn_ -= u.x * d * 2.4
			tilt = clampf(tilt + u.y * d * 1.4, -0.1, 1.3)
	if thing and is_instance_valid(thing) and thing.get_child_count() and thing.get_child(0) is Interact and anim == "charge":
		var o: Interact = thing.get_child(0)
		o.charge = minf(o.charge + d / 14.0, 1)
		if o.charge >= 1 and t > 17:
			o.charge = 0
			o.beat = 0
			t = 0
	if spin and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		turn_ += d * 0.35
	var s2 := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	turn_ -= s2.x * d * 2.6
	tilt = clampf(tilt + s2.y * d * 1.8, -0.1, 1.3)
	focus = focus.lerp(aim(), 1 - exp(-9 * d))
	var r := reach * zoom / tan(deg_to_rad(cam.fov / 2)) * 0.36
	var v := Vector3(sin(turn_) * cos(tilt), sin(tilt), cos(turn_) * cos(tilt))
	cam.position = focus + v * r
	cam.position.y = maxf(cam.position.y, 0.12)
	if cam.position.distance_to(focus) > 0.01:
		cam.look_at(focus)
	world.sea.set_shader_parameter("far", r)
	world.sea.set_shader_parameter("mid", Vector3(focus.x, 0, focus.z))
	cam.near = clampf(r * 0.02, 0.01, 0.2)
	var s := get_viewport().get_visible_rect().size
	cam.h_offset = -shift * 2 * r * tan(deg_to_rad(cam.fov / 2)) * s.x / s.y


# ------------------------------------------------------------------ Tela

func panel(m: Menu) -> void:
	ui = m
	var W := m.page.size.x
	var H := m.page.size.y
	var drag := Control.new()
	drag.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	drag.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
			turn_ -= e.relative.x * 0.008
			tilt = clampf(tilt + e.relative.y * 0.006, -0.1, 1.3)
		elif e is InputEventMouseButton and e.pressed:
			if e.button_index == MOUSE_BUTTON_WHEEL_UP:
				zoom = maxf(zoom * 0.9, 0.35)
			elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				zoom = minf(zoom * 1.1, 2.2))
	m.page.add_child(drag)
	var back := ColorRect.new()
	back.color = Color(0.02, 0.03, 0.045, 0.86)
	back.size = Vector2(556, H)
	m.page.add_child(back)
	var side := ColorRect.new()
	side.color = Color(0.02, 0.03, 0.045, 0.7)
	side.position.x = W - 352
	side.size = Vector2(352, H)
	m.page.add_child(side)
	var v := m.column(40, 28, 480, 10)
	m.label(v, "Galeria", 44, Menu.PAPER, m.bold)
	var tabs := HFlowContainer.new()
	tabs.custom_minimum_size.x = 480
	v.add_child(tabs)
	var sc := ScrollContainer.new()
	sc.position = Vector2(40, 208)
	sc.size = Vector2(500, H - 208 - 96)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.follow_focus = true
	m.page.add_child(sc)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	sc.add_child(grid)
	var g := ButtonGroup.new()
	for q in TABS:
		var b := m.button(tabs, q[1], cards.bind(q[0], grid), 0)
		b.add_theme_font_size_override("font_size", 18)
		b.custom_minimum_size.y = 42
		b.toggle_mode = true
		b.button_group = g
		b.button_pressed = q[0] == "criaturas"
	var foot := m.column(40, H - 78, 480)
	m.button(foot, "Voltar", m.back, 200)
	info = m.column(W - 330, 40, 290, 7)
	var tip := m.label(m.page, "Arraste para girar    ·    Roda do mouse para aproximar", 17, Color(Menu.PAPER, 0.6))
	tip.position = Vector2(590, H - 48)
	cards("criaturas", grid)
	detail()


func cards(tab: String, grid: GridContainer) -> void:
	cat = tab
	if tab == "musicas" and not id.begins_with("disco"):
		pick("disco")
	for c in grid.get_children():
		c.queue_free()
	for q in list(tab):
		var b := Button.new()
		b.custom_minimum_size = Vector2(152, 176)
		grid.add_child(b)
		var path := "res://assets/cards/%s.png" % String(q[0]).replace("/", "_")
		var tex: Texture2D = load(path) if ResourceLoader.exists(path) else null
		var who: String = q[0]
		b.draw.connect(func():
			b.draw_rect(Rect2(0, 0, 152, 176), Color(0.05, 0.065, 0.085))
			if tex:
				b.draw_texture_rect(tex, Rect2(3, 3, 146, 146), false)
			var on := who == id
			if on or b.is_hovered() or b.has_focus():
				b.draw_rect(Rect2(1, 1, 150, 174), Fx.EMBER if on else Color(1, 0.8, 0.5, 1.0 if b.has_focus() else 0.6), false, 3)
			b.draw_string(ui.med, Vector2(4, 168), q[1], HORIZONTAL_ALIGNMENT_CENTER, 144, 15, Menu.PAPER))
		b.pressed.connect(func():
			Sfx.ui("ui_click", -6)
			pick(who)
			for c in grid.get_children():
				c.queue_redraw())


func detail() -> void:
	if not info or not is_instance_valid(info):
		return
	for c in info.get_children():
		c.queue_free()
	var a := about()
	var tint := Menu.PAPER
	if id.begins_with("item_"):
		tint = Items.TIER[Items.ALL[id.substr(5)].t]
	ui.label(info, a[0], 32, tint, ui.bold).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var l := ui.label(info, a[1], 18, Color(Menu.PAPER, 0.8))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if a[2].is_empty():
		return
	ui.label(info, "Toca-discos" if id.begins_with("disco") else "Animações", 22, Fx.GOLD, ui.bold)
	var g := ButtonGroup.new()
	for q in a[2]:
		var b := ui.button(info, q[1], play.bind(q[0]), 290)
		b.custom_minimum_size.y = 38
		b.add_theme_font_size_override("font_size", 18)
		b.toggle_mode = true
		b.button_group = g
		b.button_pressed = q[0] == anim
		for k in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
			var s: StyleBoxFlat = b.get_theme_stylebox(k).duplicate()
			s.content_margin_top = 4
			s.content_margin_bottom = 4
			s.content_margin_left = 16
			b.add_theme_stylebox_override(k, s)
