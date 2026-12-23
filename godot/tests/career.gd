extends Node
# A whole playthrough on the real economy: -- --test --save=career --fresh [react=12] [seed=1] [only=N] [days=1: also plays the daily dungeons, a day for every four runs] [ads=1: takes every clip reward, four runs a day] [buy=1: buys everything the shop allows, 2: no baskets, 3: only the cheap things] [keep=1: writes the strength after each chapter for tests/trial.gd]
# Plays the newest chapter until it is won, spending everything between runs like a sensible player.
func _arg(k: String, d: int) -> int:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(k + "="): return int(a.get_slice("=", 1))
	return d
func _ready() -> void:
	var react := _arg("react", 12); var sd := _arg("seed", 1); var rng := RandomNumberGenerator.new(); rng.seed = sd
	var total := 0.0; var all := 0
	for c in _arg("only", 10):
		var tries := 0; var secs := 0.0; var died := {}; var t_page := 0.0; var pages := 0; var t_boss := 0.0; var left := 0.0; var full := 0
		while int(Save.data.won[c]) == 0 and tries < 40:
			tries += 1; all += 1
			var p := RunPlan.new(); p.worlds = int(Save.data.open); p.start(c, Save.stats(), false, sd * 1000 + all)
			var won := false
			while true:
				var f := p.make_fight()
				f.foe_died.connect(func(e: Fight.Foe) -> void: p.yarn += ceili(e.yarn * Save.yarn_scale(p.world())))
				var n := 0
				while not f.over and f.time < 180.0:
					if n % react == 0:
						for k in 4: f.autopilot(0.6)
					n += 1; f.step(1.0 / 60.0)
					if f.over and f.hp <= 0.0 and _arg("ads", 0) and not p.stood_up and Save.clip_used("revive", all / 4): p.stood_up = true; f.stand_up()
				if not f.over: print("STUCK ch%d page %d: %s" % [c + 1, p.page + 1, f.foes.map(func(e: Fight.Foe) -> String: return e.kind + ":" + e.state)])
				p.after(f); secs += f.time
				if p.is_boss(): t_boss = f.time
				else: t_page += f.time; pages += 1
				if f.hp <= 0.0 or not f.over: died[p.page + 1] = died.get(p.page + 1, 0) + 1; break
				if p.last_page(): won = true; left = f.hp / f.hp_max(); break
				if p.is_treasure():
					if p.hp < p.hp_max() * 0.6: p.mend(0.5)
					else:
						for id in p.perk_choices(1): p.take(id)
				for id in p.perk_choices(1): p.take(id)
				p.page += 1
			full = maxi(full, p.yarn) if won else full
			Save.finish(p, won)
			if _arg("ads", 0) and Save.clip_used("yarn", all / 4): Save.data.yarn += p.yarn
			if _arg("buy", 0):
				for id: String in [["welcome", "lunch", "basket_l"], ["welcome", "lunch"], ["welcome", "basket_s"]][_arg("buy", 0) - 1]:
					if Save.shop_open() and Save.can_buy(id): Save.deliver("%s %d" % [id, all], id)
				Save.eat(all / 4)
			_spend(rng)
			if _arg("days", 0) and Save.trials_open() and all % 4 == 0: _day(all / 4, react); _spend(rng)
		total += secs
		var s: Dictionary = Save.stats()
		print("ch%02d tries %2d  %4.0f min  yarn %4d page %3.0fs boss %3.0fs left %2.0f%%  lv %2d hp %3.0f dmg %4.1f snap %4.1f crit %.2f friends %s died %s" % [c + 1, tries, secs / 60.0, full, t_page / maxi(1, pages), t_boss, left * 100, Save.data.lv, s.hp, s.damage, s.snap, s.crit, s.friends.map(func(d: Dictionary) -> String: return "%s%d" % [d.id, d.lv]), died])
		if int(Save.data.won[c]) == 0: print("GAVE UP"); break
		if _arg("keep", 0):
			var kf := FileAccess.open("user://stats_%d_%d.txt" % [sd, c + 1], FileAccess.WRITE); kf.store_string(var_to_str(s)); kf.close()
	print("total %.1f h, %d runs, yarn %d buttons %d" % [total / 3600.0, all, Save.data.yarn, Save.data.buttons])
	get_tree().quit()
func _trial(id: String, tier: int, sd: int, react: int) -> Fight:
	var p := RunPlan.new(); p.start_trial(id, tier, Save.stats(), sd, sd * 77 + 1)
	var f := p.make_fight(); var n := 0
	while not f.over and f.time < 120.0:
		if n % react == 0:
			for k in 4: f.autopilot(0.6)
		n += 1; f.step(1.0 / 60.0)
	if not f.over: print("STUCK ", id)
	return f
func _day(day: int, react: int) -> void:
	for id: String in Balance.TRIALS:
		for i in Balance.TRIAL_RUNS + (1 if _arg("ads", 0) else 0):
			if i == Balance.TRIAL_RUNS: Save.clip_used(id, day)
			var t := Save.trial_top(id)
			if t > 1 and Save.trial_best(id, t) == 0 and i > 0: t -= 1
			if not Save.trial_sweep(id, t, day).is_empty(): continue
			if Save.trial_enter(id, t, day): Save.trial_finish(id, t, Trials.result(_trial(id, t, day * 10 + i, react)))
func _spend(rng: RandomNumberGenerator) -> void:
	while Save.stitches() > 0:
		var pick := Balance.SKILLS.keys().filter(func(id: String) -> bool: return Save.can_learn(id))
		if pick.is_empty() or not Save.learn(pick[rng.randi() % pick.size()]): break
	for i in 60:
		var ids := ["heart", "claw", "thread", "purse"]; ids.sort_custom(func(a: String, b: String) -> bool: return int(Save.data.sewing.get(a, 0)) < int(Save.data.sewing.get(b, 0)))
		if not Save.sew(ids[0]): break
	for i in 200:  # feed whoever walks along first, then knit
		var fed := false
		for id: String in Save.data.with: fed = Save.feed(id) or fed
		if not fed and Save.knit(rng).is_empty(): break
