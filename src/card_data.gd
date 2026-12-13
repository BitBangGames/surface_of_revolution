class_name CardData
extends Resource

var __id: int
var __rarity: int
var __name: String
var __cost: int
var __description: String
#var __effect: String

func _to_string() -> String:
	return __name

func set_data(
	rarity: int = Consts.BASIC,
	id: int = -1,
	name: String = "???",
	cost: int = 0,
	description: String = 
		"Draw 1 card;
		trash this",
) -> CardData:
	__id = id
	__rarity = rarity
	__name = name
	__cost = cost
	__description = description

	return self

func get_rarity() -> int:
	return __rarity
func get_id() -> int:
	return __id
func get_card_name() -> String:
	return __name
func get_cost() -> int:
	return __cost
func get_description() -> String:
	return __description

func is_passive() -> bool:
	return (__cost < 0)