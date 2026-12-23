class_name Foes
## How the newer enemies behave. Each kind names a behaviour ("ai") in balance.gd
## and sets it with numbers there. Every function returns the wished velocity.
## Rule for all of them: anything that hurts is shown first.


static func act(g: Fight, f: Fight.Foe, to: Vector2, dt: float) -> Vector2:
	var d: Dictionary = Balance.FOES[f.kind]
	match d.ai:
		"charge": return _charge(g, f, to, dt, d)
		"shell": return to.normalized() * f.speed * (0.75 + 0.5 * maxf(0.0, sin(g.time * 3.0 + f.seed_)))
		"shoot": return _shoot(g, f, to, d)
		"chase": return to.normalized() * f.speed * (0.8 + 0.4 * sin(g.time * 4.0 + f.seed_))
		"strafe": return _strafe(g, f, to, d)
		"drift": return _drift(g, f, to, d)
		"ring": return _ring(g, f, to, d)
		"hop": return to.normalized() * f.speed * (2.0 if fmod(g.time * 1.5 + f.seed_, 1.0) < 0.55 else 0.0)
		"roll": return _roll(g, f, to, dt, d)
		"lob": return _lob(g, f, to, d)
		"flutter": return _flutter(g, f, to)
		"phase": return _phase(g, f, to, d)
		"leap": return _leap(g, f, to, d)
		"march": return _march(g, f, to, d)
		"jack": return _jack(g, f, to, d)
		"slither": return to.normalized().rotated(sin(g.time * 4.2 + f.seed_) * 1.05) * f.speed * (1.0 + 0.5 * sin(g.time * 1.3 + f.seed_))
		"blink": return _blink(g, f, to, d)
		"ufo": return _ufo(g, f, to, dt, d)
		"boss": return _boss(g, f, to, dt)
		"flee": return Trials.flee(g, f, to, d)
		"thief": return Trials.thief(g, f, to)
		"mimic": return Trials.mimic(g, f, to, d)
	return Vector2.ZERO


## Does this one run along the line it is aiming at?
static func lane(f: Fight.Foe) -> bool:
	if not f.state in ["tell", "dash"]:
		return false
	var ai: String = Balance.FOES[f.kind].get("ai", "")
	if ai == "":
		return f.kind != "spool" and f.kind != "cushion"
	return ai in ["charge", "roll"] or (ai == "boss" and f.move == "charge")


static func dash_speed(f: Fight.Foe) -> float:
	var d: Dictionary = Balance.FOES[f.kind]
	if d.get("ai", "") == "roll":
		return f.speed
	return d.get("v", 8.0)


static func _fan(g: Fight, f: Fight.Foe, n: int, spread: float, v: float, dmg: float, shot: String, r: float) -> void:
	for i in n:
		g.fire(f.pos + f.aim * f.r * 0.8, f.aim.rotated((i - (n - 1) / 2.0) * spread) * v, dmg, shot, r)


static func _keep(g: Fight, f: Fight.Foe, to: Vector2, d: Dictionary) -> Vector2:
	var want := 1.0 if to.length() > d.far else (-1.0 if to.length() < d.near else 0.0)
	return (to.normalized() * want + to.normalized().orthogonal() * 0.6 * sin(g.time * 0.8 + f.seed_)) * f.speed


static func _bounce(f: Fight.Foe) -> bool:
	var lim: Vector2 = Balance.ARENA - Vector2(f.r, f.r) * 0.72
	var hit := false
	if absf(f.pos.x) >= lim.x and signf(f.aim.x) == signf(f.pos.x):
		f.aim.x *= -1.0
		hit = true
	if absf(f.pos.y) >= lim.y and signf(f.aim.y) == signf(f.pos.y):
		f.aim.y *= -1.0
		hit = true
	return hit


static func _trail(g: Fight, f: Fight.Foe, dt: float, r: float, dmg: float) -> void:
	if r > 0.0 and int(f.t / 0.09) != int((f.t - dt) / 0.09):
		g.zone(f.pos, r, 0.35, 0.9, dmg, "fire")


static func _charge(g: Fight, f: Fight.Foe, to: Vector2, dt: float, d: Dictionary) -> Vector2:
	match f.state:
		"walk":
			if f.t > d.walk and to.length() < d.range:
				f.aim = to.normalized()
				f.to("tell")
			return to.normalized().rotated(sin(g.time * 1.3 + f.seed_) * 0.8) * f.speed
		"tell":
			if f.t < d.tell * 0.6:
				f.aim = to.normalized()
			elif f.t > d.tell:
				f.to("dash")
		"dash":
			_trail(g, f, dt, d.get("trail", 0.0), f.dmg * 0.6)
			if d.has("bounce"):
				_bounce(f)
			if f.t > d.dash or (g._at_wall(f) and not d.has("bounce")):
				f.to("rest")
				if d.has("after"):
					f.aim = to.normalized()
					_fan(g, f, d.after, 0.35, 4.6, f.dmg * 0.7, d.shot, 0.16)
			return f.aim * d.v
		"rest":
			if f.t > d.rest:
				f.to("walk")
	return Vector2.ZERO


static func _shoot(g: Fight, f: Fight.Foe, to: Vector2, d: Dictionary) -> Vector2:
	if f.state == "walk":
		if f.t > d.every:
			f.to("tell")
		return _keep(g, f, to, d)
	f.aim = to.normalized()
	if f.t > d.tell:
		_fan(g, f, d.n, d.spread, d.v, f.dmg, d.shot, d.get("size", 0.16))
		f.to("walk")
	return Vector2.ZERO


static func _strafe(g: Fight, f: Fight.Foe, to: Vector2, d: Dictionary) -> Vector2:
	if f.state == "walk":
		if f.t > d.every:
			f.to("tell")
			f.n += 1
		if g._at_wall(f) and f.tick <= 0.0:
			f.tick = 0.6
			f.phase = 1 - f.phase
		var side := 1.0 if f.phase == 0 else -1.0
		return (to.normalized().orthogonal() * side + to.normalized() * (0.55 if to.length() > 2.6 else -0.2)) * f.speed
	f.aim = to.normalized()
	if f.t > d.tell:
		_fan(g, f, 2, d.spread, d.v, f.dmg, d.shot, d.size)
		f.to("walk")
	return Vector2.ZERO


static func _drift(g: Fight, f: Fight.Foe, to: Vector2, d: Dictionary) -> Vector2:
	if f.t > d.every:
		f.t = 0.0
		g.zone(f.pos, d.zone, d.delay, d.stay, f.dmg * 0.8, "bomb" if d.stay < 0.5 else "puddle", f)
	return (to.normalized() + Vector2(cos(g.time * 1.1 + f.seed_), sin(g.time * 0.9 + f.seed_)) * 0.9) * f.speed * 0.8


static func _ring(g: Fight, f: Fight.Foe, to: Vector2, d: Dictionary) -> Vector2:
	match f.state:
		"walk":
			if f.t > d.walk and to.length() < d.range:
				f.to("tell")
			return to.normalized() * f.speed
		"tell":
			if f.t > d.tell:
				f.n += 1
				for i: int in d.n:
					g.fire(f.pos, Vector2.from_angle(TAU * (i + 0.5 * (f.n % 2)) / d.n) * d.v, f.dmg * 0.8, d.shot, 0.16)
				f.to("rest")
		"rest":
			if f.t > d.rest:
				f.to("walk")
	return Vector2.ZERO


static func _roll(g: Fight, f: Fight.Foe, to: Vector2, dt: float, d: Dictionary) -> Vector2:
	match f.state:
		"walk", "tell":
			f.state = "tell"
			if f.t < d.tell * 0.7:
				f.aim = to.normalized()
			elif f.t > d.tell:
				f.phase = 1 if g.rng.randf() < 0.5 else 0
				f.to("dash")
		"dash":
			f.aim = f.aim.rotated(d.curve * (1.0 if f.phase == 1 else -1.0) * dt)
			_bounce(f)
			if f.t > d.walk:
				f.to("tell")
			return f.aim * f.speed
	return Vector2.ZERO


static func _lob(g: Fight, f: Fight.Foe, to: Vector2, d: Dictionary) -> Vector2:
	if f.state == "walk":
		if f.t > d.every:
			f.to("tell")
		return _keep(g, f, to, d)
	f.aim = to.normalized()
	if f.t > d.tell:
		for i: int in d.n:
			var off := Vector2.ZERO if i == 0 else Vector2.from_angle(g.rng.randf() * TAU) * g.rng.randf_range(1.4, 2.2)
			g.zone(g.hero_pos + g.hero_vel * 0.25 * float(i == 0) + off, d.zone, d.delay + i * 0.12, 0.1, f.dmg, "lob" if d.n == 1 else "bolt", f)
		f.to("walk")
	return Vector2.ZERO


static func _flutter(g: Fight, f: Fight.Foe, to: Vector2) -> Vector2:
	var a := g.time * 2.2 + f.seed_
	var swoop := maxf(0.0, sin(g.time * 1.4 + f.seed_ * 2.0))
	return (to.normalized() * (0.35 + swoop) + Vector2(cos(a * 1.9), sin(a * 1.5)) * (1.1 - 0.7 * swoop)) * f.speed


static func _phase(g: Fight, f: Fight.Foe, to: Vector2, d: Dictionary) -> Vector2:
	match f.state:
		"walk":
			if f.t > d.seen:
				f.to("gone")
			return to.normalized() * f.speed
		"gone":  # glides round Mochi, never lands on top
			if f.t > d.gone:
				f.to("fade")
			return (g.hero_pos + Vector2.from_angle(f.seed_ + g.time * 0.9) * 2.4 - f.pos).limit_length(1.0) * f.speed * 3.2
		"fade":
			if f.t > 0.45:
				f.to("walk")
	return Vector2.ZERO


static func _leap(g: Fight, f: Fight.Foe, to: Vector2, d: Dictionary) -> Vector2:
	match f.state:
		"walk":
			if f.t > d.walk and to.length() < d.range:
				f.to("tell")
			return to.normalized() * f.speed
		"tell":
			f.aim = to.normalized()
			if f.t > d.tell:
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
			if f.t > d.rest:
				f.to("walk")
	return Vector2.ZERO


static func _march(g: Fight, f: Fight.Foe, to: Vector2, d: Dictionary) -> Vector2:
	if f.state == "walk":
		if f.t > d.every:
			f.to("tell")
		if f.tick <= 0.0:  # turns only in right angles
			f.tick = 0.8
			f.spot = Vector2(signf(to.x), 0) if absf(to.x) > absf(to.y) else Vector2(0, signf(to.y))
		return f.spot * f.speed
	if f.t > d.tell:
		for i in 4:
			g.fire(f.pos, Vector2.from_angle(PI / 2.0 * i + (PI / 4.0 if f.n % 2 == 1 else 0.0)) * d.v, f.dmg * 0.85, d.shot, 0.18)
		f.n += 1
		f.to("walk")
	return Vector2.ZERO


static func _jack(g: Fight, f: Fight.Foe, to: Vector2, d: Dictionary) -> Vector2:
	match f.state:
		"walk", "hide":
			f.state = "hide"
			f.armor = 0.3
			if f.t > d.hide:
				f.armor = 1.0
				f.n = 0
				f.to("tell")
		"tell":
			f.aim = to.normalized()
			if f.t > 0.5 + f.n * 0.8:
				_fan(g, f, d.n, d.spread, d.v, f.dmg * 0.85, d.shot, 0.18)
				f.n += 1
			if f.t > d.show:
				f.to("hide")
	return Vector2.ZERO


static func _blink(g: Fight, f: Fight.Foe, to: Vector2, d: Dictionary) -> Vector2:
	match f.state:
		"walk":
			if f.t > d.walk:
				f.spot = g.inside(g.hero_pos + Vector2.from_angle(g.rng.randf() * TAU) * 3.1, f.r)
				f.to("gone")
			return to.normalized().orthogonal() * sin(g.time + f.seed_) * f.speed
		"gone":
			if f.t > 0.3:
				f.pos = f.spot
				f.to("tell")
		"tell":
			f.aim = to.normalized()
			if f.t > d.tell:
				_fan(g, f, d.n, d.spread, d.v, f.dmg * 0.85, d.shot, 0.18)
				f.to("walk")
	return Vector2.ZERO


static func _ufo(g: Fight, f: Fight.Foe, to: Vector2, dt: float, d: Dictionary) -> Vector2:
	match f.state:
		"walk":
			if f.t > d.walk:
				f.to("tell")
			return (to.normalized() * (1.0 if to.length() > 3.0 else -0.4) + to.normalized().orthogonal() * 0.8) * f.speed
		"tell":
			if f.t > 0.6:
				f.to("cast")
		"cast":
			if int(f.t / 0.2) != int((f.t - dt) / 0.2):
				for i in 2:
					g.fire(f.pos, Vector2.from_angle(f.seed_ + f.t * 2.2 + PI * i) * d.v, f.dmg * 0.8, d.shot, 0.17)
			if f.t > d.cast:
				f.to("walk")
	return Vector2.ZERO


# --- bosses: a list of moves, played in order ------------------------------------

const TELL := {"fan": 0.6, "ring": 0.8, "ink": 0.6, "arms": 0.7, "lob": 0.6, "leap": 0.6, "scythe": 0.65, "blink": 0.35, "swarm": 0.6,
	"charge": 0.62, "volley": 0.6, "wall": 0.7, "rain": 0.6, "spiral": 0.6}


static func _boss(g: Fight, f: Fight.Foe, to: Vector2, dt: float) -> Vector2:
	var b: Dictionary = Balance.BOSSES[f.kind]
	g._boss_phase(f, b.helpers)
	match f.state:
		"walk":
			if f.t > b.walk - f.phase * 0.22:
				f.move = b.moves[f.n % b.moves.size()]
				f.n += 1
				f.links = 0
				f.aim = to.normalized()
				f.to("tell")
			if b.has("orbit"):
				return (Vector2.from_angle(g.time * b.orbit) * Vector2(2.3, 3.0) - f.pos).limit_length(1.0) * f.speed * 1.4
			return to.normalized().rotated(0.5 * sin(g.time * 0.7)) * f.speed
		"tell":
			if f.t < TELL[f.move] * 0.6 or f.move != "charge":
				f.aim = to.normalized()
			if f.t > TELL[f.move] - f.phase * 0.05:
				f.to("cast")
				_begin(g, f, to, b)
		"dash":
			_trail(g, f, dt, b.get("trail", 0.0), f.dmg * 0.5)
			if f.t > 0.5 or g._at_wall(f):
				f.links += 1
				f.to("tell" if f.links <= f.phase else "rest")
			return f.aim * 11.0
		"leap":
			var left := 0.62 - f.t
			if left <= 0.0:
				if f.phase > 0:
					_circle(g, f, 8 + f.phase * 2, 3.6, f.dmg * 0.55, b.shot, 0)
				f.to("rest")
				return Vector2.ZERO
			return (f.spot - f.pos) / maxf(0.03, left)
		"gone":
			if f.t > 0.55:
				f.pos = f.spot
				f.aim = (g.hero_pos - f.pos).normalized()
				f.move = "fan"
				f.to("tell")
		"cast":
			return _cast(g, f, to, dt, b)
		"rest":
			if f.t > 0.95 - f.phase * 0.15:
				f.to("walk")
	return Vector2.ZERO


static func _circle(g: Fight, f: Fight.Foe, n: int, v: float, dmg: float, shot: String, gap: int) -> void:
	var at := g.rng.randi() % n
	for i in n:
		if (i - at + n) % n >= gap:
			g.fire(f.pos, Vector2.from_angle(TAU * i / n) * v, dmg, shot, 0.2)


## The moment a move lets go. Short moves end here; long ones go on in _cast.
static func _begin(g: Fight, f: Fight.Foe, to: Vector2, b: Dictionary) -> void:
	var soft := f.dmg * 0.6
	match f.move:
		"fan":
			_fan(g, f, 5 + f.phase * 2, 0.28, 5.0, soft, b.shot, 0.2)
			f.to("rest")
		"ring":
			_circle(g, f, 14 + f.phase * 2, 3.5, soft, b.shot, 3)
			f.to("rest")
		"ink":
			for i in 3 + f.phase:
				var off := Vector2.ZERO if i == 0 else Vector2.from_angle(TAU * i / (2 + f.phase) + g.time) * 1.9
				g.zone(g.hero_pos + off, 0.85, 0.85, 2.2, soft, "puddle", f)
			f.to("rest")
		"lob":
			for i in 4 + f.phase * 2:
				var off := Vector2.ZERO if i == 0 else Vector2.from_angle(g.rng.randf() * TAU) * g.rng.randf_range(1.3, 3.0)
				g.zone(g.hero_pos + off, 0.85, 0.9 + i * 0.1, 0.1, soft * 1.2, "lob", f)
			f.to("rest")
		"arms":  # straps slap down along lines that start at the boss
			var n := 4 + f.phase
			for i in n:
				var a := f.aim.rotated(TAU * i / n)
				for k in 7:
					var p := f.pos + a * (1.3 + k * 0.95)
					if absf(p.x) < Balance.ARENA.x and absf(p.y) < Balance.ARENA.y:
						g.zone(p, 0.5, 0.65 + k * 0.07, 0.12, soft * 1.2, "slap", f)
			f.to("rest")
		"leap":
			f.spot = g.inside(g.hero_pos, f.r)
			g.zone(f.spot, 1.5, 0.62, 0.1, f.dmg, "stomp", f)
			f.to("leap")
		"scythe":
			for i in 3 + f.phase:
				var s := g.fire(f.pos, f.aim.rotated((i - (2 + f.phase) / 2.0) * 0.75) * 4.6, soft, b.shot, 0.3)
				s.turn = 0.9 * (1.0 if i % 2 == 0 else -1.0)
			f.to("rest")
		"blink":
			f.spot = g.inside(g.hero_pos + Vector2.from_angle(g.rng.randf() * TAU) * 3.0, f.r)
			f.to("gone")
		"swarm":
			for k: String in b.helpers.slice(0, 2):
				if g.foes.size() < 6:
					g.spawn(k, g._free_spot(0.4))
			f.to("rest")
		"charge":
			f.to("dash")


static func _cast(g: Fight, f: Fight.Foe, to: Vector2, dt: float, b: Dictionary) -> Vector2:
	var soft := f.dmg * 0.55
	match f.move:
		"volley":
			f.aim = to.normalized()
			if int(f.t / 0.3) != int((f.t - dt) / 0.3):
				_fan(g, f, 3 if int(f.t / 0.3) % 2 == 1 else 2, 0.36, 5.4, soft, b.shot, 0.19)
			if f.t > 1.0 + f.phase * 0.3:
				f.to("rest")
		"wall":  # a row of shots crosses the page; one gap to slip through
			if int(f.t / 1.0) != int((f.t - dt) / 1.0) or f.t <= dt * 1.5:
				var gap := g.rng.randf_range(-Balance.ARENA.x + 1.1, Balance.ARENA.x - 1.1)
				var from := -1.0 if g.hero_pos.y > 0.0 else 1.0
				var x := -Balance.ARENA.x
				while x <= Balance.ARENA.x:
					if absf(x - gap) > 1.05:
						g.fire(Vector2(x, from * Balance.ARENA.y), Vector2(0, -from * 3.3), soft, b.shot, 0.2)
					x += 0.6
			if f.t > 0.5 + f.phase * 1.0:
				f.to("rest")
		"rain":
			var every := 0.2 - f.phase * 0.03
			if int(f.t / every) != int((f.t - dt) / every):
				var at := g.hero_pos if int(f.t / every) % 3 == 0 else Vector2(g.rng.randf_range(-3.5, 3.5), g.rng.randf_range(-5.2, 5.2))
				g.zone(at, 0.85, 0.85, 0.1, soft * 1.2, "bolt", f)
			if f.t > 1.6:
				f.to("rest")
		"spiral":
			var arms := 2 + (1 if f.phase == 2 else 0)
			if int(f.t / 0.14) != int((f.t - dt) / 0.14):
				for i in arms:
					var s := g.fire(f.pos, Vector2.from_angle(f.t * 3.2 + TAU * i / arms) * 3.4, soft, b.shot, 0.18)
					s.turn = 0.35
			if f.t > 2.0:
				f.to("rest")
		_:
			f.to("rest")
	return Vector2.ZERO
