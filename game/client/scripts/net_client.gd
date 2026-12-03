extends Node3D
## Cliente de rede (ADR-0003, ADR-0008): envia comandos e mostra o estado que o servidor manda.
## Uso (PC): godot --path game res://client/scenes/net_client.tscn -- [--connect=127.0.0.1:7777] [--touch]
## No Android, a tela de conexão (connect_screen.tscn) passa o endereço por ClientConfig.

const AVATAR := preload("res://client/scenes/avatar.tscn")
const CAMERA_RIG := preload("res://client/scenes/camera_rig.tscn")
const SMOOTHING := 25.0 # só suaviza o desenho entre dois estados; não prevê nada
const REASONS := {"longe": "Chegue mais perto.", "coletado": "Alguém já pegou.", "inexistente": "Isso não existe.", "rapido": "Calma, espere um instante.",
	"lugar_errado": "Este não é o lugar do que você carrega. Leia o pedestal.", "zona_errada": "Isso vai em outro lugar.",
	"sem_carga": "Você não está carregando nada.", "sem_missao": "Não há entrega agora.",
	"trancado": "Antes, ouça quem conhece a história deste item."}
const FRAME_REPORT_SEC := 5.0
const HINT_INTERVAL_SEC := 0.25

var _avatars: Dictionary = {} # peer -> Node3D
var _targets: Dictionary = {} # peer -> último Vector3 recebido do servidor
var _figures: Dictionary = {} # peer -> figura do kit, que gira e balança ao andar (só visual)
var _walk: Dictionary = {} # peer -> fase do passo
var _rig: CameraRig # câmera do jogador local; só existe depois do primeiro estado
var _touch_enabled := false
var _touch_move := Vector2.ZERO # direção do joystick de toque
var _frames: FrameStats # só em builds de debug: imprime o tempo de quadro a cada 5 s (logcat no Android)
var _campaign := "" # descoberta pela primeira missão que o servidor informa
var _carried: Array[String] = [] # o que este jogador pegou e ainda não entregou (só para mostrar; quem sabe é o servidor)
var _all_done := false
var _progress: Dictionary = {} # id da missão -> [feitos, meta, concluída]
var _active := "" # missão ativa: a primeira não concluída
var _taken: Dictionary = {} # itens que alguém já pegou (para não reaparecerem ao trocar de missão)
var _holding: Dictionary = {} # peer -> quantos itens carrega (para mostrar um na mão)
var _unlocked: Dictionary = {} # item -> quem ouviu o narrador (o servidor decide; aqui é só para mostrar)
var _hint_wait := 0.0
var _hud: Hud

@onready var _session: Session = $Session


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var address := ClientConfig.address
	if address.is_empty():
		address = CmdArgs.value(args, "connect", "127.0.0.1:%d" % Session.PORT)
	var target := ClientConfig.parse(address)
	var peer := ENetMultiplayerPeer.new()
	if target.is_empty() or peer.create_client(target[0], target[1]) != OK:
		_quit("Endereço inválido: use ip:porta (recebido '%s')" % address)
		return
	multiplayer.multiplayer_peer = peer
	multiplayer.connection_failed.connect(_quit.bind("Não foi possível conectar a %s" % address))
	multiplayer.server_disconnected.connect(_quit.bind("O servidor desconectou"))
	_session.state_received.connect(_on_state)
	_session.collect_confirmed.connect(_on_collected)
	_session.collect_denied.connect(_on_denied)
	_session.delivery_confirmed.connect(_on_delivered)
	_session.mission_updated.connect(_on_mission)
	_session.item_returned.connect(_on_returned)
	_session.match_reset.connect(_on_reset)
	_session.item_unlocked.connect(_on_unlocked)
	($Hud/Label as Label).visible = false # substituído pelo Hud
	_hud = Hud.new()
	$Hud.add_child(_hud)
	_touch_enabled = OS.has_feature("mobile") or args.has("--touch")
	if _touch_enabled:
		var touch := TouchControls.new()
		$Hud.add_child(touch)
		touch.moved.connect(_on_touch_moved)
		touch.looked.connect(_on_touch_looked)
		touch.interacted.connect(_interact)
	if OS.is_debug_build():
		_frames = FrameStats.new()
	LevelArt.dress($Level)
	_hud.set_hint("Conectando a %s..." % address)


func _physics_process(_delta: float) -> void:
	if _rig != null:
		var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		if input == Vector2.ZERO:
			input = _touch_move
		_session.send_input.rpc_id(1, input, _rig.rotation.y)


func _process(delta: float) -> void:
	for peer in _avatars:
		var avatar: Node3D = _avatars[peer]
		var before := avatar.position
		avatar.position = avatar.position.lerp(_targets[peer], 1.0 - exp(-SMOOTHING * delta))
		var step := avatar.position - before
		var figure: Node3D = _figures[peer]
		var moving := Vector2(step.x, step.z).length() > 0.001
		if moving:
			figure.rotation.y = lerp_angle(figure.rotation.y, atan2(step.x, step.z), 1.0 - exp(-12.0 * delta))
			_walk[peer] = float(_walk.get(peer, 0.0)) + delta * 11.0
		# passo: pernas e braços alternam no quadril e no ombro; parado, respira (o corpo sobe e desce devagar)
		var swing := sin(float(_walk.get(peer, 0.0))) * (1.0 if moving else 0.0)
		var blend := 1.0 - exp(-14.0 * delta)
		var legs: float = figure.get_meta("leg_swing", 0.5)
		var idle := 0.0 if moving else sin(Time.get_ticks_msec() / 520.0 + peer)
		for joint in [["LegL", legs], ["LegR", -legs], ["ArmL", -0.75], ["ArmR", 0.75]]:
			var part := figure.get_node(joint[0]) as Node3D
			var sway := idle * 0.05 if (joint[0] as String).begins_with("Arm") else 0.0
			part.rotation.x = lerpf(part.rotation.x, swing * joint[1] + sway, blend)
		figure.position.y = lerpf(figure.position.y, absf(swing) * 0.03 + idle * 0.012, blend)
	_update_guide()
	_hint_wait -= delta
	if _hint_wait <= 0.0 and _rig != null:
		_hint_wait = HINT_INTERVAL_SEC
		_hud.set_hint(_hint())
	if _frames != null:
		_frames.record(delta)
		if _frames.seconds >= FRAME_REPORT_SEC:
			print(_frames.report())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_interact()


## Tecla E e botão de toque: coloca o que carrega se há pedestal ao alcance; senão, pega o item mais próximo. O servidor valida.
func _interact() -> void:
	if _rig == null:
		return
	var zone := _zone_in_reach()
	if not zone.is_empty() and not _carried.is_empty():
		_session.request_deliver.rpc_id(1, zone)
		return
	var teller := _teller_in_reach()
	if not teller.is_empty():
		_session.request_talk.rpc_id(1, teller)
		return
	var id := _nearest_collectable_id()
	if not id.is_empty():
		_session.request_collect.rpc_id(1, id)


func _on_touch_moved(vector: Vector2) -> void:
	_touch_move = vector


func _on_touch_looked(relative: Vector2) -> void:
	if _rig != null:
		_rig.look(relative, TouchMath.LOOK_SENSITIVITY)


func _on_state(_tick: int, players: Dictionary) -> void:
	var me := multiplayer.get_unique_id()
	for peer in players:
		if not _avatars.has(peer):
			_spawn(peer, players[peer], peer == me)
		_targets[peer] = players[peer]
	for peer in _avatars.keys():
		if not players.has(peer):
			_avatars[peer].queue_free()
			_avatars.erase(peer)
			_targets.erase(peer)
			_figures.erase(peer)
			_walk.erase(peer)
	_hud.set_players(_avatars.size())


func _spawn(peer: int, position_now: Vector3, is_local: bool) -> void:
	var avatar: Node3D = AVATAR.instantiate()
	(avatar.get_node("Body") as MeshInstance3D).visible = false # a figura do kit substitui a cápsula
	var figure := Figures.build(Roles.daniel(1) if is_local else Roles.companheiro(peer))
	figure.rotation.y = PI # de costas para a câmera ao entrar; depois vira para onde anda
	avatar.add_child(figure)
	_figures[peer] = figure
	avatar.position = position_now
	$Avatars.add_child(avatar)
	_avatars[peer] = avatar
	if is_local:
		_rig = CAMERA_RIG.instantiate() as CameraRig
		avatar.add_child(_rig)


func _on_collected(id: String, by: int) -> void:
	_taken[id] = true
	_hide_item(id)
	_hold(by, 1)
	if by == multiplayer.get_unique_id():
		_carried.append(id)
		_hud.set_carrying(_carried.map(_title))
		_hud.toast("Você pegou %s." % _title(id))


func _on_delivered(id: String, by: int) -> void:
	_hold(by, -1)
	LevelArt.place($Level as Node3D, _campaign, id)
	_carried.erase(id)
	_hud.set_carrying(_carried.map(_title))
	var fact: String = _def_with(id).get("facts", {}).get(id, "")
	var who := "" if by == multiplayer.get_unique_id() else "Outro jogador colocou %s. " % _title(id)
	_hud.toast(who + fact)


func _on_denied(_id: String, reason: String) -> void:
	_hud.toast(REASONS.get(reason, reason))


func _on_returned(id: String) -> void:
	var node := $Level.get_node_or_null(NodePath(id)) as Node3D
	if node != null:
		node.visible = true
		node.add_to_group("collectable")
	_taken.erase(id)
	_hud.toast("%s voltou ao lugar." % _title(id))


func _on_mission(mission: String, collected: int, target: int, done: bool) -> void:
	if _campaign.is_empty():
		_campaign = Missions.campaign_of(mission)
		LevelArt.show_campaign($Level, _campaign)
		LevelArt.tellers($Level as Node3D, _campaign)
	var was_done: bool = _progress.get(mission, [0, 0, false])[2]
	_progress[mission] = [collected, target, done]
	if done and not was_done:
		_hud.toast(Missions.find(mission).get("done_text", "Missão concluída!"))
	# a ativa é a primeira não concluída; com tudo concluído, fica a última na tela
	var defs := Missions.list(_campaign)
	var active: Dictionary = defs[-1]
	_all_done = true
	for def in defs:
		if not _progress.get(def.id, [0, 0, false])[2]:
			active = def
			_all_done = false
			break
	if active.id != _active:
		_active = active.id
		LevelArt.show_mission($Level as Node3D, _campaign, _active)
		for item in active.get("tellers", {}):
			if not _unlocked.has(item):
				_hide_item(item)
		for id in _taken:
			_hide_item(id)
	var state: Array = _progress.get(_active, [0, 0, false])
	_hud.set_mission(active.get("title", _active), state[0], state[1], state[2])


func _hide_item(id: String) -> void:
	var node := $Level.get_node_or_null(NodePath(id)) as Node3D
	if node != null:
		node.visible = false # escondido, não apagado: volta se quem o carrega sair
		node.remove_from_group("collectable")


## A partida recomeçou: itens de volta, pedestais vazios.
func _on_reset() -> void:
	LevelArt.reset($Level as Node3D, _campaign)
	_carried.clear()
	_all_done = false
	_hud.set_carrying([])
	_taken.clear()
	_unlocked.clear()
	for peer in _holding.keys():
		_hold(peer, -int(_holding[peer]))
	_progress.clear()
	_active = "" # as missões que o servidor manda a seguir refazem a tela
	_hud.toast("Nova partida. Vamos outra vez.")


## O que fazer agora, conforme o que está perto e o que o jogador carrega.
func _hint() -> String:
	if _all_done:
		return "Tudo completo! Nova partida em instantes."
	var action := "Interagir" if _touch_enabled else "E"
	var zone := _zone_in_reach()
	if not zone.is_empty() and not _carried.is_empty():
		return "%s: colocar em \"%s\"" % [action, _title(zone)]
	var teller := _teller_in_reach()
	if not teller.is_empty():
		return "%s: falar com %s" % [action, Missions.find(_active).get("teller_names", {}).get(teller, teller)]
	var here: Vector3 = (_avatars[multiplayer.get_unique_id()] as Node3D).position
	var id := _nearest_collectable_id()
	if not id.is_empty() and here.distance_to(($Level.get_node(NodePath(id)) as Node3D).global_position) <= Interaction.REACH:
		return "%s: pegar %s" % [action, _title(id)]
	if _carried.is_empty():
		return Missions.find(_active).get("hint_find", "Procure os itens da missão")
	return Missions.find(_active).get("hint_carry", "Leve cada item ao lugar certo")


func _nearest_collectable_id() -> String:
	var here: Vector3 = (_avatars[multiplayer.get_unique_id()] as Node3D).position
	var best := ""
	var best_distance := INF
	for node in get_tree().get_nodes_in_group("collectable"):
		var distance := here.distance_to((node as Node3D).global_position)
		if distance < best_distance:
			best = str(node.name)
			best_distance = distance
	return best


## Zona de entrega mais próxima ao alcance (só para decidir qual pedido enviar; quem valida é o servidor).
func _zone_in_reach() -> String:
	var here: Vector3 = (_avatars[multiplayer.get_unique_id()] as Node3D).position
	var best := ""
	var best_distance := Delivery.REACH
	for node in get_tree().get_nodes_in_group("delivery_zone"):
		var distance := here.distance_to((node as Node3D).global_position)
		if distance <= best_distance:
			best = str(node.name)
			best_distance = distance
	return best


## Missão da campanha que conhece este item ou lugar ({} se nenhuma).
func _def_with(id: String) -> Dictionary:
	for def in Missions.list(_campaign):
		if def.get("labels", {}).has(id):
			return def
	return {}


## Nome para mostrar ao jogador: o rótulo da campanha, se houver (ex.: "457 a.C." em vez de "Marco457").
func _title(id: String) -> String:
	return _def_with(id).get("labels", {}).get(id, id)


## Pelo menu (Android) volta para a tela de conexão com o motivo; por linha de comando (PC) encerra com erro.
func _quit(message: String) -> void:
	if not ClientConfig.from_menu:
		printerr("ERRO: %s" % message)
		get_tree().quit(1)
		return
	ClientConfig.last_error = message
	_back_to_menu.call_deferred()


func _back_to_menu() -> void:
	multiplayer.multiplayer_peer = null
	get_tree().change_scene_to_file(ClientConfig.CONNECT_SCENE)


## Mostra (ou tira) uma tabuleta na mão de quem carrega algo. Só visual.
func _hold(peer: int, change: int) -> void:
	_holding[peer] = maxi(0, int(_holding.get(peer, 0)) + change)
	if not _figures.has(peer):
		return
	var hand := Figures.arm(_figures[peer], 1.0)
	var held := hand.get_node_or_null("Held")
	if _holding[peer] > 0 and held == null:
		var tablet := Architecture.clay_tablet()
		tablet.name = "Held"
		tablet.scale = Vector3.ONE * 1.3
		tablet.position = Vector3(0, -0.72, 0.16)
		hand.add_child(tablet)
	elif _holding[peer] == 0 and held != null:
		held.queue_free()


## Narrador ao alcance ("" se nenhum).
func _teller_in_reach() -> String:
	var here: Vector3 = (_avatars[multiplayer.get_unique_id()] as Node3D).position
	for node in get_tree().get_nodes_in_group("teller"):
		if here.distance_to((node as Node3D).global_position) <= Interaction.REACH:
			return str(node.name)
	return ""


## O servidor avisou que alguém ouviu o narrador: o item aparece e todos leem a fala com a pista.
func _on_unlocked(item: String, _by: int) -> void:
	_unlocked[item] = true
	if _campaign.is_empty():
		return # quem acabou de entrar recebe o estado antes de saber a campanha; a tela se ajusta na primeira missão
	var def := _def_with(item)
	var node := $Level.get_node_or_null(NodePath(item)) as Node3D
	if node != null and def.get("id", "") == _active and not _taken.has(item):
		node.visible = true
		node.add_to_group("collectable")
	var teller: String = def.get("tellers", {}).get(item, "")
	_hud.toast("%s: %s" % [def.get("teller_names", {}).get(teller, "Narrador"), def.get("speech", {}).get(item, "")])


## Aponta o próximo alvo. Com carga, aponta a área dos pedestais sem dizer qual é o certo: isso o jogador aprende.
func _update_guide() -> void:
	if _rig == null or _all_done or _campaign.is_empty():
		_hud.clear_guide()
		return
	var here: Vector3 = (_avatars[multiplayer.get_unique_id()] as Node3D).position
	var label := ""
	var target := Vector3.ZERO
	if not _carried.is_empty():
		var places := get_tree().get_nodes_in_group("delivery_zone")
		if places.is_empty():
			_hud.clear_guide()
			return
		for node in places:
			target += (node as Node3D).global_position / places.size()
		label = "Pedestais"
	else:
		var best := INF
		var def := Missions.find(_active)
		for node in get_tree().get_nodes_in_group("teller") + get_tree().get_nodes_in_group("collectable"):
			var id := str(node.name)
			var item := Missions.item_of_teller([def], id)
			if not item.is_empty() and _unlocked.has(item):
				continue # esse narrador já foi ouvido
			var distance := here.distance_to((node as Node3D).global_position)
			if distance < best:
				best = distance
				target = (node as Node3D).global_position
				label = def.get("teller_names", {}).get(id, _title(id))
	var to := target - here
	var far := Vector2(to.x, to.z).length()
	if label.is_empty() or far <= (Delivery.REACH if not _carried.is_empty() else Interaction.REACH):
		_hud.clear_guide()
		return
	_hud.set_guide(GuideMath.screen_angle(to, _rig.rotation.y), "%s · %d m" % [label, roundi(far)])
