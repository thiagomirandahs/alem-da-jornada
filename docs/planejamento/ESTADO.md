# Além da Jornada: estado em 2026-12-01, depois da consolidação

Substitui o `ESTADO.md` do pacote visual. A [auditoria](AUDITORIA_TECNICA.md) foi escrita **antes** da consolidação; os itens 1 e 5 dela estão resolvidos.

## `main` (`4b97bee`)

Contém, mesclados nesta ordem em 2026-12-01, com merge comum (sem squash):

| PR | Conteúdo | Commit de merge |
|---|---|---|
| #15 | ADR-0010, missões como dados | `61e71a7` |
| #14 | Missão 1, A grande colheita | `ce7120c` |
| #17 | Missão 2, O transporte dos alimentos | `7ef1830` |
| #19 | Missão 3, Organização dos armazéns | `15829b5` |
| #10 | Kit de arte e 8 pranchas dos Desbravadores | `341652d` |
| #12 | Kit de José e Daniel e 5 pranchas | `3f46222` |
| #8 | Android: tela de conexão, toque, APK | `4b97bee` |

Único conflito: `net_client.gd` no #8. Resolvido na branch dele mantendo os dois lados (toque e menu do Android; missões e entrega). O botão de toque "Interagir" passou a entregar também, como a tecla E. O CI do #8 passou depois da resolução.

## Testes em `main` depois da consolidação

| Teste | Resultado real |
|---|---|
| Unitários | **61 passaram, 0 falharam** (o 62º citado antes pertence a `feature/20-arte-no-jogo`, ainda fora de `main`) |
| Integração, 10 execuções seguidas | **9 passaram, 1 falhou** (a 10ª) |
| Celular (Galaxy A25, USB, servidor na rede local) | App de `main` instalado, conectou, andou pelo joystick, coletou 2 feixes pelo botão; HUD mostrou "Colheita: 2/10". **59,9 FPS**, p95 de 16,67 ms |

### Instabilidade registrada

Na execução que falhou, um colhedor entregou um saco e na entrega seguinte recebeu `longe`: ele foi empurrado para fora do alcance do celeiro pelo outro jogador, que chegou ao mesmo ponto. O outro colhedor ficou esperando e o tempo esgotou.

- É defeito do **teste** (os dois bots param no mesmo lugar) e também um **comportamento real do jogo**: jogadores se empurram.
- Mesma família das falhas vistas antes (1 em 9 na auditoria).
- Não corrigido nesta etapa.

## Fora de `main`

| Onde | Conteúdo | Situação |
|---|---|---|
| PR #20 | Auditoria, plano, backlog e este arquivo | aberto |
| `feature/20-arte-no-jogo` | Modelos do kit no jogo, paredes nas bordas, retorno após queda | no GitHub, sem PR; precisa ser refeita sobre `main` |
| `feature/21-reinicio-partida` | Reinício da partida, recusas em português | no GitHub, sem PR; idem |
| `test/android-preview` | Junção de teste | no GitHub; pode ser apagada quando as duas acima entrarem |

**Consequência visível:** o jogo em `main` voltou a ter cápsula azul e caixas, e o mapa não tem paredes (dá para cair). A versão com arte está nas duas branches acima.

## Corrigido depois da consolidação

- PR #22 (issue #21), mesclado em `cd796ca`: itens carregados voltam ao nível quando o jogador sai. Resolve o item 3 da auditoria. Não visto em cliente com tela, só por bots.

## Próxima etapa

A definir com o autor. Candidatas, pela auditoria: estabilizar o teste de integração (jogadores se empurram) e trazer para `main` a arte no jogo e o reinício. As 29 issues do backlog **não** foram criadas.

## Não verificado

- Missões 2 e 3 jogadas no celular nesta versão (só a 1 foi exercitada pelo `adb`).
- Jogo com várias pessoas reais.
- Cliente de PC com janela nesta versão (só os bots e o celular).
- Medição de carga do servidor.
