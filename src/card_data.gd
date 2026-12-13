class_name CardData
extends Resource

var __name: String
var __cost: int
var __description: String
var __rarity: int

func _to_string() -> String:
	return __name

func set_data(
	name: String = "???",
	cost: int = 0,
	description: String = 
		"Draw 1 card;
		trash this",
	rarity: int = Consts.BASIC
) -> CardData:
	__name = name
	__cost = cost
	__description = description
	__rarity = rarity

	return self

func get_card_name() -> String:
	return __name
func get_cost() -> int:
	return __cost
func get_description() -> String:
	return __description
func get_rarity() -> int:
	return __rarity

func is_passive() -> bool:
	return (__cost < 0)