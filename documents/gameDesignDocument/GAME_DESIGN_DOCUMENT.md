# Game Design Document — MaxHealth

> Documento alinhado à versão atual do jogo (build Web, Godot 4.6).

## 1. Ficha Técnica

| Item | Descrição |
|---|---|
| Título | MaxHealth |
| Gênero | Endless Runner 2D (mecânica cíclica e rejogável) |
| Engine | Godot Engine 4.6 (somente 2D) |
| Plataforma | Navegador (exportação HTML5/Web), sem instalação |
| Dispositivo-alvo | PC/notebook com teclado (sem suporte mobile) |
| Servidor / banco de dados / APIs | Não utiliza. Jogo 100% estático e client-side |
| Publicação | GitHub Pages (repositório público) |
| Tema | Saúde e bem-estar (ODS 3 — ONU) |
| Equipe | 4 integrantes (ver README) |

## 2. Proposta e Narrativa

Max é um garoto que corre sem parar por uma rua da cidade. No caminho aparecem escolhas do dia a dia: itens que fortalecem (maçã, brócolis e peso), itens que prejudicam (refrigerante, hambúrguer e donut) e perigos urbanos (placas de sinalização e pombos). Quem joga decide, em frações de segundo, o que coletar e o que evitar.

Não há texto explicativo durante a partida: a mensagem é transmitida pela própria mecânica. O que faz bem aproxima o personagem de uma barra cheia (e de pontos extras); o que faz mal o leva à "zona vermelha" e ao fim da corrida.

## 3. Público-Alvo

- **Principal:** crianças, adolescentes e jovens estudantes.
- **Secundário:** educadores e famílias que busquem um apoio lúdico para conversar sobre hábitos saudáveis.
- **Requisitos de acesso:** computador com navegador atual e teclado; nenhum conhecimento prévio de jogos.

## 4. Objetivos

**Do jogador**
- Sobreviver o máximo possível, acumulando pontos e batendo o próprio recorde.
- Coletar itens saudáveis para encher a barra de vida e gerar XP.
- Converter XP em moedas e comprar itens de proteção na loja para durar mais nas próximas corridas.

**Pedagógico**
- Reforçar, pela repetição e pela consequência imediata, a distinção entre escolhas saudáveis e prejudiciais.

## 5. Controles

| Ação | Teclas |
|---|---|
| Iniciar a partida | Botão `Jogar` do menu; a corrida começa após contagem regressiva (3, 2, 1 e VAI!) |
| Jogar novamente | `Espaço` ou `Enter` na tela de fim de jogo (botão em foco) |
| Pular | `W` ou `↑` |
| Deslizar | `S` ou `↓` (mantida pressionada; o personagem permanece deitado por no mínimo 0,35 s e no máximo 0,8 s) |
| Queda rápida | `S` ou `↓` pressionada durante o salto, para retornar ao chão mais depressa |
| Usar Maçã Dourada, Escudo ou Relógio | `1`, `2` e `3` (ou botões da HUD) |
| Menus | Mouse (botões); `Esc` retorna das Configurações ao menu |

A lista de controles também é exibida no jogo, na tela de Configurações.

## 6. Mecânicas e Regras

### 6.1 Movimentação
- A corrida é automática e precedida por contagem regressiva (3, 2, 1 e VAI!). A velocidade inicial é 13 (unidades por quadro, em referência a 60 quadros por segundo) e aumenta de forma contínua com a pontuação, até o máximo de 32.
- O jogador pula e desliza. Os itens aparecem em três alturas (chão, pulo curto e pulo alto): o deslize passa sob os obstáculos baixos, permite coletar os itens do chão e o pulo alcança os demais.

### 6.2 Itens e obstáculos

| Elemento | Exemplos | Efeito |
|---|---|---|
| Item saudável | maçã, brócolis, peso | +10 na barra de vida e +50 XP |
| Item prejudicial | refrigerante, hambúrguer, donut | −10 na barra de vida |
| Obstáculo de chão | duas variações de placa de sinalização | Derrota imediata (sem proteção ativa) |
| Obstáculo aéreo | pombo (aparece na dificuldade máxima) | Derrota imediata (sem proteção ativa) |

- Itens saudáveis e prejudiciais surgem com 50% de chance cada, a intervalos de 450 a 900 px.
- Itens não nascem a menos de 400 px de um obstáculo, e obstáculos não nascem a menos de 250 px de um item.
- Quando o personagem colide com um obstáculo enquanto cai e está acima dele, é impulsionado para cima, sem sofrer dano e sem consumir proteção.

### 6.3 Barra de vida
- Escala de 0 a 100, começando em **50**.
- **Zona vermelha (até 25):** ao chegar nela, a partida termina.
- **Zona verde (acima de 25):** faixa segura.
- **Barra cheia (100):** o jogador ganha **+100 pontos** e a barra volta para 50. O ponteiro anima até o fim da barra, brilha e retorna ao meio.
- Consequência prática: partindo de 50, três itens prejudiciais seguidos terminam a corrida; cinco itens saudáveis seguidos completam a barra.

### 6.4 Itens de proteção (comprados na loja, usados na corrida)

O jogador **ativa** o item antes do perigo (tecla ou botão). Escudo e Maçã Dourada ficam "armados" até serem necessários; o Relógio age imediatamente.

| Item | Preço | Efeito | Observações |
|---|---|---|---|
| **Maçã Dourada** | 50 moedas | Reviver: salva o jogador de uma colisão fatal ou de entrar na zona vermelha; a barra volta para 50 | Concede 1,5 s de invulnerabilidade |
| **Escudo de Proteção** | 25 moedas | Absorve uma colisão com obstáculo e o remove | Concede 1,5 s de invulnerabilidade |
| **Relógio do Tempo** | 10 moedas | Reduz a velocidade do cenário para 50% por 8 s | A pontuação continua na velocidade normal |

- São **consumíveis**: cada compra adiciona 1 unidade ao estoque; cada ativação consome 1 unidade.
- Só um efeito de cada tipo pode estar ativo por vez. Se o Escudo e a Maçã estiverem ativos juntos, o Escudo é consumido primeiro. O personagem muda de animação enquanto um item está ativo.

### 6.5 Dificuldade
- Aumenta de forma contínua, sem fases separadas: a cada 3.000 de pontuação interna (300 pontos exibidos) sobe um nível, até o máximo de 2. A velocidade aumenta 1 unidade a cada 3.000 de pontuação interna, até o máximo de 32. O intervalo entre grupos de obstáculos diminui a cada nível.
- Nível 0: 1 placa por vez. Nível 1: grupos de até 2 placas. Nível 2: grupos de até 3 placas e, em metade das ocorrências, pombos aéreos.

### 6.6 Condições de derrota
1. Colidir com obstáculo sem Escudo e sem Maçã Dourada ativos (e fora da invulnerabilidade).
2. Barra de vida chegar à zona vermelha (≤ 25) sem Maçã Dourada ativa.

## 7. Pontuação, XP e Moedas

| Conceito | Regra |
|---|---|
| Pontos | Acumulados pela distância percorrida (pontuação interna ÷ 10), mais bônus de **+100** por barra cheia |
| Recorde | Maior pontuação da sessão, exibido durante a corrida e na tela de fim de jogo |
| XP | Gerado por itens saudáveis (+50 cada) e pela distância percorrida (1 XP por ponto de distância, sem contar o bônus de barra cheia) |
| Moedas | **100 XP = 1 moeda**, convertidas automaticamente durante a corrida |
| Moedas da partida | Exibidas na tela de fim de jogo como "Moedas ganhas" |

As moedas são obtidas exclusivamente pela conversão de XP, e o saldo começa em zero. Moedas, estoque de itens e recorde permanecem durante a sessão do navegador.

## 8. Loja

Acessada pelo botão "Loja" do menu inicial e pelo botão "Abrir Loja" da tela de fim de jogo. A tela exibe o saldo de moedas e, para cada item, a descrição, o preço em moedas e a quantidade que o jogador já possui. Os botões de compra ficam desabilitados quando o saldo é insuficiente. O botão "Voltar ao Menu" encerra a visita.

| Item | Preço (moedas) |
|---|---|
| Maçã Dourada | 50 |
| Escudo de Proteção | 25 |
| Relógio do Tempo | 10 |

## 9. Configurações

Tela acessada pelo menu inicial:
- **Volume da música** e **Volume dos efeitos (SFX)**, de 0 a 100% (padrão 80%).
- Lista dos controles do jogo.
- Os volumes são **salvos no navegador** (arquivo de configuração do Godot) e reaplicados nas próximas visitas.
- Botão "Voltar ao Menu" (ou `Esc`) retorna ao menu.

## 10. HUD (durante a partida)

- **Barra de vida** com zona vermelha, zona verde e ponteiro animado.
- **Pontuação** e **recorde**.
- **Saldo de moedas** ("MOEDAS: N").
- **Botões de itens** `[1] xN`, `[2] xN`, `[3] xN`, com a quantidade em estoque; mostram o estado ativo e, no Relógio, o tempo restante.
- **Contagem regressiva inicial** (3, 2, 1 e VAI!), exibida no centro da tela antes da corrida.
- **Avisos temporários** ("ESCUDO PROTEGEU!", "MAÇÃ DOURADA: REVIVEU!", "BARRA CHEIA! +100 PONTOS").

## 11. Estrutura de Telas e Navegação

```mermaid
flowchart LR
    M[Menu principal] -->|Jogar| J[Jogo]
    M -->|Configurações| C[Configurações]
    C -->|Voltar| M
    M -->|Sair| X((Fim))
    J -->|Derrota| G[Fim de jogo]
    G -->|Voltar ao Menu| M
    G -->|Abrir Loja| L[Loja]
    G -->|Jogar novamente| J
    M -->|Loja| L
    L -->|Voltar ao Menu| M
```

### Wireframes das telas

![Wireframes das telas e fluxo de navegação](../wireframes/wireframes_todas_as_telas.png)

Os wireframes representam a organização dos elementos de cada tela (menu, jogo, fim de jogo, loja e configurações) e o fluxo de navegação entre elas. As trocas de tela utilizam transição de escurecimento (fade).

## 12. Estrutura de Cenas do Godot

![Estrutura de cenas do Godot](../estruturaDeCenas/estrutura_de_cenas.png)

```
Autoload
└── DadosJogo (scripts/dados_jogo.gd)   # moedas, XP, recorde, estoque e preços dos itens,
                                         # volumes, músicas do menu e da partida, SFX, atalhos de teclado,
                                         # cursor personalizado e transição entre cenas

res://cenas/
├── Menu.tscn                       # Control: fundo, botões Jogar / Loja / Configurações / Sair
├── configuracoes.tscn              # Control: sliders de volume, lista de controles, Voltar
├── jogo.tscn                       # Node2D (jogo.gd): cena principal
│   ├── ParallaxBackground          # (parallax_background.tscn)
│   ├── Camera2D
│   ├── chao                        # (chao.tscn)
│   ├── Menino                      # (menino.tscn) CharacterBody2D + AnimatedSprite2D
│   ├── MSG_INI                     # (MSG_INI.tscn) contagem inicial, pontos e recorde
│   ├── Musica                      # AudioStreamPlayer
│   └── HUD                         # (hud.tscn) CanvasLayer
├── game_over.tscn                  # CanvasLayer, instanciada ao fim da partida
├── loja.tscn (+ loja.gd)           # Control: 3 itens + botão de voltar
├── placa_1.tscn, placa_2.tscn      # obstáculos de chão (Area2D)
├── Pombo.tscn                      # obstáculo aéreo (Area2D)
└── item_coletavel.tscn             # item bom/ruim (Area2D), configurado por código

res://scripts/
jogo.gd · menino.gd · hud.gd · game_over.gd · menu.gd · configuracoes.gd · item_coletavel.gd · pombo.gd · dados_jogo.gd

res://audios/
trilhasSonoras/ (menu.ogg e jogo.ogg) · efeitosSonoros/ (.wav)
```

## 13. Casos de Uso

Ator único: **Jogador**.

![Diagrama de caso de uso](../diagramaCasoDeUso/diagrama_caso_de_uso.png)

| ID | Caso de uso | Descrição |
|---|---|---|
| UC01 | Jogar partida | Escolhe "Jogar" no menu e inicia a corrida após a contagem regressiva |
| UC02 | Pular | Desvia de obstáculos e alcança itens elevados |
| UC03 | Deslizar | Passa por baixo de elementos altos |
| UC04 | Coletar item | Colide com item saudável ou prejudicial e altera vida e XP |
| UC05 | Usar item de proteção | Ativa Maçã Dourada, Escudo ou Relógio (teclas 1 a 3 ou botões) |
| UC06 | Consultar pontuação e recorde | Acompanha na HUD e na tela de fim de jogo |
| UC07 | Acessar a loja | Abre a loja pelo menu inicial ou pela tela de fim de jogo |
| UC08 | Comprar item | Troca moedas por unidades de item de proteção |
| UC09 | Voltar ao menu | A partir da tela de fim de jogo ou da loja |
| UC10 | Ajustar volume | Altera volume de música e efeitos na tela de Configurações |
| UC11 | Sair | Encerra pela opção "Sair" do menu |
| UC12 | Jogar novamente | Inicia uma nova corrida a partir da tela de fim de jogo (botão ou Espaço/Enter) |

## 14. MVP (versão mínima jogável)

![MVP e evolução do jogo](../mvp/mvp.png)

O MVP é o ciclo completo: **menu → corrida → coleta e obstáculos → barra de vida → fim de jogo → nova partida**, com pontuação e recorde. A loja, os itens de proteção, as configurações de áudio e os efeitos sonoros foram acrescentados sobre esse núcleo.

## 15. Requisitos Técnicos e Restrições do Projeto

**Requisitos da extensão atendidos**
- Godot, exclusivamente 2D, exportado em HTML5, executado no navegador, sem instalação.
- Totalmente estático: todos os arquivos locais, sem API externa, banco de dados remoto ou autenticação.
- Mecânica cíclica e rejogável.
- Exportação sem suporte a threads, compatível com hospedagem estática (GitHub Pages).

**Dados da sessão**
- Moedas, estoque de itens e recorde permanecem durante a sessão do navegador.
- Os volumes de música e efeitos ficam salvos no navegador.
- O jogo é destinado a computador com teclado.

## 16. Áudio e Arte

- **Arte:** pixel art produzida em LibreSprite (personagem, itens, obstáculos, cenário, telas de menu, loja e configurações e cursor).
- **Trilha sonora:** produzida pela equipe, em duas faixas (menu e partida), com repetição contínua.
- **Efeitos sonoros:** sons de coleta de itens saudáveis e de itens prejudiciais; o volume é controlado nas Configurações.

## 17. Proposta Pedagógica

O jogo associa, de forma lúdica, hábitos saudáveis (itens bons e proteções) a hábitos prejudiciais (itens ruins e obstáculos), reforçando a distinção pela repetição, pelo risco imediato e pela recompensa progressiva do sistema de moedas, sem depender de texto expositivo dentro da jogabilidade. A abordagem se alinha ao **ODS 3 (Saúde e Bem-Estar)**.
