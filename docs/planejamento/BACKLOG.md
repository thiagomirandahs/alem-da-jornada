# Backlog proposto

**Data:** 2026-12-01 · Lista para virar issues **depois da aprovação do autor**. Nenhuma foi criada ainda. Ordem dentro de cada grupo é a prioridade. Origem: [auditoria](AUDITORIA_TECNICA.md) e [plano](PLANO_DE_EVOLUCAO.md).

## Técnicas
1. Devolver ao nível os itens de quem sai da partida (auditoria, item 3).
2. Estabilizar o teste de integração (item 4).
3. Dividir `net_client.gd`: conexão, HUD, arte do nível (seção 8).
4. Limite de frequência para `send_input` (item 7).
5. Aviso "sem resposta do servidor" depois de 3 s (item 8).
6. Remover as caixas do protótipo do nível quando o kit for a única representação (item 12).
7. Atualizar o README (item 11).

## Jogabilidade
1. Indicação do próximo objetivo e destaque do item ao alcance (item 10).
2. Personagem que entrega a missão, com diálogo.
3. Missão 4, com ADR do tipo de objetivo.
4. Missão 5, idem.
5. Missão 6, idem.
6. Registro da jornada (o que o grupo fez em cada missão).

## Visuais
1. Cenário do Egito com o kit (chão, céu, luz, casas, Nilo).
2. HUD no estilo diário de expedição (prancha 07).
3. Cabeça dos personagens menos "caixa" (revisão de José e Daniel, seção 3).
4. Títulos das missões com acento, vindos de `Missions.LIST` (item 13).

## Multiplayer
1. Pontos de entrada distintos por jogador (item 14).
2. Reconexão com identidade do jogador (item 9). Depende de contas.
3. Criação e encerramento formal de partida.
4. Predição de movimento no cliente, depois de medir a latência real.

## Android
1. Medir FPS com a arte e 8 personagens (item 6).
2. Juntar as peças de cada modelo em uma malha, se a medição pedir.
3. Avaliar conforto do joystick e da câmera com o autor jogando.
4. Testar em um segundo aparelho, mais fraco.

## Infraestrutura
1. Nakama e PostgreSQL locais em Docker (Fase 3).
2. Token de sessão ligado ao servidor de partida; avaliar DTLS (item 2).
3. Estimativa do pico real de jogadores (ADR-0009).
4. VPS, backups e monitoramento (Fase 5).
