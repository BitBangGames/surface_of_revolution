class_name TitleScreen
extends Node

func _on_play_box_gui_input(event: InputEvent) -> void:
	if (event.is_action_pressed("confirm")):
		Main.init_scene("res://src/game.tscn")

func _on_exit_box_gui_input(event: InputEvent) -> void:
	if (event.is_action_pressed("confirm")):
		Main.exit()
