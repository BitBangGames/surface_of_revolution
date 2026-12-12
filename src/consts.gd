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
		"name": "Revolve",
		"cost": 1,
		"description": "+1 Day",
	},

	{
		"name": "Village",
		"cost": 1,
		"description": "+1 Citizen",
	},
]

const COMMON_POOL: Array[Dictionary] = [
	{
		"name": "Castle",
		"cost": 1,
		"description": "+1 Emperor",
	},

	{
		"name": "Dregs",
		"cost": 2,
		"description": "+1 Slave",
	},
]

const UNCOMMON_POOL: Array[Dictionary] = [

]

const RARE_POOL: Array[Dictionary] = [

]
