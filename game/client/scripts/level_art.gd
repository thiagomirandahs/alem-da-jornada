class_name LevelArt
extends RefCounted
## Arte do nível, só no cliente: troca as peças do protótipo por modelos do kit (game/art) e monta o cenário da
## Babilônia em volta da área jogável. O servidor não usa nada daqui: ele só conhece as posições do nível.

# prefixo do nó do nível -> modelo do kit que o representa
static var _models := {"Trigo": Architecture.wheat_patch.bind(1, 3), "Saco": Architecture.grain_basket, "Jarro": Architecture.jar,
	"Celeiro": Architecture.babylon_house, "Armazem": Architecture.babylon_house.bind(3.4, 3.0, 2.2)}


static func dress(level: Node3D) -> void:
	_light(level)
	_ground(level)
	_items(level)
	_city(level)
	_places(level)


## Céu e sol do Stage no lugar dos do protótipo: a luz do jogo é a mesma das pranchas.
static func _light(level: Node3D) -> void:
	for name in ["Environment", "Sun"]:
		if level.has_node(name):
			level.get_node(name).free()
	Stage.light(level, Stage.Mood.MANHA, "", false)


static func _ground(level: Node3D) -> void:
	for spec in [["Floor", "bege"]]:
		if level.has_node(spec[0]):
			(level.get_node(spec[0]) as CSGBox3D).material = LowPoly.material(spec[1])
	level.add_child(LowPoly.box(Vector3(300, 0.4, 300), "bege", Vector3(0, -0.25, 0))) # areia além dos muros
	level.add_child(LowPoly.frustum(Vector2(3.6, 40), Vector2(3.5, 39.9), 0.03, "creme", Vector3(0, 0, -10))) # via até o portão


static func _items(level: Node3D) -> void:
	for node in level.get_children():
		for prefix in _models:
			if str(node.name).begins_with(prefix) and node.has_node("Mesh"):
				node.get_node("Mesh").visible = false
				var model: Node3D = _models[prefix].call()
				model.position.y = -node.position.y # o nó fica acima do chão, o modelo nasce no chão
				node.add_child(model)


## Portão, muralhas, torres, zigurate, jardim e palmeiras, todos fora da área jogável (60 x 60 m).
static func _city(level: Node3D) -> void:
	_place(level, Architecture.babylon_gate(7.0), Vector3(0, 0, -35), 0.0, 1.3)
	for side in [-1.0, 1.0]:
		_place(level, Architecture.city_wall(24.0, 3.6), Vector3(side * 16.5, 0, -35))
		_place(level, Architecture.city_wall(70.0, 3.6), Vector3(side * 34.0, 0, 0), 90.0 * side)
		_place(level, Architecture.babylon_tower(5.6, 2.6), Vector3(side * 32.0, 0, -35))
		_place(level, Architecture.babylon_tower(5.6, 2.6), Vector3(side * 34.0, 0, 35))
		_place(level, Nature.palm(4.2), Vector3(side * 27.0, 0, -25.0))
	_place(level, Architecture.city_wall(66.0, 3.6), Vector3(0, 0, 35), 180.0)
	_place(level, Architecture.ziggurat(3), Vector3(22, 0, -56), 0.0, 1.5)
	_place(level, Architecture.garden_terrace(3), Vector3(-24, 0, -52), 0.0, 1.4)


## Os três lugares do modo arcade, cada um com nome e cenário. As construções têm colisão no nível (Casa*).
static func _places(level: Node3D) -> void:
	# Arquivo real (oeste): casa, rolos, tabuletas e vasos do templo
	_place(level, Architecture.babylon_house(4.0, 3.6, 2.8), Vector3(-26, 0, 1), 90.0)
	for i in 4:
		_place(level, Architecture.scroll(), Vector3(-23.6, 0, -0.5 + i * 0.8), 90.0, 1.6)
		_place(level, Architecture.jar(0.6), Vector3(-27.5 + i * 0.7, 0, 15.8))
	_place(level, Architecture.clay_tablet(), Vector3(-22.8, 0, 3.6), 100.0, 2.2)
	_sign(level, "Arquivo real", Vector3(-23, 0, 9))
	# Salão da corte (leste): casa, estandartes e um estrado
	_place(level, Architecture.babylon_house(4.0, 3.6, 2.8), Vector3(26, 0, 1), -90.0)
	level.add_child(LowPoly.frustum(Vector2(7, 7), Vector2(6.6, 6.6), 0.12, "azul_petroleo", Vector3(23, 0, 11)))
	for i in 3:
		_place(level, Architecture.banner_pole(3.4, "azul_lapis"), Vector3(27.5, 0, 7.0 + i * 4.0))
	_sign(level, "Salão da corte", Vector3(23, 0, 9))
	# Estrada para Jerusalém (sul): caminho, palmeiras e pedras
	level.add_child(LowPoly.frustum(Vector2(30, 4.0), Vector2(29.8, 3.9), 0.04, "adobe", Vector3(0, 0, 23)))
	for i in 5:
		_place(level, Nature.palm(3.4 + 0.3 * (i % 3)), Vector3(-17.0 + i * 8.5, 0, 27.8))
		_place(level, Nature.rock(0.5), Vector3(-13.0 + i * 7.0, 0, 20.2), i * 50.0)
	_sign(level, "Estrada para Jerusalém", Vector3(-3, 0, 22))


## Placa com o nome do lugar: poste e rótulo visível de mais longe que os outros.
static func _sign(level: Node3D, text: String, pos: Vector3) -> void:
	level.add_child(LowPoly.prism(6, 0.07, 0.06, 2.4, "marrom_escuro", pos))
	var label := _label(text, pos + Vector3(0, 2.6, 0), "creme", 0.006)
	label.visibility_range_end = 45.0
	level.add_child(label)


static func _place(parent: Node3D, node: Node3D, pos: Vector3, yaw: float = 0.0, scale: float = 1.0) -> void:
	node.position = pos
	node.rotation_degrees.y = yaw
	node.scale = Vector3.ONE * scale
	parent.add_child(node)


## Mostra só os itens e lugares da campanha em jogo, com modelos e rótulos; os das outras somem.
static func show_campaign(level: Node3D, campaign: String) -> void:
	for node in level.get_children():
		if not (node.is_in_group("collectable") or node.is_in_group("delivery_zone") or node.is_in_group("teller")):
			continue
		if not Missions.owns(campaign, str(node.name)):
			(node as Node3D).visible = false
			node.remove_from_group("collectable")
			node.remove_from_group("delivery_zone")
			node.remove_from_group("teller")
	for def in Missions.list(campaign):
		if def.kind != "place":
			continue
		for item in def.pairs:
			_marker(level, item, def.labels.get(item, ""), def.pairs[item], def.labels.get(def.pairs[item], ""))


## Tabuleta de argila com o ano e pedestal com o nome do acontecimento.
static func _marker(level: Node3D, item: String, item_text: String, place: String, place_text: String) -> void:
	var tablet := level.get_node_or_null(NodePath(item)) as Node3D
	if tablet != null and tablet.has_node("Mesh"):
		tablet.get_node("Mesh").visible = false
		var model := Architecture.clay_tablet()
		model.scale = Vector3.ONE * 3.0
		model.position.y = 0.15 - tablet.position.y
		tablet.add_child(model)
		# o item flutua e gira devagar: chama a atenção de longe e mostra que dá para pegar
		model.create_tween().set_loops().tween_property(model, "rotation:y", TAU, 6.0).from(0.0)
		var bob := model.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		bob.tween_property(model, "position:y", model.position.y + 0.18, 1.1)
		bob.tween_property(model, "position:y", model.position.y, 1.1)
		tablet.add_child(_label(item_text, Vector3(0, 1.5, 0), "amarelo_lenco", 0.005))
	var spot := level.get_node_or_null(NodePath(place)) as Node3D
	if spot != null and spot.has_node("Mesh"):
		spot.get_node("Mesh").visible = false
		spot.add_child(LowPoly.frustum(Vector2(1.6, 1.6), Vector2(1.2, 1.2), 0.5, "creme", Vector3(0, -spot.position.y, 0)))
		spot.add_child(LowPoly.frustum(Vector2(1.3, 1.3), Vector2(1.3, 1.3), 0.08, "dourado_antigo", Vector3(0, 0.5 - spot.position.y, 0)))
		spot.add_child(_label(place_text, Vector3(0, 1.9, 0), "creme", 0.005))


static func _label(text: String, pos: Vector3, color: String, size: float = 0.006) -> Label3D:
	var label := ArtLabel.make(text, pos, size * 0.088, color)
	label.fixed_size = true # mesmo tamanho na tela de perto e de longe: de perto não cobre o personagem
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM # o texto cresce para cima e não entra no chão
	label.visibility_range_end = 25.0 # de muito longe os rótulos se amontoariam
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED # sempre de frente para quem olha
	label.no_depth_test = false # no jogo o rótulo não atravessa parede
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.width = 560.0
	label.outline_size = 28
	label.outline_modulate = Palette.color("tinta")
	return label


## Mostra a tabuleta colocada no pedestal certo, com o ano, e acende o tampo.
static func place(level: Node3D, campaign: String, item: String) -> void:
	for def in Missions.list(campaign):
		if def.kind != "place" or not def.pairs.has(item):
			continue
		var spot := level.get_node_or_null(NodePath(str(def.pairs[item]))) as Node3D
		if spot == null or spot.has_node("Placed"):
			return
		var placed := Node3D.new()
		placed.name = "Placed"
		var tablet := Architecture.clay_tablet()
		tablet.scale = Vector3.ONE * 2.4
		placed.add_child(tablet)
		placed.add_child(LowPoly.frustum(Vector2(1.36, 1.36), Vector2(1.36, 1.36), 0.04, "amarelo_brasa", Vector3(0, -0.02, 0)))
		placed.add_child(_label(def.labels.get(item, ""), Vector3(0, 1.05, 0), "amarelo_lenco", 0.005))
		placed.position.y = 0.6 - spot.position.y
		spot.add_child(placed)
		placed.scale = Vector3.ONE * 0.2 # aparece crescendo
		placed.create_tween().tween_property(placed, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Nova partida: pedestais vazios e itens de volta.
static func reset(level: Node3D, campaign: String) -> void:
	for node in level.get_children():
		if node.has_node("Placed"):
			node.get_node("Placed").free()
	for def in Missions.list(campaign):
		if def.kind != "place":
			continue
		for item in def.pairs:
			var tablet := level.get_node_or_null(NodePath(str(item))) as Node3D
			if tablet != null:
				tablet.visible = true
				tablet.add_to_group("collectable")


## Só a missão ativa fica no pátio: itens e pedestais das outras somem, e os da próxima aparecem quando ela começa.
static func show_mission(level: Node3D, campaign: String, active_id: String) -> void:
	for def in Missions.list(campaign):
		if def.kind != "place":
			continue
		var on: bool = def.id == active_id
		for teller in def.get("tellers", {}).values():
			var who := level.get_node_or_null(NodePath(str(teller))) as Node3D
			if who != null:
				who.visible = on
				if on:
					who.add_to_group("teller")
				else:
					who.remove_from_group("teller")
		for item in def.pairs:
			for id in [item, def.pairs[item]]:
				var node := level.get_node_or_null(NodePath(str(id))) as Node3D
				if node == null:
					continue
				var group := "collectable" if id == item else "delivery_zone"
				node.visible = on
				if on:
					node.add_to_group(group)
				else:
					node.remove_from_group(group)


## Narradores do modo arcade (ADR-0012): figuras do kit paradas no pátio, com o nome por cima.
static func tellers(level: Node3D, campaign: String) -> void:
	var looks := [Roles.escriba(), Roles.oficial(), Roles.sabio()]
	var i := 0
	for def in Missions.list(campaign):
		for item in def.get("tellers", {}):
			var node := level.get_node_or_null(NodePath(str(def.tellers[item]))) as Node3D
			if node == null or node.get_child_count() > 0:
				continue
			node.add_child(Figures.build(looks[i % looks.size()]))
			node.add_child(_label(def.teller_names.get(def.tellers[item], ""), Vector3(0, 2.1, 0), "amarelo_lenco", 0.005))
			i += 1
