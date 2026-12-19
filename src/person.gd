class_name Person
extends Control

var __type: int
@onready var __anim_player: AnimationPlayer = get_child(0).get_child(0)
@onready var __animation: StringName = "citizen"

func _process(_delta: float) -> void:
	if (randi() & 1):
		if (__anim_player.is_playing()):
			__anim_player.pause()
		else:
			__anim_player.play(__animation)

func set_type(type: int) -> void:
	__type = type

	match __type:
		Consts.CITIZEN:
			__animation = "citizen"
		Consts.EMPEROR:
			__animation = "emperor"
		Consts.SLAVE:
			__animation = "slave"

func die() -> void:
	match __type:
		Consts.CITIZEN:
			__animation = "citizen_dead"
		Consts.EMPEROR:
			__animation = "emperor_dead"
		Consts.SLAVE:
			__animation = "slave_dead"

func set_animation(animation: StringName) -> void:
	__animation = animation
	__anim_player.play(animation)
