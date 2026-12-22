extends Node
## What Mochi owns. One JSON file, written to a new file first and with the last
## good copy kept beside it, so a crash while saving never loses the game.

const VERSION := 1

var data := {}
## Tests play on their own file and never touch a real one.
var PATH := _path()


static func _path() -> String:
	var a := OS.get_cmdline_user_args()
	if not "--test" in a:
		return "user://mochi.json"
	for s in a:
		if s.begins_with("--save="):
			return "user://test_%s.json" % s.substr(7)
	return "user://test.json"


static func fresh() -> Dictionary:
	return {"v": VERSION, "yarn": 0, "buttons": 0, "gear": {}, "worn": {}, "sewing": {}, "knits": 0, "open": 1, "best": [0, 0, 0], "won": [0, 0, 0],
		"endless": 0, "runs": 0, "carry": 0, "seen": {}, "last": 0, "music": 0.7, "sfx": 0.9, "buzz": true, "calm": false, "lang": "", "auto": false}


func _ready() -> void:
	if "--fresh" in OS.get_cmdline_user_args() and PATH.begins_with("user://test"):
		for e in ["", ".old", ".new"]:
			DirAccess.remove_absolute(PATH + e)
	read()


func read() -> void:
	data = fresh()
	for p in [PATH, PATH + ".old"]:
		var d: Variant = _parse(p)
		if d is Dictionary:
			for k: String in data:
				if d.has(k) and typeof(d[k]) == typeof(data[k]) or (d.has(k) and data[k] is int and d[k] is float):
					data[k] = int(d[k]) if data[k] is int else d[k]
			for k in ["best", "won"]:
				if data[k].size() != 3:
					data[k] = [0, 0, 0]
			break
	if int(data.carry) > 0:  # the phone closed the game in the middle of a run
		if int(data.runs) == 0:
			data.carry = maxi(int(data.carry), Balance.knit_cost(0))
		data.yarn = int(data.yarn) + int(data.carry)
		data.carry = 0
		data.runs = maxi(1, int(data.runs))
		write()
	if data.lang == "":
		data.lang = "th" if OS.get_locale_language() == "th" else "en"
	T.lang = data.lang


func _parse(p: String) -> Variant:
	if not FileAccess.file_exists(p):
		return null
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(p)) != OK:
		return null
	return j.data


func write() -> void:
	data.last = maxi(int(data.last), int(Time.get_unix_time_from_system()))
	var f := FileAccess.open(PATH + ".new", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data))
	f.close()
	if _parse(PATH) != null:
		DirAccess.rename_absolute(PATH, PATH + ".old")
	DirAccess.rename_absolute(PATH + ".new", PATH)


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_FOCUS_OUT] and not data.is_empty():
		write()


# --- gear ---------------------------------------------------------------------

func level(id: String) -> int:  # "hat2" -> level, 0 = not found yet
	var g: Variant = data.gear.get(id)
	return int(g[0]) if g is Array else 0


func spare(id: String) -> int:
	var g: Variant = data.gear.get(id)
	return int(g[1]) if g is Array else 0


func worn(slot: String) -> int:  # rarity worn, -1 = nothing
	var w: int = int(data.worn.get(slot, -1))
	return w if level(slot + str(w)) > 0 else -1


## Knits one item. Returns {id, slot, rarity, is_new, leveled}
func knit(rng: RandomNumberGenerator) -> Dictionary:
	var cost := Balance.knit_cost(data.knits)
	if data.yarn < cost:
		return {}
	data.yarn -= cost
	var slots := Balance.SLOTS.keys()
	var rarity := 0
	var roll := rng.randf() * 100.0
	for i in Balance.RARITY.size():
		roll -= Balance.RARITY[i].w
		if roll < 0.0:
			rarity = i
			break
	var slot: String = slots[rng.randi() % slots.size()]
	if data.knits == 0:  # the first one is always a hat you can see
		slot = "hat"
		rarity = 1
	elif data.knits % 10 == 9:
		rarity = maxi(rarity, 2)
	data.knits += 1
	return add_gear(slot, rarity)


func add_gear(slot: String, rarity: int) -> Dictionary:
	var id := slot + str(rarity)
	var out := {"id": id, "slot": slot, "rarity": rarity, "is_new": level(id) == 0, "leveled": false}
	if out.is_new:
		data.gear[id] = [1, 0]
		if worn(slot) < 0 or Balance.gear_value(slot, rarity, 1) > Balance.gear_value(slot, worn(slot), level(slot + str(worn(slot)))):
			data.worn[slot] = rarity
	else:
		var g: Array = data.gear[id]
		g[1] = int(g[1]) + 1
		while int(g[1]) >= Balance.duplicates_needed(int(g[0])):
			g[1] = int(g[1]) - Balance.duplicates_needed(int(g[0]))
			g[0] = int(g[0]) + 1
			out.leveled = true
	write()
	return out


func sew(id: String) -> bool:
	var r: int = int(data.sewing.get(id, 0))
	var cost := Balance.sewing_cost(r)
	if r >= Balance.SEWING[id].max or data.buttons < cost:
		return false
	data.buttons -= cost
	data.sewing[id] = r + 1
	write()
	return true


func sewn(id: String) -> float:
	return int(data.sewing.get(id, 0)) * Balance.SEWING[id].v


## Everything Mochi wears and knows, as the numbers a run starts with.
func stats() -> Dictionary:
	var s := {"hp": Balance.HERO.hp, "damage": Balance.HERO.damage, "snap": Balance.HERO.snap, "crit": 0.05, "speed": Balance.HERO.speed}
	for id: String in Balance.SEWING:
		var k: String = Balance.SEWING[id].stat
		if s.has(k):
			s[k] += sewn(id)
	for slot: String in Balance.SLOTS:
		var r := worn(slot)
		if r >= 0:
			s[Balance.SLOTS[slot].stat] += Balance.gear_value(slot, r, level(slot + str(r)))
	s.crit = minf(s.crit, 0.6)
	return s


func look() -> Dictionary:
	var h := worn("hat")
	var c := worn("scarf")
	var m := worn("mitt")
	return {"hat": Balance.HATS[h] if h >= 0 else "", "scarf": Balance.CLOTH[c] if c >= 0 else "#2FA6A0", "mitt": Balance.CLOTH[m] if m >= 0 else ""}


# --- away -----------------------------------------------------------------------

func away_yarn(now: int) -> int:
	if data.runs == 0 or data.last == 0:
		return 0
	var h := clampf((now - int(data.last)) / 3600.0, 0.0, Balance.AWAY_MAX_HOURS)
	return int(h * Balance.AWAY_PER_HOUR * (1.0 + sewn("nap")) * (1.0 + 0.5 * (int(data.open) - 1)))


func yarn_scale(chapter: int) -> float:
	return (1.0 + sewn("purse")) * (1.0 + 0.5 * chapter)
