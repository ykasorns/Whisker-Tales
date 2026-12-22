extends SceneTree
# Balance bots: godot --headless --path . -s tests/bots.gd -- chapter runs power,power [react frames]
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var ch := int(a[0])
	var runs := int(a[1])
	var react := int(a[3]) if a.size() > 3 else 12
	for pw in a[2].split(","):
		var power := float(pw)
		var won := 0; var pages := 0.0; var secs := 0.0; var hp := 0.0; var boss := 0.0; var bosses := 0; var yarn := 0.0; var died := {}; var page_t := 0.0; var stuck := 0
		for i in runs:
			var p := RunPlan.new()
			p.start(mini(ch, 2), {"hp": 100.0 * (1 + (power - 1) * 0.7), "damage": 10.0 * power, "snap": 9.0 * power, "crit": 0.05 + (power - 1) * 0.08, "speed": 4.6}, ch == 3, 100 + i)
			while true:
				var f := p.make_fight()
				var res := [false]
				f.ended.connect(func(w: bool) -> void: res[0] = w)
				f.foe_died.connect(func(e: Fight.Foe) -> void: p.yarn += ceili(e.yarn * (1.0 + 0.5 * p.world())))
				var n := 0
				while not f.over and f.time < 180.0:
					if n % react == 0:
						for k in 4: f.autopilot(0.6)
					n += 1
					f.step(1.0 / 60.0)
				if not f.over: stuck += 1
				secs += f.time
				if p.is_boss(): boss += f.time; bosses += 1
				else: page_t += f.time
				if not res[0]:
					died[p.page + 1] = died.get(p.page + 1, 0) + 1
					break
				p.hp = f.hp
				pages += 1
				if p.last_page() or p.page >= 60:
					won += 1; hp += f.hp / f.hp_max()
					break
				if p.is_treasure():
					if p.hp < f.hp_max() * 0.6: p.hp += f.hp_max() * 0.5
					else:
						for id in p.perk_choices(1): p.take(id)
				for id in p.perk_choices(1): p.take(id)
				p.page += 1
			yarn += p.yarn
		print("ch%d x%.1f: won %d/%d pages %.1f, run %.0fs (page %.0fs boss %.0fs) hp left %.0f%% yarn %.0f died %s stuck %d" % [ch + 1, power, won, runs, pages / runs, secs / runs, page_t / maxf(1, pages), boss / maxf(1, bosses), 100 * hp / maxf(1, won), yarn / runs, died, stuck])
	quit()
