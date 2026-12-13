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
	NEGOTIATIONS,
	CITY,
	CASTLE,
	ABUNDANCE,
	SLEEPLESS_NIGHTS,
}

enum {
	FERTILITY,
	INBREEDING,
	RUMMAGE,
	CLIMATE_CHANGE,
}

enum {
	MANIFESTO,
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
		"Whenever you draw a Passive, draw 1 card",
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
		"Draw 3 cards",
	],

	[
		"Sleepless Nights",
		1,
		"+2 Days;
		draw 1 card",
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
		"+1 Emperor;
		increase this gain by 1",
	],
	
	[
		"Rummage",
		0,
		"Put a card from your discard pile on top of your draw pile",
	],

	[
		"Climate Change",
		3,
		"+7 Heat",
	],
]

const RARE_POOL: Array[Array] = [
	[
		"Manifesto",
		-1,
		"Whenever you trash a card, +1 Slave",
	],

	[
		"Population Bomb",
		3,
		"+4 Emperors;
		+4 Citizens;
		+4 Slaves",
	],

	[
		"Supernova",
		5,
		"Trash your hand;
		take an extra turn",
	],
]

const SFX_PATHS: PackedStringArray = [
	"res://sfx/sfx_bonk.wav",
]
