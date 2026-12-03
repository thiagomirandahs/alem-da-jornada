#!/usr/bin/env bash
# Teste de integração (ADR-0008), sem interface:
#   1. servidor + 2 clientes em script (coleta validada, entrada adulterada, mensagens inválidas, saída de cliente);
#   2. outro servidor + 9 conexões: só 8 entram.
#   3. missão da colheita: 2 clientes colhem os 10 feixes, a conclusão é registrada uma vez e quem entra depois a vê.
#   4. quem sai carregando um item o devolve ao nível.
#   5. campanha de Daniel: linha do tempo (objetivo de associar).
# Uso, na raiz do repositório:  GODOT=/caminho/do/godot bash game/tests/integration/run.sh
# (rode antes: godot --headless --path game --import)
set -u
: "${GODOT:?defina GODOT com o caminho do executável do Godot}"
PORT="${PORT:-17777}"
LOGS="$(mktemp -d)"
PIDS=()
trap 'kill "${PIDS[@]}" 2>/dev/null' EXIT

# start_server <porta> <log>: sobe o servidor e espera ficar pronto; guarda o pid em SERVER
start_server() {
	"$GODOT" --headless --path game res://server/server_world.tscn -- --port="$1" "${@:3}" >"$2" 2>&1 &
	SERVER=$!
	PIDS+=("$SERVER")
	for _ in $(seq 100); do
		grep -q "servidor pronto" "$2" && return 0
		sleep 0.2
	done
	echo "FALHOU: servidor não subiu na porta $1"; cat "$2"; exit 1
}
godot_script() { "$GODOT" --headless --path game -s "$@"; }

status=0
fail() { echo "FALHOU: $1"; status=1; }

# 1. dois clientes
start_server "$PORT" "$LOGS/server.log" --campaign=jose --reset-after=0
SERVER1=$SERVER
bot() { godot_script res://tests/integration/bot.gd -- --role="$1" --port="$PORT" >"$LOGS/$1.log" 2>&1; }
bot a & A=$!
bot b & B=$!
wait "$A"; RA=$?
wait "$B"; RB=$?
kill -0 "$SERVER1" 2>/dev/null; ALIVE1=$?
[ "$RA" -eq 0 ] || fail "cliente a (código $RA)"
[ "$RB" -eq 0 ] || fail "cliente b (código $RB)"
[ "$ALIVE1" -eq 0 ] || fail "o servidor caiu"
grep -qE "ERROR|SCRIPT ERROR|Parse Error" "$LOGS/server.log" && fail "erros no log do servidor"

# 2. limite de jogadores
start_server "$((PORT + 1))" "$LOGS/server2.log" --campaign=jose --reset-after=0
SERVER2=$SERVER
godot_script res://tests/integration/fill.gd -- --port="$((PORT + 1))" >"$LOGS/fill.log" 2>&1; RF=$?
ENTRADAS="$(grep -c "entrou" "$LOGS/server2.log")"
kill -0 "$SERVER2" 2>/dev/null; ALIVE2=$?
[ "$RF" -eq 0 ] || fail "limite de jogadores (código $RF)"
[ "$ENTRADAS" -eq 8 ] || fail "o servidor registrou $ENTRADAS entradas, esperado 8"
[ "$ALIVE2" -eq 0 ] || fail "o servidor caiu com 9 conexões"


# 3. missão coletiva: dois clientes colhem os 10 feixes; quem entra depois vê a missão concluída
start_server "$((PORT + 2))" "$LOGS/server3.log" --campaign=jose --reset-after=0
SERVER3=$SERVER
mbot() { godot_script res://tests/integration/bot.gd -- --role="$1" --port="$((PORT + 2))" >"$LOGS/$1.log" 2>&1; }
mbot w0 & W0=$!
mbot w1 & W1=$!
wait "$W0"; RW0=$?
wait "$W1"; RW1=$?
mbot late; RL=$?
CONCLUSOES="$(grep -c "missão .* concluída" "$LOGS/server3.log")"
kill -0 "$SERVER3" 2>/dev/null; ALIVE3=$?
[ "$RW0" -eq 0 ] || fail "colhedor w0 (código $RW0)"
[ "$RW1" -eq 0 ] || fail "colhedor w1 (código $RW1)"
[ "$RL" -eq 0 ] || fail "cliente tardio (código $RL)"
[ "$CONCLUSOES" -eq 3 ] || fail "o servidor registrou $CONCLUSOES conclusões, esperado 3 (uma por missão)"
[ "$ALIVE3" -eq 0 ] || fail "o servidor caiu na missão"

# 4. quem sai carregando devolve o item: um cliente coleta um saco e sai; outro entra e coleta o mesmo saco
start_server "$((PORT + 3))" "$LOGS/server4.log" --campaign=jose --reset-after=0
SERVER4=$SERVER
dbot() { godot_script res://tests/integration/bot.gd -- --role="$1" --port="$((PORT + 3))" >"$LOGS/$1.log" 2>&1; }
dbot drop; RD=$?
dbot pick; RP=$?
kill -0 "$SERVER4" 2>/dev/null; ALIVE4=$?
[ "$RD" -eq 0 ] || fail "cliente que coleta e sai (código $RD)"
[ "$RP" -eq 0 ] || fail "cliente que recolhe o item devolvido (código $RP)"
[ "$(grep -c "Saco01 devolvido" "$LOGS/server4.log")" -eq 2 ] || fail "esperadas 2 devoluções do saco (os dois clientes saem carregando)"
[ "$ALIVE4" -eq 0 ] || fail "o servidor caiu na devolução"

# 5. campanha de Daniel (padrão), linha do tempo: lugar errado recusado, cada marco no seu lugar, missão concluída
start_server "$((PORT + 4))" "$LOGS/server5.log" --reset-after=2
SERVER5=$SERVER
godot_script res://tests/integration/bot.gd -- --role=tl --port="$((PORT + 4))" >"$LOGS/tl.log" 2>&1; RT=$?
kill -0 "$SERVER5" 2>/dev/null; ALIVE5=$?
[ "$RT" -eq 0 ] || fail "linha do tempo (código $RT)"
[ "$(grep -c "liberado" "$LOGS/server5.log")" -eq 12 ] || fail "esperadas 12 liberações por narrador (4 símbolos, 3 decretos, 5 marcos)"
[ "$(grep -c "trancado" "$LOGS/server5.log")" -eq 1 ] || fail "o item trancado não foi recusado"
[ "$(grep -c "missão imperios concluída" "$LOGS/server5.log")" -eq 1 ] || fail "os impérios não foram concluídos uma vez"
[ "$(grep -c "missão decretos concluída" "$LOGS/server5.log")" -eq 1 ] || fail "os decretos não foram concluídos uma vez"
[ "$(grep -c "missão linha_do_tempo concluída" "$LOGS/server5.log")" -eq 1 ] || fail "a linha do tempo não foi concluída uma vez"
[ "$(grep -c "lugar_errado" "$LOGS/server5.log")" -eq 1 ] || fail "o lugar errado não foi recusado"
[ "$(grep -c "partida reiniciada" "$LOGS/server5.log")" -eq 1 ] || fail "a partida não reiniciou uma vez"
[ "$ALIVE5" -eq 0 ] || fail "o servidor caiu na linha do tempo"
if [ "$status" -ne 0 ]; then
	for f in server a b server2 fill server3 w0 w1 late server4 drop pick server5 tl; do echo "----- $f.log"; cat "$LOGS/$f.log"; done
else
	echo "rede ok: 2 clientes, coleta validada pelo servidor, 9ª conexão recusada, três missões concluídas, cada uma uma vez, item devolvido por quem sai, linha do tempo concluída e partida reiniciada"
	grep -E "coletou|recusado" "$LOGS/server.log"
fi
exit "$status"
