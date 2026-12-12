extends Node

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
const INIT_HEAT: int = 0b11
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
		"description": "+1 Day",
	},

	{
		"description": "+1 Emperor",
	},

	{
		"description": "+1 Citizen",
	},

	{
		"description": "+1 Slave",
	},
]

const COMMON_POOL: Array[Dictionary] = [

]

const UNCOMMON_POOL: Array[Dictionary] = [

]

const RARE_POOL: Array[Dictionary] = [

]
