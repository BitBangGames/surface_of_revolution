class_name Game
extends Node

var __population: PackedByteArray
var __day: int
var __heat: int
var __night_phase: bool

var __draw_pile: Array[CardData]
var __hand: Array[CardData]
var __discard_pile: Array[CardData]

static var __singleton: Game = null

static func get_singleton() -> Game:
	if (__singleton == null):
		__singleton = Game.new()

	return __singleton

func _init() -> void:
	if (__singleton != null and __singleton != self):
		queue_free()

	__singleton = self

func _ready() -> void:
	print(init_game())

func _process(_delta: float) -> void:
	if (__day >= Consts.DAY_GOAL):
		Main.set_state(Consts.WIN_STATE)

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_PREDELETE:
			__singleton = null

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
		gain_card(Consts.BASIC, Consts.VILLAGE)
	for i: int in Consts.INIT_CARD_COUNTS[1]:
		gain_card(Consts.BASIC, Consts.REVOLVE)
	draw(Consts.INIT_HAND_SIZE)

	print(__hand)

	return set_seed

func get_card(rarity: int, id: int) -> CardData:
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

	var data: Array = pool[id]

	return CardData.new().callv("set_data", [rarity] + [id] + data)

func gain_card(rarity: int, id: int) -> void:
	__discard_pile.push_back(get_card(rarity, id))

func draw(amount: int) -> void:
	for i: int in amount:
		if (__draw_pile.is_empty()):
			if (__discard_pile.is_empty()):
				return

			__draw_pile = __discard_pile
			__draw_pile.shuffle()
			__discard_pile = []

		var card: CardData = __draw_pile[0]
		__hand.push_back(card)
		__draw_pile.remove_at(0)

		if (card.is_passive() and have_card(Consts.COMMON, Consts.POCKET_CHANGE)):
			draw(1)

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
		Main.play_sound(Consts.SFX_BONK)
		return OK
		
	__heat = __heat - __hand[idx].get_cost()

	#match (__hand[idx].get_card_name()):
	#	"Village":
	#		if (__population.push_back(Consts.CITIZEN)):
	#			return FAILED

	#	"Revolve":
	#		__day = __day + 1

	#	_:
	#		draw(1)
	#		return trash(__hand, idx)

	return discard(idx)

func can_reproduce(type: int) -> bool:
	match type:
		Consts.EMPEROR:
			return (
				true if have_card(Consts.UNCOMMON, Consts.FERTILITY)
				else (randi() & 1 == 1)
			)
		Consts.SLAVE:
			return (
				not (randi() & 111) if have_card(Consts.UNCOMMON, Consts.FERTILITY)
				else not (randi() & 1111)
			)
		_:
			return (
				not (randi() & 1) if have_card(Consts.UNCOMMON, Consts.FERTILITY)
				else not (randi() & 11)
			)

func have_card(rarity: int, id: int) -> bool:
	return (__hand + __draw_pile + __discard_pile).any(
		func(x: CardData) -> bool: return (x.get_rarity() == rarity and x.get_id() == id)
	)

func add_days(amount: int) -> void:
	__day = __day + amount

func end_turn() -> void:
	add_days(1)
	__night_phase = true

	while not (__hand.is_empty()):
		__heat = __heat + __hand[0].get_cost()
		if (discard(0)):
			return
