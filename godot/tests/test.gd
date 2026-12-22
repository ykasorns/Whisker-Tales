extends Node
# godot --headless --path . res://tests/test.tscn -- --test --save=unit --fresh
var bad := 0
var n := 0
func ok(c: bool, what: String) -> void:
	n += 1
	if not c: bad += 1; print("FAIL ", what)
func _ready() -> void:
	_words(); _assets(); _save(); _knit(); _away(); _fight(); _plan()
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
	Save.data.yarn = 123; Save.data.gear = {"hat2": [3, 1]}; Save.data.worn = {"hat": 2}; Save.data.best = [5, 0, 0]
	Save.write(); Save.data = {}; Save.read()
	ok(Save.data.yarn == 123 and Save.level("hat2") == 3 and Save.spare("hat2") == 1 and Save.worn("hat") == 2 and int(Save.data.best[0]) == 5, "save comes back")
	Save.data.yarn = 200; Save.write()
	var f := FileAccess.open(Save.PATH, FileAccess.WRITE); f.store_string('{"yarn": 9'); f.close()
	Save.read(); ok(Save.data.yarn == 123, "broken save falls back to the last good copy")
	Save.data.carry = 40; Save.write(); Save.read(); ok(Save.data.yarn == 163 and Save.data.carry == 0 and Save.data.runs == 1, "yarn of a cut-off run comes home")
	Save.data = Save.fresh(); Save.data.carry = 3; Save.write(); Save.read(); ok(Save.data.yarn == Balance.knit_cost(0), "the first run always pays for the first hat")
	Save.data.knits = 0
	Save.data.knits = 9; Save.data.yarn = 5000; Save.write(); Save.read(); var kr := RandomNumberGenerator.new(); ok(not Save.knit(kr).is_empty() and Save.data.knits == 10, "knitting works after a restart")
	for junk in ['[]', '{"yarn":"x","gear":5,"best":[1],"won":null,"sfx":1}', '']:
		for e in ["", ".old"]:
			f = FileAccess.open(Save.PATH + e, FileAccess.WRITE); f.store_string(junk); f.close()
		Save.read(); ok(Save.data.yarn == 0 and Save.data.gear is Dictionary and Save.data.best.size() == 3 and Save.data.won.size() == 3, "junk save: " + junk)
		Save.stats()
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
func _plan() -> void:
	for c in 3:
		var p := RunPlan.new(); p.start(c, Save.stats(), false, 7)
		for i in Balance.PAGES:
			p.page = i; ok(p.waves().size() > 0 and not p.waves()[0].is_empty(), "waves")
		ok(p.is_boss() and p.last_page() and p.waves() == [[Balance.CHAPTERS[c].boss]], "boss page")
	var e := RunPlan.new(); e.start(0, Save.stats(), true, 7); e.page = 23; ok(e.is_boss() and not e.last_page() and e.world() == 2, "endless goes on")
	for i in 60:
		for id in e.perk_choices(1): e.take(id)
	ok(e.perk_choices().is_empty(), "patches run out")
