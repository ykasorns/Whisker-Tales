extends Node
# godot --headless --path . res://tests/test.tscn -- --test --save=unit --fresh
var bad := 0
var n := 0
func ok(c: bool, what: String) -> void:
	n += 1
	if not c: bad += 1; print("FAIL ", what)
func _ready() -> void:
	_words(); _assets(); _save(); _old_save(); _knit(); _grow(); _friends(); _away(); _fight(); _zones(); _plan()
	print("%d checks, %d failed" % [n, bad])
	get_tree().quit(1 if bad else 0)
func _words() -> void:
	for k: String in T.W:
		ok(T.W[k].size() == 2 and T.W[k][0] != "" and T.W[k][1] != "", "words " + k)
		ok(T.W[k][0].count("%") == T.W[k][1].count("%"), "placeholders " + k)
	for p: String in Balance.PERKS: ok(T.W.has("p_" + p) and T.W.has("p_" + p + "_d"), "perk words " + p)
	for p: String in Balance.SEWING: ok(T.W.has("w_" + p) and T.W.has("w_" + p + "_d"), "sewing words " + p)
	for s: String in Balance.SLOTS:
		for i in 5: ok(T.W.has(s + str(i)), "gear words " + s + str(i))
	for c: Dictionary in Balance.CHAPTERS: ok(T.W.has(c.id) and T.W.has(c.boss), "chapter words")
func _assets() -> void:
	for p: String in Balance.PERKS: ok(ResourceLoader.exists("res://assets/icons/%s.png" % Balance.PERKS[p].icon), "icon " + p)
	for s: String in Balance.SLOTS:
		for i in 5: ok(Kit.gear_icon(s, i) != null, "gear icon " + s)
	for f: String in Balance.FOES: ok(ResourceLoader.exists("res://models/%s.glb" % f) and Arena.FLUFF.has(f), "model " + f)
	for a in ["throw", "hit0", "hit5", "snap0", "snap2", "pounce", "hurt", "pop", "sprout", "shoot", "boom", "yarn", "tap", "page", "patch", "knit", "reveal0", "reveal4", "win", "lose", "boss", "purr"]: ok(ResourceLoader.exists("res://assets/audio/%s.wav" % a), "sound " + a)
	for a in ["home", "meadow", "attic", "winter", "boss"]: ok(ResourceLoader.exists("res://assets/audio/%s.ogg" % a), "music " + a)
func _save() -> void:
	Save.data.yarn = 123; Save.data.gear = {"hat2": [3, 1]}; Save.data.worn = {"hat": 2}; Save.data.best[0] = 5; Save.data.quilt = {"y_quick": 2}; Save.data.friends = {"owl": 4}; Save.data.with = ["owl"]
	Save.write(); Save.data = {}; Save.read()
	ok(Save.data.yarn == 123 and Save.level("hat2") == 3 and Save.spare("hat2") == 1 and Save.worn("hat") == 2 and int(Save.data.best[0]) == 5, "save comes back")
	ok(typeof(Save.data.quilt.y_quick) == TYPE_INT and Save.friend("owl") == 4 and Save.data.with == ["owl"], "quilt and friends come back whole")
	Save.data.yarn = 200; Save.write()
	var f := FileAccess.open(Save.PATH, FileAccess.WRITE); f.store_string('{"yarn": 9'); f.close()
	Save.read(); ok(Save.data.yarn == 123, "broken save falls back to the last good copy")
	Save.data.carry = 40; Save.write(); Save.read(); ok(Save.data.yarn == 163 and Save.data.carry == 0 and Save.data.runs == 1, "yarn of a cut-off run comes home")
	Save.data = Save.fresh(); Save.data.carry = 3; Save.write(); Save.read(); ok(Save.data.yarn == Balance.knit_cost(0), "the first run always pays for the first hat")
	Save.data.knits = 0
	Save.data.knits = 9; Save.data.yarn = 5000; Save.write(); Save.read(); var kr := RandomNumberGenerator.new(); ok(not Save.knit(kr).is_empty() and Save.data.knits == 10, "knitting works after a restart")
	for junk in ['[]', '{"yarn":"x","gear":5,"best":[1],"won":null,"sfx":1,"friends":{"dog":2,"owl":"x"},"with":[3,"dog"],"quilt":{"zz":1},"open":99}', '']:
		for e in ["", ".old"]:
			f = FileAccess.open(Save.PATH + e, FileAccess.WRITE); f.store_string(junk); f.close()
		Save.read(); ok(Save.data.yarn == 0 and Save.data.gear is Dictionary and Save.data.best.size() == 10 and Save.data.won.size() == 10 and Save.data.friends.is_empty() and Save.data.with.is_empty() and Save.data.quilt.is_empty() and int(Save.data.open) <= 10, "junk save: " + junk)
		Save.stats()
func _old_save() -> void:
	# a real version 1 file: chapter 3 won, Endless open (open = 4 back then)
	for e in [".old", ".new"]: DirAccess.remove_absolute(Save.PATH + e)
	var f := FileAccess.open(Save.PATH, FileAccess.WRITE)
	f.store_string('{"v":1,"yarn":321,"buttons":7,"gear":{"hat1":[2,1],"scarf0":[1,0]},"worn":{"hat":1,"scarf":0},"sewing":{"heart":3},"knits":9,"open":4,"best":[8,8,8],"won":[3,1,1],"endless":17,"runs":22,"carry":0,"seen":{"tap":true},"last":1700000000,"music":0.7,"sfx":0.9,"buzz":true,"calm":false,"lang":"th","auto":false}'); f.close()
	Save.read()
	ok(Save.data.yarn == 321 and Save.data.buttons == 7 and Save.level("hat1") == 2 and Save.data.sewing.heart == 3 and Save.data.endless == 17, "old save keeps everything")
	ok(Save.data.best == [8, 8, 8, 0, 0, 0, 0, 0, 0, 0] and Save.data.won == [3, 1, 1, 0, 0, 0, 0, 0, 0, 0], "old save keeps its chapters")
	ok(Save.is_open(3) and not Save.is_open(4) and Save.is_open(Balance.ENDLESS), "chapter 4 opens for whoever beat chapter 3, Endless stays open")
	ok(Save.friend("chick") == 1 and Save.friend("mouse") == 1 and Save.friend("seal") == 1 and Save.data.with.size() == 1, "old bosses bring their friends home")
	ok(int(Save.data.lv) > 1 and Save.stitches() == int(Save.data.lv) - 1, "pages read before count as experience")
	var lv: int = Save.data.lv; Save.write(); Save.read(); ok(Save.data.lv == lv and Save.data.v == 2, "and only once")
func _grow() -> void:
	Save.data = Save.fresh()
	ok(Save.stitches() == 0 and not Save.learn("y_quick"), "no stitch, no patch")
	ok(Save.gain(Balance.level_cost(1) + 1) == 1 and Save.data.lv == 2 and Save.data.xp == 1 and Save.stitches() == 1, "level up")
	ok(not Save.learn("y_open") and Save.learn("y_quick") and Save.learn("y_open") == false, "top patch first, one stitch each")
	var was: float = Save.stats().hp; Save.gain(9999999); ok(Save.data.lv == Balance.LEVEL_MAX and Save.stats().hp > was * 1.5, "level counts")
	for i in 100:
		for id: String in Balance.SKILLS: Save.learn(id)
	ok(Save.stitches() == 0, "every stitch finds a place")
	for id: String in Balance.SKILLS: ok(Save.skill(id) == Balance.SKILLS[id].max, "patch full " + id)
	Save.unpick(); ok(Save.stitches() == 27, "unpicking gives all stitches back")
func _friends() -> void:
	Save.data = Save.fresh()
	ok(Save.meet("chick") and not Save.meet("chick") and Save.data.with == ["chick"], "a friend comes home once and tags along")
	Save.meet("mouse"); ok(Save.data.with == ["chick"], "room for one"); Save.walk_with("mouse"); ok(Save.data.with == ["mouse"], "swap"); Save.walk_with("mouse"); ok(Save.data.with == [], "rest"); Save.walk_with("owl"); ok(Save.data.with == [], "cannot take who is still lost")
	for id in ["seal", "turtle", "piglet"]: Save.meet(id)
	Save.data.with = []; Save.walk_with("seal"); Save.walk_with("chick"); Save.walk_with("turtle"); ok(Save.data.with == ["chick", "turtle"], "five friends: room for two")
	ok(not Save.feed("chick"), "no yarn, no treat"); Save.data.yarn = 30; ok(Save.feed("chick") and Save.friend("chick") == 2 and Save.data.yarn == 0, "feeding")
	Save.data.yarn = 999999
	for i in 30: Save.feed("chick")
	ok(Save.friend("chick") == Balance.PET_MAX, "friends stop growing")
	# every friend, small and grown, does its trick and shortens or eases a fight
	for id: String in Balance.PETS:
		for lv in [1, 10]:
			var f := Fight.new(); f.setup({"hp": 500.0, "damage": 10.0, "snap": 9.0, "crit": 0.0, "speed": 4.6, "friends": [{"id": id, "lv": lv}]}, {}, 200.0, [["spool", "pompom", "beetle"], ["cushion", "spool"], ["sock", "pompom", "pompom"]], 2.0, 1.0, 4)
			var n := [0, 0]
			f.friend_acted.connect(func(_p: Fight.Friend, _a: Vector2, _r: float) -> void: n[0] += 1)
			f.foe_hit.connect(func(_e: Fight.Foe, _a: float, k: String) -> void: n[1] += 1 if k in ["friend", "boom", "burn"] else 0)
			while not f.over and f.time < 120: f.autopilot(); f.step(1.0 / 60.0)
			ok(f.over and n[0] + n[1] > 0 and f.friends[0].pos.is_finite(), "friend %s lv %d did something" % [id, lv])
func _knit() -> void:
	Save.data = Save.fresh(); var r := RandomNumberGenerator.new(); r.seed = 3
	ok(Save.knit(r).is_empty(), "no yarn, no knitting")
	Save.data.yarn = 20; var g := Save.knit(r)
	ok(g.id == "hat1" and Save.data.yarn == 0 and Save.worn("hat") == 1, "first knit is a hat, worn at once")
	var seen := {}
	for i in 1500:
		Save.data.yarn = 1000; g = Save.knit(r); seen[g.id] = true
	ok(seen.size() == 20, "every item can be knitted (%d)" % seen.size())
	var s := Save.stats(); ok(s.hp > 150 and s.damage > 15 and s.crit <= 0.6, "gear counts: %s" % s)
	Save.data = Save.fresh(); Save.data.buttons = 1; ok(Save.sew("heart") and not Save.sew("heart") and Save.stats().hp == 108, "sewing")
func _away() -> void:
	Save.data = Save.fresh(); Save.data.runs = 1; Save.data.last = 100000
	ok(Save.away_yarn(100000 + 3600) == 12, "one hour away"); ok(Save.away_yarn(100000 + 999999) == 96, "eight hours at most"); ok(Save.away_yarn(5) == 0, "clock turned back gives nothing")
func _fight() -> void:
	# every kind of enemy with every patch at full rank: always ends, nothing leaves the page, no broken numbers
	var all := {}
	for p: String in Balance.PERKS: all[p] = Balance.PERKS[p].max
	for kind: String in Balance.FOES:
		for perks: Dictionary in [{}, all]:
			var f := Fight.new(); f.setup({"hp": 9999.0, "damage": 10.0, "snap": 9.0, "crit": 0.1, "speed": 4.6}, perks, 9999.0, [[kind, kind]], 1.0, 1.0, 5)
			var out := [false]
			while not f.over and f.time < 240:
				f.autopilot(); f.step(1.0 / 60.0)
				if absf(f.hero_pos.x) > Balance.ARENA.x or absf(f.hero_pos.y) > Balance.ARENA.y or not is_finite(f.hp): out[0] = true
				for e in f.foes:
					if absf(e.pos.x) > Balance.ARENA.x + .5 or absf(e.pos.y) > Balance.ARENA.y + .5 or not is_finite(e.hp + e.pos.x + e.pos.y): out[0] = true
			ok(f.over and not out[0], "fight against %s (%d patches) t=%.0f" % [kind, perks.size(), f.time])
	var f := Fight.new(); f.setup({"hp": 10.0, "damage": 1.0, "snap": 1.0, "crit": 0.0, "speed": 4.6}, {"lives": 1}, 10.0, [["pompom"]], 1.0, 1.0, 5)
	f.hurt(99); ok(not f.over and f.hp == 5, "nine lives"); f.safe = 0; f.hurt(99); ok(f.over and f.hp == 0, "only once")
func _zones() -> void:
	var f := Fight.new(); f.setup({"hp": 100.0, "damage": 1.0, "snap": 1.0, "crit": 0.0, "speed": 4.6}, {}, 100.0, [["pompom"]], 1.0, 1.0, 5)
	var z := f.zone(f.hero_pos, 1.0, 0.5, 0.1, 10.0, "lob")
	for i in 20: f._zone(z, 1.0 / 60.0)
	ok(f.hp == 100, "a circle warns first")
	for i in 20: f._zone(z, 1.0 / 60.0)
	ok(f.hp == 90 and z.dead, "then hurts once and goes")
	f.safe = 0; f.shield = 1; f.hurt(50); ok(f.hp == 90 and f.shield == 0, "a shield takes the hit")
	var s := f.spawn("snail", Vector2.ZERO); s.to("walk"); var h := s.hp; f._damage(s, 10, "hit"); ok(is_equal_approx(h - s.hp, 3), "the shell turns the yarn away"); f._damage(s, 10, "snap"); ok(is_equal_approx(h - s.hp, 13), "a snap cracks it")
	for d: Dictionary in Balance.CHAPTERS: ok(Balance.PETS.has(d.friend) and Balance.FOES.has(d.boss) and d.foes.all(func(k: String) -> bool: return Balance.FOES.has(k)), "chapter data " + d.id)
func _plan() -> void:
	for c in 10:
		var p := RunPlan.new(); p.start(c, Save.stats(), false, 7)
		for i in Balance.PAGES:
			p.page = i; ok(p.waves().size() > 0 and not p.waves()[0].is_empty(), "waves")
		ok(p.is_boss() and p.last_page() and p.waves() == [[Balance.CHAPTERS[c].boss]], "boss page")
	var e := RunPlan.new(); e.start(0, Save.stats(), true, 7); e.page = 23; ok(e.is_boss() and not e.last_page() and e.world() == 2, "endless goes on"); e.worlds = 10; e.page = 79; ok(e.world() == 9 and is_finite(e.level()), "endless walks through all ten"); e.page = 800; ok(is_finite(e.level()) and not e.waves().is_empty(), "and never breaks")
	for i in 60:
		for id in e.perk_choices(1): e.take(id)
	ok(e.perk_choices().is_empty(), "patches run out")
