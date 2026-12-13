extends Node

enum {
	TITLE_STATE,
	GAME_STATE,
	WIN_STATE,
	LOSE_STATE,
	RULEBOOK_STATE,
}

enum {
	EMPEROR,
	CITIZEN,
	SLAVE,
}

enum {
	BASIC,
	COMMON,
	UNCOMMON,
	RARE,
}

const DAY_GOAL: int = 0b1100100
const INIT_HAND_SIZE: int = 0b101
const INIT_POPULATION: PackedByteArray = [
	EMPEROR,
	EMPEROR,
	CITIZEN,
	CITIZEN,
	CITIZEN,
	CITIZEN,
	CITIZEN,
	CITIZEN,
	CITIZEN,
	CITIZEN,
	SLAVE,
	SLAVE,
]

const BASIC_POOL: Array[Dictionary] = [
	{
		"name": "Village",
		"cost": 1,
		"description": "+1 Citizen",
	},

	{
		"name": "Revolve",
		"cost": 1,
		"description": "+1 Day",
	},
]

const COMMON_POOL: Array[Dictionary] = [
	{
		"name": "Pocket Change",
		"cost": -1,
		"description": "Whenever you draw a Passive, draw 1"
	},

	{
		"name": "Negotiations",
		"cost": 0,
		"description": "+1 Day for each Emperor"
	},

	{
		"name": "City",
		"cost": 0,
		"description": "+2 Citizens"
	},

	{
		"name": "Castle",
		"cost": 1,
		"description": "+1 Emperor",
	},

	{
		"name": "Abundance",
		"cost": 1,
		"description": "Draw 3",
	},

	{
		"name": "Restless Nights",
		"cost": 1,
		"description": 
			"+2 Days;
			draw 1",
	},

	{
		"name": "Dregs",
		"cost": 2,
		"description": "+1 Slave",
	},
]

const UNCOMMON_POOL: Array[Dictionary] = [
	{
		"name": "Fertility",
		"cost": -1,
		"description": "All reproduction rates are doubled"
	},

	{
		"name": "Climate Change",
		"cost": 0,
		"description": "Double your Heat",
	},

	{
		"name": "Inbreeding",
		"cost": 0,
		"description": 
			"+1 Emperor;
			increase this gain by 1"
	},
]

const RARE_POOL: Array[Dictionary] = [
	{
		"name": "Manifesto",
		"cost": -1,
		"description": "Whenever you trash a card, +1 Slave",
	},

	{
		"name": "Population Bomb",
		"cost": 3,
		"description":
			"+4 Emperors;
			+4 Citizens;
			+4 Slaves"
	},

	{
		"name": "Supernova",
		"cost": 5,
		"description":
			"Trash your hand;
			take an extra turn",
	},
]
