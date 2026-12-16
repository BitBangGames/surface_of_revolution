class_name CardData
extends Resource

var __id: int
var __rarity: int
var __name: String
var __cost: int
var __description: String
var __passive: bool

func _to_string() -> String:
	return __name

func set_data(
	rarity: int = Consts.BASIC,
	id: int = -1,
	name: String = "???",
	cost: int = 0,
	description: String = 
		"Draw a card
		Trash this",
	passive: bool = false,
) -> CardData:
	__id = id
	__rarity = rarity
	__name = name
	__cost = cost
	__description = description
	__passive = passive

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
	return __passive

func set_cost(val: int) -> void:
	__cost = val
func set_description(val: String) -> void:
	__description = val