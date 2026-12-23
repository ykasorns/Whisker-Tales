class_name Fight
extends RefCounted
## The rules of one page. Knows nothing about pictures: the arena listens to
## the signals, and the balance bots run it with no screen at all.
## Positions are Vector2(x, z) on the page.

signal foe_spawned(f: Foe)
signal foe_hit(f: Foe, amount: float, kind: String)
signal foe_died(f: Foe)
signal ball_thrown(b: Ball)
signal ball_bounced(b: Ball)
signal ball_done(b: Ball)
signal snapped(points: PackedVector2Array, links: int, damage: float)
signal shot_fired(s: Shot)
signal shot_gone(s: Shot)
signal hero_hurt(amount: float)
signal hero_pounced
signal hero_revived
signal hero_shielded
signal hero_healed(amount: float)
signal zone_added(z: Zone)
signal zone_landed(z: Zone)
signal zone_gone(z: Zone)
signal friend_acted(p: Friend, at: Vector2, radius: float)
signal boom(at: Vector2, radius: float)
signal boss_phase(f: Foe, phase: int)
signal wave_started(i: int, total: int)
signal foe_left(f: Foe)  # gone without being beaten
signal pick_added(p: Pick)
signal pick_gone(p: Pick, taken: bool)
signal scored(at: Vector2, amount: int)
signal basket_changed(left: int)
signal ended(won: bool)


class Foe:
	var kind: String
	var pos: Vector2
	var push := Vector2.ZERO  # knockback speed
	var dir := Vector2.DOWN
	var hp: float
	var hp_max: float
	var dmg: float
	var speed: float
	var r: float
	var size := 1.0
	var state := "pop"
	var t := 0.0  # time in this state
	var aim := Vector2.DOWN
	var n := 0
	var phase := 0
	var slow := 0.0  # 0..0.7
	var slow_t := 0.0
	var burn := 0.0
	var burn_t := 0.0
	var tick := 0.0
	var seed_ := 0.0
	var dead := false
	var boss := false
	var yarn := 0
	var move := ""  # the boss move being played
	var links := 0  # how many times in a row
	var spot := Vector2.ZERO
	var armor := 1.0  # part of a hit that gets through; a snap ignores it
	var mark := 0.0
	var mark_t := 0.0

	func solid() -> bool:
		return not dead and not state in ["pop", "gone", "fade", "leap"]

	func to(s: String) -> void:
		state = s
		t = 0.0


class Ball:
	var pos: Vector2
	var target: Foe
	var links: Array[Foe] = []
	var points := PackedVector2Array()  # where a link that died was standing
	var left := 0
	var back := false
	var damage := 0.0
	var cut := false
	var size := 1.0
	var done := false


class Shot:
	var pos: Vector2
	var vel: Vector2
	var r := 0.16
	var dmg := 8.0
	var life := 5.0
	var kind := "pin"
	var turn := 0.0
	var dead := false
	var friend: Friend = null  # thrown by a friend: hits foes, not Mochi
	var target: Foe = null


## A stitched circle: a warning first, then it hurts.
class Zone:
	var pos: Vector2
	var r := 1.0
	var delay := 0.8
	var stay := 0.1
	var dmg := 10.0
	var kind := "lob"
	var t := 0.0
	var landed := false
	var dead := false
	var from: Foe = null
	var ours := false  # true: ours, it hurts the foes


## Something to pick up from the page.
class Pick:
	var pos: Vector2
	var worth := 1
	var t := 0.0
	var life := 6.0
	var dead := false


class Friend:
	var id := ""
	var lv := 1
	var pos: Vector2
	var vel := Vector2.ZERO
	var dir := Vector2.UP
	var cd := 1.0
	var t := 0.0
	var run := 0.0
	var goal := Vector2.ZERO
	var target: Foe = null
	var again := 0


var rng := RandomNumberGenerator.new()
var hero_pos := Vector2(0, 3.2)
var hero_vel := Vector2.ZERO
var hero_dir := Vector2.UP
var hp := 100.0
var stats := {}  # hp, damage, snap, crit, speed: final numbers for this run
var perks := {}  # id -> rank
var move := Vector2.ZERO  # wish, length 0..1
var foes: Array[Foe] = []
var balls: Array[Ball] = []
var shots: Array[Shot] = []
var zones: Array[Zone] = []
var friends: Array[Friend] = []
var skills := {}  # quilt patches, id -> rank
var shield := 0
var web := 0.0  # seconds Mochi is still sticky
var throws := 0
var pounced := []  # who this pounce has already scratched
var waves: Array = []
var wave := -1
var time := 0.0
var over := false
var safe := 0.0
var pounce_t := 0.0
var pounce_cd := 0.0
var pounce_dir := Vector2.UP
var throw_cd := 0.5
var hits := 0
var kills := 0
var revived := false
var level := 1.0  # hp scale of the foes
var hurt_scale := 1.0
var needle_a := 0.0
var _next_wave := 0.6
# a daily dungeon: the rules are in trials.gd
var rule := ""  # "" is an ordinary page
var tier := 1
var limit := 60.0
var clock := 60.0
var score := 0
var picks: Array[Pick] = []
var basket := 0  # cookies still in it
var beats := {}  # name -> seconds until it happens again


func setup(stats_: Dictionary, perks_: Dictionary, hp_: float, waves_: Array, level_: float, hurt_: float, seed__: int) -> void:
	stats = stats_
	perks = perks_
	hp = minf(hp_, hp_max())
	waves = waves_
	level = level_
	hurt_scale = hurt_
	rng.seed = seed__
	skills = stats.get("skills", {})
	shield = 1 if skill("p_quilt") > 0.0 else 0
	for d: Dictionary in stats.get("friends", []):
		var p := Friend.new()
		p.id = d.id
		p.lv = d.lv
		p.pos = hero_pos + Vector2(0.5 - friends.size(), 0.6)
		p.cd = 1.2 + friends.size() * 0.7
		friends.append(p)


## Strength of a quilt patch: rank times its value, 0 when it is not sewn.
func skill(id: String) -> float:
	return int(skills.get(id, 0)) * Balance.SKILLS[id].v


func inside(p: Vector2, r: float) -> Vector2:
	var a: Vector2 = Balance.ARENA - Vector2(r, r)
	return p.clamp(-a, a)


func heal(amount: float) -> void:
	hp = minf(hp_max(), hp + amount)
	hero_healed.emit(amount)


func rank(id: String) -> int:
	return perks.get(id, 0)


func hp_max() -> float:
	return stats.hp + rank("fluffy") * Balance.PERKS.fluffy.v


func speed() -> float:
	return stats.speed * (1.0 + rank("catnip") * Balance.PERKS.catnip.v) * (0.55 if web > 0.0 else 1.0)


func pounce() -> bool:
	if pounce_cd > 0.0 or over:
		return false
	pounce_dir = move.normalized() if move.length() > 0.2 else hero_dir
	pounce_t = Balance.HERO.pounce_time
	pounce_cd = Balance.HERO.pounce_cd * (1.0 - skill("p_spry"))
	pounced.clear()
	web = 0.0
	if skill("p_ready") > 0.0:
		throw_cd = 0.0
	safe = maxf(safe, pounce_t + 0.12)
	hero_pounced.emit()
	return true


func step(dt: float) -> void:
	if over:
		return
	time += dt
	if rule == "":
		_waves(dt)
	else:
		Trials.step(self, dt)
		if over:
			return
	_hero(dt)
	if rule != "stars":
		_throw(dt)
	for b in balls:
		_ball(b, dt)
	for f in foes:
		_foe(f, dt)
	_spread(dt)
	for s in shots:
		_shot(s, dt)
	for z in zones:
		_zone(z, dt)
	for i in friends.size():
		Friends.step(self, friends[i], i, dt)
	_needles(dt)
	zones = zones.filter(func(z: Zone) -> bool: return not z.dead)
	balls = balls.filter(func(b: Ball) -> bool: return not b.done)
	foes = foes.filter(func(f: Foe) -> bool: return not f.dead)
	shots = shots.filter(func(s: Shot) -> bool: return not s.dead)


# --- waves -------------------------------------------------------------------

func _waves(dt: float) -> void:
	if not foes.is_empty():
		return
	if wave >= waves.size() - 1:
		if balls.is_empty() or wave == waves.size() - 1:
			over = true
			ended.emit(true)
		return
	_next_wave -= dt
	if _next_wave > 0.0:
		return
	_next_wave = 0.45
	wave += 1
	wave_started.emit(wave, waves.size())
	for k: String in waves[wave]:
		spawn(k, _free_spot(Balance.FOES[k].r))


func _free_spot(r: float) -> Vector2:
	var a: Vector2 = Balance.ARENA - Vector2(r, r) * 1.2
	var best := Vector2.ZERO
	var far := -1.0
	for i in 14:
		var p := Vector2(rng.randf_range(-a.x, a.x), rng.randf_range(-a.y, a.y))
		var d := minf(p.distance_to(hero_pos), 4.5)
		for f in foes:
			d = minf(d, p.distance_to(f.pos) * 1.6)
		if d > far:
			far = d
			best = p
	return best


func spawn(kind: String, at: Vector2, size := 1.0) -> Foe:
	var d: Dictionary = Balance.FOES[kind]
	var f := Foe.new()
	f.kind = kind
	f.pos = at
	f.size = size
	f.boss = d.cost == 0.0
	f.hp_max = d.hp * level * (0.45 if size < 1.0 else 1.0)
	f.hp = f.hp_max
	f.dmg = d.dmg * hurt_scale * (0.7 if size < 1.0 else 1.0)
	f.speed = d.speed * (1.5 if size < 1.0 else 1.0) * rng.randf_range(0.92, 1.08)
	f.r = d.r * (0.68 if size < 1.0 else 1.0)
	f.yarn = 0 if size < 1.0 else d.yarn
	f.seed_ = rng.randf() * TAU
	f.armor = 0.3 if d.get("ai", "") == "shell" else 1.0
	f.dir = (hero_pos - at).normalized()
	f.t = -rng.randf() * 0.25
	foes.append(f)
	foe_spawned.emit(f)
	return f


# --- Mochi -------------------------------------------------------------------

func _hero(dt: float) -> void:
	safe -= dt
	pounce_cd -= dt
	web -= dt
	if pounce_t > 0.0:
		pounce_t -= dt
		hero_vel = pounce_dir * Balance.HERO.pounce_speed
		if skill("p_claw") > 0.0:
			for f in foes.duplicate():
				if f.solid() and not f in pounced and f.pos.distance_to(hero_pos) < f.r + 0.55:
					pounced.append(f)
					_damage(f, stats.damage * skill("p_claw"), "claw")
	else:
		hero_vel = hero_vel.lerp(move.limit_length(1.0) * speed(), 1.0 - exp(-16.0 * dt))
	hero_pos += hero_vel * dt
	var a: Vector2 = Balance.ARENA - Vector2(0.3, 0.3)
	hero_pos = hero_pos.clamp(-a, a)
	if move.length() > 0.15:
		hero_dir = move.normalized()
	if safe > 0.0:
		return
	for f in foes:
		if f.dmg > 0.0 and f.solid() and f.pos.distance_to(hero_pos) < f.r * 0.85 + Balance.HERO.radius:
			hurt(f.dmg)
			f.push += (f.pos - hero_pos).normalized() * (1.5 if f.boss else 5.0)
			break


func hurt(amount: float) -> void:
	if safe > 0.0 or over:
		return
	safe = Balance.HERO.hurt_safe
	if shield > 0:
		shield -= 1
		safe = 1.0
		hero_shielded.emit()
		for p in friends:
			if p.id == "turtle" and p.lv >= Balance.PET_STAR:
				_boom(hero_pos, 1.9, stats.damage * Friends.power(p.id, p.lv))
		return
	amount *= 1.0 - skill("p_soft")
	hp -= amount
	hero_hurt.emit(amount)
	if hp > 0.0:
		return
	if rank("lives") > 0 and not revived:
		revived = true
		_get_up()
		return
	hp = 0.0
	over = true
	ended.emit(false)


func _get_up() -> void:
	hp = hp_max() * 0.5
	safe = 2.0
	for f in foes:
		f.push += (f.pos - hero_pos).normalized() * 8.0
	for s in shots:
		_drop(s)
	hero_revived.emit()


## Back into a fight that was already lost, where it stopped.
func stand_up() -> void:
	if over and hp <= 0.0:
		over = false
		_get_up()


# --- the yarn ----------------------------------------------------------------

func _nearest(from: Vector2, reach: float, skip: Array[Foe]) -> Foe:
	var best: Foe = null
	var d := reach
	for f in foes:
		if not f.solid() or f in skip:
			continue
		var e := from.distance_to(f.pos) - f.r
		if e < d:
			d = e
			best = f
	return best


func throw_every() -> float:
	return Balance.HERO.throw_every / (1.0 + rank("paws") * Balance.PERKS.paws.v + skill("y_quick"))


func _throw(dt: float) -> void:
	throw_cd -= dt
	if throw_cd > 0.0 or pounce_t > 0.0:
		return
	var taken: Array[Foe] = []
	var more := 0
	throws += 1
	if skill("y_open") > 0.0 and throws == 1:
		more += 1
	if skill("y_storm") > 0.0 and throws % 6 == 0:
		more += 2
	for i in 1 + rank("twin") + more:
		var f := _nearest(hero_pos, Balance.HERO.reach, taken)
		if f == null:
			if i == 0:
				throws -= 1
				return
			f = taken[0]
		taken.append(f)
		var b := Ball.new()
		b.pos = hero_pos
		b.target = f
		b.left = Balance.HERO.bounces + rank("bounce") + int(skill("y_hop"))
		b.size = 1.0 + rank("big") * Balance.PERKS.big.v
		b.damage = stats.damage * (1.0 + rank("big") * Balance.PERKS.big.v * 0.8) * (1.0 + skill("y_arm")) * (0.65 if i > 0 else 1.0)
		balls.append(b)
		ball_thrown.emit(b)
	throw_cd = throw_every()


func _ball(b: Ball, dt: float) -> void:
	if b.done:
		return
	var goal := hero_pos
	if not b.back:
		if b.target == null or b.target.dead:
			_aim_next(b)
		if not b.back:
			goal = b.target.pos
	var go: float = Balance.HERO.ball_speed * dt * (1.35 if b.back else 1.0)
	var to := goal - b.pos
	var near := 0.3 if b.back else b.target.r * 0.7
	if to.length() <= go + near:
		b.pos = b.pos + to.limit_length(maxf(0.0, to.length() - near))
		if b.back:
			_snap(b)
		else:
			_ball_hits(b, b.target)
	else:
		b.pos += to.normalized() * go


func _aim_next(b: Ball) -> void:
	b.target = _nearest(b.pos, Balance.HERO.hop_range, b.links) if b.left > 0 else null
	if b.target == null:
		b.back = true


func _ball_hits(b: Ball, f: Foe) -> void:
	b.links.append(f)
	b.points.append(f.pos)
	b.left -= 1
	hits += 1
	var crit: bool = rng.randf() < stats.crit + rank("moonlit") * Balance.PERKS.moonlit.v
	var from := b.points[b.points.size() - 2] if b.points.size() > 1 else hero_pos
	f.push += (f.pos - from).normalized() * (0.5 if f.boss else 3.2)
	if f.state == "dash" and (f.kind == "wolf" or Balance.FOES[f.kind].has("cuts")):
		b.cut = true
		b.back = true  # his scissors cut the thread
	if rank("frost") > 0:
		f.slow = rank("frost") * Balance.PERKS.frost.v * (0.5 if f.boss else 1.0)
		f.slow_t = 2.5
	if rank("hot") > 0:
		f.burn = rank("hot") * Balance.PERKS.hot.v * _power()
		f.burn_t = 3.0
	ball_bounced.emit(b)
	_damage(f, b.damage * (2.0 if crit else 1.0), "crit" if crit else "hit")
	if rank("bomb") > 0 and hits % 4 == 0:
		_boom(f.pos, 1.5, (Balance.PERKS.bomb.v * rank("bomb")) * _power())
	if not b.back:
		_aim_next(b)


## Perk damage grows with Mochi's own strength, so patches never fade.
func _power() -> float:
	return stats.damage / Balance.HERO.damage


func _boom(at: Vector2, radius: float, dmg: float) -> void:
	boom.emit(at, radius)
	for f in foes.duplicate():
		if f.solid() and f.pos.distance_to(at) < radius + f.r:
			f.push += (f.pos - at).normalized() * (0.5 if f.boss else 4.0)
			_damage(f, dmg, "boom")


func _snap(b: Ball) -> void:
	b.done = true
	ball_done.emit(b)
	if b.cut or b.links.is_empty():
		return
	var n := b.links.size()
	var mid := Vector2.ZERO
	for i in n:
		if not b.links[i].dead:
			b.points[i] = b.links[i].pos
		mid += b.points[i]
	mid /= n
	var dmg: float = stats.snap * (1.0 + 0.45 * (n - 1)) * (1.0 + rank("knot") * Balance.PERKS.knot.v + skill("k_tight"))
	if skill("k_crit") > 0.0 and rng.randf() < skill("k_crit"):
		dmg *= 2.0
	snapped.emit(b.points, n, dmg)
	var seen: Array[Foe] = b.links.duplicate()
	for f: Foe in b.links:
		if f.dead:
			continue
		if n > 1 and not f.boss:
			f.push += (mid - f.pos).limit_length(1.6) * 5.5
		if skill("k_grip") > 0.0:
			f.slow = maxf(f.slow if f.slow_t > 0.0 else 0.0, skill("k_grip") * (0.5 if f.boss else 1.0))
			f.slow_t = maxf(f.slow_t, 1.0)
		_damage(f, dmg, "snap")
		if rank("static") > 0:
			var g := _nearest(f.pos, 2.6, seen)
			if g != null:
				seen.append(g)
				_damage(g, dmg * rank("static") * Balance.PERKS.static.v, "static")
	if n >= 3 and skill("k_mend") > 0.0 and hp < hp_max():
		heal(hp_max() * skill("k_mend"))
	if n >= 4 and skill("k_burst") > 0.0:
		_boom(mid, 1.7, dmg * skill("k_burst"))


func _needles(dt: float) -> void:
	var n := rank("needles")
	if n == 0:
		return
	needle_a += dt * 3.4
	for i in n + 1:
		var p := needle_pos(i)
		for f in foes:
			if f.solid() and f.tick <= 0.0 and f.pos.distance_to(p) < f.r + 0.25:
				f.tick = 0.45
				_damage(f, Balance.PERKS.needles.v * _power(), "needle")


func needle_pos(i: int) -> Vector2:
	return hero_pos + Vector2.from_angle(needle_a + TAU * i / (rank("needles") + 1)) * 1.25


func _damage(f: Foe, amount: float, kind: String) -> void:
	if f.dead:
		return
	if f.armor < 1.0 and not kind in ["snap", "static", "boom"]:
		amount *= f.armor
	if f.mark_t > 0.0:
		amount *= 1.0 + f.mark
	f.hp -= amount
	foe_hit.emit(f, amount, kind)
	if f.hp > 0.0:
		return
	f.dead = true
	kills += 1
	foe_died.emit(f)
	if rule != "":
		Trials.beaten(self, f)
	var d: Dictionary = Balance.FOES[f.kind]
	if d.has("burst"):
		for i: int in d.burst:
			fire(f.pos, Vector2.from_angle(TAU * i / d.burst + f.seed_) * d.v, f.dmg * 0.7, d.shot, 0.17)
	if (f.kind == "sock" or d.has("split")) and f.size == 1.0:
		for s in [-1.0, 1.0]:
			var c := spawn(f.kind, f.pos + Vector2(s * 0.4, 0), 0.62)
			c.push = Vector2(s * 4.0, rng.randf_range(-2, 2))
	if f.boss:
		for g in foes:
			if not g.dead:
				_damage(g, 99999.0, "boom")
		for s in shots:
			_drop(s)
		for z in zones:
			_lift(z)


# --- circles on the page ------------------------------------------------------------

func zone(at: Vector2, r: float, delay: float, stay: float, dmg: float, kind: String, from: Foe = null, ours_ := false) -> Zone:
	var z := Zone.new()
	z.pos = inside(at, 0.2)
	z.r = r
	z.delay = delay
	z.stay = stay
	z.dmg = dmg
	z.kind = kind
	z.from = from
	z.ours = ours_
	zones.append(z)
	zone_added.emit(z)
	return z


func _lift(z: Zone) -> void:
	if not z.dead:
		z.dead = true
		zone_gone.emit(z)


func _zone(z: Zone, dt: float) -> void:
	if z.dead:
		return
	z.t += dt
	if z.t < z.delay:
		return
	if not z.landed:
		z.landed = true
		zone_landed.emit(z)
		if z.ours:
			for f in foes.duplicate():
				if f.solid() and f.pos.distance_to(z.pos) < z.r + f.r:
					_damage(f, z.dmg, "boom")
	if not z.ours and hero_pos.distance_to(z.pos) < z.r + 0.12 and safe <= 0.0:
		hurt(z.dmg)
	if z.t > z.delay + z.stay:
		_lift(z)


# --- shots -------------------------------------------------------------------

func fire(at: Vector2, vel: Vector2, dmg: float, kind := "pin", r := 0.16) -> Shot:
	var s := Shot.new()
	s.pos = at
	s.vel = vel
	s.dmg = dmg
	s.kind = kind
	s.r = r
	shots.append(s)
	shot_fired.emit(s)
	return s


## Walks off the page: no fluff, no yarn.
func leave(f: Foe) -> void:
	if not f.dead:
		f.dead = true
		foe_left.emit(f)


func _drop(s: Shot) -> void:
	if not s.dead:
		s.dead = true
		shot_gone.emit(s)


func _shot(s: Shot, dt: float) -> void:
	if s.dead:
		return
	if s.turn != 0.0:
		s.vel = s.vel.rotated(s.turn * dt)
	if s.friend != null:
		if s.target != null and s.target.solid():
			s.vel = (s.target.pos - s.pos).normalized() * s.vel.length()
		for f in foes:
			if f.solid() and f.pos.distance_to(s.pos) < f.r + s.r:
				_drop(s)
				Friends._hit(self, s.friend, f)
				return
	s.pos += s.vel * dt
	s.life -= dt
	var a: Vector2 = Balance.ARENA + Vector2(0.4, 0.4)
	if s.life <= 0.0 or absf(s.pos.x) > a.x or absf(s.pos.y) > a.y:
		_drop(s)
	elif s.friend == null and s.pos.distance_to(hero_pos) < s.r + Balance.HERO.radius * 0.8 and safe <= 0.0:
		_drop(s)
		if s.kind == "web":
			web = 1.3
		hurt(s.dmg)


# --- enemies -----------------------------------------------------------------

func _spread(dt: float) -> void:
	for i in foes.size():
		var f := foes[i]
		for j in range(i + 1, foes.size()):
			var g := foes[j]
			var d := g.pos - f.pos
			var gap := f.r + g.r - d.length()
			if gap > 0.0 and not _flies(f) and not _flies(g):
				var p := (d.normalized() if d.length() > 0.01 else Vector2.RIGHT) * gap * minf(1.0, 9.0 * dt)
				if not f.boss:
					f.pos -= p * (1.0 if g.boss else 0.5)
				if not g.boss:
					g.pos += p * (1.0 if f.boss else 0.5)


func _flies(f: Foe) -> bool:
	return f.kind == "moth" or not f.solid() and f.state != "pop" or Balance.FOES[f.kind].has("fly") and not f.boss


func _foe(f: Foe, dt: float) -> void:
	if f.dead:
		return
	f.t += dt
	f.tick -= dt
	if f.state == "pop":
		if f.t > (1.1 if f.boss else 0.6):
			f.to("walk")
		return
	if f.burn_t > 0.0:
		var before := int(f.burn_t * 2.0)
		f.burn_t -= dt
		if int(f.burn_t * 2.0) != before:
			_damage(f, f.burn * 0.5, "burn")
			if f.dead:
				return
	f.slow_t -= dt
	f.mark_t -= dt
	var k := 1.0 - (f.slow if f.slow_t > 0.0 else 0.0)
	f.pos += f.push * dt
	f.push *= exp(-7.0 * dt)
	var to := hero_pos - f.pos
	var v := Vector2.ZERO
	match f.kind:
		"pompom":
			# hops: moves only while in the air
			var hop := fmod(time * k * 1.7 + f.seed_, 1.0)
			v = to.normalized() * f.speed * (2.0 if hop < 0.55 else 0.0)
		"sock":
			v = to.normalized() * f.speed * (0.7 + 0.6 * sin(time * 5.0 + f.seed_))
		"beetle":
			match f.state:
				"walk":
					v = to.normalized().rotated(sin(time + f.seed_) * 0.8) * f.speed
					if f.t > 1.4 and to.length() < 5.2:
						f.aim = to.normalized()
						f.to("tell")
				"tell":
					f.aim = f.aim.slerp(to.normalized(), minf(1.0, 3.0 * dt)) if f.t < 0.45 else f.aim
					if f.t > 0.75:
						f.to("dash")
				"dash":
					v = f.aim * 9.0
					if f.t > 0.6 or _at_wall(f):
						f.to("rest")
				"rest":
					if f.t > 0.9:
						f.to("walk")
		"spool":
			match f.state:
				"walk":
					var want := 1.0 if to.length() > 4.4 else (-1.0 if to.length() < 3.0 else 0.0)
					v = (to.normalized() * want + to.normalized().orthogonal() * 0.6 * sin(time * 0.8 + f.seed_)) * f.speed
					if f.t > 1.7:
						f.to("tell")
				"tell":
					f.aim = to.normalized()
					if f.t > 0.6:
						for a in ([-0.28, 0.0, 0.28] if level > 1.6 else [0.0]):
							fire(f.pos + f.aim * 0.4, f.aim.rotated(a) * 5.4, f.dmg)
						f.to("walk")
		"moth":
			var a := time * 1.5 + f.seed_
			v = (to.normalized() * 0.75 + Vector2(cos(a * 2.1), sin(a * 1.7)) * 1.0) * f.speed
		"cushion":
			match f.state:
				"walk":
					v = to.normalized() * f.speed
					if f.t > 2.0 and to.length() < 4.2:
						f.to("tell")
				"tell":
					if f.t > 0.8:
						for i in 10:
							fire(f.pos, Vector2.from_angle(TAU * i / 10.0 + f.seed_) * 4.2, f.dmg)
						f.to("rest")
				"rest":
					if f.t > 0.7:
						f.to("walk")
		"tangle":
			v = _tangle(f, to, dt)
		"mothqueen":
			v = _queen(f, to, dt)
		"wolf":
			v = _wolf(f, to, dt)
		_:
			v = Foes.act(self, f, to, dt)
	if f.state in ["tell", "dash"]:
		f.dir = f.aim
	elif to.length() > 0.05:
		f.dir = f.dir.slerp(to.normalized(), minf(1.0, 8.0 * dt)) if absf(f.dir.angle_to(to)) < 3.0 else to.normalized()
	f.pos += v * k * dt
	var lim: Vector2 = Balance.ARENA - Vector2(f.r, f.r) * 0.7
	f.pos = f.pos.clamp(-lim, lim)


func _at_wall(f: Foe) -> bool:
	var lim: Vector2 = Balance.ARENA - Vector2(f.r, f.r) * 0.72
	return absf(f.pos.x) >= lim.x or absf(f.pos.y) >= lim.y


## A boss gets angrier at two thirds and one third of its health.
func _boss_phase(f: Foe, helpers: Array) -> void:
	var want := 0 if f.hp > f.hp_max * 0.66 else (1 if f.hp > f.hp_max * 0.33 else 2)
	if want > f.phase:
		f.phase = want
		boss_phase.emit(f, want)
		for k: String in helpers:
			spawn(k, _free_spot(0.4))


func _tangle(f: Foe, to: Vector2, _dt: float) -> Vector2:
	_boss_phase(f, ["pompom", "pompom", "pompom"])
	match f.state:
		"walk":
			if f.t > 1.3 - f.phase * 0.25:
				f.n += 1
				f.aim = to.normalized()
				f.to("tell" if f.n % 2 == 1 else "puff")
			return to.normalized() * f.speed
		"tell":
			if f.t < 0.55:
				f.aim = to.normalized()
			elif f.t > 0.9:
				f.to("dash")
		"dash":  # rolls and bounces off the edges of the page
			var lim: Vector2 = Balance.ARENA - Vector2(f.r, f.r) * 0.72
			if absf(f.pos.x) >= lim.x and signf(f.aim.x) == signf(f.pos.x):
				f.aim.x *= -1.0
			if absf(f.pos.y) >= lim.y and signf(f.aim.y) == signf(f.pos.y):
				f.aim.y *= -1.0
			if f.t > 1.5 + f.phase * 0.4:
				f.to("rest")
			return f.aim * (7.0 + f.phase * 0.8)
		"puff":
			if f.t > 0.8:
				var n := 9 + f.phase * 3
				for i in n:
					fire(f.pos, Vector2.from_angle(TAU * i / n + f.n) * 3.6, f.dmg * 0.6, "loop", 0.2)
				f.to("rest")
		"rest":
			if f.t > 1.1 - f.phase * 0.2:
				f.to("walk")
	return Vector2.ZERO


func _queen(f: Foe, to: Vector2, _dt: float) -> Vector2:
	_boss_phase(f, ["moth", "moth", "moth"])
	match f.state:
		"walk":
			if f.t > 2.2 - f.phase * 0.3:
				f.n += 1
				f.to(["puff", "tell", "spiral"][f.n % 3])
			var orbit := Vector2.from_angle(time * 0.8) * Vector2(2.4, 2.6)
			return (orbit - f.pos).limit_length(1.0) * f.speed * 1.4
		"puff":  # a ring of dust with one gap to slip through
			if f.t > 0.8:
				var gap := rng.randi() % 16
				for i in 16:
					if (i - gap + 16) % 16 > 2:
						fire(f.pos, Vector2.from_angle(TAU * i / 16.0) * 3.3, f.dmg * 0.6, "dust", 0.2)
				f.to("walk")
		"tell":
			if f.t < 0.5:
				f.aim = to.normalized()
			elif f.t > 0.8:
				f.to("dash")
		"dash":
			if f.t > 0.75 or _at_wall(f):
				f.to("walk")
			return f.aim * 10.0
		"spiral":
			var shot := int(f.t / 0.13)
			if f.t > 0.4 and shot != int((f.t - _dt) / 0.13):
				for i in 2 + (1 if f.phase == 2 else 0):
					var s := fire(f.pos, Vector2.from_angle(f.t * 3.4 + TAU * i / (3 if f.phase == 2 else 2)) * 3.4, f.dmg * 0.55, "dust", 0.18)
					s.turn = 0.35
			if f.t > 2.2:
				f.to("walk")
	return Vector2.ZERO


func _wolf(f: Foe, to: Vector2, _dt: float) -> Vector2:
	_boss_phase(f, ["sock", "beetle"])
	match f.state:
		"walk":
			if f.t > 1.2 - f.phase * 0.2:
				if f.n % 4 == 3:
					f.n += 1
					f.to("puff")
				else:
					f.aim = to.normalized()
					f.to("tell")
			return to.normalized().rotated(0.9 * signf(sin(time * 0.7))) * f.speed
		"tell":
			if f.t < 0.34:
				f.aim = to.normalized()
			elif f.t > 0.6 - f.phase * 0.06:
				f.to("dash")
		"dash":
			if f.t > 0.42 or _at_wall(f):
				f.n += 1
				# cuts come in a row: two, then three when he is angry
				if f.n % 4 < (1 if f.phase == 0 else 3) and f.n % 4 != 0:
					f.to("tell")
				else:
					f.to("rest")
			return f.aim * 12.5
		"puff":  # throws his blades in a fan, twice when angry
			f.aim = to.normalized()
			if f.t > 0.7:
				for i in 5 + f.phase * 2:
					var a := (i - (4 + f.phase * 2) / 2.0) * 0.3
					fire(f.pos + f.aim * 0.6, f.aim.rotated(a) * 5.6, f.dmg * 0.55, "blade", 0.2)
				f.to("rest")
		"rest":
			if f.t > 0.9 - f.phase * 0.15:
				f.to("walk")
	return Vector2.ZERO


# --- playing by itself ---------------------------------------------------------

## A good-enough player: looks at sixteen directions and takes the one that
## keeps clear of everything about to arrive. Used by AUTO and by the bots.
func autopilot(skill := 1.0) -> void:
	var best := Vector2.ZERO
	var low := INF
	var near := _nearest(hero_pos, 99.0, []) if rule != "guard" else Trials.threat(self)
	for i in 17:
		var d := Vector2.ZERO if i == 16 else Vector2.from_angle(TAU * i / 16.0)
		var cost := _danger(hero_pos + d * speed() * 0.28, 0.28) + _danger(hero_pos + d * speed() * 0.6, 0.6) * 0.7 * skill
		if near != null:
			var gap := near.pos.distance_to(hero_pos + d * 1.2)
			cost += absf(gap - (4.2 if near.boss else 3.4)) * 0.22
		var e: Vector2 = Balance.ARENA - (hero_pos + d * 1.2).abs()
		cost += (maxf(0.0, 1.3 - e.x) + maxf(0.0, 1.3 - e.y)) * 0.5
		cost += (d - move).length() * 0.06
		if rule == "stars":
			cost += Trials.pull(self, hero_pos + d * speed() * 0.35)
		if cost < low:
			low = cost
			best = d
	move = move.lerp(best, 0.35)
	if pounce_cd <= 0.0 and safe <= 0.0 and _danger(hero_pos + move * 0.4, 0.12) > 2.2 * (2.0 - skill):
		pounce()


func _danger(p: Vector2, after: float) -> float:
	var c := 0.0
	for f in foes:
		if not f.solid():
			continue
		var q := f.pos
		if f.state == "dash":
			q += f.aim * Foes.dash_speed(f) * after
		else:
			q += (hero_pos - f.pos).normalized() * f.speed * after
		var d := q.distance_to(p) - f.r - 0.35
		c += maxf(0.0, 1.3 - d) ** 2 * 1.6
		if Foes.lane(f):
			var rel := p - f.pos
			var along := rel.dot(f.aim)
			if along > 0.0 and absf(rel.cross(f.aim)) < f.r + 0.55:
				c += 2.0
	for z in zones:
		if not z.ours and z.t + after > z.delay - 0.5:
			c += maxf(0.0, z.r + 0.45 - p.distance_to(z.pos)) * 3.0
	for s in shots:
		if s.friend != null:
			continue
		var d := (s.pos + s.vel * after).distance_to(p) - s.r - 0.3
		c += maxf(0.0, 0.75 - d) ** 2 * 5.0
	return c
