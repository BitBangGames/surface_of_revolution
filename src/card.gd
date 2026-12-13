class_name Card
extends Control

var __card_data: CardData

func _init(card_data: CardData) -> void:
	__card_data = card_data

func _ready() -> void:
	(get_node("DescriptionBox") as Label).set_text(__card_data.get_description())
	(get_node("NameBox") as Label).set_text(__card_data.get_card_name())
	(get_node("RarityBox") as Label).set_text('*'.repeat(__card_data.get_rarity()))
	(get_node("CostBox") as Label).set_text(
		'!' if __card_data.is_passive()
		else var_to_str(__card_data.get_cost())
	)
