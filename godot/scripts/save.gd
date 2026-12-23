extends Node
## What Mochi owns. One JSON file, written to a new file first and with the last
## good copy kept beside it, so a crash while saving never loses the game.

const VERSION := 2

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


static func _zeros() -> Array:
	var a := []
	a.resize(Balance.CHAPTERS.size())
	a.fill(0)
	return a


static func fresh() -> Dictionary:
	return {"v": VERSION, "yarn": 0, "buttons": 0, "gear": {}, "worn": {}, "sewing": {}, "knits": 0, "open": 1, "best": _zeros(), "won": _zeros(),
		"lv": 1, "xp": 0, "quilt": {}, "friends": {}, "with": [],
		"treats": 0, "daily": {}, "trials": {}, "pend": {},
		"owned": {}, "receipts": [], "skin": "", "baskets": 0, "meals": 0, "meal_day": -9,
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
			_upgrade(int(d.get("v", 1)) if d.get("v", 1) is float else 1)
			break
	if not data.pend.is_empty():  # closed in the middle of a dungeon: pay what was won
		var p: Dictionary = data.pend
		data.pend = {}
		_pay(p.id, p.tier, p.score)
		write()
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


## Brings a save from any older version up to date. Never takes anything away.
func _upgrade(was: int) -> void:
	for k in ["best", "won"]:  # version 1 knew three chapters
		var a: Array = data[k]
		for i in a.size():
			a[i] = int(a[i]) if a[i] is float or a[i] is int else 0
		while a.size() < Balance.CHAPTERS.size():
			a.append(0)
	for k in ["sewing", "quilt", "friends", "worn"]:  # JSON gives numbers back as floats
		var m: Dictionary = data[k]
		for id: String in m.keys():
			if m[id] is float or m[id] is int:
				m[id] = int(m[id])
			else:
				m.erase(id)
	_mend_trials()
	_mend_shop()
	for id: String in data.friends.keys():
		if not Balance.PETS.has(id):
			data.friends.erase(id)
	for id: String in data.quilt.keys():
		if not Balance.SKILLS.has(id):
			data.quilt.erase(id)
	data.with = data.with.filter(func(id: Variant) -> bool: return id is String and data.friends.has(id))
	data.open = clampi(int(data.open), 1, Balance.CHAPTERS.size())
	data.v = VERSION
	if was < 2:  # pages already read count as experience
		for i in Balance.CHAPTERS.size():
			for page in int(data.best[i]):
				gain(Balance.page_xp(i, page == Balance.PAGES - 1))
	for i in Balance.CHAPTERS.size():  # bosses beaten before there were friends
		if int(data.won[i]) > 0:
			meet(Balance.CHAPTERS[i].friend)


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
	var up := 1.0 + Balance.LEVEL_GAIN * (int(data.lv) - 1)
	for k in ["hp", "damage", "snap"]:
		s[k] *= up
	s.crit = minf(s.crit, 0.6)
	s.skills = data.quilt.duplicate()
	s.friends = along()
	return s


func along() -> Array:
	var a := []
	for id: String in data.with.slice(0, room()):
		a.append({"id": id, "lv": friend(id)})
	return a


func look() -> Dictionary:
	var h := worn("hat")
	var c := worn("scarf")
	var m := worn("mitt")
	if data.skin != "":
		var s: Dictionary = Balance.SKINS[data.skin].duplicate()
		s.friends = along()
		return s
	return {"hat": Balance.HATS[h] if h >= 0 else "", "scarf": Balance.CLOTH[c] if c >= 0 else "#2FA6A0", "mitt": Balance.CLOTH[m] if m >= 0 else "", "friends": along()}


# --- growing -----------------------------------------------------------------------

## Adds experience. Returns how many levels that made.
func gain(xp: int) -> int:
	var ups := 0
	data.xp = int(data.xp) + xp
	while int(data.lv) < Balance.LEVEL_MAX and int(data.xp) >= Balance.level_cost(data.lv):
		data.xp = int(data.xp) - Balance.level_cost(data.lv)
		data.lv = int(data.lv) + 1
		ups += 1
	if int(data.lv) >= Balance.LEVEL_MAX:
		data.xp = 0
	return ups


func skill(id: String) -> int:
	return int(data.quilt.get(id, 0))


## One stitch per level, until the whole quilt is sewn.
func stitches() -> int:
	var all := 0
	var used := 0
	for id: String in Balance.SKILLS:
		all += Balance.SKILLS[id].max
		used += skill(id)
	return mini(int(data.lv) - 1, all) - used


## A patch needs the one above it.
func can_learn(id: String) -> bool:
	var above := ""
	for k: String in Balance.SKILLS:
		if k == id:
			break
		if Balance.SKILLS[k].strip == Balance.SKILLS[id].strip:
			above = k
	return skill(id) < Balance.SKILLS[id].max and (above == "" or skill(above) > 0)


func learn(id: String) -> bool:
	if stitches() < 1 or not can_learn(id):
		return false
	data.quilt[id] = skill(id) + 1
	write()
	return true


func unpick() -> void:
	data.quilt = {}
	write()


# --- friends -----------------------------------------------------------------------

func friend(id: String) -> int:  # level, 0 = still lost in the book
	return int(data.friends.get(id, 0))


func room() -> int:
	return 2 if data.friends.size() >= Balance.SECOND_PET else 1


## A friend comes home. Returns true the first time.
func meet(id: String) -> bool:
	if friend(id) > 0:
		return false
	data.friends[id] = 1
	if data.with.size() < room():
		data.with.append(id)
	return true


## Takes a friend along or lets it rest. With no room, the first one makes way.
func walk_with(id: String) -> void:
	if friend(id) == 0:
		return
	if id in data.with:
		data.with.erase(id)
	else:
		while data.with.size() >= room():
			data.with.pop_front()
		data.with.append(id)
	write()


func feed(id: String) -> bool:
	var lv := friend(id)
	if lv == 0 or lv >= Balance.PET_MAX or int(data.treats) < Balance.feed_cost(lv):
		return false
	data.treats = int(data.treats) - Balance.feed_cost(lv)
	data.friends[id] = lv + 1
	write()
	return true


func endless_open() -> bool:
	return int(data.won[Balance.ENDLESS_AFTER - 1]) > 0 or int(data.open) > Balance.ENDLESS_AFTER


func is_open(c: int) -> bool:
	return endless_open() if c == Balance.ENDLESS else c < int(data.open)


## Adds up what a run brought home.
func finish(plan: RunPlan, won: bool) -> Dictionary:
	if int(data.runs) == 0:  # the first run always pays for the first hat
		plan.yarn = maxi(plan.yarn, Balance.knit_cost(0))
	var out := {"won": won, "yarn": plan.yarn, "buttons": 0, "opened": "", "endless": false, "record": false, "friend": "", "treats": 0, "xp": plan.xp, "lv": int(data.lv), "had": int(data.xp), "ups": 0}
	data.runs = int(data.runs) + 1
	data.yarn = int(data.yarn) + plan.yarn
	data.carry = 0
	var reached := plan.page + 1
	var c := plan.chapter
	if plan.endless:
		out.record = reached > int(data.endless) and int(data.endless) > 0
		out.buttons = (plan.page / Balance.PAGES) * (1 + (plan.worlds - 1) / 2)
		data.endless = maxi(int(data.endless), reached)
	else:
		out.record = reached > int(data.best[c]) and int(data.best[c]) > 0 and not won
		data.best[c] = maxi(int(data.best[c]), reached)
		if won:
			var first: bool = int(data.won[c]) == 0
			out.buttons = 2 + c + (3 if first else 0)
			out.treats = Balance.boss_treats(c)
			data.won[c] = int(data.won[c]) + 1
			if meet(Balance.CHAPTERS[c].friend):
				out.friend = Balance.CHAPTERS[c].friend
			if int(data.open) == c + 1 and c + 1 < Balance.CHAPTERS.size():
				data.open = c + 2
				out.opened = Balance.CHAPTERS[c + 1].id
			out.endless = first and c == Balance.ENDLESS_AFTER - 1
	data.buttons = int(data.buttons) + out.buttons
	data.treats = int(data.treats) + out.treats
	out.ups = gain(plan.xp)
	write()
	return out


# --- the daily dungeons ---------------------------------------------------------------

static func today() -> int:  # days since 1970 on the player's own clock
	var now: float = Time.get_unix_time_from_system() + Time.get_time_zone_from_system().bias * 60.0
	return int(now / 86400.0)


static func until_tomorrow() -> int:  # seconds
	var now: float = Time.get_unix_time_from_system() + Time.get_time_zone_from_system().bias * 60.0
	return 86400 - int(now) % 86400


func trials_open() -> bool:
	return int(data.won[Balance.TRIAL_AFTER - 1]) > 0


## A new day gives new runs. One day back is only a trip to another time zone;
## further back means the clock was wrong before, and nobody gets locked out.
func trial_left(id: String, day: int) -> int:
	return maxi(0, Balance.TRIAL_RUNS + used("clip_" + id, day) - used(id, day))


static func _new_day(was: int, day: int) -> bool:
	return day > was or day < was - 1


## How often something limited was used today.
func used(id: String, day: int) -> int:
	return 0 if _new_day(int(data.daily.get("day", -9)), day) else int(data.daily.get(id, 0))


func _use(id: String, day: int) -> void:
	if _new_day(int(data.daily.get("day", -9)), day):
		data.daily = {"day": day}
	data.daily[id] = int(data.daily.get(id, 0)) + 1


func trial_best(id: String, tier: int) -> int:  # stars
	var a: Array = data.trials.get(id, [])
	return int(a[tier - 1]) if tier <= a.size() else 0


## Two stars open the next level.
func trial_top(id: String) -> int:
	var n := 1
	while n < Balance.TRIAL_TIERS and trial_best(id, n) >= 2:
		n += 1
	return n


## A run is spent at the door. If the game is closed inside, `pend` pays out later.
func trial_enter(id: String, tier: int, day: int) -> bool:
	if not trials_open() or trial_left(id, day) < 1 or tier > trial_top(id):
		return false
	_use(id, day)
	data.pend = {"id": id, "tier": tier, "score": 0}
	write()
	return true


func trial_finish(id: String, tier: int, score: int) -> Dictionary:
	data.pend = {}
	var out := _pay(id, tier, score)
	write()
	return out


## Three stars once: the same pay again without going in.
func trial_sweep(id: String, tier: int, day: int) -> Dictionary:
	if trial_left(id, day) < 1 or trial_best(id, tier) < 3:
		return {}
	_use(id, day)
	var out := _pay(id, tier, Balance.TRIALS[id].goals[2])
	write()
	return out


func _pay(id: String, tier: int, score: int) -> Dictionary:
	var gives: String = Balance.TRIALS[id].gives
	var out := {"id": id, "tier": tier, "score": score, "stars": Balance.trial_stars(id, score), "gives": gives, "pay": Balance.trial_pay(id, tier, score),
		"opened": false, "best": trial_best(id, tier), "lv": int(data.lv), "had": int(data.xp), "ups": 0}
	var top := trial_top(id)
	var a: Array = data.trials.get(id, [])
	while a.size() < tier:
		a.append(0)
	a[tier - 1] = maxi(int(a[tier - 1]), out.stars)
	data.trials[id] = a
	out.opened = trial_top(id) > top
	if gives == "xp":
		out.ups = gain(out.pay)
	else:
		data[gives] = int(data[gives]) + out.pay
	return out


func _mend_trials() -> void:
	for id: String in data.trials.keys():
		if not Balance.TRIALS.has(id) or not data.trials[id] is Array:
			data.trials.erase(id)
			continue
		data.trials[id] = data.trials[id].slice(0, Balance.TRIAL_TIERS).map(func(v: Variant) -> int: return clampi(int(v), 0, 3) if v is float or v is int else 0)
	for k: String in data.daily.keys():
		if data.daily[k] is float or data.daily[k] is int:
			data.daily[k] = int(data.daily[k])
		else:
			data.daily.erase(k)
	var p: Dictionary = data.pend
	if not (Balance.TRIALS.has(p.get("id", 0)) and p.get("tier") is float and p.get("score") is float):
		data.pend = {}
	else:
		data.pend = {"id": p.id, "tier": clampi(int(p.tier), 1, Balance.TRIAL_TIERS), "score": maxi(0, int(p.score))}


# --- the shop -------------------------------------------------------------------------

func shop_open() -> bool:
	return int(data.won[Balance.SHOP_AFTER - 1]) > 0


func owns(id: String) -> bool:
	return int(data.owned.get(id, 0)) > 0


## One basket for every chapter sewn up, so nobody buys their way past the book.
func baskets_left() -> int:
	return maxi(0, data.won.filter(func(n: int) -> bool: return n > 0).size() - int(data.baskets))


## May the player buy this now? What is already paid for is always handed over.
func can_buy(id: String) -> bool:
	var g: Dictionary = Balance.GOODS[id]
	if g.has("keep") or g.has("once"):
		return not owns(id)
	if g.has("meals"):
		return int(data.meals) == 0
	return baskets_left() > 0


## Hands over a paid order, exactly once for every receipt. Saved before the store hears
## about it: if the phone dies in between, the order comes back and is known.
func deliver(receipt: String, id: String) -> bool:
	if receipt in data.receipts or not Balance.GOODS.has(id):
		return false
	var g: Dictionary = Balance.GOODS[id]
	data.receipts.append(receipt)
	if g.has("keep") or g.has("once"):
		data.owned[id] = 1
	if g.has("basket"):
		data.baskets = int(data.baskets) + 1
	if g.has("meals"):
		data.meals = int(data.meals) + g.meals
	else:
		data.buttons = int(data.buttons) + int(g.get("buttons", 0))
		data.treats = int(data.treats) + int(g.get("treats", 0))
	write()
	return true


## The lunch box counts meals, not days: a day without playing costs nothing.
func meal_ready(day: int) -> bool:
	return int(data.meals) > 0 and _new_day(int(data.meal_day), day)


func eat(day: int) -> bool:
	if not meal_ready(day):
		return false
	data.meals = int(data.meals) - 1
	data.meal_day = day
	data.buttons = int(data.buttons) + Balance.GOODS.lunch.buttons
	data.treats = int(data.treats) + Balance.GOODS.lunch.treats
	write()
	return true


func put_on(id: String) -> void:  # "" = back to Mochi's own clothes
	if id == "" or owns(id) and Balance.SKINS.has(id):
		data.skin = id
		write()


func clips_left(spot: String, day: int) -> int:
	return maxi(0, Balance.CLIPS[spot] - used("clip_" + spot, day))


## A clip was watched to the end (or the player owns the ad-free tale).
func clip_used(spot: String, day: int) -> bool:
	if clips_left(spot, day) < 1:
		return false
	_use("clip_" + spot, day)
	write()
	return true


func _mend_shop() -> void:
	for id: String in data.owned.keys():
		if Balance.GOODS.has(id) and (data.owned[id] is float or data.owned[id] is int):
			data.owned[id] = int(data.owned[id])
		else:
			data.owned.erase(id)
	data.receipts = data.receipts.filter(func(r: Variant) -> bool: return r is String)
	data.baskets = maxi(0, int(data.baskets))
	data.meals = maxi(0, int(data.meals))
	if data.skin != "" and not (Balance.SKINS.has(data.skin) and owns(data.skin)):
		data.skin = ""


# --- away -----------------------------------------------------------------------

func away_yarn(now: int) -> int:
	if data.runs == 0 or data.last == 0:
		return 0
	var h := clampf((now - int(data.last)) / 3600.0, 0.0, Balance.AWAY_MAX_HOURS)
	return int(h * Balance.AWAY_PER_HOUR * (1.0 + sewn("nap")) * (1.0 + 0.5 * (int(data.open) - 1)))


func yarn_scale(chapter: int) -> float:
	return (1.0 + sewn("purse")) * (1.0 + 0.5 * chapter)
