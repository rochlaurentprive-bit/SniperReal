extends RefCounted
## First distinction rewards an intact return. The other is operation-specific.
## Store the two flags separately from mission completion for legacy saves.
const TASKS = [
	["shots", 1],
	["quiet", 0],
	["hits", 0],
	["time", 100],
	["shots", 2],
	["time", 80],
	["hits", 0],
	["shots", 1],
	["time", 90],
	["hits", 0],
	["shots", 2],
	["time", 95],
	["hits", 0],
	["shots", 3],
	["time", 130],
	["shots", 1],
	["hits", 0],
	["time", 105],
	["shots", 2],
	["hits", 0],
	["time", 90],
	["shots", 2],
	["hits", 0],
	["time", 155],
	["shots", 5]
]
var letters = []
var escorted = []
var surveys = []
var awards = {}
var best = {}
var last = 0
var new_best = false
var wounded = false
var misses = 0


func begin():
	last = 0
	new_best = false
	wounded = false
	misses = 0


static func has_agent(index):
	return index >= 0 and index < 25 and index % 5 == 1


func support(zone):
	return (zone * 5 + 1) in escorted


func read(config):
	letters.clear()
	var posts = config.get_value("campagne", "colombiers", [])
	if posts is Array:
		for i in posts:
			if typeof(i) == TYPE_INT and i >= 0 and i < 25 and i not in letters:
				letters.append(i)
	escorted.clear()
	var agents = config.get_value("campagne", "liaisons", [])
	if agents is Array:
		for i in range(1, 25, 5):
			if i in agents:
				escorted.append(i)
	surveys.clear()
	var saved = config.get_value("campagne", "releves", [])
	if saved is Array:
		for index in 25:
			if index in saved:
				surveys.append(index)
	awards = config.get_value("campagne", "distinctions", {}).duplicate()
	best = config.get_value("campagne", "temps", {}).duplicate()


func write(config):
	config.set_value("campagne", "colombiers", letters.duplicate())
	config.set_value("campagne", "liaisons", escorted.duplicate())
	config.set_value("campagne", "releves", surveys.duplicate())
	config.set_value("campagne", "distinctions", awards.duplicate())
	config.set_value("campagne", "temps", best.duplicate())


static func next_open(index, cleared):
	for delta in range(1, 26):
		var n = (index + delta) % 25
		if n not in cleared:
			return n
	return index


static func duration(seconds):
	return "%02d:%02d" % [int(seconds) / 60, int(seconds) % 60]


func description(index):
	var t = TASKS[index]
	match t[0]:
		"shots":
			return "Un seul tir maximum" if t[1] == 1 else "%d tirs maximum" % t[1]
		"quiet":
			return "Aucune détection"
		"time":
			return "Finir en " + duration(t[1]) + " ou moins"
	return "Aucun tir manqué"


func flags(index, seconds, shots, contacts):
	var task = TASKS[index]
	var passed = false
	match task[0]:
		"shots":
			passed = shots <= task[1]
		"quiet":
			passed = contacts == 0
		"time":
			passed = seconds <= task[1]
		"hits":
			passed = misses == 0
	return (0 if wounded else 1) | (2 if passed else 0)


func complete(index, seconds, shots, contacts, surveyed = false):
	if surveyed and index not in surveys:
		surveys.append(index)
	last = flags(index, seconds, shots, contacts)
	awards[index] = awards.get(index, 0) | last
	new_best = not best.has(index) or seconds < best[index]
	if new_best:
		best[index] = seconds


func count():
	var n = 0
	for bits in awards.values():
		n += (bits & 1) + ((bits >> 1) & 1)
	return n
