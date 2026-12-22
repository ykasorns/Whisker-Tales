extends SceneTree
# Films a fight played by the autopilot: -s tests/film.gd -- outdir chapter page seconds every perks(comma) start
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var plan := RunPlan.new()
	plan.start(int(a[1]), {"hp": 160.0, "damage": 10.0, "snap": 10.0, "crit": 0.12, "speed": 4.6}, false, 7)
	plan.page = int(a[2])
	if a.size() > 5 and a[5] != "-":
		for p in a[5].split(","): plan.take(p)
	var ar := Arena.new()
	root.add_child(ar)
	await process_frame
	ar.set_theme(Balance.CHAPTERS[plan.world()].id, 3)
	var f := plan.make_fight()
	ar.show_fight(f, {"hat": "hat_beanie" if int(a[1]) == 1 else ("hat_witch" if int(a[1]) == 2 else ""), "scarf": "#2FA6A0"})
	var every := int(a[4])
	var start := float(a[6]) if a.size() > 6 else 0.0
	var n := 0
	for i in int(float(a[3]) * 60.0):
		f.autopilot(0.8)
		f.step(1.0 / 60.0)
		ar.tick(1.0 / 60.0)
		if f.over: ar.outro = "win"
		if i / 60.0 >= start and i % every == 0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("%s/%03d.jpg" % [a[0], n], 0.85)
			n += 1
	quit()
