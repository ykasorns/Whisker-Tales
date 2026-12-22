extends SceneTree
# Fixed-seed fights: the outcome of every old foe must not move when the rules are reorganised.
func _init() -> void:
	for kind in ["pompom", "beetle", "spool", "sock", "moth", "cushion", "tangle", "mothqueen", "wolf"]:
		var f := Fight.new(); f.setup({"hp": 900.0, "damage": 10.0, "snap": 9.0, "crit": 0.1, "speed": 4.6}, {"bounce": 1, "hot": 1}, 900.0, [[kind, kind]], 1.0, 1.0, 5)
		var n := 0
		while not f.over and f.time < 200:
			if n % 6 == 0: f.autopilot()
			n += 1; f.step(1.0 / 60.0)
		print("%s t=%.3f hp=%.2f hits=%d" % [kind, f.time, f.hp, f.hits])
	quit()
