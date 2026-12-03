class_name Missions
extends RefCounted
## Campanhas e suas missões como dados (ADR-0010, ADR-0011). Uma missão ativa por vez: a primeira não concluída.
## kind "collect": conta os ids coletados (prefix).
## kind "deliver": conta os ids entregues numa zona (prefix, zone).
## kind "place": cada item tem o seu lugar certo (pairs: item -> zona); labels são os textos mostrados no cliente.

const DEFAULT := "daniel"
const CAMPAIGNS := {
	"daniel": [
		# capítulo 2 do roteiro: os impérios de Daniel 8, como símbolos (sem cena de luta); textos do estudo indicado pelo autor
		{"id": "imperios", "title": "Os impérios", "kind": "place",
			"pairs": {"SimboloCarneiro": "ImperioMedoPersa", "SimboloBode": "ImperioGrecia", "SimboloChifre": "ImperioAlexandre", "SimboloQuatro": "ImperioGenerais"},
			"labels": {"SimboloCarneiro": "O carneiro", "SimboloBode": "O bode", "SimboloChifre": "O chifre notável", "SimboloQuatro": "Os quatro chifres",
				"ImperioMedoPersa": "Medo-Pérsia", "ImperioGrecia": "Grécia", "ImperioAlexandre": "Alexandre, o primeiro rei", "ImperioGenerais": "Os quatro generais"},
			"facts": {
				"SimboloCarneiro": "O carneiro de dois chifres são os reis da Média e da Pérsia (Daniel 8:20).",
				"SimboloBode": "O bode é o reino da Grécia (Daniel 8:21).",
				"SimboloChifre": "O chifre notável é o primeiro rei, Alexandre (Daniel 8:21).",
				"SimboloQuatro": "Quebrado o chifre, o reino se dividiu em quatro (Daniel 8:22): Cassandro, Lisímaco, Ptolomeu e Seleuco."},
			"tellers": {"SimboloCarneiro": "NarradorCarneiro", "SimboloBode": "NarradorBode", "SimboloChifre": "NarradorChifre", "SimboloQuatro": "NarradorQuatro"},
			"teller_names": {"NarradorCarneiro": "Intérprete do carneiro", "NarradorBode": "Intérprete do bode", "NarradorChifre": "Intérprete do chifre", "NarradorQuatro": "Intérprete dos quatro"},
			"speech": {
				"SimboloCarneiro": "Na visão, um carneiro tinha dois chifres, e o que subiu depois ficou mais alto: a Média e a Pérsia, com a Pérsia à frente (Daniel 8:3 e 8:20). A tabuleta está ao fundo, à esquerda, perto do portão.",
				"SimboloBode": "Um bode veio do ocidente tão depressa que nem tocava no chão: é a Grécia (Daniel 8:5 e 8:21). A tabuleta está ao fundo, à direita, perto do portão.",
				"SimboloChifre": "O bode tinha um chifre notável: o primeiro rei, Alexandre. No auge, o chifre se quebrou (Daniel 8:8). A tabuleta está atrás de quem olha o portão, à esquerda.",
				"SimboloQuatro": "No lugar do chifre quebrado nasceram quatro: o império se dividiu entre quatro generais (Daniel 8:22). A tabuleta está atrás, à direita."},
			"hint_find": "Fale com os intérpretes para achar os símbolos", "hint_carry": "Leve cada símbolo ao que ele representa",
			"done_text": "Medo-Pérsia, Grécia e a divisão em quatro: os impérios da visão. Agora, os três decretos."},
		{"id": "decretos", "title": "Os três decretos", "kind": "place",
			"pairs": {"DecretoCiro": "LugarTemplo", "DecretoDario": "LugarConfirma", "DecretoArtaxerxes": "LugarCidade"},
			"labels": {"DecretoCiro": "Decreto de Ciro (c. 538 a.C.)", "DecretoDario": "Decreto de Dario I (c. 520 a.C.)",
				"DecretoArtaxerxes": "Decreto de Artaxerxes (457 a.C.)",
				"LugarTemplo": "Autoriza reconstruir o templo", "LugarConfirma": "Confirma e conclui o templo",
				"LugarCidade": "Restaura a cidade: o ponto de partida"},
			"facts": {
				"DecretoCiro": "Ciro autoriza o regresso dos cativos e a reconstrução do templo (Esdras 1). Ainda não fala da cidade.",
				"DecretoDario": "Dario I confirma e financia o decreto de Ciro, e o templo é concluído (Esdras 6).",
				"DecretoArtaxerxes": "No sétimo ano de Artaxerxes, Esdras recebe autoridade para restaurar Jerusalém (Esdras 7). É a ordem de Daniel 9:25: 457 a.C."},
			# modo arcade (ADR-0012): cada decreto fica trancado até alguém ouvir o narrador dele
			"tellers": {"DecretoCiro": "NarradorCiro", "DecretoDario": "NarradorDario", "DecretoArtaxerxes": "NarradorArtaxerxes"},
			"teller_names": {"NarradorCiro": "Escriba do arquivo", "NarradorDario": "Oficial da corte", "NarradorArtaxerxes": "Esdras, o escriba"},
			"speech": {
				"DecretoCiro": "Ciro, rei da Pérsia, libertou os cativos e mandou reconstruir o templo em Jerusalém (Esdras 1). O decreto dele ficou no Arquivo real, à esquerda de quem olha o portão, mais ao fundo.",
				"DecretoDario": "Dario confirmou o decreto de Ciro e pagou a obra: o templo ficou pronto (Esdras 6). O decreto dele está no Salão da corte, à direita de quem olha o portão, mais ao fundo.",
				"DecretoArtaxerxes": "No sétimo ano de Artaxerxes recebi ordem para restaurar Jerusalém, com juízes e leis (Esdras 7). Este é o ponto de partida. Deixei o decreto na Estrada para Jerusalém, no fim do pátio, longe do portão."},
			"hint_find": "Fale com os narradores para achar os decretos", "hint_carry": "Leve cada decreto ao que ele fez",
			"done_text": "Três decretos, uma só ordem (Esdras 6:14). O ponto de partida é 457 a.C. Agora, a linha do tempo."},
		{"id": "linha_do_tempo", "title": "A linha do tempo", "kind": "place",
			"tellers": {"Marco457": "Narrador457", "Marco27": "Narrador27", "Marco31": "Narrador31", "Marco34": "Narrador34", "Marco1844": "Narrador1844"},
			"teller_names": {"Narrador457": "Guardião do decreto", "Narrador27": "Escriba das semanas", "Narrador31": "Contador dos dias",
				"Narrador34": "Mensageiro das 70 semanas", "Narrador1844": "Sábio do santuário"},
			"speech": {
				"Marco457": "A contagem começa em 457 a.C., quando saiu a ordem para restaurar Jerusalém (Daniel 9:25). A tabuleta está atrás de quem olha o portão, à esquerda.",
				"Marco27": "Sessenta e nove semanas de anos são 483 anos. De 457 a.C. chegamos a 27 d.C.: o Messias é ungido. A tabuleta está atrás, um pouco à esquerda.",
				"Marco31": "No meio da última semana, três anos e meio depois de 27, está 31 d.C.: a cruz (Daniel 9:27). A tabuleta está atrás, bem no meio.",
				"Marco34": "Sete anos depois de 27, em 34 d.C., terminam as 70 semanas, os 490 anos. A tabuleta está atrás, um pouco à direita.",
				"Marco1844": "Dos 2.300 anos, tirados os 490, sobram 1.810. De 34 d.C. chegamos a 1844 (Daniel 8:14). A tabuleta está atrás, à direita."},
			"hint_find": "Fale com os narradores para achar os anos", "hint_carry": "Leve cada ano ao pedestal do acontecimento certo",
			"pairs": {"Marco457": "Vaga457", "Marco27": "Vaga27", "Marco31": "Vaga31", "Marco34": "Vaga34", "Marco1844": "Vaga1844"},
			"labels": {"Marco457": "457 a.C.", "Marco27": "27 d.C.", "Marco31": "31 d.C.", "Marco34": "34 d.C.", "Marco1844": "1844",
				"Vaga457": "O decreto de Artaxerxes", "Vaga27": "O batismo de Jesus", "Vaga31": "A cruz",
				"Vaga34": "Fim das 70 semanas", "Vaga1844": "Purificação do santuário"},
			# textos curtos a partir do estudo indicado pelo autor (docs/design/profecia-2300.md)
			"facts": {
				"Marco457": "457 a.C. — O decreto de Artaxerxes manda restaurar Jerusalém (Esdras 7). Aqui começam as 70 semanas e os 2.300 anos.",
				"Marco27": "27 d.C. — 69 semanas depois, Jesus é batizado e ungido. Messias quer dizer o Ungido (Daniel 9:25).",
				"Marco31": "31 d.C. — No meio da última semana, a cruz: cessa o sacrifício (Daniel 9:27).",
				"Marco34": "34 d.C. — Terminam as 70 semanas, 490 anos. O evangelho vai aos gentios.",
				"Marco1844": "1844 — Terminam os 2.300 anos: e o santuário será purificado (Daniel 8:14)."},
			"done_text": "Linha do tempo completa! 457 a.C. + 2.300 anos = 1844. Uma linha, cinco marcos."},
	],
	"jose": [
		{"id": "colheita", "title": "Colheita", "kind": "collect", "prefix": "Trigo"},
		{"id": "transporte", "title": "Transporte", "kind": "deliver", "prefix": "Saco", "zone": "Celeiro"},
		{"id": "armazens", "title": "Armazéns", "kind": "deliver", "prefix": "Jarro", "zone": "Armazem"},
	],
}
# shortcut: o cesto do teste de coleta pertence à campanha de José; some quando esse teste ganhar nível próprio.
const EXTRA_OBJECTS := {"jose": ["Basket"]}


## Missões da campanha; campanha desconhecida devolve lista vazia (o servidor recusa subir).
static func list(campaign: String) -> Array:
	return CAMPAIGNS.get(campaign, [])


## Ids que a missão exige, em ordem, dentre os objetos do nível.
static func needed(def: Dictionary, objects: Dictionary) -> Array[String]:
	if def.kind != "place":
		return Mission.required(objects, def.prefix)
	var ids: Array[String] = []
	for id in def.pairs:
		if objects.has(id):
			ids.append(id)
	ids.sort()
	return ids


## O nó do nível (item ou zona) pertence à campanha?
static func owns(campaign: String, node_name: String) -> bool:
	if node_name in EXTRA_OBJECTS.get(campaign, []):
		return true
	for def in list(campaign):
		if def.kind == "place":
			if def.pairs.has(node_name) or node_name in def.pairs.values() or node_name in def.get("tellers", {}).values():
				return true
		elif node_name.begins_with(def.prefix) or node_name == def.get("zone", ""):
			return true
	return false


## Campanha a que pertence a missão ("" se nenhuma) e a definição dela.
static func campaign_of(mission_id: String) -> String:
	for campaign in CAMPAIGNS:
		for def in CAMPAIGNS[campaign]:
			if def.id == mission_id:
				return campaign
	return ""


static func find(mission_id: String) -> Dictionary:
	for campaign in CAMPAIGNS:
		for def in CAMPAIGNS[campaign]:
			if def.id == mission_id:
				return def
	return {}


## Item que este narrador libera nas missões dadas ("" se nenhum).
static func item_of_teller(defs: Array, teller: String) -> String:
	for def in defs:
		var tellers: Dictionary = def.get("tellers", {})
		for item in tellers:
			if tellers[item] == teller:
				return item
	return ""


## Item com narrador fica trancado até alguém ouvi-lo (ADR-0012). unlocked: item -> peer que ouviu.
static func is_locked(defs: Array, item: String, unlocked: Dictionary) -> bool:
	for def in defs:
		if def.get("tellers", {}).has(item):
			return not unlocked.has(item)
	return false
