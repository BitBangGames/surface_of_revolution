extends Node

enum {
	TITLE_STATE,
	GAME_STATE,
	WIN_STATE,
	LOSE_STATE,
	HOW_TO_PLAY_STATE,
}

enum {
	CITIZEN,
	EMPEROR,
	SLAVE,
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
	CITY,
	SHRED,
	PLAGUE,
	CASTLE,
	ABUNDANCE,
	INSOMNIA,
	TIT_FOR_TAT,
	NEGOTIATE,
	DREGS,
	OPPRESS,
}

enum {
	FERTILITY,
	FINESSE,
	IMPATIENT,
	RUMMAGE,
	CLIMATE_CHANGE,
	RECYCLE,
	FEEDBACK,
	GAMBLE,
	INBREED,
	TOURISM,
}

enum {
	MANIFESTO,
	LARCENY,
	ALL_IN,
	FIVE_STAR_MEAL,
	TIME_STOP,
	THIRD_EYE,
	COLLECT,
	REVOLT,
	SUPERNOVA,
}

enum {
	SFX_BONK,
	SFX_TRASH,
}

const INIT_CARD_COUNTS: Vector2i = Vector2i(0b111, 0b11)
const DAY_GOAL: int = 0b1100100
const INIT_HAND_SIZE: int = 0b101
const INIT_HEAT: int = 0b11
const INIT_POPULATION: Array[int] = [
	SLAVE,
	SLAVE,
	SLAVE,
	SLAVE,
	SLAVE,
	SLAVE,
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
	EMPEROR,
	EMPEROR,
	EMPEROR,
	EMPEROR,
	EMPEROR,
	EMPEROR,
]

const RARITY_DIST: PackedByteArray = [
	COMMON,
	COMMON,
	COMMON,
	COMMON,
	COMMON,
	COMMON,
	COMMON,
	COMMON,
	COMMON,
	COMMON,
	COMMON,
	UNCOMMON,
	UNCOMMON,
	UNCOMMON,
	UNCOMMON,
	RARE,
]

const CARD_HAND_OFFSET: float =  15.0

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
		"When you draw a Passive, draw a card",
	],

	[
		"Thief",
		-1,
		"When you play a 0 cost card, +1 Day",
	],

	[
		"City",
		0,
		"+2 Citizens
		+1 Day",
	],

	[
		"Shred",
		0,
		"Trash a card",
	],

	[
		"Plague",
		0,
		"-1 Slave
		+4 Days"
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
		"Insomnia",
		1,
		"+2 Days
		Draw a card",
	],

	[
		"Tit For Tat",
		1,
		"Trash a card
		Draw 2 cards",
	],

	[
		"Negotiate",
		1,
		"+1 Emperor per Passive",
	],

	[
		"Dregs",
		2,
		"+1 Slave",
	],

	[
		"Oppress",
		3,
		"+1 Day and +1 Emperor per Slave",
	],
]

const UNCOMMON_POOL: Array[Array] = [
	[
		"Fertility",
		-1,
		"All reproduction rates are doubled",
	],

	[
		"Finesse",
		-1,
		"Draw an extra card each turn",
	],

	[
		"Impatient",
		-1,
		"Gained cards are put on top of your draw pile",
	],
	
	[
		"Rummage",
		0,
		"Put your last discard in your hand",
	],

	[
		"Climate Change",
		0,
		"+7 Heat
		Trash this",
	],

	[
		"Recycle",
		1,
		"Trash a card
		+Days equal to its cost + 1",
	],

	[
		"Feedback",
		1,
		"+2 Days per card played this turn
		Trash this",
	],

	[
		"Gamble",
		2,
		"Trash a card
		Gain a random card at least as rare",
	],

	[
		"Inbreed",
		2,
		"Draw a card
		+1 Emperor per card in hand",
	],

	[
		"Tourism",
		3,
		"+2 Emperors
		+4 Citizens
		+2 Slaves",
	],
]

const RARE_POOL: Array[Array] = [
	[
		"Manifesto",
		-1,
		"When you trash a card, +1 Slave",
	],

	[
		"Larceny",
		-1,
		"All cards cost 1 less (min. 0)"
	],

	[
		"All In",
		0,
		"Trash this
		If you have no cards, YOU WIN!",
	],

	[
		"5-Star Meal",
		0,
		"Draw 2 cards
		When trashed, +5 Slaves",
	],

	[
		"Time Stop",
		1,
		"+1 Day
		Increase this by 1",
	],

	[
		"Third Eye",
		1,
		"Trash the top 2 cards of your draw pile",
	],

	[
		"Collect",
		3,
		"Trash a card
		Gain 3 copies of it
		Trash this"
	],

	[
		"Revolt",
		3,
		"+2 Slaves for each Emperor
		Trash this",
	],

	[
		"Supernova",
		9,
		"Trash your hand
		+5 Days per card trashed",
	],
]

const SFX_PATHS: PackedStringArray = [
	"res://sfx/sfx_bonk.wav",
	"res://sfx/sfx_trash.wav",
]
