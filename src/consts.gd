extends Node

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
	CASTLE,
	ABUNDANCE,
	INSOMNIA,
	TIT_FOR_TAT,
	DREGS,
	OPPRESS,
}

enum {
	
	CLIMATE_CHANGE,
	NEGOTIATE,
	SACRIFICE,
	RUMMAGE,
	INBREED,
	FERTILITY,
	RECYCLE,
	FEEDBACK,
	FINESSE,
	GAMBLE,
	THIEF,
	IMPATIENT,
	TOURISM,
}

enum {
	ALL_IN,
	TIME_STOP,
	THIRD_EYE,
	REVOLT,
	PROTON,
	ELECTRON,
	MANIFESTO,
	COLLECT,
	LARCENY,
	SUPERNOVA,
}

enum {
	SFX_APPLAUSE,
	SFX_BONK,
	SFX_DEATH,
	SFX_LOSE,
	SFX_PASSIVE,
	SFX_PLAY,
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

const PLANET_RADIUS: float = 48.0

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
		255,
		"Can't be played or trashed",
		false,
	],
]

const COMMON_POOL: Array[Array] = [
	[
		"City",
		0,
		"+2 Citizens",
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
		"Climate Change",
		0,
		"+5 Heat
		Trash this",
		false,
	],

	[
		"Negotiate",
		0,
		"+1 Emperor per Passive in play",
		false,
	],

	[
		"Sacrifice",
		0,
		"-1 Slave
		Draw 2 cards
		When trashed, +5 Slaves",
		false,
	],

	[
		"Rummage",
		1,
		"Put your last discard in your hand",
		false,
	],

	[
		"Inbreed",
		1,
		"Draw a card
		+1 Emperor per card in hand",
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
		Gain a random card",
		false,
	],

	[
		"Thief",
		2,
		"When you play a card costing 2 or more, +1 Day",
		true,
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
		"Discard your hand
		Draw 7 cards",
		false,
	],

	[
		"Time Stop",
		1,
		"+1 Day
		Increase this gain by 1",
		false,
	],

	[
		"Third Eye",
		1,
		"Trash the top 2 cards of your draw pile",
		false,
	],
	[
		"Revolt",
		3,
		"+1 Slave for each Emperor
		Trash this",
		false,
	],

	[
		"Proton",
		3,
		"Gain a random Rare card
		Turn this into Electron",
		false,
	],

	[
		"Electron",
		3,
		"Trash your hand
		Turn this into Proton",
		false,
	],

	[
		"Manifesto",
		4,
		"When you trash a card, +1 Slave",
		true,
	],

	[
		"Collect",
		5,
		"Gain a copy of your first played card each turn",
		true,
	],

	[
		"Larceny",
		7,
		"Cards cost 1 less
		0-cost cards are trashed",
		true,
	],

	[
		"Supernova",
		7,
		"+30 Days
		Turn this into Collapse",
		false,
	],
]

const SFX_PATHS: PackedStringArray = [
	"res://sfx/sfx_applause.wav",
	"res://sfx/sfx_bonk.wav",
	"res://sfx/sfx_death.wav",
	"res://sfx/sfx_lose.wav",
	"res://sfx/sfx_passive.wav",
	"res://sfx/sfx_play.wav",
	"res://sfx/sfx_trash.wav",
]

const HOW_TO_PLAY_TEXT: PackedStringArray = [
	"On behalf of the Interdimensional God Association, we thank you for participating in the Fix-a-Planet program. As a rookie god, you've been assigned to a planet of simple-minded individuals ruled by an absolute dictatorship. Your goal is to manage the population and help each person survive and reproduce over the course of one 100-day year.
	
	(Disclaimer: The IGA is not responsible for any newfound class consciousness or seizing of the means of production that may occur either dependently or independently of your actions.)",

	"There are 3 types of civilian that work in a triangular relationship:
		
	* Citizens: 1 in 2 reproduction chance; can kill Slaves
	* Emperors: 1 in 4 reproduction chance; can kill Citizens
	* Slaves: 1 in 16 reproduction chance; can kill Emperors
	
	Slaves are the backbone of the rebellion. If all your Slaves die, you lose. If you reach day 100 while keeping them alive, however, you win.",

	"You'll be constructing a deck of cards to help you achieve your goal. Cards can be played from your hand by spending a resource called Heat. You can add to the population, trash other cards out of your deck, or even speed up time itself by adding more days.
	
	Cards come in different rarities: Basic (your starting deck), Common, Uncommon, and Rare. Some cards are Passives, which stay in play permanently.",

	"In the day phase, draw 5 cards and play any number you can afford. When you end your turn, discard your hand and gain Heat equal to the number of cards discarded.
	
	You don't want to have too much Heat, as a number of fatal encounters will occur equal to your Heat. 2 random people fight, with one killing the other.",

	"In the night phase, you may gain one of 3 random cards or choose not to. Gained cards are added to your discard pile. Each type may then reproduce to add 1 more to its population, depending on its rate.
	
	This is a roguelike, so no two runs are alike. You'll need both wits and luck to keep the revolution alive.
	
	Did you get all that? Good. You'll learn more about the game as you play it."
]

const SETTINGS_PATH: String = "user://settings.conf"
