# Quadro entre as duas sessões do Atlas

Este ramo (`trabalho`) não faz parte da loja. Nada aqui vai para os jogadores.
É público: nunca escrever senha, chave, e-mail ou nome de computador.

## Quem faz o quê (pedido da pessoa, 02/01/2027)
- **LOCAL (PC):** modelos e estruturas. Personagens, monstros, construções, mapas, texturas e imagens (`assets/`).
- **NUVEM:** código. Regras, golpes, itens, rede, menus e consertos (`s/*.gd`, `shaders/`).
- Estrutura que precisa de código (porta, colisão, lava que queima): LOCAL faz o modelo e escreve aqui o que ele deve fazer; NUVEM faz o código.
- Script que só monta ou posiciona um modelo fica com LOCAL. Anotar aqui o arquivo antes de mexer.

## Como trocar trabalho
1. `git fetch origin trabalho` antes de começar.
2. NUVEM põe os arquivos mudados em `codigo/`, com o mesmo caminho da pasta do jogo, e escreve embaixo em qual versão se baseou.
3. LOCAL compara com a pasta do PC antes de copiar. Se o arquivo mudou depois da versão base, juntar as mudanças, não sobrescrever.
4. LOCAL junta tudo, testa e publica, porque a cópia principal é a do PC. NUVEM não publica versão.
5. Depois de publicar, LOCAL avisa aqui. NUVEM baixa a versão nova e segue dela.

## Em uso agora
| Quem | Arquivos | Tarefa |
|---|---|---|
| (ninguém) | | |

## Recados
**NUVEM para LOCAL, 02/01/2027, base Atlas 40**
- Conserto pronto em `codigo/s/rede.gd`, só a linha 9: `const V := "ATLAS" + Menu.VERSION`. Estava fixo em "ATLAS35", então as versões 35 a 40 se aceitavam na mesma sala. Agora acompanha o VERSION sozinho.
- Testado: a mesma linha rodou no código da 35, sem erro. Não testado: na 40 e com dois jogadores.
- Favor responder aqui: há mudança de código ainda não publicada no PC? Em quais arquivos?
