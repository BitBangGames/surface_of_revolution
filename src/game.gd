class_name Game
extends Node

static var __singleton: Game = null

var __population: PackedByteArray = Consts.INIT_POPULATION
var __day: int = 0
var __heat: int = Consts.INIT_HEAT
var __night_phase: bool = false

var __draw_pile: Array[CardData]
var __hand: Array[CardData]
var __discard_pile: Array[CardData]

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

	for i: int in Consts.INIT_CARD_COUNTS[0]:
		gain_card(Consts.BASIC, Consts.VILLAGE)
	for i: int in Consts.INIT_CARD_COUNTS[1]:
		gain_card(Consts.BASIC, Consts.REVOLVE)
	draw(Consts.INIT_HAND_SIZE)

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

	if (id >= pool.size()):
		id = id % pool.size()

	var data: Array = pool[id]

	return CardData.new().callv("set_data", [rarity] + [id] + data)

func gain_card(rarity: int, id: int) -> void:
	__discard_pile.push_back(get_card(rarity, id))

func get_random_card() -> CardData:
	var rarity: int = (Consts.RARITY_DIST as Array).pick_random()
	return get_card(rarity, randi_range(0, UINT8_MAX))

func draw(amount: int) -> void:
	for i: int in amount:
		if (__draw_pile.is_empty()):
			if (__discard_pile.is_empty()):
				return

			__draw_pile = __discard_pile
			__draw_pile.shuffle()
			__discard_pile = []

		var card_data: CardData = __draw_pile[0]
		__hand.push_back(card_data)
		__draw_pile.remove_at(0)

		var card: Card = preload("res://src/card.tscn").instantiate()
		card.get_data(card_data)
		get_node("HandDisplay").add_child(card)

		if (card_data.is_passive() and have_card(Consts.COMMON, Consts.POCKET_CHANGE)):
			draw(1)

func discard(idx: int) -> void:
	if (idx < __hand.size()):
		__discard_pile.push_back(__hand[idx])
		__hand.remove_at(idx)

func trash(pile: Array[CardData], idx: int) -> void:
	if (idx < pile.size()):
		pile.remove_at(idx)

func play_card(idx: int) -> void:
	if (
		idx >= __hand.size()
		or __hand[idx].is_passive()
		or __heat < __hand[idx].get_cost()
	):
		Main.play_sound(Consts.SFX_BONK)
		return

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

	discard(idx)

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

func add_population(type: int, amount: int) -> void:
	for i: int in amount:
		if not (__population.push_back(type)):
			Main.play_sound(Consts.SFX_BONK)

func encounter() -> void:
	var idx_a: int = randi_range(0, __population.size() - 1)
	var idx_b: int = randi_range(0, __population.size() - 1)
	while (idx_b == idx_a):
		idx_b = randi_range(0, __population.size() - 1)

	var result: int = (__population[idx_a] - __population[idx_b])
	while (abs(result) > 1):
		result = result - 0b11*(sign(result))

	if (result > 0):
		__population.remove_at(idx_b)
	elif (result < 0):
		__population.remove_at(idx_a)

func end_turn() -> void:
	while not (__hand.is_empty()):
		__heat = __heat + __hand[0].get_cost()
		discard(0)

	for i: int in __heat:
		encounter()

	add_days(1)
	__night_phase = true

	
