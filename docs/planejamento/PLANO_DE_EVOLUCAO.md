# Plano de evolução

**Data:** 2026-12-01 · Proposta. Depende da aprovação do autor. Parte da [auditoria](AUDITORIA_TECNICA.md).

Não dou estimativa em dias: não há histórico de velocidade confiável. Dou o tamanho em PRs pequenos, que é o que já medimos.

## Etapa A: consolidar (antes de qualquer conteúdo novo)

| Entrega | Depende de | Tamanho | Pronto quando |
|---|---|---|---|
| Enviar ao GitHub as três branches locais | nada | sem PR | `git branch -vv` mostra remoto em todas |
| Mesclar #8, #10, #12, #14, #15, #17, #19 | decisão do autor | 7 mesclagens | `main` contém as três missões, a arte e o Android |
| PR da arte no jogo e do reinício | mesclagem acima | 2 PRs | `main` é a versão que roda no celular |
| Itens que saem com o jogador voltam ao lugar | mesclagem | 1 PR | Teste: um cliente sai carregando e a missão ainda conclui |
| Teste de integração estável | mesclagem | 1 PR | 30 execuções seguidas sem falha |

## Etapa B: medir o celular

| Entrega | Depende de | Tamanho | Pronto quando |
|---|---|---|---|
| FPS e tempo de quadro no Galaxy A25 com a arte e 8 personagens | Etapa A | 1 PR e relatório | Números no relatório; se abaixo de 30 FPS, juntar as peças de cada modelo em uma malha |

## Etapa C: o jogo parecer um jogo

Uma coisa por vez, nesta ordem.

| Entrega | Depende de | Tamanho | Pronto quando |
|---|---|---|---|
| Indicação do objetivo e do que está ao alcance | A | 1 PR | Um jogador novo conclui a missão 1 sem instrução |
| Cenário do Egito no lugar do protótipo (chão, céu, luz do `Stage`, casas, Nilo) | A, B | 2 PRs | Nenhuma peça do protótipo visível |
| HUD no estilo da prancha 07 | A | 2 PRs | Texto solto substituído; legível no celular |
| Personagem que dá a missão, com diálogo curto | decisão: quem é o jogador | 2 PRs | Cada missão começa e termina com uma fala |

## Etapa D: missões 4 a 6, com mecânica nova

Cada uma pede um tipo de objetivo novo, logo um ADR curto (o ADR-0010 prevê isso).

| Missão | Mecânica proposta | Liga com a história |
|---|---|---|
| 4. Preparação para a escassez | Estoque com meta e prazo: o grupo decide quanto guardar de cada item | Os sete anos de fartura |
| 5. Distribuição dos recursos | Pedidos de moradores com estoque limitado: atender todos sem zerar | José administra a fome |
| 6. A decisão difícil | Votação do grupo entre duas opções, com consequência visível | Os irmãos de José |

## Etapa E: contas e progresso (Fase 3 do plano mestre)

Nakama e PostgreSQL, login, progresso salvo, token de sessão ligado ao servidor de partida. **Só depois disso o servidor pode ser exposto fora da rede local.**

## Etapa F: produção (Fase 5)

VPS, Docker, backups, monitoramento. Antes, estimar o pico real de jogadores (ADR-0009).

## O que eu não faria agora

- Missões 4 a 6 antes da Etapa A: mais código em cima de 7 PRs abertos.
- Universo de Daniel no jogo: a campanha de José ainda não fecha.
- Os 11 pacotes de arte restantes: a primeira fatia não foi aprovada.
- Nakama: nada do que existe hoje precisa de conta para ser testado.
