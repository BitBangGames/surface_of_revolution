extends Node

#enum {
#	TITLE_STATE,
#	GAME_STATE,
#	WIN_STATE,
#	LOSE_STATE,
#	HOW_TO_PLAY_STATE,
#}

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
	COLLAPSE,
}

enum {
	CITY,
	SHRED,
	PLAGUE,
	POCKET_CHANGE,
	THIEF,
	CASTLE,
	ABUNDANCE,
	INSOMNIA,
	TIT_FOR_TAT,
	NEGOTIATE,
	DREGS,
	OPPRESS,
}

enum {
	
	RUMMAGE,
	CLIMATE_CHANGE,
	FERTILITY,
	RECYCLE,
	FEEDBACK,
	FINESSE,
	GAMBLE,
	INBREED,
	IMPATIENT,
	TOURISM,
}

enum {
	ALL_IN,
	FIVE_STAR_MEAL,
	TIME_STOP,
	THIRD_EYE,
	MANIFESTO,
	COLLECT,
	REVOLT,
	LARCENY,
	SUPERNOVA,
}

enum {
	SFX_BONK,
	SFX_PASSIVE,
	SFX_PLAY,
	SFX_TRASH,
}

enum {
	PASS_POCKET_CHANGE,
	PASS_THIEF,
	PASS_FERTILITY,
	PASS_FINESSE,
	PASS_IMPATIENT,
	PASS_MANIFESTO,
	PASS_LARCENY,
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
		false,
	],

	[
		"Revolve",
		1,
		"+1 Day",
		false,
	],

	[
		"Collapse",
		99,
		"When trashed, return this to your hand",
		false,
	],
]

const COMMON_POOL: Array[Array] = [
	[
		"City",
		0,
		"+2 Citizens
		+1 Day",
		false,
	],

	[
		"Shred",
		0,
		"Trash a card",
		false,
	],

	[
		"Plague",
		0,
		"-1 Slave
		+4 Days",
		false,
	],

	[
		"Pocket Change",
		1,
		"When you play a Passive, draw a card",
		true,
	],

	[
		"Thief",
		1,
		"When you play a 0 cost card, +1 Day",
		true,
	],

	[
		"Castle",
		1,
		"+1 Emperor",
		false,
	],

	[
		"Abundance",
		1,
		"Draw 3 cards",
		false,
	],

	[
		"Insomnia",
		1,
		"+2 Days
		Draw a card",
		false,
	],

	[
		"Tit For Tat",
		1,
		"Trash a card
		Draw 2 cards",
		false,
	],

	[
		"Negotiate",
		1,
		"+1 Emperor per Passive in play",
		false,
	],

	[
		"Dregs",
		2,
		"+1 Slave",
		false,
	],

	[
		"Oppress",
		3,
		"+1 Day and +1 Emperor per Slave",
		false,
	],
]

const UNCOMMON_POOL: Array[Array] = [
	[
		"Rummage",
		0,
		"Put your last discard in your hand",
		false,
	],

	[
		"Climate Change",
		0,
		"+5 Heat
		Trash this",
		false,
	],

	[
		"Fertility",
		1,
		"Double all reproduction rates",
		true,
	],

	[
		"Recycle",
		1,
		"Trash a card
		+Days equal to its cost + 1",
		false,
	],

	[
		"Feedback",
		1,
		"+2 Days per card played this turn
		Trash this",
		false,
	],

	[
		"Finesse",
		1,
		"Draw an extra card each turn",
		true,
	],

	[
		"Gamble",
		2,
		"Trash a card
		Gain a random card at least as rare",
		false,
	],

	[
		"Inbreed",
		2,
		"Draw a card
		+1 Emperor per card in hand",
		false,
	],

	[
		"Impatient",
		2,
		"Gained cards are put on top of your draw pile",
		true,
	],

	[
		"Tourism",
		3,
		"+2 Emperors
		+4 Citizens
		+2 Slaves",
		false,
	],
]

const RARE_POOL: Array[Array] = [
	[
		"All In",
		0,
		"Trash this
		Discard your hand
		Draw 7 cards",
		false,
	],

	[
		"5-Star Meal",
		0,
		"Draw 2 cards
		When trashed, +5 Slaves",
		false,
	],

	[
		"Time Stop",
		1,
		"+1 Day
		Increase this by 1",
		false,
	],

	[
		"Third Eye",
		1,
		"Trash the top 2 cards of your draw pile",
		false,
	],

	[
		"Manifesto",
		2,
		"When you trash a card, +1 Slave",
		true,
	],

	[
		"Collect",
		3,
		"Trash this
		Trash a card
		Gain 3 copies of it",
		false,
	],

	[
		"Revolt",
		3,
		"+2 Slaves for each Emperor
		Trash this",
		false,
	],

	[
		"Larceny",
		5,
		"All cards cost 1 less (min. 0)",
		true,
	],

	[
		"Supernova",
		7,
		"+30 Days
		Trash this and gain a Collapse",
		false,
	],
]

const SFX_PATHS: PackedStringArray = [
	"res://sfx/sfx_bonk.wav",
	"res://sfx/sfx_passive.wav",
	"res://sfx/sfx_play.wav",
	"res://sfx/sfx_trash.wav",
]
