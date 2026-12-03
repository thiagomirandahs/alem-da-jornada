# ADR-0012: Itens liberados por narrador (modo arcade)

- **Status:** Aceito em 2026-12-02 pelo autor do projeto (já implementado e mesclado)
- **Data:** 2026-12-02

## Contexto

O autor quer que os jogadores procurem os itens ouvindo a história de cada um (`docs/design/modo-arcade.md`). Hoje todo item da missão pode ser pego desde o início.

## Decisão proposta

- Uma missão pode declarar `tellers` (item → narrador). Item com narrador começa **trancado**.
- Mensagem nova do cliente, `request_talk(narrador)`. O servidor confere que o narrador existe na campanha e que o jogador está ao alcance, e então libera o item **para a partida inteira** (`push_unlocked`).
- O servidor recusa pegar item trancado (`trancado`). A regra é pura (`Missions.is_locked`), com teste.
- As falas ficam nos dados da missão; o cliente só as mostra.

## Alternativas

1. Trancar só no cliente (esconder o item). Mais simples, mas a regra ficaria só na interface, o que o AGENTS.md proíbe.
2. Liberar por jogador. Mais estado e menos cooperação; fica para quando houver pistas por jogador.

## Consequências

- Mais um estado por partida (`_unlocked`), enviado a quem entra depois e zerado no reinício.
- O servidor passa a conhecer a posição dos narradores (grupo `teller` no nível).
