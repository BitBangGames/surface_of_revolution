class_name TitleScreen
extends Node

func _ready() -> void:
	Main.play_music()

func _on_play_box_gui_input(event: InputEvent) -> void:
	if (event.is_action_pressed("confirm")):
		Main.init_scene("res://src/game.tscn")

func _on_exit_box_gui_input(event: InputEvent) -> void:
	if (event.is_action_pressed("confirm")):
		Main.exit()

func _on_how_to_play_box_gui_input(event: InputEvent) -> void:
	if (event.is_action_pressed("confirm")):
		Main.init_scene("res://src/how_to_play.tscn")

func _on_settings_box_gui_input(event: InputEvent) -> void:
	if (event.is_action_pressed("confirm")):
		Main.init_scene("res://src/settings.tscn")
