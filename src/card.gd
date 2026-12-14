class_name Card
extends Control

@onready var __card_data: CardData
@onready var __idx: int = get_index()

@export var __in_hand: bool = true

func get_data(card_data: CardData) -> void:
	__card_data = card_data

	(get_node("DescriptionBox") as Label).set_text(__card_data.get_description())
	(get_node("NameBox") as Label).set_text(__card_data.get_card_name())
	(get_node("RarityBox") as Label).set_text('*'.repeat(__card_data.get_rarity()))
	(get_node("CostBox/Sprite2D/TextBox") as Label).set_text(
		'!' if __card_data.is_passive()
		else "%d" % __card_data.get_cost()
	)

func _on_mouse_entered() -> void:
	if (__in_hand):
		get_parent().move_child(self, -1)
		set_position(get_position() + Vector2(0, -80))

func _on_mouse_exited() -> void:
	if (__in_hand):
		get_parent().move_child(self, __idx)
		set_position(get_position() + Vector2(0, 80))

func set_in_hand(opt: bool) -> void:
	__in_hand = opt
