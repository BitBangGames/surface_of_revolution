class_name Game
extends Node

var __population: PackedByteArray
var __day: int
var __heat: int
var __night_phase: bool

var __draw_pile: Array[CardData]
var __hand: Array[CardData]
var __discard_pile: Array[CardData]

func _ready() -> void:
	print(init_game())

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
		return ERR_PARAMETER_RANGE_ERROR

	__discard_pile.push_back(__hand[idx])
	__hand.remove_at(idx)

	return OK

func trash(pile: Array[CardData], idx: int) -> Error:
	if (idx >= pile.size()):
		return ERR_PARAMETER_RANGE_ERROR
	pile.remove_at(idx)

	return OK

func play_card(idx: int) -> Error:
	if (__hand[idx].is_passive() or __heat < __hand[idx].get_cost()):
		return OK
	__heat = __heat - __hand[idx].get_cost()

	match __hand[idx].get_card_name():
		"Village":
			if (__population.push_back(Consts.CITIZEN)):
				return FAILED

		"Revolve":
			__day = __day + 1

		_:
			draw(1)
			return trash(__hand, idx)

	return discard(idx)

func can_reproduce(type: int) -> bool:
	match type:
		Consts.EMPEROR:
			return (
				true if have_card("Fertility")
				else (randi() & 1 == 1)
			)
		Consts.SLAVE:
			return (
				not (randi() & 111) if have_card("Fertility")
				else not (randi() & 1111)
			)
		_:
			return (
				not (randi() & 1) if have_card("Fertility")
				else not (randi() & 11)
			)

func have_card(card_name: String) -> bool:
	return (__hand + __draw_pile + __discard_pile).any(
		func(x: CardData) -> bool: return x.get_name() == card_name
	)

func end_turn() -> void:
	__day = __day + 1
	__night_phase = true

	while not (__hand.is_empty()):
		__heat = __heat + __hand[0].get_cost()
		if (discard(0)):
			return
