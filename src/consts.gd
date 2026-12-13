extends Node

enum {
	TITLE_STATE,
	GAME_STATE,
	WIN_STATE,
	LOSE_STATE,
	RULEBOOK_STATE,
}

enum {
	SLAVE = -1,
	CITIZEN,
	EMPEROR,
}

enum {
	BASIC,
	COMMON,
	UNCOMMON,
	RARE,
}

enum {
	VILLAGE,
	REVOLVE,
}

enum {
	POCKET_CHANGE,
	THIEF,
	NEGOTIATIONS,
	CITY,
	CASTLE,
	ABUNDANCE,
	INSOMNIA,
	TIT_FOR_TAT,
	DREGS,
}

enum {
	FERTILITY,
	INBREEDING,
	RUMMAGE,
	GAMBLE,
	CLIMATE_CHANGE,
}

enum {
	MANIFESTO,
	ALL_IN,
	FIVE_STAR_MEAL,
	THIRD_EYE,
	POPULATION_BOMB,
	SUPERNOVA,
}

enum {
	SFX_BONK,
}

const INIT_CARD_COUNTS: Vector2i = Vector2i(0b111, 0b11)
const DAY_GOAL: int = 0b1100100
const INIT_HAND_SIZE: int = 0b101
const INIT_HEAT: int = 0b101
const INIT_POPULATION: PackedByteArray = [
	SLAVE,
	SLAVE,
	CITIZEN,
	CITIZEN,
	CITIZEN,
	CITIZEN,
	CITIZEN,
	CITIZEN,
	CITIZEN,
	CITIZEN,
	EMPEROR,
	EMPEROR,
]

const RARITY_DIST: PackedByteArray = [
	COMMON,
	COMMON,
	COMMON,
	COMMON,
	UNCOMMON,
	UNCOMMON,
	UNCOMMON,
	RARE,
]

const BASIC_POOL: Array[Array] = [
	[
		"Village",
		1,
		"+1 Citizen",
	],

	[
		"Revolve",
		1,
		"+1 Day",
	],
]

const COMMON_POOL: Array[Array] = [
	[
		"Pocket Change",
		-1,
		"When you draw a Passive, draw 1 card",
	],

	[
		"Thief",
		-1,
		"When you play a 0 cost card, +1 Day"
	],

	[
		"Negotiations",
		0,
		"+1 Day for each Emperor",
	],

	[
		"City",
		0,
		"+2 Citizens",
	],

	[
		"Castle",
		1,
		"+1 Emperor",
	],

	[
		"Abundance",
		1,
		"+3 Cards",
	],

	[
		"Insomnia",
		1,
		"+2 Days

		+1 Card",
	],

	[
		"Tit For Tat",
		1,
		"Trash a card
		
		+2 Cards"
	],

	[
		"Dregs",
		2,
		"+1 Slave"
	],
]

const UNCOMMON_POOL: Array[Array] = [
	[
		"Fertility",
		-1,
		"All reproduction rates are doubled",
	],



	[
		"Inbreeding",
		0,
		"+1 Emperor

		Increase this gain by 1",
	],
	
	[
		"Rummage",
		0,
		"Put a discard on top of your draw pile",
	],

	[
		"Gamble",
		1,
		"Trash a card
		
		Gain a random card"
	],

	[
		"Climate Change",
		3,
		"+7 Heat
		
		Trash this",
	],
]

const RARE_POOL: Array[Array] = [
	[
		"Manifesto",
		-1,
		"When you trash a card, +1 Slave",
	],

	[
		"All In",
		-1,
		"If this is the only card in your deck, YOU WIN!",
	],

	[
		"5-Star Meal",
		0,
		"+4 Cards
		
		When trashed, +5 Slaves",
	],

	[
		"Third Eye",
		2,
		"Look at your top 2 draw pile cards and trash any",
	],

	[
		"Population Bomb",
		3,
		"+4 Emperors

		+4 Citizens

		+4 Slaves",
	],

	[
		"Supernova",
		9,
		"Trash your hand

		+20 Days

		+5 Cards",
	],
]

const SFX_PATHS: PackedStringArray = [
	"res://sfx/sfx_bonk.wav",
]
