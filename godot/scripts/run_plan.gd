class_name RunPlan
extends RefCounted
## One dive into the book: which page we are on, what waits there, and what
## Mochi has picked up on the way.

var chapter := 0
var page := 0  # 0-based
var endless := false
var perks := {}
var hp := 100.0
var stats := {}
var yarn := 0
var buttons := 0
var kills := 0
var tutorial := false
var worlds := 3  # chapters the Endless Tale walks through
var revived := false
var stood_up := false  # a clip put Mochi back on its feet, once a run
var xp := 0
var trial := ""  # a daily dungeon instead of a chapter
var tier := 1
var rng := RandomNumberGenerator.new()


func start(chapter_: int, stats_: Dictionary, endless_ := false, seed_ := 0) -> void:
	chapter = chapter_
	endless = endless_
	stats = stats_
	hp = stats.hp
	rng.seed = seed_ if seed_ != 0 else randi()


## One round in a daily dungeon, with the patches it lends today.
func start_trial(id: String, tier_: int, stats_: Dictionary, day: int, seed_ := 0) -> void:
	trial = id
	tier = tier_
	start(tier - 1, stats_, false, seed_)
	perks = Balance.trial_perks(id, day)
	hp = hp_max()


## Name of the set the page is built on.
func set_name() -> String:
	return trial if trial != "" else Balance.CHAPTERS[world()].id


func world() -> int:
	return loops() % worlds if endless else chapter


func loops() -> int:
	return page / Balance.PAGES


func in_book() -> int:
	return page % Balance.PAGES


func is_boss() -> bool:
	return trial == "" and in_book() == Balance.PAGES - 1


func is_treasure() -> bool:
	return trial == "" and in_book() == 3


func last_page() -> bool:
	return trial != "" or not endless and page == Balance.PAGES - 1


## How strong a chapter is. The Endless Tale starts a little behind the newest
## chapter and climbs one chapter per loop, then keeps climbing past the last.
func _strength(key: String, step: float) -> float:
	if not endless:
		return Balance.CHAPTERS[chapter][key]
	var at := worlds - 3 + loops()
	var last := Balance.CHAPTERS.size() - 1
	return float(Balance.CHAPTERS[mini(at, last)][key]) * pow(1.3, maxi(0, at - last)) * pow(step, loops())


func level() -> float:
	return _strength("hp", 1.2) * (1.0 + 0.13 * in_book())


func hurt_scale() -> float:
	return _strength("dmg", 1.08) * (1.0 + 0.04 * in_book())


func waves() -> Array:
	if tutorial and page == 0:
		return [["pompom"], ["pompom", "pompom"], ["pompom", "pompom", "pompom"]]
	var c: Dictionary = Balance.CHAPTERS[world()]
	if is_boss():
		return [[c.boss]]
	var kinds: Array = c.foes.slice(0, mini(c.foes.size(), 1 + in_book() / 1 + (1 if chapter > 0 or endless else 0)))
	if in_book() == 0 and chapter > 0 and not endless:
		kinds = [c.foes[0]]  # meet them one at a time
	var out := []
	var count := 3 if in_book() < 3 else 4
	for w in count:
		var left := 3.0 + in_book() * 0.8 + w * 1.0 + (minf(chapter, 3) * 0.6 if not endless else minf(loops(), 5) * 0.7)
		var one := []
		while left >= 1.0 and one.size() < 11:
			var k: String = kinds[rng.randi() % kinds.size()]
			if Balance.FOES[k].cost > left:
				k = kinds[0]
				if Balance.FOES[k].cost > left:
					break
			one.append(k)
			left -= Balance.FOES[k].cost
		out.append(one)
	return out


func make_fight() -> Fight:
	var f := Fight.new()
	if trial != "":  # no pile of patches here, so levels climb slower than chapters do
		var d: Dictionary = Balance.TRIALS[trial]
		var k := pow(Balance.TRIAL_STEP, tier - 1)
		f.setup(stats, perks, hp, [], d.hp * k, d.dmg * k, rng.randi())
		Trials.begin(f, trial, tier)
		return f
	f.setup(stats, perks, hp, waves(), level(), hurt_scale(), rng.randi())
	f.revived = revived
	return f


## Carries what a finished page leaves behind to the next one.
func after(f: Fight) -> void:
	hp = f.hp
	revived = f.revived
	if hp > 0.0 and trial == "":
		xp += Balance.page_xp(world(), is_boss())


func perk_choices(n := 3) -> Array[String]:
	var pool: Array[String] = []
	for id: String in Balance.PERKS:
		if perks.get(id, 0) < Balance.PERKS[id].max:
			pool.append(id)
	var out: Array[String] = []
	while out.size() < n and not pool.is_empty():
		var i := rng.randi() % pool.size()
		out.append(pool[i])
		pool.remove_at(i)
	return out


func take(id: String) -> void:
	perks[id] = perks.get(id, 0) + 1
	if id == "fluffy":
		hp += Balance.PERKS.fluffy.v
	hp = minf(hp, hp_max())


func hp_max() -> float:
	return stats.hp + perks.get("fluffy", 0) * Balance.PERKS.fluffy.v


func mend(part: float) -> void:
	hp = minf(hp_max(), hp + hp_max() * part)
