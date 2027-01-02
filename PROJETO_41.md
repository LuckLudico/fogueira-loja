# Atlas 41: o Reino do Juramento

Projeto do mundo de fantasia e dos mutagênicos até o nível 100. Base: Atlas 40, mais o `rede.gd` que já está em `codigo/`.
Escrito pelo PC. **A pessoa quer que os dois criem ideias:** nada aqui é fechado. A nuvem pode trocar, somar ou cortar; anotar em "Ideias da nuvem", no fim.

Pedido dela, resumido: mundo de fantasia; chefe final é um dragão branco que protege uma espada gigante e desce para lutar; gigante carrasco carregando carruagens; cutscenes; um jeito de liberar o mundo; itens novos; mutagênicos até o nível 100; melhorias para cada personagem tiradas de outros jogos e coerentes com ele; itens para essas habilidades; conquistas; construções massivas. Tudo bem feito, sem pressa.

## 1. História
Os pedaços de gigante espalhados pelos outros mundos (o elmo, o rosto, a mão, a espada cravada) são do mesmo rei. Aqui caiu a espada verdadeira dele, a **Jura**: 210 m, cravada torta no meio de um reino morto.
O dragão branco, **Alvorn**, está enrolado nela há séculos. Todos acham que ele guarda um tesouro.
**A virada:** a espada vaza uma névoa vermelha que esvazia as pessoas por dentro. Alvorn não protege a espada de nós. Ele protege o mundo da espada.

## 2. Como libera
1. Depois de ver qualquer final, aparece a **Carruagem Perdida** nos mundos 1 a 6: uma no 2º ou 3º mundo da partida e outra no 4º ou 5º. Pista: sino ao longe e névoa vermelha no chão.
2. Vem com dois Padres e dois Cavaleiros Vazios. Vencer a escolta abre a carruagem: ganha uma **Lasca da Jura**. Fica salva na conta na hora, para todo o grupo.
3. Com três Lascas, a **sala da espada** da estação acende. Cena: as lascas voam até a lâmina do pedestal, ela sangra névoa e a porta branca abre.
4. A partir daí o Reino entra como a Terra: pelo monitor de destino depois do Deserto de Sangue, pelo teleporte da Atlas e no Explorador. Seria o 8 do seletor.
5. Na Brisa continua só o Final 1, então a porta do Reino não abre nela.

## 3. O mundo
Fim de tarde frio, céu claro leitoso, sol baixo, grama alta prateada, folhas brancas caindo, névoa vermelha rasa perto da espada. Mapa de 440 m de raio, como os outros. A espada e o dragão aparecem de qualquer lugar, e a cabeça dele acompanha quem chega mais perto.

| Construção | Tamanho | O que tem |
|---|---|---|
| Portão dos Reis | 46 m | Chegada. Dois reis de pedra ajoelhados sobre as espadas |
| Ponte do Juramento | 150 m de vão | Torres, estátuas e abismo com névoa embaixo |
| Castelo de Alvorada | 90 m | Muralha, pátio, salão do trono onde se entra. Sino 1 |
| Catedral dos Sinos | 95 m | Nave gótica, vitrais acesos, turíbulo gigante que balança. Sino 2 |
| Vila Calada | 9 casas | Enxaimel torto; em duas se entra. Poço e forca |
| Árvore Branca | 70 m | Copa branca; a fonte nas raízes cura uma vez |
| Torre do Mago | 60 m | Quebrada em pedaços que flutuam; dá para subir |
| Cemitério de Dragões | 120 m | Costelas e crânios dos que vieram antes dele |
| Campo das Espadas | arena de 75 m de raio | Centenas de espadas fincadas em volta da Jura, com quatro correntes gigantes presas nela |

**Objetivo (no lugar do templo):** tocar três sinos. Dois nas construções; o terceiro vai pendurado na carruagem do Carrasco, que anda pela estrada. Cada sino arrebenta uma corrente da espada, treme o mapa e faz o dragão reagir. No terceiro, a névoa em volta do Campo das Espadas se abre.

## 4. Monstros
| id | Nome | Ideia |
|---|---|---|
| `vazio` | Cavaleiro Vazio | Armadura sem ninguém, névoa vermelha dentro. Escudo bloqueia pela frente; corte, estocada, trombada |
| `padre` | Padre do Turíbulo | Alto, chapéu preto de meio metro. Gira o turíbulo; a fumaça cura os outros. Matar primeiro |
| `gargula` | Gárgula | Parada, é estátua da paisagem. Acorda, mergulha, e vira pedra no ar para cair em cima |
| `mimico` | Baú Mímico | Parece o nosso baú, mas respira de leve. Morde e corre. Sempre solta um item |
| `ginete` | Ginete sem Cabeça | Cavalo esquelético e lança. Investida longa; a montaria empina quando erra |
| `ogro` | Ogro do Pedágio | Usa a porta de um castelo como escudo e um pilar como porrete |
| `carrasco` | **O Carrasco** (chefe do meio) | 24 m, curvado, máscara de ferro, puxa duas carruagens por cordas |

**O Carrasco** anda em paz pela estrada com quatro Padres. Se alguém bater ou parar na frente, luta: pisa, varre com a corrente, **roda a carruagem como martelo**, arranca a roda e joga. Cortar as quatro cordas o põe de joelhos com a nuca exposta (dano triplo). Morto, o sino e a cápsula rara ficam com o grupo.

## 5. Alvorn
Tocar a Jura chama a luta. Cena: ele abre o olho, desenrola, desce a lâmina em espiral, salta, e o pouso apaga as velas da arena. Título: **ALVORN, O GUARDIÃO BRANCO**.

1. **O Guardião (100 a 60%), no chão:** mordida, duas patadas, rabada que se pula, sopro de chama branca em leque, baforada no chão que fica queimando, empurrão de asa.
2. **O Céu (60 a 30%):** circula a espada, rasantes, linha de fogo, pousa no cabo e ruge: raios caem nas espadas fincadas. **Bater numa espada acesa devolve o raio nele e o derruba** (caído por 6 s, dano triplo).
3. **O Juramento (30 a 0%):** a Jura racha, a névoa entra no peito dele e as escamas ficam com veios vermelhos. Giro com sopro em volta, espinhos de névoa que saem do chão, mergulho que atravessa a arena.

**Fim:** com a vida no zero ele não morre. Deita a cabeça no chão e olha para o jogador. Duas escolhas:
- **Finalizar: Final 5, "Juramento quebrado".** Você leva a força da espada, e a névoa se solta sobre o reino.
- **Poupar: Final 6, "O novo guardião".** Você toca a testa dele e ele volta a se enrolar na Jura; você ergue as correntes outra vez.

Em grupo, vale a escolha de quem aperta primeiro, com 5 s para alguém cancelar.

## 6. Cenas
Abertura da porta na estação; chegada (nuvens, ponte, castelo, espada, olho do dragão abrindo, nome do mundo); encontro com o Carrasco (4 s); cada sino (3 s, corrente arrebentando); descida do dragão; virada das fases 2 e 3; os dois finais. Todas com o aviso de pular, como as de hoje.

## 7. Itens novos
| id | Nome | Raridade | Efeito |
|---|---|---|---|
| `ferradura` | Ferradura da Sorte | Comum | +3% de chance de o baú dar uma raridade acima |
| `vela` | Vela de Cera Negra | Comum | +6% de dano à noite e dentro de construções |
| `pao` | Pão de Viagem | Comum | Cura 12 de vida ao entrar em combate (a cada 15 s) |
| `sino` | Sino Rachado | Raro | 8% de chance de o golpe badalar: inimigos em 6 m ficam 40% mais lentos por 2 s |
| `incenso` | Incenso | Raro | Parado por 1,5 s, a fumaça cura 2% da vida por segundo |
| `esgrima` | Luva de Esgrima | Raro | O primeiro golpe depois de arrancar causa +60% |
| `elmo_vazio` | Elmo do Vazio | Épico | Bloqueia um golpe inteiro a cada 12 s (−1,5 s por cópia) |
| `caidos` | Lâmina dos Caídos | Épico | A cada 10 s cai uma espada no inimigo mais forte por perto |
| `seringa` | Seringa Instável | Épico | Os seus mutagênicos equipados ficam 15% mais fortes |
| `grimorio` | Grimório da Torre | Lendário | 20% de chance de a habilidade não gastar recarga |
| `helice` | Segunda Hélice | Lendário, único | Abre um quarto espaço nesta partida, com um mutagênico sorteado entre os seus liberados |
| `jura` | Lâmina do Juramento | Relíquia | +40% de dano. A cada 30 abates, a espada gigante desce num corte em linha. Só vem do Final 5 |
| `escama_alva` | Escama de Alvorn | Relíquia | −20% de dano recebido e chama branca em quem bate em você. Só vem do Final 6 |
| `guizo` | Guizo do Carrasco | Relíquia | Inimigos comuns com menos de 12% de vida são executados |

Um por personagem, e só caem para ele (usar `fits`):
| id | Para | Efeito |
|---|---|---|
| `pod` | 2B | Lendário: Drone Sentinela, Drone Lâmina e Drone Gravitacional agem 30% mais vezes |
| `obsidiana` | Rex | Lendário: +25% de área e dano em poças, correntes e explosões de lava |
| `lua_partida` | Criança | Lendário: toda cura de sangue rende 30% mais, e o que passar do máximo vira escudo |
| `reator` | Protetor | Lendário: voo, mísseis e K-9 recarregam 25% mais rápido |

## 8. Mutagênicos do 60 ao 100
Hoje vão até o 55 (11 por personagem). Entram 9 em cada um. O 100 é sempre a **forma final**, que muda o corpo por alguns segundos.

**2B** (referências: Nier Automata, Bayonetta, Vanquish)
| Nível | Tipo | id | Nome | Efeito |
|---|---|---|---|---|
| 60 | aditiva | `esquiva` | Esquiva Perfeita | Impulso no instante do golpe: inimigos em 15 m ficam lentos por 1,5 s e o próximo tiro causa o triplo |
| 65 | extra | `laminas` | Drone Lâmina | Depois do Arpão, quatro lâminas de luz giram em volta por 6 s |
| 70 | prática | `katana` | Katana de Fótons | Troca o tiro por espada: combo de 4, e o último solta uma onda cortante |
| 75 | aditiva | `miragem` | Miragem | O Impulso deixa um holograma que atrai inimigos por 3 s e explode |
| 80 | extra | `gravidade` | Drone Gravitacional | A cada 14 s puxa os inimigos por perto para um ponto |
| 85 | prática | `satelite2` | Canhão Orbital | Troca o tiro por um feixe que carrega segurando e atravessa tudo |
| 90 | extra | `planar` | Asas de Voo | Segurar pulo no ar plana e solta mísseis leves |
| 95 | aditiva | `protocolo` | Protocolo B | Abaixo de 30% de vida, 10 s com +50% de cadência e sem recarga (1 vez por minuto) |
| 100 | extra | `celeste` | **Forma Celeste** | A cada 40 abates, 12 s de armadura branca, tiro duplo e Impulso livre |

**Rex** (God of War, Asura's Wrath, Monster Hunter, Elden Ring)
| Nível | Tipo | id | Nome | Efeito |
|---|---|---|---|---|
| 60 | aditiva | `ira` | Ira Crescente | Bater e apanhar enchem a ira: até +60% de dano. Esfria fora de combate |
| 65 | extra | `correntes` | Correntes Vivas | As correntes dos braços chicoteiam sozinhas a cada 3 s |
| 70 | prática | `lanca` | Lança de Obsidiana | Troca a Pedrada por uma lança que prende o alvo no chão e explode |
| 75 | aditiva | `carga2` | Soco Carregado | Segurar o soco carrega até 3 níveis; o terceiro dá 4× e abre o chão |
| 80 | extra | `solo` | Solo Fundido | Onde ele pisa fica lava por 3 s |
| 85 | prática | `negra` | Chama Negra | Fogo preto: 25% menos dano direto, mas queima 2% da vida máxima por segundo (chefes 0,3%) e passa para quem está perto do morto |
| 90 | aditiva | `caldeira` | Caldeira | Cada abate adianta a Super Nova em 1 s |
| 95 | extra | `cinzas` | Cinzas Teimosas | Ao cair, vira brasa por 5 s; se matar 3 inimigos, volta com 40% da vida (1 vez por mundo) |
| 100 | extra | `tita` | **Titã Desperto** | A cada 40 abates, 12 s com o dobro do tamanho, correntes partidas e lava a cada passo |

**Criança da Lua** (Bloodborne, Hades II, Hollow Knight, Elden Ring)
| Nível | Tipo | id | Nome | Efeito |
|---|---|---|---|---|
| 60 | aditiva | `revide` | Revide | Até 3 s depois de apanhar, bater devolve até 60% da vida perdida |
| 65 | extra | `caveiras` | Caveiras Famintas | A cada 4 abates, três caveiras perseguem inimigos |
| 70 | prática | `foice` | Foice Lunar | Troca a espada por uma foice: mais lenta, área bem maior, +40% de dano, puxa para perto |
| 75 | aditiva | `visceral` | Golpe Visceral | Inimigo congelado, derrubado ou de costas leva uma estocada de 5× que cura 15 |
| 80 | extra | `fases` | Fases da Lua | A cada 15 s muda: Nova (−30% de dano recebido), Crescente (+20% de corrida), Cheia (+35% de dano), Minguante (cura) |
| 85 | prática | `alva` | Armadura Alva | Escamas de dragão branco: −20% de dano recebido, imune a frio e calor, plana com a capa; corre 10% menos |
| 90 | aditiva | `tres_raios` | Raio Trino | O Raio de Sangue sai em três e salta entre inimigos |
| 95 | extra | `sombra` | Sombra Gêmea | Uma sombra repete seus golpes de espada com 40% do dano |
| 100 | extra | `rainha` | **Rainha da Lua Vermelha** | A cada 40 abates, 12 s com asas de sangue, golpes que voam e cura em dobro |

**Protetor da Paz** (Titanfall 2, Armored Core VI, Overwatch)
| Nível | Tipo | id | Nome | Efeito |
|---|---|---|---|---|
| 60 | aditiva | `vortice` | Punho Vórtice | O soco apanha projéteis no ar e devolve com o dobro do dano |
| 65 | extra | `minas` | Minas de Luz | Solta uma mina a cada 5 s andando; três no chão ao mesmo tempo |
| 70 | prática | `rotativo` | Canhão Rotativo | Troca o tiro por metralhadora: demora 0,6 s para girar e depois não para |
| 75 | aditiva | `terminal` | Armadura Terminal | Golpe fatal deixa com 1 de vida e 5 s de escudo total (1 vez por mundo) |
| 80 | extra | `enxame` | Enxame | A cada 8 s, seis mísseis nos inimigos mais próximos |
| 85 | prática | `plasma2` | Lâmina de Plasma | Troca o soco por uma espada de energia: avança 12 m cortando |
| 90 | aditiva | `assalto` | Propulsor de Assalto | Voando rápido, atropela: 200% do dano base em quem estiver na frente |
| 95 | extra | `domo` | Domo de Apoio | A cada 45 s abre um domo de 8 m que segura projéteis por 6 s, também para o grupo |
| 100 | extra | `colosso2` | **Protocolo Colosso** | A cada 40 abates, 12 s com armadura extra e dois canhões de ombro; se o K-9 estiver ativo, ele acopla |

**Níveis da conta:** `need(n)` cresce 260 por nível. Do 55 ao 100 seriam mais uns 900 mil de XP. Sugestão: parar de crescer no 55 (cerca de 14.540 por nível). Sem baixar o que já existe. A nuvem mede quanto dá uma partida e decide.
**Tela:** a lista de cada tipo passa a ter até 9 linhas e a trilha vai até 100: precisa rolar.
**Rede:** `Equipa.limpo` já confere nível e id; os novos têm que passar por ele.

## 9. Conquistas novas
| Libera | Nome | Como |
|---|---|---|
| `ferradura` | Carona estranha | Abra uma Carruagem Perdida |
| `sino` | Três badaladas | Toque os três sinos do Reino |
| `guizo` | O carrasco do carrasco | Derrote o Carrasco |
| `elmo_vazio` | Ninguém em casa | Derrote 100 Cavaleiros Vazios |
| `incenso` | Missa de sétimo dia | Derrote 50 Padres do Turíbulo |
| `caidos` | Para-raios | Derrube Alvorn com o próprio raio |
| `grimorio` | Aprendiz de mago | Chegue ao topo da Torre do Mago |
| `jura` | Juramento quebrado | Final 5 |
| `escama_alva` | O novo guardião | Final 6 |
| `esgrima` | Por um triz | Passe pela rasante de Alvorn com um impulso, sem levar dano |
| `seringa` | Cobaia exemplar | Chegue ao nível 60 da conta |
| `helice` | Forma final | Use uma forma final do nível 100 |
| `pod`, `obsidiana`, `lua_partida`, `reator` | Um por personagem | Vença o Reino com ele |

`vela` e `pao` já começam liberados.

## 10. Quem faz o quê
**PC (modelos, mapa, imagem, som):** dragão, espada, Carrasco, carruagem, 6 monstros, 9 construções, mapa de altura, itens, peças dos mutagênicos e das formas finais, imagens das conquistas, música e sons. Junta, testa e publica.
**NUVEM (código):** mundo 8, liberação, sinos, IA dos monstros, chefes, cenas, finais, itens, mutagênicos, tela, conquistas, rede.

### Como os modelos chegam
- **Criaturas:** `assets/alien/<id>.glb`, com `Skeleton3D`, uma malha só e `AnimationPlayer` com as animações prontas. Frente é **+Z**, pés em y = 0, metros de verdade. Sem deslocamento na animação: quem anda é o código.
- **Nomes das animações:** `parado`, `andar`, `correr`, `morrer`, `ferido`, `golpe_*`. Alvorn: `enrolado`, `desce`, `pousa`, `ruge`, `anda`, `mordida`, `pata_e`, `pata_d`, `rabada`, `sopro`, `empurra`, `decola`, `voa`, `plana`, `rasante`, `cai`, `caido`, `levanta`, `giro`, `rende`, `morre`.
- **`assets/world/reino41/bichos.json`:** por animação, duração, se repete, janela do golpe em segundos, osso que acerta, raio, passos e velocidade do chão.
- **Construções:** mesmo formato da v40 (`assets/world/reino41/<id>.glb`, com `id`, `id__f`, `id__vidro`, `id_c`) e `reino41.json` com planta, luzes, chamas e pontos. `Titas` já sabe ler.
- **Mapa:** `assets/world/reino41/altura.res` (721 × 721, passo de 1,5 m, igual ao `N` e `STEP` do `world.gd`) e `mapa.json` com posição e giro de cada construção, estrada do Carrasco, sinos, chegada e arena.
- **Itens:** mais peças dentro de `hero/itens`, com o id da tabela.

**Ordem de entrega:** dragão e espada; Carrasco e carruagem; monstros; construções e mapa; itens e peças; som. Enquanto um modelo não chega, usar no lugar um que já existe, com o mesmo id.

### Cuidados que já custaram caro
- Código em `WorkerThreadPool`: todo valor com tipo, sem `filter(func…)`. Sem isso o jogo fecha sozinho.
- Dicionário com objetos na chave: percorrer com `.keys()`, nunca direto. Direto, o jogo congela.
- Nada de nomes de outros jogos dentro do Atlas; as referências são só nossas.

## Ideias da nuvem
**1. `espadachim`, o Cavaleiro das Mil Espadas** (pedido da pessoa, veio com imagem). Elite do Reino, cerca de 3,2 m.
- **Aparência:** armadura pesada, cinza e enferrujada, com furos e rebites; elmo fechado de grade; ombreiras enormes, a direita cheia de espinhos; seis ou mais espadas cravadas nas costas; no braço esquerdo, três lâminas compridas no lugar da mão; lâminas também num dos pés; saia de malha com duas maças penduradas; punho direito de ferro.
- **Modelo:** `assets/alien/espadachim.glb`. As espadas das costas vêm como malhas separadas, `costas_1` a `costas_6`, presas ao osso do peito: o código esconde uma a cada arremesso. Uma espada solta se chama `espada`, com o cabo na origem e a lâmina em +Z.
- **Animações:** `parado`, `andar`, `correr`, `golpe_garra`, `golpe_soco`, `golpe_arranca` (puxa uma espada das costas), `golpe_arremessa`, `golpe_chuva` (finca o punho no chão), `ferido`, `morrer`.
- **Luta:** arranca uma espada das costas e arremessa; ela fica fincada no chão. Com metade da vida ele soca o chão e as espadas fincadas voltam voando para ele, cortando quem estiver no caminho. Sem espadas, corre e usa só a garra.
- **Conquista que libera `caidos`:** passa a aceitar também "Derrote 10 Cavaleiros das Mil Espadas".

**2. Lugar da carruagem.** A Carruagem Perdida usa o mesmo modelo da que o Carrasco puxa, menor e tombada.

**3. Alvorn reconhece quem já o poupou.** Depois do Final 6, na próxima visita ele abaixa a cabeça antes de descer, e a fala muda.

**4. Cemitério de Dragões.** Com o filhote (`ovo`) ao lado, ele para diante dos crânios, baixa a cabeça e ganha 25% de dano até o fim do mundo.
