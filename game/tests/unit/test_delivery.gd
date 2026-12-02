extends RefCounted

const ZONES := {"Celeiro": Vector3(0, 1, 18)}


func test_perto_e_com_carga_aceita() -> String:
	return _expect("", Delivery.check(Vector3(0, 0, 16), ZONES, "Celeiro", "Celeiro", ["Saco01"]))


func test_longe_recusa() -> String:
	return _expect(Delivery.TOO_FAR, Delivery.check(Vector3(0, 0, 0), ZONES, "Celeiro", "Celeiro", ["Saco01"]))


func test_sem_carga_recusa_mesmo_perto() -> String:
	return _expect(Delivery.NOT_CARRYING, Delivery.check(Vector3(0, 0, 17), ZONES, "Celeiro", "Celeiro", []))


func test_zona_errada_recusa() -> String:
	return _expect(Delivery.WRONG_ZONE, Delivery.check(Vector3(0, 0, 17), {"Celeiro": Vector3(0, 1, 18), "Armazem": Vector3(0, 1, 17)}, "Armazem", "Celeiro", ["Saco01"]))


func test_zona_inexistente_recusa() -> String:
	return _expect(Delivery.NO_ZONE, Delivery.check(Vector3(0, 0, 17), ZONES, "Nada", "Celeiro", ["Saco01"]))


func test_carrega_so_o_que_coletou_e_nao_entregou() -> String:
	var taken := {"Saco02": 7, "Saco01": 7, "Saco03": 9, "Trigo01": 7}
	var carried := Delivery.carried_by(7, "Saco", taken, {"Saco02": 7})
	return "" if carried == ["Saco01"] else "esperado [Saco01], obtido %s" % [carried]


func test_missao_ativa_e_a_primeira_nao_concluida() -> String:
	if Mission.active_index([true, false]) != 1 or Mission.active_index([false, false]) != 0:
		return "índice ativo errado"
	return "" if Mission.active_index([true, true]) == 2 else "todas concluídas deveria dar 2"


func _expect(expected: String, actual: String) -> String:
	return "" if expected == actual else "esperado '%s', obtido '%s'" % [expected, actual]


const PAIRS := {"Marco457": "Vaga457", "Marco27": "Vaga27"}
const PLACES := {"Vaga457": Vector3(0, 0, 0), "Vaga27": Vector3(7, 0, 0)}


func test_associar_aceita_no_lugar_certo() -> String:
	return _expect("", Delivery.check_place(Vector3(0, 0, 1), PLACES, "Vaga457", ["Marco457"], PAIRS)) \
		+ _expect("Marco457", Delivery.match_for("Vaga457", ["Marco27", "Marco457"], PAIRS))


func test_associar_recusa_no_lugar_errado() -> String:
	return _expect(Delivery.WRONG_PLACE, Delivery.check_place(Vector3(7, 0, 1), PLACES, "Vaga27", ["Marco457"], PAIRS))


func test_associar_recusa_longe_e_sem_carga() -> String:
	return _expect(Delivery.TOO_FAR, Delivery.check_place(Vector3(30, 0, 0), PLACES, "Vaga457", ["Marco457"], PAIRS)) \
		+ _expect(Delivery.NOT_CARRYING, Delivery.check_place(Vector3(0, 0, 1), PLACES, "Vaga457", [], PAIRS))


func test_carrega_dentre_os_ids_da_missao() -> String:
	var carried := Delivery.carried_of(7, ["Marco27", "Marco457"], {"Marco457": 7, "Marco27": 9}, {})
	return "" if carried == ["Marco457"] else "esperado [Marco457], obtido %s" % [carried]


func test_campanhas_sabem_o_que_e_seu() -> String:
	if not Missions.owns("daniel", "Marco457") or not Missions.owns("daniel", "Vaga1844") or Missions.owns("daniel", "Trigo01"):
		return "campanha de Daniel com itens errados"
	if not Missions.owns("jose", "Trigo01") or not Missions.owns("jose", "Celeiro") or not Missions.owns("jose", "Basket") or Missions.owns("jose", "Marco27"):
		return "campanha de José com itens errados"
	return "" if Missions.campaign_of("linha_do_tempo") == "daniel" and Missions.list("nada").is_empty() else "campanha da missão errada"


func test_missoes_de_associar_existem_no_nivel_e_tem_rotulo() -> String:
	var level := (load("res://shared/level.tscn") as PackedScene).instantiate()
	var problem := ""
	for campaign in Missions.CAMPAIGNS:
		for def in Missions.list(campaign):
			if def.kind != "place":
				continue
			for item in def.pairs:
				for id in [item, def.pairs[item]]:
					if not level.has_node(NodePath(str(id))):
						problem = "%s: '%s' não existe no nível" % [def.id, id]
					elif not def.labels.has(id):
						problem = "%s: '%s' sem rótulo" % [def.id, id]
				if not def.get("facts", {}).has(item):
					problem = "%s: '%s' sem texto" % [def.id, item]
	level.free()
	return problem
