class_name HowToPlay
extends Node

var __idx: int = 0

func _process(_delta: float) -> void:
	if (Input.is_action_just_pressed("confirm")):
		__idx += 1
		if (__idx == Consts.HOW_TO_PLAY_TEXT.size()):
			Main.init_scene("res://src/title_screen.tscn")

		else:
			(get_child(0) as Label).set_text(Consts.HOW_TO_PLAY_TEXT[__idx])
