class_name Game
extends Node

static var __singleton: Game = null

var __population: PackedByteArray
var __day: int = 0
var __heat: int = Consts.INIT_HEAT
var __night_phase: bool = false
var __cards_played: int = 0

var __draw_pile: Array[CardData]
var __hand: Array[CardData]
var __discard_pile: Array[CardData]
var __passives: Array[CardData]
var __played_card: CardData = null

var __recycle: bool = false

@onready var __planet_sprite: Sprite2D = get_node("Planet/Sprite2D")
@onready var __hand_display: Control = get_node("HandDisplay")
@onready var __tooltip: Label = get_node("Tooltip")

var __trash_prompt: bool = false

signal card_trashed()

static func get_singleton() -> Game:
	if (__singleton == null):
		__singleton = Game.new()

	return __singleton

func _init() -> void:
	if (__singleton != null and __singleton != self):
		queue_free()

	__singleton = self

func _ready() -> void:
	Main.set_victory(false)
	print(init_game())

func _process(_delta: float) -> void:
	if (get_type(Consts.SLAVE) <= 0):
		Main.init_scene("res://src/end_screen.tscn")

	elif (__day >= Consts.DAY_GOAL):
		Main.set_victory(true)
		Main.init_scene("res://src/end_screen.tscn")

	if (Input.is_action_just_pressed("cancel")):
		await end_turn()

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_PREDELETE:
			__singleton = null
		

func init_game(set_seed: int = 0) -> int:
	if not (set_seed):
		randomize()
		set_seed = RandomNumberGenerator.new().get_seed()
		
	seed(set_seed)

	for i: int in Consts.INIT_POPULATION.size():
		update_population(Consts.INIT_POPULATION[i], 1)

	add_days(0)
	set_heat(Consts.INIT_HEAT)

	for i: int in Consts.INIT_CARD_COUNTS[0]:
		gain_card(Consts.BASIC, Consts.VILLAGE)
	for i: int in Consts.INIT_CARD_COUNTS[1]:
		gain_card(Consts.BASIC, Consts.REVOLVE)
	init_draw()

	return set_seed

func init_draw() -> void:
	draw(Consts.INIT_HAND_SIZE)
	draw(count_passive(Consts.UNCOMMON, Consts.FINESSE))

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

	var data_arr: Array = pool[id]
	var data: CardData = CardData.new().callv("set_data", [rarity] + [id] + data_arr)

	var cost: int = max(
		0, data.get_cost() - count_passive(Consts.RARE, Consts.LARCENY)
	)
	data.set_cost(cost)

	return data

func gain_card(rarity: int, id: int) -> void:
	if (count_passive(Consts.UNCOMMON, Consts.IMPATIENT) > 0):
		__draw_pile.push_front(get_card(rarity, id))
	else:
		__discard_pile.push_front(get_card(rarity, id))
	
	update_piles()

func get_random_card() -> CardData:
	var rarity: int = (Consts.RARITY_DIST as Array).pick_random()

	var pool_size: int
	match rarity:
		Consts.COMMON:
			pool_size = Consts.COMMON_POOL.size()
		Consts.UNCOMMON:
			pool_size = Consts.UNCOMMON_POOL.size()
		Consts.RARE:
			pool_size = Consts.RARE_POOL.size()
		_:
			pool_size = Consts.BASIC_POOL.size()

	return get_card(rarity, randi_range(0, pool_size - 1))

func identical_cards(card_a: CardData, card_b: CardData) -> bool:
	return (
		card_a.get_rarity() == card_b.get_rarity()
		and card_a.get_id() == card_b.get_id()
	)

func get_card_rewards() -> void:
	var arr: Array[CardData] = []

	for i: int in 0b11:
		arr.push_back(get_random_card())
	while (identical_cards(arr[0], arr[1])):
		arr[1] = get_random_card()
	while (identical_cards(arr[0], arr[0b10]) or identical_cards(arr[1], arr[0b10])):
		arr[0b10] = get_random_card()

	var card_rewards: Control = get_node("CardReward")
	for i: int in 0b11:
		(card_rewards.get_child(i) as Card).set_data(arr[i])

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
		card.set_data(card_data)

		for node: Card in (__hand_display.get_children()):
			node.set_position(
				node.get_position() + Vector2(-Consts.CARD_HAND_OFFSET, 0)
			)
		__hand_display.add_child(card)
		card.update_idx()
		card.set_position(
			card.get_position() + Vector2(Consts.CARD_HAND_OFFSET*(__hand.size() - 1), 0)
		)

		update_piles()

func discard(idx: int) -> void:
	if (idx < __hand.size()):
		__discard_pile.push_front(__hand[idx])
		__hand.remove_at(idx)

		remove_card_at(idx)

		update_piles()

	else:
		Main.play_sound(Consts.SFX_BONK)

func trash(idx: int) -> void:
	if (idx < 0):
		if (
			__played_card.get_rarity() == Consts.UNCOMMON
			and __played_card.get_id() == Consts.SACRIFICE
		):
			update_population(Consts.SLAVE, 0b101)

		__played_card = null
		Main.play_sound(Consts.SFX_TRASH)
		
	elif (idx < __hand.size()):
		if (
			__hand[idx].get_rarity() == Consts.BASIC
			and __hand[idx].get_id() == Consts.COLLAPSE
		):
			Main.play_sound(Consts.SFX_BONK)
			return

		if (
			__hand[idx].get_rarity() == Consts.UNCOMMON
			and __hand[idx].get_id() == Consts.SACRIFICE
		):
			update_population(Consts.SLAVE, 0b101)

		elif (
			__hand[idx].get_rarity() == Consts.BASIC
			and __hand[idx].get_id() == Consts.COLLAPSE
		):
			__draw_pile.push_front(get_card(Consts.BASIC, Consts.COLLAPSE))
			draw(1)
			
		card_trashed.emit()

		if (__recycle):
			add_days(__hand[idx].get_cost() + 1)
			__recycle = false

		__hand.remove_at(idx)
		remove_card_at(idx)

		set_trash_prompt(false)
		Main.play_sound(Consts.SFX_TRASH)

	update_population(Consts.SLAVE, count_passive(Consts.RARE, Consts.MANIFESTO))

func transform_card(rarity: int, id: int) -> void:
	__played_card = get_card(rarity, id)
	discard_from_play()

func discard_from_play() -> void:
	if (__played_card.get_cost() == 0 and count_passive(Consts.RARE, Consts.LARCENY) > 0):
		trash(-1)
	else:
		__discard_pile.push_front(__played_card)
		__played_card = null
		update_piles()

func play_card(idx: int) -> void:
	__played_card = __hand[idx]
	if (
		idx >= __hand.size()
		or __heat < __played_card.get_cost()
		or (
			__played_card.get_rarity() == Consts.BASIC
			and __played_card.get_id() == Consts.COLLAPSE
		)
	):
		Main.play_sound(Consts.SFX_BONK)
		__played_card = null
		return

	__cards_played += 1
	if (__cards_played == 1):
		for i: int in count_passive(Consts.RARE, Consts.COLLECT):
			gain_card(__played_card.get_rarity(), __played_card.get_id())

	set_heat(__heat - __played_card.get_cost())

	if (__played_card.get_cost() > 1):
		add_days(count_passive(Consts.UNCOMMON, Consts.THIEF))

	__hand.remove_at(idx)
	remove_card_at(idx)

	if (__played_card.is_passive()):
		__passives.push_front(__played_card)
		if (
			__played_card.get_rarity() == Consts.RARE
			and __played_card.get_id() == Consts.LARCENY
		):
			refresh_deck()
		
		update_piles()

		Main.play_sound(Consts.SFX_PASSIVE)
		return

	Main.play_sound(Consts.SFX_PLAY)

	match [__played_card.get_rarity(), __played_card.get_id()]:
		[Consts.BASIC, Consts.VILLAGE]:
			update_population(Consts.CITIZEN, 1)

		[Consts.BASIC, Consts.REVOLVE]:
			add_days(1)

		[Consts.COMMON, Consts.CITY]:
			update_population(Consts.CITIZEN, 0b10)

		[Consts.COMMON, Consts.SHRED]:
			discard_from_play()
			set_trash_prompt(true)
			return

		[Consts.COMMON, Consts.PLAGUE]:
			update_population(Consts.SLAVE, -1)
			add_days(0b100)

		[Consts.COMMON, Consts.CASTLE]:
			update_population(Consts.EMPEROR, 1)

		[Consts.COMMON, Consts.ABUNDANCE]:
			draw(0b11)

		[Consts.COMMON, Consts.INSOMNIA]:
			add_days(0b10)
			draw(1)

		[Consts.COMMON, Consts.TIT_FOR_TAT]:
			discard_from_play()
			set_trash_prompt(true)

			if (get_trash_prompt()):
				await card_trashed
				draw(0b10)
			return

		[Consts.COMMON, Consts.DREGS]:
			update_population(Consts.SLAVE, 1)

		[Consts.COMMON, Consts.OPPRESS]:
			add_days(get_type(Consts.SLAVE))
			update_population(Consts.EMPEROR, get_type(Consts.SLAVE))

		[Consts.UNCOMMON, Consts.CLIMATE_CHANGE]:
			set_heat(__heat + 0b101)
			trash(-1)
			return

		[Consts.UNCOMMON, Consts.NEGOTIATE]:
			update_population(Consts.EMPEROR, __passives.size())

		[Consts.UNCOMMON, Consts.SACRIFICE]:
			update_population(Consts.SLAVE, -1)
			draw(0b10)

		[Consts.UNCOMMON, Consts.RUMMAGE]:
			if not (__discard_pile.is_empty()):
				__draw_pile.push_front(__discard_pile.front())
				__discard_pile.pop_front()
				draw(1)

		[Consts.UNCOMMON, Consts.INBREED]:
			draw(1)
			update_population(Consts.EMPEROR, __hand.size())

		[Consts.UNCOMMON, Consts.RECYCLE]:
			discard_from_play()
			__recycle = true
			set_trash_prompt(true)
			return

		[Consts.UNCOMMON, Consts.FEEDBACK]:
			add_days(__cards_played << 1)
			trash(-1)
			return

		[Consts.UNCOMMON, Consts.GAMBLE]:
			discard_from_play()
			set_trash_prompt(true)

			if (get_trash_prompt()):
				await card_trashed

				var card: CardData = get_random_card()
				gain_card(card.get_rarity(), card.get_id())

			return

		[Consts.UNCOMMON, Consts.TOURISM]:
			update_population(Consts.EMPEROR, 0b10)
			update_population(Consts.CITIZEN, 0b100)
			update_population(Consts.SLAVE, 0b10)

		[Consts.RARE, Consts.ALL_IN]:
			while not (__hand.is_empty()):
				discard(0)
			draw(0b111)

		[Consts.RARE, Consts.TIME_STOP]:
			add_days(__played_card.get_time_stop())
			__played_card.set_time_stop()
			__played_card.set_description(
				"+%d Days
				Increase this gain by 1" % __played_card.get_time_stop()
			)

		[Consts.RARE, Consts.THIRD_EYE]:
			var __third_eye_cards: Array[CardData] = __draw_pile.slice(0, 0b10)
			if (__third_eye_cards.size() > 0):
				__tooltip.set_text(Main.arr_to_str(__third_eye_cards))
				__tooltip.set_visible(true)
			var hand_size: int = __hand.size()

			for i: int in 0b10:
				draw(1)
				if (__hand.size() > hand_size):
					trash(__hand.size() - 1)

			discard_from_play()
			await get_tree().create_timer(1.0).timeout
			if (__tooltip.get_text() == Main.arr_to_str(__third_eye_cards)):
				__tooltip.set_visible(false)
			return

		[Consts.RARE, Consts.PROTON]:
			var card: CardData = get_random_card()
			while (card.get_rarity() < Consts.RARE):
				card = get_random_card()
			gain_card(card.get_rarity(), card.get_id())

			transform_card(Consts.RARE, Consts.ELECTRON)
			return

		[Consts.RARE, Consts.ELECTRON]:
			while not (__hand.all(
				func(x: CardData) -> bool: return (
					x.get_rarity() == Consts.BASIC and x.get_id() == Consts.COLLAPSE
				)
			)):
				var hand_size: int = __hand.size()
				var trash_idx: int = 0
				while (__hand.size() == hand_size):
					trash(trash_idx)
					trash_idx += 1

			transform_card(Consts.RARE, Consts.PROTON)
			return

		[Consts.RARE, Consts.REVOLT]:
			update_population(
				Consts.SLAVE, get_type(Consts.EMPEROR)
			)
			trash(-1)
			return

		[Consts.RARE, Consts.SUPERNOVA]:
			add_days(0b11110)
			transform_card(Consts.BASIC, Consts.COLLAPSE)
			return

		_:
			draw(1)
			trash(-1)
			return

	discard_from_play()

func can_reproduce(type: int) -> bool:
	var base_rate: int
	
	match type:
		Consts.EMPEROR:
			base_rate = 0b11
		Consts.SLAVE:
			base_rate = 0b1111
		_:
			base_rate = 1

	var modified_rate: int = base_rate >> count_passive(Consts.UNCOMMON, Consts.FERTILITY)
	return (randi() & modified_rate) == modified_rate

func count_passive(rarity: int, id: int) -> int:
	return (__passives).filter(
		func(x: CardData) -> bool: return (x.get_rarity() == rarity and x.get_id() == id)
	).size()

func add_days(amount: int) -> void:
	__day += amount

	if (__night_phase):
		(get_node("DaysBox") as Label).set_text(
			"Night
			%d/%d" % [__day, Consts.DAY_GOAL]
		)
	else:
		(get_node("DaysBox") as Label).set_text(
			"Day
			%d/%d" % [__day, Consts.DAY_GOAL]
		)

func get_type(type: int) -> int:
	return __population.count(type)

func update_population(type: int, amount: int) -> void:
	if (amount >= 0):
		for i: int in amount:
			if (__population.push_back(type)):
				Main.play_sound(Consts.SFX_BONK)
			else:
				var person: Person = preload("res://src/person.tscn").instantiate()

				(person.get_child(0) as Sprite2D).set_flip_h(randi() & 1)
				__planet_sprite.add_child(person)
				person.set_position(person.get_position() + Vector2(
					randf_range(-Consts.PLANET_RADIUS, Consts.PLANET_RADIUS),
					randf_range(-Consts.PLANET_RADIUS, Consts.PLANET_RADIUS)
				))

				person.set_type(type)

	else:
		for i: int in abs(amount):
			var idx: int = __population.find(type)
			match(__population[idx]):
				Consts.CITIZEN:
					Main.play_sound(Consts.SFX_DEATH)
				Consts.EMPEROR:
					Main.play_sound(Consts.SFX_DEATH, 0.75)
				Consts.SLAVE:
					Main.play_sound(Consts.SFX_DEATH, 1.5)
			__population.remove_at(idx)
			
			var person: Person = __planet_sprite.get_child(idx)
			__planet_sprite.remove_child(person)
			person.queue_free()

	(get_node("TypesBox") as Label).set_text(
		"Slaves
		%d
		Citizens
		%d
		Emperors
		%d" % [get_type(Consts.SLAVE), get_type(Consts.CITIZEN), get_type(Consts.EMPEROR)]
	)

func set_heat(amount: int) -> void:
	__heat = amount

	(get_node("HeatBox/Sprite2D/TextBox") as Label).set_text("%d" % __heat)

func encounter() -> void:
	var idx_a: int = randi_range(0, __population.size() - 1)
	if ((__population as Array).all(
		func(x: int) -> bool: return x == __population[idx_a]
	)):
		return

	var idx_b: int = randi_range(0, __population.size() - 1)
	while (__population[idx_a] == __population[idx_b]):
		idx_b = randi_range(0, __population.size() - 1)

	var person_a: Person = get_node("Encounter").get_child(0).get_child(0)
	var person_b: Person = get_node("Encounter").get_child(0).get_child(1)
	(person_b.get_child(0) as Sprite2D).set_flip_h(true)

	person_a.set_type(__population[idx_a])
	person_b.set_type(__population[idx_b])
	await get_tree().create_timer(0.75).timeout

	var result: int = (__population[idx_a] - __population[idx_b])
	while (abs(result) > 1):
		result = result - 0b11*(sign(result))

	if (result > 0):
		update_population(__population[idx_b], -1)
		person_b.die()
	elif (result < 0):
		update_population(__population[idx_a], -1)
		person_a.die()
	await get_tree().create_timer(0.75).timeout

func end_turn() -> void:
	if (__night_phase or get_trash_prompt()):
		Main.play_sound(Consts.SFX_BONK)
	else:
		(get_node("EndTurnButton") as Control).set_visible(false)
		__cards_played = 0
		while not (__hand.is_empty()):
			set_heat(__heat + 1)
			discard(0)

		(get_node("Encounter") as CanvasItem).set_visible(true)
		for i: int in __heat:
			(get_node("Encounter").get_child(0) as Label).set_text("%d/%d" % [(i + 1), __heat])
			await encounter()
		(get_node("Encounter") as CanvasItem).set_visible(false)

		__night_phase = true
		add_days(1)

		get_card_rewards()
		(get_node("CardReward") as Control).set_visible(true)

func reproduce() -> void:
	(get_node("CardReward") as Control).set_visible(false)

	for person: int in 0b11:
		if (can_reproduce(person)):
			update_population(person, 1)

	__night_phase = false
	(get_node("EndTurnButton") as Control).set_visible(true)
	add_days(0)
	init_draw()

func get_trash_prompt() -> bool:
	return __trash_prompt

func set_trash_prompt(val: bool) -> void:
	__trash_prompt = val

	if (__trash_prompt and __hand.all(
		func(x: CardData) -> bool: return (
			x.get_rarity() == Consts.BASIC and x.get_id() == Consts.COLLAPSE
		)
	)):
		__trash_prompt = false

func update_piles() -> void:
	(get_node("DiscardPileBox") as Label).set_text(
		"Discards
		%d" % __discard_pile.size()
	)
	(get_node("DrawPileBox") as Label).set_text(
		"Draw Pile
		%d" % __draw_pile.size()
	)
	(get_node("PassivesBox") as Label).set_text(
		"Passives
		%d" % __passives.size()
	)

func refresh_deck() -> void:
	for i: int in __hand.size():
		__hand[i] = get_card(
			__hand[i].get_rarity(), __hand[i].get_id()
		)
	for i: int in __discard_pile.size():
		__discard_pile[i] = get_card(
			__discard_pile[i].get_rarity(), __discard_pile[i].get_id()
		)
	for i: int in __draw_pile.size():
		__draw_pile[i] = get_card(
			__draw_pile[i].get_rarity(), __draw_pile[i].get_id()
		)

	for card: Card in __hand_display.get_children():
		card.set_data(__hand[card.get_index()])

func remove_card_at(idx: int) -> void:
	var card: Card = __hand_display.get_child(idx)
	__hand_display.remove_child(card)
	card.queue_free()

	for node: Card in __hand_display.get_children():
		if (node.get_index() < idx):
			node.set_position(
				node.get_position() + Vector2(Consts.CARD_HAND_OFFSET, 0)
			)
		else:
			node.set_position(node.get_position() + Vector2(-Consts.CARD_HAND_OFFSET, 0))
			node.update_idx()

func _on_end_turn_button_gui_input(event: InputEvent) -> void:
	if (event.is_action_pressed("confirm")):
		await end_turn()

func _on_skip_reward_gui_input(event: InputEvent) -> void:
	if (event.is_action_pressed("confirm")):
		reproduce()

func _on_passives_box_mouse_entered() -> void:
	if (__passives.size() > 0):
		__tooltip.set_text(Main.arr_to_str(__passives))
		__tooltip.set_visible(true)

func _on_passives_box_mouse_exited() -> void:
	if (__tooltip):
		__tooltip.set_visible(false)

func _on_discard_pile_box_mouse_entered() -> void:
	if (__discard_pile.size() > 0):
		__tooltip.set_text(Main.arr_to_str(__discard_pile))
		__tooltip.set_visible(true)

func _on_discard_pile_box_mouse_exited() -> void:
	if (__tooltip):
		__tooltip.set_visible(false)
