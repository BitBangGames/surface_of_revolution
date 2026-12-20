class_name Settings
extends Node

func update_settings() -> void:
	(get_node("SFXBox") as Label).set_text("Sound Effects: %d%%" % (roundi(Main.get_sfx_vol()*10)*10))
	(get_node("MusicBox") as Label).set_text("Music: %d%%" % (roundi(Main.get_music_vol()*10)*10))
	if (Main.is_fullscreen()):
		(get_node("FullscreenBox") as Label).set_text("Fullscreen: On")
	else:
		(get_node("FullscreenBox") as Label).set_text("Fullscreen: Off")

	Main.play_sound(Consts.SFX_PLAY)

func _on_sfx_box_gui_input(event: InputEvent) -> void:
	if (event.is_action_pressed("confirm")):
		if (Main.get_sfx_vol() == 1.0):
			Main.set_sfx_vol(0)
		else:
			Main.set_sfx_vol(Main.get_sfx_vol() + 0.1)
		update_settings()

func _on_music_box_gui_input(event: InputEvent) -> void:
	if (event.is_action_pressed("confirm")):
		if (Main.get_music_vol() == 1.0):
			Main.set_music_vol(0)
		else:
			Main.set_music_vol(Main.get_music_vol() + 0.1)
		update_settings()

func _on_fullscreen_box_gui_input(event: InputEvent) -> void:
	if (event.is_action_pressed("confirm")):
		Main.set_fullscreen(not Main.is_fullscreen())
		update_settings()

func _on_back_box_gui_input(event: InputEvent) -> void:
	if (event.is_action_pressed("confirm")):
		Main.init_scene("res://src/title_screen.tscn")
