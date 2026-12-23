extends SceneTree
# How each daily dungeon goes for the strength a player has after a chapter (career.gd keep=1 writes that down).
# -s tests/trial.gd -- cave [seed=1] [react=12]     -> scores at level = chapter, +1, +2;  (-n) = fell n times
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var id := a[0]; var sd := 1; var react := 12
	for x in a:
		if x.begins_with("seed="): sd = int(x.substr(5))
		if x.begins_with("react="): react = int(x.substr(6))
	for c in [1, 3, 5, 7, 9, 10]:
		var p := "user://stats_%d_%d.txt" % [sd, c]
		if not FileAccess.file_exists(p): continue
		var st: Dictionary = str_to_var(FileAccess.get_file_as_string(p)); var line := "%-7s after ch%-2d" % [id, c]
		for t in [c, c + 1, c + 2]:
			if t > 10: continue
			var sc := []; var fell := 0; var secs := 0.0
			for i in 5:
				var q := RunPlan.new(); q.start_trial(id, t, st, 40 + i, 9 + i * 7)
				var f := q.make_fight(); var n := 0
				while not f.over and f.time < 120.0:
					if n % react == 0:
						for k in 4: f.autopilot(0.6)
					n += 1; f.step(1.0 / 60.0)
				if not f.over: print("STUCK ", id)
				sc.append(Trials.result(f)); fell += int(f.hp <= 0.0); secs += f.time / 5.0
			line += "  L%d %s%s %2.0fs" % [t, "/".join(sc.map(func(v: int) -> String: return str(v))), "(-%d)" % fell if fell else "", secs]
		print(line)
	quit()
