class_name Delivery
extends RefCounted
## Regra de entrega (ADR-0003, ADR-0010): só o servidor decide, com a posição que ele mesmo calculou.

const REACH := 3.0
const NO_ZONE := "inexistente"
const TOO_FAR := "longe"
const NOT_CARRYING := "sem_carga"
const WRONG_ZONE := "zona_errada"
const NO_MISSION := "sem_missao"


## Retorna "" se pode entregar; senão, o motivo. expected_zone: a zona da missão ativa. zones: id -> posição. carried: ids que o jogador carrega.
static func check(player_pos: Vector3, zones: Dictionary, zone_id: String, expected_zone: String, carried: Array) -> String:
	if not zones.has(zone_id):
		return NO_ZONE
	if zone_id != expected_zone:
		return WRONG_ZONE
	if player_pos.distance_to(zones[zone_id]) > REACH:
		return TOO_FAR
	if carried.is_empty():
		return NOT_CARRYING
	return ""


## Ids que o jogador carrega: coletou (taken: id -> peer) e ainda não entregou (delivered: id -> peer), só do prefixo.
static func carried_by(peer: int, prefix: String, taken: Dictionary, delivered: Dictionary) -> Array[String]:
	var ids: Array[String] = []
	for id in taken:
		if str(id).begins_with(prefix) and taken[id] == peer and not delivered.has(id):
			ids.append(str(id))
	ids.sort()
	return ids


const WRONG_PLACE := "lugar_errado"


## Ids que o jogador carrega dentre `ids`: coletou e ainda não entregou.
static func carried_of(peer: int, ids: Array, taken: Dictionary, delivered: Dictionary) -> Array[String]:
	var mine: Array[String] = []
	for id in ids:
		if taken.get(id, 0) == peer and not delivered.has(id):
			mine.append(str(id))
	mine.sort()
	return mine


## Objetivo "associar" (ADR-0011): qual item carregado tem este lugar como certo ("" se nenhum). pairs: item -> zona.
static func match_for(zone_id: String, carried: Array, pairs: Dictionary) -> String:
	for id in carried:
		if pairs.get(id, "") == zone_id:
			return id
	return ""


## "" se pode colocar algo neste lugar; senão o motivo. Lugar errado não tira o item do jogador.
static func check_place(player_pos: Vector3, zones: Dictionary, zone_id: String, carried: Array, pairs: Dictionary) -> String:
	var reason := check(player_pos, zones, zone_id, zone_id, carried)
	if reason.is_empty() and match_for(zone_id, carried, pairs).is_empty():
		return WRONG_PLACE
	return reason
