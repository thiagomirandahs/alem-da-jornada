# Além da Jornada: estado em 2026-12-09

A [auditoria](AUDITORIA_TECNICA.md) é de 2026-12-01, antes da consolidação; vários itens dela já foram resolvidos (veja abaixo).

## `main` (`c9abd78`)

**Campanha padrão: Daniel**, a profecia das 2.300 tardes e manhãs ([roteiro](../design/profecia-2300.md), [modo arcade](../design/modo-arcade.md)).

| Parte | O que há |
|---|---|
| Missão 1, os impérios | Quatro intérpretes; carneiro, bode, chifre notável e quatro chifres vão a Medo-Pérsia, Grécia, Alexandre e os quatro generais |
| Missão 2, os três decretos | Três narradores (escriba, oficial, Esdras) em três lugares: Arquivo real, Salão da corte, Estrada para Jerusalém. O decreto fica trancado até alguém ouvir o narrador. Cada um vai ao pedestal do que fez |
| Missão 3, a linha do tempo | Cinco narradores, um por marco (457 a.C., 27, 31, 34, 1844). Cada tabuleta vai ao pedestal do acontecimento |
| Jogo | Mapa de 60 x 60 m, HUD com progresso e dicas, seta para o próximo lugar, texto de cada marco, reinício da partida |
| Personagens | Daniel e companheiros, com caminhada articulada |
| Plataformas | PC e Android (APK de debug), servidor autoritativo, até 8 jogadores na rede local |
| Campanha de José | Três missões (colher, transportar, armazenar), com `--campaign=jose` |

Capítulos do roteiro: **3 de 7 construídos** (o 2, impérios; o 5, decretos; o 6, linha do tempo). Faltam: a pergunta em Susã, o princípio dia-ano, as 70 semanas e o santuário.

## Testes em `main`

| Teste | Resultado real em 2026-12-09 |
|---|---|
| Unitários | **73 passaram, 0 falharam** |
| Integração (1 execução após a última mesclagem) | passou |

## Celular (Galaxy A25)

- 2026-12-03, ou antes: o capítulo dos impérios jogado do começo ao fim por comandos de toque (59 FPS).
- Visto em versões anteriores: os decretos jogados do começo ao fim por comandos de toque (conclusão no log do servidor), a linha do tempo antes de ter narradores, a seta, os rótulos, cerca de 59 a 60 FPS.
- **Não registrado:** a linha do tempo com narradores jogada no celular; o reinício visto na tela; mais de um jogador real.

## Resolvido desde a auditoria

Branches só locais (item 1), itens de quem sai (3), pilha de PRs (5), recusas em português e rótulos (13 e parte do 10), arte no jogo e indicação do próximo objetivo.

## Pendências

- **Revisão de conteúdo pelo autor:** falas, nomes dos narradores, lugares e a identificação de símbolos.
- **Teste de integração dos dois colhedores (José):** falha às vezes; causa não confirmada.
- **Segurança:** sem autenticação nem criptografia. Só rede local.
- **Sem som.** Sem contas, sem progresso salvo.
- Rótulos e textos longos ainda podem se sobrepor em alguns ângulos.
- FPS com 8 jogadores não medido.
- Branches antigas já mescladas continuam no GitHub.

## Próxima etapa

A definir com o autor. Candidata: o capítulo 3 do roteiro (um dia por um ano).
