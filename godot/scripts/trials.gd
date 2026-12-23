class_name Trials
## The daily dungeons. Each has one rule of its own on top of the ordinary fight.
## Called by Fight only when a rule is set, so ordinary pages never notice.


static func begin(g: Fight, id: String, tier: int) -> void:
	var d: Dictionary = Balance.TRIALS[id]
	g.rule = d.rule
	g.tier = tier
	g.limit = d.time
	g.clock = d.time
	match g.rule:
		"break":
			g.beats = {"chest": 0.5}
		"rush":
			g.beats = {"more": 0.4, "gold": 7.0}
		"stars":
			g.beats = {"star": 0.3, "big": 6.0, "rock": 2.0, "wall": 9.0}
			g.hero_pos = Vector2.ZERO
		"guard":
			g.basket = Balance.PICNIC
			g.beats = {"wave": 0.6}
			g.hero_pos = Vector2(0, 1.6)


## True when this beat is due, and winds it up again.
static func _due(g: Fight, k: String, dt: float, every: float) -> bool:
	g.beats[k] -= dt
	if g.beats[k] > 0.0:
		return false
	g.beats[k] += every
	return true


static func step(g: Fight, dt: float) -> void:
	g.clock -= dt
	match g.rule:
		"rush": _rush(g, dt)
		"break": _break(g, dt)
		"stars": _stars(g, dt)
		"guard": _guard(g, dt)
	for p in g.picks:
		_pick(g, p, dt)
	g.picks = g.picks.filter(func(p: Fight.Pick) -> bool: return not p.dead)
	if g.clock <= 0.0 and not g.over:
		g.clock = 0.0
		finish(g)


static func finish(g: Fight) -> void:
	for f in g.foes:
		g.leave(f)
	for s in g.shots:
		g._drop(s)
	for z in g.zones:
		g._lift(z)
	for p in g.picks:
		p.dead = true
		g.pick_gone.emit(p, false)
	g.picks.clear()
	g.over = true
	g.ended.emit(true)


## What the run is worth. A guard who falls only saves what the time stood for.
static func result(g: Fight) -> int:
	if g.rule == "guard":
		return g.basket if g.hp > 0.0 and g.clock <= 0.0 or _calm(g) else int(g.basket * (1.0 - g.clock / g.limit))
	return g.score


static func _add(g: Fight, at: Vector2, n: int) -> void:
	g.score += n
	g.scored.emit(at, n)


static func beaten(g: Fight, f: Fight.Foe) -> void:
	match g.rule:
		"rush":
			_add(g, f.pos, 6 if f.kind == "goldpom" else 1)
		"guard":
			if f.state == "carry":  # drops what it stole
				g.basket += 1
				g.basket_changed.emit(g.basket)


# --- cave: they keep coming ----------------------------------------------------------

const WOOL := ["pompom", "pompom", "sock", "moth", "spool", "beetle"]

static func _rush(g: Fight, dt: float) -> void:
	var gone := 1.0 - g.clock / g.limit
	var here := g.foes.filter(func(f: Fight.Foe) -> bool: return f.kind != "goldpom").size()
	if _due(g, "more", dt, 0.42) and here < 6 + int(gone * 5.0):
		var kinds := mini(WOOL.size(), 3 + int(gone * 3.0) + g.tier / 3)
		for i in 2:
			var k: String = WOOL[g.rng.randi() % kinds]
			g.spawn(k, g._free_spot(Balance.FOES[k].r))
	if _due(g, "gold", dt, 10.0):
		g.spawn("goldpom", g._free_spot(0.4))


## Runs from Mochi and along the edge, and is gone after a while.
static func flee(g: Fight, f: Fight.Foe, to: Vector2, d: Dictionary) -> Vector2:
	if f.t > d.stay:
		g.leave(f)
	var lim: Vector2 = Balance.ARENA - Vector2(0.9, 0.9)
	var wall := Vector2(-signf(f.pos.x) * maxf(0.0, absf(f.pos.x) - lim.x), -signf(f.pos.y) * maxf(0.0, absf(f.pos.y) - lim.y))
	var away := -to.normalized() * clampf(4.2 - to.length(), 0.25, 1.0)
	var side := to.normalized().orthogonal() * (1.0 if sin(f.seed_) > 0.0 else -1.0)
	return (away + side * 0.7 + wall * 2.4).limit_length(1.0) * f.speed * (0.75 + 0.35 * sin(g.time * 2.0 + f.seed_))


# --- vault: the hungry chest -----------------------------------------------------------

static func _break(g: Fight, dt: float) -> void:
	if g.beats.chest > 0.0:
		g.beats.chest -= dt
		if g.beats.chest <= 0.0:
			g.spawn("mimic", Vector2(0, -2.0))
		return
	var chest: Fight.Foe = null
	for f in g.foes:
		if f.kind == "mimic":
			chest = f
	if chest == null:
		g.score = 100
		finish(g)
	else:
		g.score = mini(99, int(100.0 * (1.0 - chest.hp / chest.hp_max)))


## Shut it hops about and hardly feels the yarn, only a snap. Then it opens wide
## to spit buttons, and that is the moment for everything.
static func mimic(g: Fight, f: Fight.Foe, to: Vector2, d: Dictionary) -> Vector2:
	g._boss_phase(f, ["beetle", "beetle"])
	f.armor = 1.0 if f.state == "open" else 0.25
	match f.state:
		"walk":
			if f.t > 0.5:
				f.to("tell")
			return to.normalized() * f.speed
		"tell":
			f.aim = to.normalized()
			if f.t > d.tell - f.phase * 0.08:
				f.n += 1
				f.spot = g.inside(g.hero_pos, f.r)
				g.zone(f.spot, d.zone, d.air, 0.1, f.dmg, "stomp", f)
				f.to("leap")
		"leap":
			var left: float = d.air - f.t
			if left <= 0.0:
				f.to("rest")
				return Vector2.ZERO
			return (f.spot - f.pos) / maxf(0.03, left)
		"rest":
			if f.t > 0.35:
				f.links = 0
				f.to("open" if f.n % 2 == 0 else "walk")
		"open":
			f.aim = to.normalized()
			if f.t > 0.7 + f.links * 0.75 and f.links < 4:
				f.links += 1
				var n := 3 + f.phase * 2
				for i in n:
					g.fire(f.pos + f.aim * 0.7, f.aim.rotated((i - (n - 1) / 2.0) * 0.32) * 4.4, f.dmg * 0.55, "button", 0.2)
			if f.t > 3.9:
				f.to("walk")
	return Vector2.ZERO


# --- meteor: catch the good ones, dodge the rest ------------------------------------------

static func _stars(g: Fight, dt: float) -> void:
	var gone := 1.0 - g.clock / g.limit
	if g.clock > 3.0:
		if _due(g, "star", dt, 0.8):
			_put(g, 1, 6.0)
		if _due(g, "big", dt, 6.5):
			_put(g, 4, 5.0)
	if g.clock < 1.2:
		return
	var hurt := 11.0 * g.hurt_scale
	if _due(g, "rock", dt, maxf(0.7, 1.35 - gone * 0.5 - g.tier * 0.03)):
		var lead := g.hero_pos + g.hero_vel * 0.45
		g.zone(lead, 0.95, 1.0, 0.1, hurt, "star")
		for i in 2 + int(gone * 3.0) + g.tier / 3:
			g.zone(Vector2(g.rng.randf_range(-3.6, 3.6), g.rng.randf_range(-5.2, 5.2)), g.rng.randf_range(0.7, 1.15), g.rng.randf_range(1.0, 1.5), 0.1, hurt, "star")
	if _due(g, "wall", dt, maxf(5.0, 8.5 - g.tier * 0.25)):  # a row of sparks with a gap to slip through
		var down := 1.0 if g.rng.randf() < 0.5 else -1.0
		var gap := g.rng.randi_range(1, 7)
		for i in 9:
			if absi(i - gap) > 1:
				g.fire(Vector2(-3.8 + i * 0.95, -5.8 * down), Vector2(0, 2.7 * down), hurt * 0.8, "orb", 0.2)


static func _put(g: Fight, worth: int, life: float) -> void:
	var p := Fight.Pick.new()
	p.worth = worth
	p.life = life
	var best := Vector2.ZERO
	for i in 5:  # not on top of Mochi
		best = Vector2(g.rng.randf_range(-3.4, 3.4), g.rng.randf_range(-5.0, 5.0))
		if best.distance_to(g.hero_pos) > 1.6:
			break
	p.pos = best
	p.t = -0.5  # still falling
	g.picks.append(p)
	g.pick_added.emit(p)


static func _pick(g: Fight, p: Fight.Pick, dt: float) -> void:
	p.t += dt
	if p.t > 0.0 and p.pos.distance_to(g.hero_pos) < 0.78:
		p.dead = true
		g.pick_gone.emit(p, true)
		_add(g, p.pos, p.worth)
	elif p.t > p.life:
		p.dead = true
		g.pick_gone.emit(p, false)


## For the autopilot: how badly it wants to be somewhere else.
static func pull(g: Fight, at: Vector2) -> float:
	var best := 4.0
	for p in g.picks:
		best = minf(best, at.distance_to(p.pos) - (1.5 if p.worth > 1 else 0.0))
	return best * 0.55


# --- picnic: ants ----------------------------------------------------------------------

static func _calm(g: Fight) -> bool:
	return int(g.beats.get("n", 0)) >= 7 and g.foes.is_empty()


static func _guard(g: Fight, dt: float) -> void:
	var n := int(g.beats.get("n", 0))
	g.beats.wave -= dt
	if n < 7 and (g.beats.wave <= 0.0 or (n > 0 and g.foes.is_empty() and g.beats.wave < 9.0)):
		g.beats.n = n + 1
		g.beats.wave = 10.5
		g.wave_started.emit(n, 7)
		var side := g.rng.randi() % 4
		for i in 4 + n + g.tier / 4:
			if i % 4 == 3:
				side = g.rng.randi() % 4  # from another side too
			g.spawn("ant", _edge(g, side))
		for i in clampi(n - 1, 0, 3):
			g.spawn("bee", _edge(g, g.rng.randi() % 4))
		if n >= 4:
			g.spawn("snail", _edge(g, g.rng.randi() % 4))
	elif _calm(g) or g.basket <= 0 and not g.foes.any(func(f: Fight.Foe) -> bool: return f.state == "carry"):
		finish(g)


static func _edge(g: Fight, side: int) -> Vector2:
	var a := Balance.ARENA - Vector2(0.4, 0.4)
	var k := g.rng.randf_range(-0.85, 0.85)
	return [Vector2(k * a.x, -a.y), Vector2(a.x, k * a.y), Vector2(k * a.x, a.y), Vector2(-a.x, k * a.y)][side]


## Marches to the basket, takes one cookie and runs. Beaten on the way out it drops it.
static func thief(g: Fight, f: Fight.Foe, to: Vector2) -> Vector2:
	if g.rule != "guard":
		return to.normalized() * f.speed
	if f.state == "carry":
		var a := Balance.ARENA - Vector2(f.r, f.r) * 0.75
		if absf(f.pos.x) >= a.x or absf(f.pos.y) >= a.y:
			g.leave(f)
		f.dir = f.aim
		return f.aim * f.speed * 1.15
	var go := -f.pos
	if go.length() < 0.95:
		if g.basket > 0:
			g.basket -= 1
			g.basket_changed.emit(g.basket)
			var out := Balance.ARENA - f.pos.abs()  # the nearest way off the page
			f.aim = Vector2(signf(f.pos.x + 0.01), 0) if out.x < out.y else Vector2(0, signf(f.pos.y + 0.01))
			f.to("carry")
		else:
			return to.normalized() * f.speed
	return go.normalized().rotated(sin(g.time * 3.0 + f.seed_) * 0.35) * f.speed


## The one to stop first: whoever carries, else whoever is nearest to the basket.
static func threat(g: Fight) -> Fight.Foe:
	var best: Fight.Foe = null
	var low := INF
	for f in g.foes:
		if not f.solid():
			continue
		var c := f.pos.length() + f.pos.distance_to(g.hero_pos) * 0.5 - (3.0 if f.state == "carry" else 0.0)
		if c < low:
			low = c
			best = f
	return best
