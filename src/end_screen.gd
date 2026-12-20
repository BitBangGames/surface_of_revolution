class_name EndScreen
extends Node

func _ready() -> void:
	if (Main.get_victory()):
		(get_node("Person") as Person).set_animation("slave")
		(get_node("BigTextBox") as Label).set_text("YOU WIN!")
		(get_node("SmallTextBox") as Label).set_text("Freedom is having nothing left to lose.")
		Main.play_sound(Consts.SFX_APPLAUSE)

	else:
		(get_node("Person") as Person).set_animation("slave_dead")
		Main.stop_music()
		Main.play_sound(Consts.SFX_LOSE)

func _process(_delta: float) -> void:
	if (Input.is_action_just_pressed("confirm")):
		Main.init_scene("res://src/title_screen.tscn")
