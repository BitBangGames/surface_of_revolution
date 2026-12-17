class_name Card
extends Control

@onready var __card_data: CardData

@export var __in_hand: bool = true

func set_data(card_data: CardData) -> void:
	__card_data = card_data

	(get_node("DescriptionBox") as Label).set_text(__card_data.get_description())
	(get_node("NameBox") as Label).set_text(__card_data.get_card_name())
	(get_node("RarityBox") as Label).set_text('*'.repeat(__card_data.get_rarity()))
	(get_node("CostBox/Sprite2D/TextBox") as Label).set_text(
		"%d" % __card_data.get_cost()
	)

	if (__card_data.get_rarity() == Consts.BASIC and __card_data.get_id() == Consts.COLLAPSE):
		(get_node("CostBox") as Control).set_visible(false)

	update_idx()

func get_data() -> CardData:
	return __card_data

func update_idx() -> void:
	(get_node("IdxBox") as Label).set_text("%d" % (get_index() + 1))

func _on_mouse_entered() -> void:
	if (__in_hand):
		set_z_index(1)
		set_position(get_position() + Vector2(0, -80))

		if (
			__card_data.get_rarity() == Consts.RARE
			and __card_data.get_id() == Consts.THIRD_EYE
			and Game.get_singleton().third_eye_cards().size() > 0):
			Game.get_singleton().get_tooltip().set_text(
				Main.arr_to_str(Game.get_singleton().third_eye_cards())
			)
			Game.get_singleton().get_tooltip().set_visible(true)

func _on_mouse_exited() -> void:
	if (__in_hand):
		set_z_index(0)
		set_position(get_position() + Vector2(0, 80))

		if (Game.get_singleton().get_tooltip()):
			Game.get_singleton().get_tooltip().set_visible(false)

func _gui_input(event: InputEvent) -> void:
	if (event.is_action_pressed("confirm")):
		if (__in_hand):
			if (Game.get_singleton().get_trash_prompt()):
				Game.get_singleton().trash(get_index())
			else:
				await Game.get_singleton().play_card(get_index())

		else:
			Game.get_singleton().gain_card(__card_data.get_rarity(), __card_data.get_id())
			Game.get_singleton().reproduce()
