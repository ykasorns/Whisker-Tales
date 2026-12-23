extends Node
# godot --headless --path . res://tests/test.tscn -- --test --save=unit --fresh
var bad := 0
var state := ""
var n := 0
func ok(c: bool, what: String) -> void:
	n += 1
	if not c: bad += 1; print("FAIL ", what)
func _ready() -> void:
	_words(); _assets(); _save(); _old_save(); _knit(); _grow(); _friends(); _away(); _fight(); _zones(); _plan(); _daily(); _dungeons(); _goods(); _orders(); _stand_up(); await _clips(); await _google()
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
	for id: String in Balance.PETS: ok(T.W.has(id) and T.W.has(id + "_d") and T.W.has(id + "_5"), "friend words " + id)
	for id: String in Balance.SKILLS: ok(T.W.has(id) and T.W.has(id + "_d"), "skill words " + id)
	for id: String in Balance.GOODS: ok(T.W.has("g_" + id), "shop words " + id)
	for id: String in Balance.TRIALS: ok(T.W.has(id) and T.W.has(id + "_d") and T.W.has(id + "_go") and T.W.has("goods_" + Balance.TRIALS[id].gives), "dungeon words " + id)
func _assets() -> void:
	for p: String in Balance.PERKS: ok(ResourceLoader.exists("res://assets/icons/%s.png" % Balance.PERKS[p].icon), "icon " + p)
	for s: String in Balance.SLOTS:
		for i in 5: ok(Kit.gear_icon(s, i) != null, "gear icon " + s)
	for f: String in Balance.FOES: ok(ResourceLoader.exists("res://models/%s.glb" % f) and Arena.FLUFF.has(f), "model " + f)
	for a in ["throw", "hit0", "hit5", "snap0", "snap2", "pounce", "hurt", "pop", "sprout", "shoot", "boom", "yarn", "tap", "page", "patch", "knit", "reveal0", "reveal4", "win", "lose", "boss", "purr", "shield", "friend", "land", "level", "munch"]: ok(ResourceLoader.exists("res://assets/audio/%s.wav" % a), "sound " + a)
	for a in ["home", "meadow", "attic", "winter", "boss", "beach", "bakery", "hollow", "toybox", "desert", "sky", "stars", "last", "daily"]: ok(ResourceLoader.exists("res://assets/audio/%s.ogg" % a), "music " + a)
	for id: String in Arena.CLOTH:
		ok(ResourceLoader.exists("res://assets/ground/%s.webp" % id), "ground " + id)
		for p: String in Arena.CLOTH[id].props: ok(ResourceLoader.exists("res://models/%s.glb" % p), "prop " + p)
	for c: Dictionary in Balance.CHAPTERS: ok(Kit.icon(c.boss) != null and Kit.icon(c.friend) != null, "faces " + c.id)
	for id: String in Balance.TRIALS: ok(Arena.CLOTH.has(id) and Kit.icon(DungeonScreen.FACES[id]) != null and Kit.icon(DungeonScreen.ICONS[Balance.TRIALS[id].gives]) != null, "dungeon pictures " + id)
	for id: String in Balance.SKINS: ok(Balance.GOODS.has(id) and ResourceLoader.exists("res://models/%s.glb" % Balance.SKINS[id].hat), "outfit " + id)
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
	for junk in ['[]', '{"yarn":"x","gear":5,"best":[1],"won":null,"sfx":1,"friends":{"dog":2,"owl":"x"},"with":[3,"dog"],"quilt":{"zz":1},"open":99,"daily":{"day":"x","cave":[1]},"trials":{"cave":[9,"x"],"zz":[1],"vault":3},"pend":{"id":"cave"},"treats":"q","owned":{"noads":"x","zz":1},"receipts":[4],"skin":"sakura","baskets":-5,"meals":"many"}', '']:
		for e in ["", ".old"]:
			f = FileAccess.open(Save.PATH + e, FileAccess.WRITE); f.store_string(junk); f.close()
		Save.read(); ok(Save.data.yarn == 0 and Save.data.gear is Dictionary and Save.data.best.size() == 10 and Save.data.won.size() == 10 and Save.data.friends.is_empty() and Save.data.with.is_empty() and Save.data.quilt.is_empty() and int(Save.data.open) <= 10 and Save.data.owned.is_empty() and Save.data.receipts.is_empty() and Save.data.skin == "" and Save.data.baskets == 0 and Save.data.meals == 0, "junk save: " + junk)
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
	ok(not Save.feed("chick"), "no treats, no feeding"); Save.data.treats = 3; ok(Save.feed("chick") and Save.friend("chick") == 2 and Save.data.treats == 0, "feeding")
	Save.data.treats = 999999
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
func _daily() -> void:
	Save.data = Save.fresh()
	ok(not Save.trial_enter("cave", 1, 100), "closed until the first boss is beaten"); Save.data.won[0] = 1
	for i in 3: ok(Save.trial_left("cave", 100) == 3 - i and Save.trial_enter("cave", 1, 100), "three runs a day"); Save.trial_finish("cave", 1, 0)
	ok(not Save.trial_enter("cave", 1, 100) and Save.trial_left("vault", 100) == 3, "then it is over, the others are not touched")
	ok(Save.trial_left("cave", 99) == 0, "a flight west gives nothing"); ok(Save.trial_left("cave", 101) == 3, "a new day does"); ok(Save.trial_left("cave", 50) == 3, "a clock that was wrong locks nobody out")
	ok(not Save.trial_enter("cave", 2, 101), "level 2 is shut")
	Save.data.yarn = 0; Save.trial_enter("cave", 1, 101); var g := Save.trial_finish("cave", 1, Balance.TRIALS.cave.goals[1])
	ok(g.stars == 2 and g.opened and Save.trial_top("cave") == 2 and g.pay > 0 and Save.data.yarn == g.pay, "two stars pay and open the next level")
	ok(Save.trial_sweep("cave", 1, 101).is_empty(), "no collecting before three stars"); Save.trial_enter("cave", 1, 101); Save.trial_finish("cave", 1, 9999); ok(Save.data.yarn == g.pay + Balance.trial_full("cave", 1), "pay stops at the full pay")
	g = Save.trial_sweep("cave", 1, 101); ok(g.pay == Balance.trial_full("cave", 1) and Save.trial_left("cave", 101) == 0 and Save.trial_sweep("cave", 1, 101).is_empty(), "collecting costs a run")
	for q: Array in [["vault", "buttons"], ["picnic", "treats"], ["meteor", "xp"]]:
		var was: int = Save.data[q[1]]; Save.trial_enter(q[0], 1, 101); g = Save.trial_finish(q[0], 1, 10); ok(g.gives == q[1] and (int(Save.data[q[1]]) > was or g.ups > 0), "goods of " + q[0])
	var c: Array = [Save.data.best.duplicate(), Save.data.won.duplicate(), Save.data.open, Save.data.runs]; Save.trial_enter("vault", 1, 102); Save.trial_finish("vault", 1, 100); ok(c == [Save.data.best, Save.data.won, Save.data.open, Save.data.runs], "chapters are left alone")
	# closed in the middle
	Save.trial_enter("cave", 1, 102); Save.data.pend.score = Balance.TRIALS.cave.goals[2]; var y: int = Save.data.yarn; Save.write(); Save.read(); ok(Save.data.yarn == y + Balance.trial_full("cave", 1) and Save.data.pend.is_empty() and Save.trial_left("cave", 102) == 2, "closed inside: paid, and only once"); Save.read(); ok(Save.data.yarn == y + Balance.trial_full("cave", 1), "really once")
	ok(typeof(Save.data.trials.cave[0]) == TYPE_INT and Save.trial_best("cave", 1) == 3 and typeof(Save.data.daily.day) == TYPE_INT, "stars come back whole")
	for id: String in Balance.TRIALS:
		var last := 0
		for t in 10: ok(Balance.trial_full(id, t + 1) > last, "deeper pays more"); last = Balance.trial_full(id, t + 1)
		var seen := {}
		for d in 30:
			var p := Balance.trial_perks(id, d); ok(p.size() == 3 and p == Balance.trial_perks(id, d), "patches of the day"); seen[str(p)] = true
		ok(seen.size() > 1 or Balance.TRIALS[id].pool.size() == 3, "other days, other patches")
func _dungeons() -> void:
	for id: String in Balance.TRIALS:
		for t in [1, 10]:
			var p := RunPlan.new(); p.start_trial(id, t, {"hp": 9999.0, "damage": 14.0, "snap": 14.0, "crit": 0.1, "speed": 4.6, "skills": {}, "friends": [{"id": "owl", "lv": 5}, {"id": "starfox", "lv": 5}]}, 5, 3)
			var f := p.make_fight(); var bad_ := false; var ends := [0]; f.ended.connect(func(_w: bool) -> void: ends[0] += 1)
			while not f.over and f.time < 100:
				f.autopilot(); f.step(1.0 / 60.0)
				if f.basket < 0 or f.basket > Balance.PICNIC or f.foes.size() > 40: bad_ = true
				for e in f.foes:
					if absf(e.pos.x) > Balance.ARENA.x + .5 or absf(e.pos.y) > Balance.ARENA.y + .5 or not is_finite(e.hp + e.pos.x + e.pos.y): bad_ = true
			ok(f.over and ends[0] == 1 and not bad_ and f.time <= f.limit + 0.1 and Trials.result(f) >= 0, "dungeon %s level %d t=%.0f score %d" % [id, t, f.time, Trials.result(f)])
			ok(p.last_page() and not p.is_boss() and not p.is_treasure(), "one round only")
	var p2 := RunPlan.new(); p2.start_trial("picnic", 1, {"hp": 100.0, "damage": 0.0, "snap": 0.0, "crit": 0.0, "speed": 4.6}, 5, 3); var g := p2.make_fight(); g.safe = 999.0
	while not g.over: g.step(1.0 / 60.0)
	ok(g.basket == 0 and Trials.result(g) == 0, "nobody guards: the ants take it all")
	var a := Fight.new(); a.setup({"hp": 100.0, "damage": 1.0, "snap": 1.0, "crit": 0.0, "speed": 4.6}, {}, 100.0, [], 1.0, 1.0, 5); Trials.begin(a, "picnic", 1); var e := a.spawn("ant", Vector2(0.5, 0)); e.to("walk"); Trials.thief(a, e, Vector2.UP); ok(e.state == "carry" and a.basket == Balance.PICNIC - 1, "an ant takes one"); a._damage(e, 9999, "hit"); ok(a.basket == Balance.PICNIC, "beaten, it gives it back")
	var early := Fight.new(); early.setup({"hp": 100.0, "damage": 1.0, "snap": 1.0, "crit": 0.0, "speed": 4.6}, {}, 100.0, [], 1.0, 1.0, 5); Trials.begin(early, "picnic", 1)
	ok(Trials.result(early) == 0, "leaving the picnic at once pays nothing"); early.step(1.0 / 60.0); ok(Trials.result(early) == 0, "nor a moment later")
	early.clock = early.limit / 2.0; ok(Trials.result(early) == Balance.PICNIC / 2, "half the time, half the cookies")
	# a save from before the dungeons
	var old := Save.fresh(); for k in ["treats", "daily", "trials", "pend"]: old.erase(k)
	old.yarn = 77; old.won[0] = 1; old.friends = {"chick": 3}
	var o := FileAccess.open(Save.PATH, FileAccess.WRITE); o.store_string(JSON.stringify(old)); o.close(); Save.read()
	ok(Save.data.yarn == 77 and Save.data.treats == 0 and Save.data.pend.is_empty() and Save.friend("chick") == 3 and Save.trial_left("cave", Save.today()) == 3 and Save.trials_open(), "an older save gets the dungeons and loses nothing")
func _goods() -> void:
	Save.data = Save.fresh()
	ok(not Save.shop_open() and Save.baskets_left() == 0 and not Save.can_buy("basket_l"), "shut before the first boss"); Save.data.won[0] = 4
	ok(Save.shop_open() and Save.baskets_left() == 1 and Save.can_buy("basket_s"), "one chapter, one basket, however often it was won")
	for id: String in Balance.GOODS:
		var g: Dictionary = Balance.GOODS[id]; ok(not g.has("yarn") and not g.has("xp"), "no luck and no levels for sale: " + id)
	var s0: Dictionary = Save.stats()
	ok(Save.deliver("a", "basket_l") and Save.data.buttons == 40 and Save.data.treats == 80 and Save.baskets_left() == 0 and not Save.can_buy("basket_s"), "a basket")
	ok(not Save.deliver("a", "basket_l") and Save.data.buttons == 40, "the same receipt pays once"); ok(Save.deliver("b", "basket_s") and Save.data.buttons == 50 and Save.baskets_left() == 0, "paid is paid, even past the limit"); ok(not Save.deliver("c", "nothing"), "unknown goods")
	Save.data.won[1] = 1; ok(Save.baskets_left() == 0, "the extra one counts"); Save.data.won[2] = 1; ok(Save.baskets_left() == 1, "a new chapter, a new basket")
	ok(Save.can_buy("welcome") and Save.deliver("w", "welcome") and not Save.can_buy("welcome") and Save.data.buttons == 75 and Save.data.treats == 150, "welcome, once")
	ok(Save.can_buy("sakura") and Save.deliver("s", "sakura") and not Save.can_buy("sakura") and Save.data.skin == "", "an outfit goes into the drawer")
	Save.put_on("night"); ok(Save.data.skin == "", "not yours"); Save.put_on("sakura"); ok(Save.data.skin == "sakura" and Save.look().hat == "hat_sakura" and Save.look().has("friends") and Save.stats() == s0, "worn, and no stronger for it"); Save.put_on(""); ok(not Save.look().has("dye"), "and off again"); Save.put_on("sakura")
	ok(Save.deliver("l", "lunch") and Save.data.meals == 30 and not Save.can_buy("lunch"), "thirty lunches, no second box yet")
	var b: int = Save.data.buttons; ok(Save.eat(500) and Save.data.buttons == b + 4 and not Save.eat(500) and not Save.eat(499) and Save.eat(501), "one a day")
	ok(Save.data.meals == 28 and Save.meal_ready(700) and Save.meal_ready(300), "days away cost nothing, a wrong clock locks nobody out")
	for i in 28: Save.eat(1000 + i)
	ok(Save.data.meals == 0 and Save.data.buttons == b + 120 and Save.can_buy("lunch") and not Save.eat(2000), "empty after thirty")
	Save.write(); Save.read(); ok(Save.owns("sakura") and Save.data.skin == "sakura" and not Save.deliver("w", "welcome") and Save.data.baskets == 2 and typeof(Save.data.owned.sakura) == TYPE_INT, "all of it comes back after a restart")
	# clips
	Save.data.daily = {}; ok(Save.trial_left("cave", 50) == 3, "three runs")
	for i in 3: Save.trial_enter("cave", 1, 50); Save.trial_finish("cave", 1, 0)
	ok(Save.trial_left("cave", 50) == 0 and Save.clip_used("cave", 50) and Save.trial_left("cave", 50) == 1 and Save.trial_left("vault", 50) == 3, "one more run, only here"); ok(not Save.clip_used("cave", 50), "once a day")
	Save.trial_enter("cave", 1, 50); Save.trial_finish("cave", 1, 0); ok(Save.trial_left("cave", 50) == 0 and Save.trial_left("cave", 51) == 3 and Save.clips_left("cave", 51) == 1, "tomorrow is a new day")
	for i in 3: ok(Save.clip_used("revive", 51), "clip %d" % i)
	ok(not Save.clip_used("revive", 51) and Save.clips_left("yarn", 51) == 3 and Save.trial_left("cave", 51) == 3, "every spot counts for itself")
func _orders() -> void:
	ok(not Shop.sells() and Shop.offer("yarn") == "" and Shop.store == null, "without a store there is no shop and no clip")
	Save.data = Save.fresh(); Save.data.won[0] = 1; Save.data.runs = 2; Save.data.won[1] = 1
	var st: Node = load("res://scripts/test_store.gd").new(); st.hands_off = true; Shop.add_child(st); st.book = []; Shop.store = st; Shop.ads = st; st.paid.connect(Shop._on_paid); st.refused.connect(func(_i: String) -> void: Shop.busy = false)
	Shop.buy("basket_l"); ok(Save.data.buttons == 40 and st.orders().is_empty() and not Shop.busy, "bought, handed over, used up")
	st.says = false; Shop.buy("noads"); ok(not Save.owns("noads") and not Shop.busy, "changed their mind"); st.says = true
	Shop.buy("noads"); ok(Save.owns("noads") and st.orders().size() == 1, "kept for good"); Shop.buy("noads"); ok(st.orders().size() == 1, "not twice")
	st.book.append(["cut", "basket_s", false]); ok(Shop.restore() == 1 and Save.data.buttons == 50 and st.orders().size() == 1, "paid but cut off before it arrived"); st.book.append(["cut", "basket_s", false]); ok(Shop.restore() == 0 and Save.data.buttons == 50 and st.orders().size() == 1, "known already: only finished again")
	Save.data = Save.fresh(); ok(Shop.restore() == 1 and Save.owns("noads"), "a new phone gets the ad-free tale back"); ok(Shop.offer("yarn") == "", "nothing in the very first run")
	Save.data.runs = 1; ok(Shop.offer("yarn") == "free", "ad-free: just take it"); Save.data.owned = {}; ok(Shop.offer("yarn") == "clip", "or watch")
func _clips() -> void:
	var st: Node = Shop.store
	st.says = false; ok(not await Shop.claim("yarn") and Save.clips_left("yarn", Save.today()) == 3, "closed early: nothing won, nothing used"); st.says = true
	for i in 3: ok(await Shop.claim("yarn"), "watched")
	ok(not await Shop.claim("yarn") and Shop.offer("yarn") == "", "three a day"); Shop.store = null; Shop.ads = null; Shop.gifts = true; ok(Shop.offer("away") == "free" and not Shop.sells(), "on the web: free, and no shop"); Shop.gifts = false; st.queue_free()
func _stand_up() -> void:
	var p := RunPlan.new(); p.start(0, {"hp": 100.0, "damage": 10.0, "snap": 9.0, "crit": 0.0, "speed": 4.6}, false, 5); p.page = 7
	var f := p.make_fight(); var ends := [0]; f.ended.connect(func(_w: bool) -> void: ends[0] += 1)
	for i in 200: f.step(1.0 / 60.0)
	f.stand_up(); ok(not f.over and ends[0] == 0, "nothing to stand up from"); var n := f.foes.size(); f.safe = 0.0; f.hurt(9999.0); p.after(f); ok(f.over and ends[0] == 1 and p.hp == 0.0, "down")
	f.stand_up(); ok(not f.over and f.hp == 50.0 and f.safe > 1.0 and f.foes.size() == n and not f.revived, "up again with half, nine lives still unused")
	var t := f.time
	while not f.over and f.time < 200.0: f.autopilot(); f.step(1.0 / 60.0)
	ok(f.over and f.time > t and ends[0] == 2, "and the fight goes on to an end")

## Google's side played by a puppet: what the game does must not depend on a phone being there.
class FakeAds:
	extends Object
	signal on_initialization_complete(d: Dictionary)
	signal on_consent_info_updated_success
	signal on_consent_info_updated_failure(e: Dictionary)
	signal on_consent_form_load_success_listener(id: int)
	signal on_consent_form_load_failure_listener(e: Dictionary)
	signal on_consent_form_dismissed(id: int, e: Dictionary)
	signal on_rewarded_ad_loaded(id: int)
	signal on_rewarded_ad_failed_to_load(id: int, e: Dictionary)
	signal on_rewarded_ad_showed_full_screen_content(id: int)
	signal on_rewarded_ad_user_earned_reward(id: int, d: Dictionary)
	signal on_rewarded_ad_dismissed_full_screen_content(id: int)
	signal on_rewarded_ad_failed_to_show_full_screen_content(id: int, e: Dictionary)
	var status := 1
	var uid := 0
	var asked := 0
	var forms := 0
	var begun := 0
	var plan := "watched"
	var request := {}
	var rules := {}
	var muted := false
	func update(_d: Dictionary) -> void:
		asked += 1
		if plan == "offline": on_consent_info_updated_failure.emit({"code": 2})
		else: on_consent_info_updated_success.emit()
	func get_consent_status() -> int: return status
	func get_is_consent_form_available() -> bool: return true
	func get_privacy_options_requirement_status() -> int: return 2 if status == 3 else 1
	func load_consent_form() -> void: on_consent_form_load_success_listener.emit(4)
	func initialize() -> void: begun += 1; on_initialization_complete.emit({})
	func set_publisher_first_party_id_enabled(_b: bool) -> void: pass
	func set_request_configuration(d: Dictionary, _ids: Array) -> void: rules = d
	func create() -> int: uid += 1; return uid
	func load(_unit: String, d: Dictionary, _w: Array, id: int) -> void:
		request = d
		if plan == "offline": on_rewarded_ad_failed_to_load.emit(id, {"code": 2})
		else: on_rewarded_ad_loaded.emit(id)
	func destroy(_id: int) -> void: pass
	func show(id: int) -> void:
		if id == 4 and status == 2: forms += 1; status = 3; on_consent_form_dismissed.emit(id, {}); return
		muted = AudioServer.is_bus_mute(0)
		if plan == "never": return
		if plan == "broken": on_rewarded_ad_failed_to_show_full_screen_content.emit(id, {"code": 1}); return
		on_rewarded_ad_showed_full_screen_content.emit(id)
		if plan == "watched": on_rewarded_ad_user_earned_reward.emit(id, {})
		on_rewarded_ad_dismissed_full_screen_content.emit(id)
		if plan == "late": Engine.get_main_loop().create_timer(0.3).timeout.connect(func() -> void: on_rewarded_ad_user_earned_reward.emit(id, {}))
func _frames() -> void:
	for i in 5: await get_tree().process_frame
func _google() -> void:
	ok(not Shop.Google.here(), "no Google on this machine")
	var g := FakeAds.new(); var names := ["PoingGodotAdMob", "PoingGodotAdMobRewardedAd", "PoingGodotAdMobConsentInformation", "PoingGodotAdMobUserMessagingPlatform"]
	for s: String in names: Engine.register_singleton(s, g)
	Save.data = Save.fresh(); Shop.gifts = false; Shop.store = null
	var a: Node = Shop.Google.new(); Shop.add_child(a); Shop.ads = a
	Shop.wake(); await _frames(); ok(g.asked == 0 and Shop.offer("yarn") == "", "nobody is asked before the first run")
	Save.data.runs = 1; Shop.wake(); await _frames()
	ok(g.asked == 1 and g.begun == 1 and Shop.offer("yarn") == "clip", "then a clip is waiting")
	ok(g.request.extras.npa == "1" and g.rules.max_ad_content_rating == "G", "calm ads only")
	ok(await Shop.claim("yarn") and g.muted and not AudioServer.is_bus_mute(0) and not Shop.busy, "watched, and the game kept quiet")
	await _frames(); ok(Shop.offer("yarn") == "clip", "the next clip is loaded")
	g.plan = "early"; ok(not await Shop.claim("yarn") and Save.clips_left("yarn", Save.today()) == 2, "closed early: nothing")
	await _frames(); g.plan = "late"; ok(await Shop.claim("yarn"), "a reward told late still counts")
	await _frames(); g.plan = "broken"; ok(not await Shop.claim("away") and not Shop.busy, "a clip that breaks gives the game back")
	await _frames(); g.plan = "never"; a.patience = 0.2; ok(not await Shop.claim("away") and not Shop.busy and not AudioServer.is_bus_mute(0), "so does one that never opens")
	await _frames(); a.loaded_at -= 4000.0; g.plan = "offline"; ok(Shop.offer("away") == "", "an old clip is not offered, and without network there is no button")
	Sound.hushed = true; Sound.notification(NOTIFICATION_APPLICATION_PAUSED); Sound.notification(NOTIFICATION_APPLICATION_RESUMED); ok(AudioServer.is_bus_mute(0), "back from another app, the clip still has the sound"); Sound.hushed = false; ok(not AudioServer.is_bus_mute(0), "sound is back")
	a.queue_free(); g.status = 0; g.asked = 0
	a = Shop.Google.new(); Shop.add_child(a); Shop.ads = a; Shop.wake(); await _frames(); Shop.wake(); await _frames(); ok(g.asked == 2, "no network when asking for consent: asked again later")
	a.queue_free(); g.plan = "watched"; g.status = 2; g.begun = 0
	a = Shop.Google.new(); Shop.add_child(a); Shop.ads = a
	Shop.wake(); await _frames(); ok(g.forms == 0 and g.begun == 0 and a.form == 4, "a form is due: it waits until the player is home")
	get_tree().current_scene.set("state", "home"); Shop.wake(); await _frames(); ok(g.forms == 1 and g.begun == 1 and a.may_change_mind(), "asked once, then clips")
	a.queue_free(); Save.data.owned = {"noads": 1}; g.asked = 0; Shop.ads = Shop.Google.new(); Shop.add_child(Shop.ads); Shop.wake(); await _frames(); ok(g.asked == 0 and Shop.offer("yarn") == "free", "who paid for no ads never meets Google")
	Shop.ads.queue_free(); Shop.ads = null
	for s: String in names: Engine.unregister_singleton(s)
	g.free()
