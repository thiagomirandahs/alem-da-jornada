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


## Céu e sol do Stage no lugar dos do protótipo: a luz do jogo é a mesma das pranchas.
static func _light(level: Node3D) -> void:
	for name in ["Environment", "Sun"]:
		if level.has_node(name):
			level.get_node(name).free()
	Stage.light(level, Stage.Mood.MANHA, "", false)


static func _ground(level: Node3D) -> void:
	for spec in [["Floor", "bege"], ["Obstacle1", "tijolo"], ["Obstacle2", "tijolo"]]:
		if level.has_node(spec[0]):
			(level.get_node(spec[0]) as CSGBox3D).material = LowPoly.material(spec[1])
	level.add_child(LowPoly.box(Vector3(300, 0.4, 300), "bege", Vector3(0, -0.25, 0))) # areia além dos muros
	level.add_child(LowPoly.frustum(Vector2(3.6, 24), Vector2(3.5, 23.9), 0.03, "creme", Vector3(0, 0, -8))) # via até o portão


static func _items(level: Node3D) -> void:
	for node in level.get_children():
		for prefix in _models:
			if str(node.name).begins_with(prefix) and node.has_node("Mesh"):
				node.get_node("Mesh").visible = false
				var model: Node3D = _models[prefix].call()
				model.position.y = -node.position.y # o nó fica acima do chão, o modelo nasce no chão
				node.add_child(model)


## Portão, muralhas, torres, zigurate, jardim e palmeiras, todos fora da área jogável (40 x 40 m).
static func _city(level: Node3D) -> void:
	_place(level, Architecture.babylon_gate(7.0), Vector3(0, 0, -25), 0.0, 1.3)
	for side in [-1.0, 1.0]:
		_place(level, Architecture.city_wall(17.0, 3.6), Vector3(side * 13.0, 0, -25))
		_place(level, Architecture.city_wall(50.0, 3.6), Vector3(side * 24.0, 0, 0), 90.0 * side)
		_place(level, Architecture.babylon_tower(5.6, 2.6), Vector3(side * 23.0, 0, -25))
		_place(level, Architecture.babylon_tower(5.6, 2.6), Vector3(side * 24.0, 0, 25))
		_place(level, Nature.palm(4.2), Vector3(side * 17.0, 0, -17.0))
		_place(level, Nature.palm(3.8), Vector3(side * 18.0, 0, 17.5))
	_place(level, Architecture.city_wall(46.0, 3.6), Vector3(0, 0, 25), 180.0)
	_place(level, Architecture.ziggurat(3), Vector3(17, 0, -46), 0.0, 1.5)
	_place(level, Architecture.garden_terrace(3), Vector3(-18, 0, -42), 0.0, 1.4)


static func _place(parent: Node3D, node: Node3D, pos: Vector3, yaw: float = 0.0, scale: float = 1.0) -> void:
	node.position = pos
	node.rotation_degrees.y = yaw
	node.scale = Vector3.ONE * scale
	parent.add_child(node)
