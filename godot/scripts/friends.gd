class_name Friends
## What each friend does in a fight. One trick, on its own clock, and always one
## that helps the throw or the snap.


static func power(id: String, lv: int) -> float:
	return Balance.PETS[id].v * (1.0 + 0.15 * (lv - 1))


static func every(id: String, lv: int) -> float:
	return Balance.PETS[id].cd / (1.0 + 0.03 * (lv - 1))


static func step(g: Fight, p: Fight.Friend, i: int, dt: float) -> void:
	p.cd -= dt
	p.t += dt
	if p.run > 0.0:  # out on an errand
		p.run -= dt
		p.vel = (p.goal - p.pos) / maxf(0.05, p.run + dt)
		p.pos += p.vel * dt
		if p.run <= 0.0:
			_arrive(g, p)
	else:
		var side := -1.0 if i == 0 else 1.0
		var home := g.hero_pos - g.hero_dir * 0.75 + g.hero_dir.orthogonal() * side * 0.55
		var gap := home - p.pos
		p.vel = gap * 5.0
		p.pos += gap * (1.0 - exp(-5.0 * dt))
	if p.vel.length() > 0.4:
		p.dir = p.vel.normalized()
	if p.cd <= 0.0 and p.run <= 0.0 and _start(g, p):
		p.cd = every(p.id, p.lv)


static func _hit(g: Fight, p: Fight.Friend, f: Fight.Foe, part := 1.0) -> void:
	g._damage(f, power(p.id, p.lv) * g.stats.damage * part, "friend")


static func _go(p: Fight.Friend, f: Fight.Foe) -> void:
	p.target = f
	p.goal = f.pos
	p.run = 0.26


static func _start(g: Fight, p: Fight.Friend) -> bool:
	var star := p.lv >= Balance.PET_STAR
	var near := g._nearest(p.pos, 5.5, [])
	match p.id:
		"turtle":
			if g.shield > 0:
				return false
			g.shield = 1
			g.friend_acted.emit(p, g.hero_pos, 0.8)
			return true
		"piglet":
			if g.hp >= g.hp_max() * 0.97 or near == null:
				return false
			g.heal(g.hp_max() * power(p.id, p.lv) * (2.0 if star and g.hp < g.hp_max() * 0.35 else 1.0))
			g.friend_acted.emit(p, g.hero_pos, 0.8)
			return true
		"owl":  # a wingbeat sweeps the air clean when it gets crowded
			var r := 3.4 if star else 2.6
			var close := g.shots.filter(func(s: Fight.Shot) -> bool: return not s.dead and s.pos.distance_to(g.hero_pos) < r)
			if close.size() < 2 and (near == null or near.pos.distance_to(g.hero_pos) > 1.5):
				return false
			for s: Fight.Shot in close:
				g._drop(s)
			g.friend_acted.emit(p, g.hero_pos, r)
			for f in g.foes.duplicate():
				if f.solid() and f.pos.distance_to(g.hero_pos) < r + f.r:
					f.push += (f.pos - g.hero_pos).normalized() * (0.5 if f.boss else 5.0)
					_hit(g, p, f)
			return true
	if near == null:
		return false
	match p.id:
		"chick":
			for k in 2 if star else 1:
				var s := g.fire(p.pos, (near.pos - p.pos).normalized().rotated(k * 0.35) * 9.0, 0.0, "seed", 0.16)
				s.friend = p
				s.target = near
		"seal":
			var r := 2.9 if star else 2.2
			g.friend_acted.emit(p, near.pos, r)
			for f in g.foes.duplicate():
				if f.solid() and f.pos.distance_to(near.pos) < r + f.r:
					f.slow = maxf(f.slow if f.slow_t > 0.0 else 0.0, minf(0.75, power(p.id, p.lv)) * (0.5 if f.boss else 1.0))
					f.slow_t = 3.0
					g._damage(f, g.stats.damage * 0.4, "friend")
		"fennec":  # finds the weak seam of the toughest one
			var best := near
			for f in g.foes:
				if f.solid() and f.hp > best.hp:
					best = f
			best.mark = power(p.id, p.lv)
			best.mark_t = 5.0 if star else 3.5
			_go(p, best)
		"starfox":
			var spots: Array[Vector2] = []
			for k in 2 if star else 1:
				spots.append(_crowd(g, spots))
			for at in spots:
				g.zone(at, 1.5, 0.45, 0.0, power(p.id, p.lv) * g.stats.damage * 1.6, "star", null, true)
		_:
			_go(p, near)
	return true


static func _crowd(g: Fight, skip: Array[Vector2]) -> Vector2:
	var best := g.foes[0].pos
	var most := -1.0
	for f in g.foes:
		if not f.solid():
			continue
		var n := 0.0
		for e in g.foes:
			n += 1.0 if e.pos.distance_to(f.pos) < 1.7 else 0.0
		for s in skip:
			n -= 3.0 if s.distance_to(f.pos) < 1.2 else 0.0
		if n > most:
			most = n
			best = f.pos
	return best


static func _arrive(g: Fight, p: Fight.Friend) -> void:
	var f := p.target
	p.target = null
	if f == null or f.dead or not f.solid():
		return
	var star := p.lv >= Balance.PET_STAR
	g.friend_acted.emit(p, f.pos, 0.6)
	match p.id:
		"mouse":  # tugs it over to its neighbours, so the next throw links them
			var other := g._nearest(f.pos, 6.0, [f])
			if other != null and not f.boss:
				f.push += (other.pos - f.pos).limit_length(2.6) * 4.6
				if star and not other.boss:
					other.push += (f.pos - other.pos).limit_length(2.6) * 2.4
			_hit(g, p, f)
		"pup":
			f.slow = maxf(f.slow if f.slow_t > 0.0 else 0.0, 0.35 if f.boss else 0.7)
			f.slow_t = maxf(f.slow_t, 1.1)
			_hit(g, p, f)
			if star and p.again == 0:
				var next := g._nearest(p.pos, 4.0, [f])
				if next != null:
					p.again = 1
					_go(p, next)
					return
			p.again = 0
		"fennec":
			_hit(g, p, f, 2.0)
		"dragonet":
			for e in g.foes.duplicate():
				if e.solid() and e.pos.distance_to(f.pos) < (1.9 if star else 1.3) + e.r:
					e.burn = maxf(e.burn if e.burn_t > 0.0 else 0.0, power(p.id, p.lv) * g.stats.damage)
					e.burn_t = 3.0
