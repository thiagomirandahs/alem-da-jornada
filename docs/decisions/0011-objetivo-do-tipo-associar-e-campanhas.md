# ADR-0011: Objetivo do tipo "associar" e campanhas como dados

- **Status:** Aceito em 2026-12-02 pelo autor do projeto (já implementado e mesclado)
- **Data:** 2026-12-01

## Contexto

O autor decidiu que o foco do jogo passa a ser a profecia das 2.300 tardes e manhãs (Daniel 8 e 9), com o roteiro em `docs/design/profecia-2300.md`. O primeiro capítulo a construir é a linha do tempo: cada ano (457 a.C., 27, 31, 34, 1844) tem um acontecimento certo. O ADR-0010 só previa "coletar" e "entregar numa zona" e dizia que um tipo novo pede nova decisão. As missões de José precisam continuar existindo, porque os testes de rede dependem delas.

## Decisão proposta

- **Objetivo "associar" (`kind: "place"`):** a missão traz pares item → lugar. O servidor só aceita a entrega quando o jogador, no alcance do lugar, carrega o item daquele lugar. No lugar errado responde `lugar_errado` e o item continua com o jogador. Regra pura em `Delivery.check_place` e `Delivery.match_for`, com teste.
- **Campanhas como dados (`Missions.CAMPAIGNS`):** `daniel` (padrão) e `jose`. O servidor escolhe com `--campaign=`, ignora itens e lugares de outra campanha e recusa subir com campanha desconhecida. O cliente descobre a campanha pela primeira missão que o servidor informa e mostra só o que é dela.
- Os textos mostrados ao jogador (anos e acontecimentos) ficam nos dados da missão, com origem no estudo indicado pelo autor.

## Alternativas

1. Um nível por campanha (cenas separadas). Mais limpo, mas duplica chão, muros e testes agora. Fica para quando houver o segundo cenário (Susã).
2. Apagar as missões de José. Quebra a integração sem ganho.

## Consequências

- Um único nível carrega os nós das duas campanhas; os que não são da campanha ficam invisíveis no cliente e inexistentes no servidor.
- "Ordenar" e "medir" (roteiro) ainda não existem: os pedestais ficam em ordem fixa e o jogador associa ano e acontecimento. A distância proporcional não foi feita (27, 31 e 34 ficariam a centímetros).
- Se uma campanha precisar de cenário próprio, vale a alternativa 1 e nova decisão.
