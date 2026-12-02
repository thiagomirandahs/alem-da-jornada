# Auditoria técnica

**Data:** 2026-12-01 · **Quem fez:** agente de IA, a pedido do autor · **Escopo:** repositório inteiro, PRs abertos e branches locais

Tudo aqui foi conferido no repositório nesta data. O que não foi conferido está na seção 9.

## 1. Onde o código está

`main` tem só a fundação. Quase todo o jogo está fora dela.

| Onde | Conteúdo | CI |
|---|---|---|
| `main` (`887c794`) | Fase 0, personagem e câmera no PC, servidor autoritativo, uma coleta validada, medição de carga | passa |
| PR #8 | Android: tela de conexão, toque, APK | passa, mesclável |
| PR #10 | Kit de arte e 8 pranchas dos Desbravadores | passa, mesclável |
| PR #12 (sobre #10) | Kit de José e Daniel e 5 pranchas | passa, mesclável |
| PR #14 | Missão 1 | passa, mesclável |
| PR #15 | ADR-0010, só documento | passa, mesclável |
| PR #17 (sobre #14) | Missão 2 | passa, mesclável |
| PR #19 (sobre #17) | Missão 3 | passa, mesclável |
| `feature/20-arte-no-jogo` | Arte no cliente, paredes, retorno após queda | **só local, sem PR** |
| `feature/21-reinicio-partida` | Reinício da partida, mensagens em português | **só local, sem PR** |
| `test/android-preview` | Tudo junto; é o que roda no Galaxy A25 | **só local, sem PR** |

Tamanho: 4.901 linhas de GDScript na branch de preview.

## 2. Testes executados nesta auditoria

Na branch `test/android-preview`, Godot 4.7.2, Windows:

| Teste | Resultado real |
|---|---|
| Unitários (`tests/run.gd`) | **62 passaram, 0 falharam** |
| Integração (`tests/integration/run.sh`), 9 execuções | **8 passaram, 1 falhou** (os dois colhedores falharam; não consegui reproduzir para ver a causa) |
| CI dos 7 PRs abertos | Todos verdes |

Não executados: medição de carga, FPS no celular com a arte nova.

## 3. O que funciona

- Servidor autoritativo com ENet: posição, coleta, entrega e conclusão decididas só no servidor. Entrada inválida é descartada. Máximo de 8 jogadores, 9ª conexão recusada.
- Três missões em sequência (colher, transportar, armazenar), com estado enviado a quem entra depois e reinício da partida.
- Cliente no PC e no Android (Galaxy A25): o autor concluiu a missão 1 no celular pelo Wi-Fi.
- Kit de arte por código, com teste automático de paleta, material, geometria e orçamento de triângulos.
- Processo: issues, PRs pequenos, CI com verificação de segredos, ADRs.

## 4. Parcialmente implementado

- **Arte no jogo:** só o jogador e os objetos usam o kit. Chão, céu, luz e paredes são os do protótipo.
- **Interface:** um rótulo de texto no canto. A prancha 07 (diário de expedição) não foi implementada.
- **Controles de toque:** funcionam, mas ninguém avaliou conforto.
- **Missões 2 e 3:** mesma mecânica (pegar e entregar), só muda o item e o destino.
- **ADR-0010:** implementado nos PRs #17 e #19, mas ainda com status "Proposto".

## 5. Problemas

| # | Gravidade | Problema | Evidência |
|---|---|---|---|
| 1 | **Crítico** | Três branches com o jogo jogável existem só neste PC. Um problema no disco perde a arte no jogo, o reinício e a integração com Android | `git branch -vv`: sem remoto |
| 2 | **Crítico** | Sem autenticação nem criptografia: quem alcança a porta entra e joga | ADR-0008, "Consequências". Aceitável só em rede local |
| 3 | **Alto** | Jogador que sai carregando sacos ou jarros trava a missão: os itens ficam "com ele" para sempre | `_taken` guarda o peer e `_on_peer_disconnected` não devolve nada |
| 4 | **Alto** | Teste de integração instável (1 falha em 9). Um teste que falha sozinho deixa de ser confiável e pode travar o CI | Seção 2 |
| 5 | **Alto** | 7 PRs abertos, 3 empilhados, e o mesmo arquivo (`net_client.gd`) alterado em 5 lugares. Já houve conflito ao juntar | Conflito resolvido à mão na preview |
| 6 | **Alto** | Custo de desenho no celular desconhecido: cada personagem do kit tem de 40 a 87 peças, cada uma um objeto de desenho separado. Com 8 jogadores e o cenário, são centenas | `Figures.build` cria um `MeshInstance3D` por peça; FPS não medido |
| 7 | **Médio** | Sem limite de frequência para `send_input`: um cliente pode inundar o servidor | Só coleta e entrega têm intervalo mínimo |
| 8 | **Médio** | O cliente mostra "Conectado" por cerca de 30 s depois que o servidor cai | Observado no teste de Android anterior |
| 9 | **Médio** | Sem reconexão: quem cai volta como jogador novo, sem a carga | Não existe identidade de jogador além do peer |
| 10 | **Médio** | O botão de interagir pede o item mais próximo mesmo longe; não há indicação do objetivo nem do que está ao alcance | Log do teste no celular: 4 recusas "longe" seguidas |
| 11 | **Médio** | README descreve só a Fase 1; não cita missões | `README.md` linha 9 |
| 12 | **Baixo** | Nível com caixas escondidas por baixo dos modelos do kit (duas representações do mesmo objeto) | `_dress_level` em `net_client.gd` |
| 13 | **Baixo** | Títulos das missões no HUD saem sem acento ("Armazens"); o campo `title` de `Missions.LIST` não é usado | `_on_mission` usa `capitalize()` |
| 14 | **Baixo** | Todos renascem no mesmo ponto após queda ou reinício | `SPAWN_AT` único |

Não encontrei: segredos no repositório (o CI confere), dependências externas (não há nenhuma além do Godot), regra de negócio só no cliente.

## 6. Segurança

- Bom: validação de tipo e tamanho em toda mensagem, identidade pelo remetente da conexão, servidor escuta só em `127.0.0.1` por padrão, clientes não falam entre si.
- Falta (itens 2 e 7): autenticação, criptografia e limite de frequência. **Não expor o servidor à internet antes disso.**
- Recompensa e progresso ainda não existem, então não há o que fraudar. Quando existirem, só o backend grava (AGENTS.md).

## 7. Desempenho e escala

- Servidor, medido em novembro: uma partida de 8 jogadores custa cerca de 10,6% de um núcleo e 86 MB. A saída de rede cresce com o quadrado dos jogadores.
- 4.000 cadastrados não são 4.000 simultâneos. **O pico real nunca foi estimado com dados**, e é ele que define o custo (ADR-0009).
- Celular: 60 FPS medidos **antes** da arte. Depois, não medido (item 6).

## 8. Arquitetura

- A separação está correta: regras puras em `game/shared/`, decisão em `game/server/`, desenho em `game/client/`.
- Risco: `net_client.gd` acumula conexão, entrada, HUD, toque, arte do nível e missões. É o arquivo que mais conflita. Dividir antes de crescer.
- Risco: o nível é uma cena única com tudo dentro. Três missões no mesmo terreno de 40 por 40 m não escalam para seis.

## 9. Não verificado

- Medição de carga e FPS no celular nesta data.
- Jogo com várias pessoas reais ao mesmo tempo (só bots).
- Precisão histórica da arte.
- Causa da falha intermitente do teste de integração.
- Funcionamento em outro Android além do Galaxy A25.

## 10. Prioridades

1. Enviar as branches locais ao GitHub (item 1).
2. Mesclar a pilha de PRs (item 5).
3. Corrigir o travamento por saída de jogador e a instabilidade do teste (itens 3 e 4).
4. Medir o celular com a arte (item 6).
5. Só então, conteúdo novo.
