class_name Person
extends Control

var __type: int
@onready var __anim_player: AnimationPlayer = get_child(0).get_child(0)

func _process(_delta: float) -> void:
	if (randi() & 1):
		if (__anim_player.is_playing()):
			__anim_player.pause()
		else:
			__anim_player.play()

func set_type(type: int) -> void:
	__type = type

	match __type:
		Consts.CITIZEN:
			__anim_player.play("citizen")
		Consts.EMPEROR:
			__anim_player.play("emperor")
		Consts.SLAVE:
			__anim_player.play("slave")

func get_anim_player() -> AnimationPlayer:
	return __anim_player

func die() -> void:
	match __type:
		Consts.CITIZEN:
			__anim_player.play("citizen_dead")
		Consts.EMPEROR:
			__anim_player.play("emperor_dead")
		Consts.SLAVE:
			__anim_player.play("slave_dead")
