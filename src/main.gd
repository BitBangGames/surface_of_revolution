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

class_name Main
extends Node

static var __singleton: Main = null

var __fullscreen: bool = false
var __state: int

var __population: PackedByteArray
var __day: int
var __heat: int
var __night_phase: bool

var __draw_pile: Array[CardData]
var __hand: Array[CardData]
var __discard_pile: Array[CardData]

static func get_singleton() -> Main:
	if (__singleton == null):
		__singleton = Main.new()

	return __singleton

func _init() -> void:
	if (__singleton != null and __singleton != self):
		queue_free()

	__singleton = self

	#add_child(__sound_player)
	#add_child(__music_player)

	print("Surface of Revolution by Bit Bang Games")
	print("Source code: https://github.com/BitBangGames/surface_of_revolution")
	print("https://godotengine.org/license")

func _ready() -> void:
	set_state(Consts.GAME_STATE)

func _process(_delta: float) -> void:
	if (Input.is_action_just_pressed("fullscreen")):
		set_fullscreen(not __fullscreen)

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_PREDELETE:
			__singleton = null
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
			add_child(preload("res://src/planet.tscn").instantiate())
			print(init_game())

func get_card(rarity: int, card_name: String) -> CardData:
	var pool: Array[Array]
	match rarity:
		Consts.COMMON:
			pool = Consts.COMMON_POOL
		Consts.UNCOMMON:
			pool = Consts.UNCOMMON_POOL
		Consts.RARE:
			pool = Consts.RARE_POOL
		_:
			pool = Consts.BASIC_POOL

	var data: Array
	for card: Array in pool:
		if (card_name in card):
			data = Array(card)
			break

	data.push_back(rarity)
	return CardData.new().callv("set_data", data)

func gain_card(rarity: int, card_name: String) -> void:
	__discard_pile.push_back(get_card(rarity, card_name))

func draw(amount: int) -> void:
	for i: int in amount:
		if (__draw_pile.is_empty()):
			if (__discard_pile.is_empty()):
				return

			__draw_pile = __discard_pile
			__draw_pile.shuffle()
			__discard_pile = []

		__hand.push_back(__draw_pile[0])
		__draw_pile.remove_at(0)

func discard(idx: int) -> Error:
	if (idx >= __hand.size()):
		return Error.ERR_PARAMETER_RANGE_ERROR

	__discard_pile.push_back(__hand[idx])
	__hand.remove_at(idx)

	return Error.OK

func trash(pile: Array[CardData], idx: int) -> Error:
	if (idx >= pile.size()):
		return Error.ERR_PARAMETER_RANGE_ERROR
	pile.remove_at(idx)

	return Error.OK

func can_reproduce(type: int) -> bool:
	match type:
		Consts.EMPEROR:
			return (randi() & 1)
		Consts.SLAVE:
			return not (randi() & 1111)
		_:
			return not (randi() & 11)

func init_game(set_seed: int = 0) -> int:
	if not (set_seed):
		randomize()
		set_seed = RandomNumberGenerator.new().get_seed()
		
	seed(set_seed)

	__day = 0
	__heat = Consts.INIT_HEAT
	__population = Consts.INIT_POPULATION
	__night_phase = false

	for i: int in Consts.INIT_CARD_COUNTS[0]:
		gain_card(Consts.BASIC, "Village")
	for i: int in Consts.INIT_CARD_COUNTS[1]:
		gain_card(Consts.BASIC, "Revolve")
	draw(Consts.INIT_HAND_SIZE)

	return set_seed

func end_turn() -> void:
	while not (__hand.is_empty()):
		__heat = __heat + __hand[0].get_cost()
		if (discard(0)):
			return

func play_card(idx: int) -> Error:
	if not (__hand[idx].is_passive()):
		if (__heat < __hand[idx].get_cost()):
			return Error.OK
		__heat = __heat - __hand[idx].get_cost()

	match __hand[idx].get_card_name():
		"Village":
			if (__population.push_back(Consts.CITIZEN)):
				return Error.FAILED

		"Revolve":
			__day = __day + 1
			
		_:
			draw(1)
			return trash(__hand, idx)

	return discard(idx)

func exit(err: Error = Error.OK) -> void:
	queue_free()
	get_tree().quit(err)
