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

var __settings: ConfigFile = ConfigFile.new()
var __fullscreen: bool = false
var __victory: bool = false

var __sound_player: AudioStreamPlayer = AudioStreamPlayer.new()
var __music_player: AudioStreamPlayer = AudioStreamPlayer.new()

func _init() -> void:
	add_child(__sound_player)
	add_child(__music_player)

	var err: Error = __settings.load(Consts.SETTINGS_PATH)
	if (err):
		__settings.set_value("Settings", "music", 0.8)
		__settings.set_value("Settings", "sfx", 1.0)
		__settings.set_value("Settings", "fullscreen", false)
		if (__settings.save(Consts.SETTINGS_PATH)):
			play_sound(Consts.SFX_BONK)

	var sfx_vol: float = __settings.get_value("Settings", "sfx")
	set_sfx_vol(sfx_vol)
	var music_vol: float = __settings.get_value("Settings", "music")
	set_music_vol(music_vol)
	var fullscreen: bool = __settings.get_value("Settings", "fullscreen")
	set_fullscreen(fullscreen)

	print("Surface of Revolution by Bit Bang Games")
	print("Source code: https://github.com/BitBangGames/surface_of_revolution")
	print("https://godotengine.org/license")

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

func is_fullscreen() -> bool:
	return __fullscreen

func set_fullscreen(val: bool) -> void:
	__fullscreen = val
	__settings.set_value("Settings", "fullscreen", __fullscreen)
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN if (__fullscreen)
		else DisplayServer.WINDOW_MODE_WINDOWED
	)
	__settings.set_value("Settings", "fullscreen", val)

func get_sfx_vol() -> float:
	return __sound_player.get_volume_linear()

func get_music_vol() -> float:
	return __music_player.get_volume_linear()

func set_sfx_vol(val: float) -> void:
	__sound_player.set_volume_linear(val)
	__settings.set_value("Settings", "sfx", val)

func set_music_vol(val: float) -> void:
	__music_player.set_volume_linear(val)
	__settings.set_value("Settings", "music", val)

func play_sound(idx: int, speed: float = 1.0) -> void:
	var stream: AudioStreamWAV = load(Consts.SFX_PATHS[idx])
	__sound_player.set_stream(stream)
	__sound_player.set_pitch_scale(speed)
	__sound_player.play()

func play_music(speed: float = 1.0) -> void:
	if (__music_player.get_stream()):
		__music_player.set_stream_paused(false)
	else:
		var stream: AudioStreamOggVorbis = preload("res://mus/mus_sor.ogg")
		__music_player.set_stream(stream)
		__music_player.set_pitch_scale(speed)
		__music_player.play()

func stop_music() -> void:
	__music_player.set_stream_paused(true)

func init_scene(scene: String) -> void:
	var err: Error = get_tree().change_scene_to_file(scene)
	if (err):
		exit(err)

func arr_to_str(arr: Array[CardData]) -> String:
	var string: String = ""
	for i: int in arr.size():
		string += arr[i]._to_string()

		if (i < arr.size() - 1):
			string = string + "\n"

	return string

func get_victory() -> bool:
	return __victory

func set_victory(val: bool) -> void:
	__victory = val

func exit(err: Error = OK) -> void:
	for node: Node in get_tree().root.get_children():
		node.queue_free()
	get_tree().quit(err)
