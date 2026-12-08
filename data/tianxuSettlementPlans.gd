class_name TianxuSettlementPlans
extends RefCounted

# Capitals list nine districts in reading order, with two street coordinates per axis.
# S sect, A academy, W services, M market, Q civic, T training, R/H homes, X landmark.
const CAPITALS: Dictionary = {
	"blade": ["XSTMQWRHA", Vector2i(19, 43), Vector2i(22, 45)],
	"spear": ["ASRXQTWHM", Vector2i(22, 44), Vector2i(19, 42)],
	"sword": ["XASRQMWHT", Vector2i(21, 41), Vector2i(20, 43)],
	"fist": ["RATSXQHMW", Vector2i(24, 43), Vector2i(21, 42)],
	"palm": ["WSARQXTMH", Vector2i(20, 43), Vector2i(19, 43)],
	"finger": ["ASHXWQRTM", Vector2i(19, 42), Vector2i(23, 44)],
	"fire": ["SXAWMTQHR", Vector2i(23, 43), Vector2i(20, 40)],
	"water": ["ASWHXQRMT", Vector2i(23, 44), Vector2i(22, 44)],
	"thunder": ["TSXAMWRHQ", Vector2i(20, 40), Vector2i(21, 45)],
	"wind": ["HRXWQMTAS", Vector2i(22, 41), Vector2i(20, 41)],
	"earth": ["AXSTHRQWM", Vector2i(18, 39), Vector2i(19, 40)],
	"wood": ["HXAQSWMTR", Vector2i(21, 44), Vector2i(23, 46)],
}

# The two cross streets step between blocks at different points in each capital.
const CROSS_STREET_OFFSETS: Dictionary = {
	"blade": [Vector2i(-4, -3), Vector2i(0, -1), Vector2i(3, -3)],
	"spear": [Vector2i(1, -1), Vector2i(4, 1), Vector2i(-2, -4)],
	"sword": [Vector2i(-3, -4), Vector2i(2, 2), Vector2i(4, -1)],
	"fist": [Vector2i(3, 3), Vector2i(-3, -3), Vector2i(1, -1)],
	"palm": [Vector2i(3, -2), Vector2i(0, -5), Vector2i(-2, 1)],
	"finger": [Vector2i(-5, -3), Vector2i(-2, 1), Vector2i(3, -2)],
	"fire": [Vector2i(4, 5), Vector2i(-3, 0), Vector2i(1, 3)],
	"water": [Vector2i(-5, -4), Vector2i(0, 1), Vector2i(2, -5)],
	"thunder": [Vector2i(-4, -2), Vector2i(3, 0), Vector2i(-2, -6)],
	"wind": [Vector2i(2, 2), Vector2i(-3, -2), Vector2i(4, 5)],
	"earth": [Vector2i(-2, 2), Vector2i(5, 5), Vector2i(0, -3)],
	"wood": [Vector2i(2, -1), Vector2i(-6, -5), Vector2i(-2, -4)],
}

# Village quadrants use a sect and task hall, a market, houses and a village green.
# Each entry gives its four districts, the street junction and its staffed gate.
const VILLAGES: Dictionary = {
	"blade": [["SQMH", 13, 16, "west"], ["MSHQ", 17, 14, "north"], ["HQSM", 15, 17, "south"]],
	"spear": [["HMSQ", 16, 13, "north"], ["SQHM", 14, 17, "east"], ["MQHS", 17, 16, "west"]],
	"sword": [["QSMH", 15, 13, "south"], ["SMHQ", 16, 17, "west"], ["HMQS", 13, 15, "east"]],
	"fist": [["MSQH", 17, 15, "south"], ["HMQS", 15, 16, "north"], ["SQMH", 14, 13, "east"]],
	"palm": [["QHSM", 16, 14, "east"], ["SHMQ", 13, 17, "south"], ["MQSH", 15, 13, "west"]],
	"finger": [["SQHM", 17, 13, "west"], ["QMSH", 14, 15, "north"], ["HSMQ", 16, 16, "south"]],
	"fire": [["SMQH", 15, 15, "north"], ["MQHS", 13, 16, "east"], ["QHMS", 17, 17, "south"]],
	"water": [["QMSH", 13, 13, "west"], ["HSQM", 17, 14, "south"], ["SMHQ", 15, 17, "north"]],
	"thunder": [["SHQM", 16, 17, "west"], ["HSMQ", 14, 13, "east"], ["MQSH", 17, 15, "north"]],
	"wind": [["MQSH", 13, 14, "east"], ["QHSM", 17, 16, "north"], ["HSQM", 15, 13, "west"]],
	"earth": [["HMSQ", 14, 16, "south"], ["MSHQ", 16, 13, "west"], ["QSHM", 13, 17, "north"]],
	"wood": [["HQMS", 17, 17, "east"], ["QSMH", 14, 14, "west"], ["SMQH", 16, 15, "south"]],
}


static func for_place(school: String, village: int) -> Array:
	if village == 0:
		return CAPITALS[school]
	var plan: Array = VILLAGES[school][village - 1]
	return [plan[0], Vector2i(plan[1], 0), Vector2i(plan[2], 0), plan[3]]


static func cross_streets(school: String, village: int, streets: Vector2i, column: int) -> Vector2i:
	if village == 0:
		return streets + (CROSS_STREET_OFFSETS[school][column] as Vector2i)
	if column == 0:
		return streets
	var shift: int = 3 if streets.x <= 15 else -3
	return Vector2i(clampi(streets.x + shift, 13, 17), 0)
