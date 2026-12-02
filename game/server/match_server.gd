extends Node3D
## Servidor da partida: dono do estado oficial (ADR-0003, ADR-0008). Sem tela.
## Uso: godot --headless --path game res://server/server_world.tscn -- [--port=7777] [--bind=127.0.0.1] [--stats]

const COLLECT_COOLDOWN_MSEC := 300
const STATS_INTERVAL_SEC := 5.0
const SPAWN_AT := Vector3(0, 0.1, 2.0)

var _bodies: Dictionary = {} # peer -> CharacterBody3D
var _inputs: Dictionary = {} # peer -> {"move": Vector2, "yaw": float}, só o último vale
var _objects: Dictionary = {} # id -> posição dos itens coletáveis do nível
var _taken: Dictionary = {} # id -> peer que coletou
var _zones: Dictionary = {} # id -> posição das zonas de entrega
var _tellers: Dictionary = {} # id -> posição dos narradores
var _unlocked: Dictionary = {} # item -> peer que ouviu o narrador (ADR-0012)
var _delivered: Dictionary = {} # id -> peer que entregou
var _missions: Array = [] # missões da campanha escolhida (--campaign=)
var _needed: Array = [] # por missão (ordem de _missions): ids exigidos
var _mission_done: Array = [] # por missão: já concluída
var _reset_after := 20.0 # segundos entre a última missão e o reinício (--reset-after=); 0 desliga
var _reset_pending := false
var _last_collect: Dictionary = {} # peer -> instante do último pedido (ms)
var _spawned := 0
var _tick := 0
var _stats: ServerStats # só existe com --stats
var _stats_last_msec := 0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var _session: Session = $Session
@onready var _players: Node3D = $Players


func _ready() -> void:
	Engine.max_fps = 60 # sem tela, girar mais rápido que a física só gasta CPU
	var args := OS.get_cmdline_user_args()
	var port := CmdArgs.value(args, "port", str(Session.PORT)).to_int()
	var peer := ENetMultiplayerPeer.new()
	peer.set_bind_ip(CmdArgs.value(args, "bind", "127.0.0.1")) # exposição em rede só se pedida
	if port < 1024 or port > 65535 or peer.create_server(port, Session.MAX_PLAYERS) != OK:
		printerr("ERRO: não foi possível abrir a porta %s" % CmdArgs.value(args, "port", str(Session.PORT)))
		get_tree().quit(1)
		return
	multiplayer.multiplayer_peer = peer
	(multiplayer as SceneMultiplayer).server_relay = false # clientes não falam entre si
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	_session.input_received.connect(_on_input)
	_session.collect_requested.connect(_on_collect_requested)
	_session.deliver_requested.connect(_on_deliver_requested)
	_session.talk_requested.connect(_on_talk_requested)
	var campaign := CmdArgs.value(args, "campaign", Missions.DEFAULT)
	_missions = Missions.list(campaign)
	if _missions.is_empty():
		printerr("ERRO: campanha desconhecida: %s" % campaign)
		get_tree().quit(1)
		return
	for node in get_tree().get_nodes_in_group("collectable"):
		if Missions.owns(campaign, str(node.name)): # itens de outra campanha não existem nesta partida
			_objects[str(node.name)] = (node as Node3D).global_position
	for node in get_tree().get_nodes_in_group("teller"):
		if Missions.owns(campaign, str(node.name)):
			_tellers[str(node.name)] = (node as Node3D).global_position
	for node in get_tree().get_nodes_in_group("delivery_zone"):
		if Missions.owns(campaign, str(node.name)):
			_zones[str(node.name)] = (node as Node3D).global_position
	for def in _missions:
		_needed.append(Missions.needed(def, _objects))
		_mission_done.append(false)
	_reset_after = CmdArgs.value(args, "reset-after", "20").to_float()
	if args.has("--stats"):
		_stats = ServerStats.new()
		_stats_last_msec = Time.get_ticks_msec()
		var timer := Timer.new()
		timer.wait_time = STATS_INTERVAL_SEC
		timer.timeout.connect(_print_stats)
		add_child(timer)
		timer.start()
	print("servidor pronto na porta %d" % port)


func _physics_process(delta: float) -> void:
	var start := Time.get_ticks_usec()
	_simulate(delta)
	if _stats != null:
		_stats.record_tick(Time.get_ticks_usec() - start)


func _print_stats() -> void:
	var host := (multiplayer.multiplayer_peer as ENetMultiplayerPeer).host
	var now := Time.get_ticks_msec()
	var seconds := (now - _stats_last_msec) / 1000.0
	_stats_last_msec = now
	print(_stats.report(_bodies.size(), seconds,
		host.pop_statistic(ENetConnection.HOST_TOTAL_SENT_DATA),
		host.pop_statistic(ENetConnection.HOST_TOTAL_RECEIVED_DATA),
		OS.get_static_memory_usage()))


func _simulate(delta: float) -> void:
	var positions := {}
	for peer in _bodies:
		var body: CharacterBody3D = _bodies[peer]
		var input: Dictionary = _inputs.get(peer, {"move": Vector2.ZERO, "yaw": 0.0})
		body.velocity = Movement.step(body.velocity, input.move, input.yaw, body.is_on_floor(), _gravity, delta)
		body.move_and_slide()
		if Movement.fell(body.position.y):
			body.position = SPAWN_AT
			body.velocity = Vector3.ZERO
		positions[peer] = body.position
	if positions.is_empty():
		return
	_tick += 1
	_session.push_state.rpc(_tick, positions)


func _on_peer_connected(peer: int) -> void:
	var body := CharacterBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = CapsuleShape3D.new()
	shape.position.y = 1.0
	body.add_child(shape)
	_players.add_child(body)
	body.position = Vector3(float(_spawned % Session.MAX_PLAYERS) * 1.2 - 4.2, 0.1, 2.0)
	_spawned += 1
	_bodies[peer] = body
	for id in _taken: # quem entra depois também precisa saber o que já foi coletado
		_session.push_collected.rpc_id(peer, id, _taken[id])
	for item in _unlocked:
		_session.push_unlocked.rpc_id(peer, item, _unlocked[item])
	for i in _missions.size():
		_session.push_mission.rpc_id(peer, _missions[i].id, Mission.progress(_needed[i], _completions(i)), _needed[i].size(), _mission_done[i])
	print("jogador %d entrou (%d/%d)" % [peer, _bodies.size(), Session.MAX_PLAYERS])


func _on_peer_disconnected(peer: int) -> void:
	if _bodies.has(peer):
		_bodies[peer].queue_free()
	_bodies.erase(peer)
	_inputs.erase(peer)
	_last_collect.erase(peer)
	for def in _missions: # o que ele carregava volta ao lugar; o que já colheu ou entregou fica
		if def.kind != "collect":
			for id in _carried(peer, def):
				_taken.erase(id)
				_session.push_returned.rpc(id)
				print("%s devolvido: jogador %d saiu" % [id, peer])
	print("jogador %d saiu (%d/%d)" % [peer, _bodies.size(), Session.MAX_PLAYERS])


func _on_input(peer: int, move: Vector2, yaw: float) -> void:
	if _bodies.has(peer):
		_inputs[peer] = {"move": move, "yaw": yaw}


func _on_collect_requested(peer: int, id: String) -> void:
	if not _bodies.has(peer):
		return
	var now := Time.get_ticks_msec()
	if now - int(_last_collect.get(peer, -COLLECT_COOLDOWN_MSEC)) < COLLECT_COOLDOWN_MSEC:
		_session.push_denied.rpc_id(peer, id, "rapido")
		return
	_last_collect[peer] = now
	var reason := Interaction.check((_bodies[peer] as CharacterBody3D).position, _objects, _taken, id)
	if reason.is_empty() and Missions.is_locked(_missions, id, _unlocked):
		reason = "trancado" # ninguém ouviu o narrador deste item ainda
	if reason.is_empty():
		_taken[id] = peer
		_session.push_collected.rpc(id, peer)
		print("jogador %d coletou %s" % [peer, id])
		if _in_mission(id):
			_update_missions()
	else:
		_session.push_denied.rpc_id(peer, id, reason)
		print("jogador %d recusado em %s: %s" % [peer, id, reason])


func _on_deliver_requested(peer: int, zone: String) -> void:
	if not _bodies.has(peer):
		return
	var now := Time.get_ticks_msec()
	if now - int(_last_collect.get(peer, -COLLECT_COOLDOWN_MSEC)) < COLLECT_COOLDOWN_MSEC:
		_session.push_denied.rpc_id(peer, zone, "rapido")
		return
	_last_collect[peer] = now
	var active := _active_delivery()
	if active.is_empty():
		_session.push_denied.rpc_id(peer, zone, Delivery.NO_MISSION)
		return
	var carried := _carried(peer, active)
	var here := (_bodies[peer] as CharacterBody3D).position
	var item := ""
	var reason := ""
	if active.kind == "place": # cada item tem o seu lugar; no errado ele continua com o jogador
		reason = Delivery.check_place(here, _zones, zone, carried, active.pairs)
		item = Delivery.match_for(zone, carried, active.pairs)
	else:
		reason = Delivery.check(here, _zones, zone, active.zone, carried)
		if reason.is_empty():
			item = carried[0]
	if reason.is_empty():
		_delivered[item] = peer
		_session.push_delivered.rpc(item, peer)
		print("jogador %d entregou %s em %s" % [peer, item, zone])
		_update_missions()
	else:
		_session.push_denied.rpc_id(peer, zone, reason)
		print("jogador %d recusado na entrega em %s: %s" % [peer, zone, reason])


## O que conta como progresso da missão i: coletas ou entregas.
func _completions(i: int) -> Dictionary:
	return _taken if _missions[i].kind == "collect" else _delivered


func _in_mission(id: String) -> bool:
	for needed in _needed:
		if needed.has(id):
			return true
	return false


## Missão de entrega ativa (a primeira não concluída), ou {} se a ativa não é de entrega.
func _active_delivery() -> Dictionary:
	var i := Mission.active_index(_mission_done)
	if i < _missions.size() and _missions[i].kind != "collect":
		return _missions[i]
	return {}


## Informa o progresso de todas as missões e conclui, uma única vez, cada uma que atingiu a meta.
func _update_missions() -> void:
	for i in _missions.size():
		var done := Mission.is_done(_needed[i], _completions(i))
		_session.push_mission.rpc(_missions[i].id, Mission.progress(_needed[i], _completions(i)), _needed[i].size(), done)
		if done and not _mission_done[i]:
			_mission_done[i] = true
			print("missão %s concluída: por jogador %s" % [_missions[i].id, Mission.contributions(_needed[i], _completions(i))])
	_schedule_reset()


## O que o jogador carrega da missão: coletou e ainda não entregou.
func _carried(peer: int, def: Dictionary) -> Array[String]:
	if def.kind == "place":
		return Delivery.carried_of(peer, def.pairs.keys(), _taken, _delivered)
	return Delivery.carried_by(peer, def.prefix, _taken, _delivered)


## Quando a última missão conclui, espera um pouco (para todos lerem) e recomeça a partida.
func _schedule_reset() -> void:
	if _reset_after <= 0.0 or _reset_pending or _mission_done.has(false):
		return
	_reset_pending = true
	await get_tree().create_timer(_reset_after).timeout
	_taken.clear()
	_delivered.clear()
	_unlocked.clear()
	_mission_done.fill(false)
	for peer in _bodies:
		(_bodies[peer] as CharacterBody3D).position = SPAWN_AT
	_reset_pending = false
	_session.push_reset.rpc()
	for i in _missions.size():
		_session.push_mission.rpc(_missions[i].id, 0, _needed[i].size(), false)
	print("partida reiniciada")


## Falar com um narrador libera o item dele para a partida inteira (ADR-0012).
func _on_talk_requested(peer: int, teller: String) -> void:
	if not _bodies.has(peer):
		return
	var now := Time.get_ticks_msec()
	if now - int(_last_collect.get(peer, -COLLECT_COOLDOWN_MSEC)) < COLLECT_COOLDOWN_MSEC:
		_session.push_denied.rpc_id(peer, teller, "rapido")
		return
	_last_collect[peer] = now
	var item := Missions.item_of_teller(_missions, teller)
	if not _tellers.has(teller) or item.is_empty():
		_session.push_denied.rpc_id(peer, teller, Interaction.NOT_FOUND)
	elif (_bodies[peer] as CharacterBody3D).position.distance_to(_tellers[teller]) > Interaction.REACH:
		_session.push_denied.rpc_id(peer, teller, Interaction.TOO_FAR)
	elif _unlocked.has(item):
		_session.push_unlocked.rpc_id(peer, item, _unlocked[item]) # já ouvido: só repete a fala para quem pediu
	else:
		_unlocked[item] = peer
		_session.push_unlocked.rpc(item, peer)
		print("jogador %d ouviu %s: %s liberado" % [peer, teller, item])
