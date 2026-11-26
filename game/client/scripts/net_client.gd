extends Node3D
## Cliente de rede (ADR-0003, ADR-0008): envia comandos e mostra o estado que o servidor manda.
## Uso (PC): godot --path game res://client/scenes/net_client.tscn -- [--connect=127.0.0.1:7777] [--touch]
## No Android, a tela de conexão (connect_screen.tscn) passa o endereço por ClientConfig.

const AVATAR := preload("res://client/scenes/avatar.tscn")
const CAMERA_RIG := preload("res://client/scenes/camera_rig.tscn")
const LEVEL := preload("res://shared/level.tscn")
const SMOOTHING := 25.0 # só suaviza o desenho entre dois estados; não prevê nada
const FRAME_REPORT_SEC := 5.0
const REASONS := {"longe": "chegue mais perto", "coletado": "já foi coletado", "inexistente": "não existe", "rapido": "calma, espere um instante",
	"zona_errada": "esse item vai em outro lugar, ou ainda não é a vez dele", "sem_carga": "você não está carregando nada", "sem_missao": "não há entrega agora"}

var _avatars: Dictionary = {} # peer -> Node3D
var _targets: Dictionary = {} # peer -> último Vector3 recebido do servidor
var _figures: Dictionary = {} # peer -> figura do kit, que gira para onde anda (só visual)
var _rig: CameraRig # câmera do jogador local; só existe depois do primeiro estado
var _touch_enabled := false
var _touch_move := Vector2.ZERO # direção do joystick de toque
var _frames: FrameStats # só em builds de debug: imprime o tempo de quadro a cada 5 s (logcat no Android)
var _message := ""
var _missions: Dictionary = {} # id da missão -> linha do HUD

@onready var _session: Session = $Session
@onready var _label: Label = $Hud/Label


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
	_session.mission_updated.connect(_on_mission)
	_session.match_reset.connect(_on_reset)
	_dress_level()
	_touch_enabled = OS.has_feature("mobile") or args.has("--touch")
	if _touch_enabled:
		var touch := TouchControls.new()
		$Hud.add_child(touch)
		touch.moved.connect(_on_touch_moved)
		touch.looked.connect(_on_touch_looked)
		touch.interacted.connect(_interact)
	if OS.is_debug_build():
		_frames = FrameStats.new()
	_message = "Conectando a %s..." % address
	_update_hud()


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
		if _figures.has(peer) and Vector2(step.x, step.z).length() > 0.001:
			var figure: Node3D = _figures[peer]
			figure.rotation.y = lerp_angle(figure.rotation.y, atan2(step.x, step.z), 1.0 - exp(-12.0 * delta))
	if _frames != null:
		_frames.record(delta)
		if _frames.seconds >= FRAME_REPORT_SEC:
			print(_frames.report())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_interact()


func _interact() -> void:
	if _rig == null:
		return
	var zone := _zone_in_reach()
	if not zone.is_empty():
		_session.request_deliver.rpc_id(1, zone)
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
	_update_hud()


func _spawn(peer: int, position_now: Vector3, is_local: bool) -> void:
	var avatar: Node3D = AVATAR.instantiate()
	(avatar.get_node("Body") as MeshInstance3D).visible = false # a figura do kit substitui a cápsula
	var figure := Figures.build(Roles.jose_administrador() if is_local else Roles.trabalhador())
	avatar.add_child(figure)
	_figures[peer] = figure
	avatar.position = position_now
	$Avatars.add_child(avatar)
	_avatars[peer] = avatar
	if is_local:
		_rig = CAMERA_RIG.instantiate() as CameraRig
		avatar.add_child(_rig)
		_message = "Conectado."


func _on_collected(id: String, by: int) -> void:
	var node := $Level.get_node_or_null(NodePath(id))
	if node != null and node.is_in_group("collectable"):
		node.queue_free()
	_message = "Você coletou %s" % id if by == multiplayer.get_unique_id() else "Jogador %d coletou %s" % [by, id]
	_update_hud()


func _on_denied(id: String, reason: String) -> void:
	_message = "%s: %s" % [id, REASONS.get(reason, reason)]
	_update_hud()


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


func _update_hud() -> void:
	var help := "Esquerda: andar | direita: câmera | Interagir: coletar ou entregar" if _touch_enabled \
		else "WASD: andar | mouse: câmera | E: coletar ou entregar | Esc: soltar o mouse"
	_label.text = "Você: jogador %d | Jogadores: %d\n%s\n%s" % [multiplayer.get_unique_id(), _avatars.size(), help, _message]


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


func _on_mission(mission: String, collected: int, target: int, done: bool) -> void:
	var title := str(mission).capitalize()
	_missions[mission] = "%s: concluída!" % title if done else "%s: %d/%d" % [title, collected, target]
	_update_hud()


## Zona de entrega ao alcance (só para decidir qual pedido enviar; quem valida é o servidor).
func _zone_in_reach() -> String:
	var here: Vector3 = (_avatars[multiplayer.get_unique_id()] as Node3D).position
	for node in get_tree().get_nodes_in_group("delivery_zone"):
		if here.distance_to((node as Node3D).global_position) <= Delivery.REACH:
			return str(node.name)
	return ""


## Só visual (cliente): troca as caixas do nível por modelos do kit de arte. O servidor continua usando só as posições.
func _dress_level() -> void:
	var models := {"Trigo": Architecture.wheat_patch.bind(1, 3), "Saco": Architecture.grain_basket, "Jarro": Architecture.jar,
		"Celeiro": Architecture.granary, "Armazem": Architecture.egypt_house}
	for node in $Level.get_children():
		for prefix in models:
			if str(node.name).begins_with(prefix) and node.has_node("Mesh"):
				node.get_node("Mesh").visible = false
				var model: Node3D = models[prefix].call()
				model.position.y = -node.position.y # o nó fica a 0,3 m do chão, o modelo nasce no chão
				node.add_child(model)


## A partida recomeçou: nível novo (os itens coletados voltam) e HUD limpo.
func _on_reset() -> void:
	var old := $Level
	old.name = "LevelOld"
	old.queue_free()
	var fresh := LEVEL.instantiate()
	fresh.name = "Level"
	add_child(fresh)
	move_child(fresh, old.get_index())
	_dress_level()
	_missions.clear()
	_message = "Partida reiniciada."
	_update_hud()
