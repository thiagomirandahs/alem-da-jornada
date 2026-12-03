# Proposta: modo arcade (procurar os itens pela história)

**Status:** proposta, aguarda aprovação do autor · **Data:** 2026-12-02

## O pedido

Hoje os itens ficam à vista no pátio e o jogador só os carrega ao pedestal. O autor quer que os jogadores **saiam procurando** e cumpram pequenas tarefas ligadas à história para achar cada item, e assim **aprendam** como foram os três decretos e como funciona a linha do tempo.

## Ideia central

Cada item passa por quatro passos, sempre os mesmos:

1. **Ouvir.** Um personagem conta um trecho curto da história (duas ou três frases).
2. **Receber a pista.** Ele diz onde o item está guardado.
3. **Achar.** O item só aparece depois da conversa, num lugar do mapa ligado à história.
4. **Colocar.** Levar ao pedestal certo, como já funciona.

O aprendizado está no passo 1 e se confirma no 4: quem não ouviu não sabe em qual pedestal pôr.

## Exemplo: os três decretos

| Item | Quem conta | O que conta | Onde está |
|---|---|---|---|
| Decreto de Ciro | Escriba do arquivo | Ciro liberta os cativos e autoriza reconstruir o templo (Esdras 1) | Junto aos vasos do templo |
| Decreto de Dario I | Oficial da corte | Dario confirma o decreto de Ciro e o templo é concluído (Esdras 6) | No arquivo real, entre os rolos |
| Decreto de Artaxerxes | Esdras, na estrada | No sétimo ano do rei, Esdras recebe autoridade para restaurar Jerusalém (Esdras 7); é o ponto de partida, 457 a.C. | Com o próprio Esdras, junto ao portão |

Os textos vêm do estudo indicado pelo autor e das passagens que ele cita. Os lugares ("vasos do templo", "arquivo real") são escolha de cenário, a conferir com quem revisa o conteúdo.

## Linha do tempo

Mesmo formato, um personagem por marco: o decreto (457 a.C.), o batismo (27), a cruz (31), o fim das 70 semanas (34) e a purificação do santuário (1844). Cada um explica **a conta** até o seu marco (por exemplo: 69 semanas são 483 anos; 457 a.C. mais 483 anos dá 27 d.C.).

## Cooperação

- Cada personagem fala com **quem chega primeiro**; os outros veem que aquele trecho já foi ouvido e por quem.
- Opção mais forte, para depois: cada jogador recebe uma pista diferente, e o grupo precisa juntá-las.

## O que muda no jogo

| Parte | Mudança | Tamanho |
|---|---|---|
| Servidor | Item "trancado" até alguém falar com o personagem dele. Uma mensagem nova (`request_talk`) e uma regra pura com teste. O servidor recusa pegar item trancado | 1 PR pequeno, com ADR curto |
| Dados | Cada item ganha `quem conta`, `fala` e `pista` | junto |
| Cliente | Personagens no mapa (o kit já tem escriba, oficial, sábio), balão de fala, item que aparece | 1 PR |
| Mapa | Lugares distintos em vez de um pátio só: arquivo, pátio de estudo, portão, jardim | 1 a 2 PRs |

## Ordem sugerida

1. **Etapa 1:** personagens e itens trancados **no pátio atual**, só para os três decretos. Prova a ideia com o menor custo.
2. **Etapa 2:** o autor joga e decide se é isso.
3. **Etapa 3:** mapa maior com os lugares.
4. **Etapa 4:** linha do tempo no mesmo formato.

## Decisões do autor

1. Todos procuram juntos (um ouve, vale para o grupo) ou cada jogador tem de ouvir? Proposta: juntos.
2. Tamanho do mapa: quatro lugares bastam para começar?
3. Os lugares dos itens e os nomes dos personagens (Esdras aparece como personagem?).
4. Tamanho das falas: duas ou três frases, para ler no celular.
5. Quem revisa os textos.

## O que não entra

Combate, perseguição, tempo contra o relógio com punição, pontuação que compare jogadores.
