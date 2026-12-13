# Surface of Revolution
# Copyright (C) 2026 Bit Bang Games

# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.

# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
# GNU General Public License for more details.

# You should have received a copy of the GNU General Public License
# along with this program. If not, see <https://www.gnu.org/licenses/>.

extends Node

var __fullscreen: bool = false
var __state: int

func _init() -> void:
	#add_child(__sound_player)
	#add_child(__music_player)

	print("Surface of Revolution by Bit Bang Games")
	print("Source code: https://github.com/BitBangGames/surface_of_revolution")
	print("https://godotengine.org/license")

func _process(_delta: float) -> void:
	if (Input.is_action_just_pressed("fullscreen")):
		set_fullscreen(not __fullscreen)

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_PREDELETE:
			print_orphan_nodes()

		NOTIFICATION_WM_CLOSE_REQUEST:
			exit()

func _unhandled_input(event: InputEvent) -> void:
	if (event is InputEventMouseMotion or event is InputEventMouseButton):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif (event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion):
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func set_fullscreen(val: bool) -> void:
	__fullscreen = val
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN if (__fullscreen)
		else DisplayServer.WINDOW_MODE_WINDOWED
	)

func set_state(val: int) -> void:
	__state = val

	match val:
		Consts.GAME_STATE:
			var err: Error = get_tree().change_scene_to_file("res://src/game.tscn")
			if (err):
				exit(err)

func exit(err: Error = OK) -> void:
	for node: Node in get_tree().root.get_children():
		node.queue_free()
	get_tree().quit(err)
