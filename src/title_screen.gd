class_name TitleScreen
extends Node

func _on_play_box_gui_input(event: InputEvent) -> void:
	if (event.is_action_pressed("confirm")):
		var err: Error = get_tree().change_scene_to_file("res://src/game.tscn")
		if (err):
			Main.exit(err)

func _on_exit_box_gui_input(event: InputEvent) -> void:
	if (event.is_action_pressed("confirm")):
		Main.exit()
