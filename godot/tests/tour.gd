extends Node
# Drives the real game with real touches and takes pictures.
# godot --path . --resolution 540x1080 res://tests/tour.tscn -- --test [--fresh] outdir step step ...
# steps: wait:2  tap:x,y  drag:x1,y1,x2,y2,sec  shot:name  play:sec  set:key=json  call:method  win  reload
var main: Node
var view: SubViewport
func _ready() -> void:
	var a := Array(OS.get_cmdline_user_args()).filter(func(s: String) -> bool: return not s.begins_with("--"))
	var out: String = a[0]
	for s: String in a.slice(1):
		if s.begins_with("set:"):
			var kv := s.substr(4).split("=", true, 1)
			var jv: Variant = JSON.parse_string(kv[1])
			Save.data[kv[0]] = int(jv) if jv is float and Save.data[kv[0]] is int else jv
			if kv[0] == "lang": T.lang = Save.data.lang
	get_tree().create_timer(75.0).timeout.connect(func() -> void: get_tree().quit(1))
	main = load("res://main.tscn").instantiate()
	var home: Node = self
	if "--big" in OS.get_cmdline_user_args():  # full store size, larger than this screen
		view = SubViewport.new(); view.size = Vector2i(1080, 2160); view.own_world_3d = true; view.render_target_update_mode = SubViewport.UPDATE_ALWAYS; view.msaa_3d = Viewport.MSAA_4X
		add_child(view); home = view
	home.add_child(main)
	await get_tree().process_frame
	for s: String in a.slice(1):
		var q := s.split(":", true, 1)
		var n := q[1].split(",") if q.size() > 1 else PackedStringArray()
		match q[0]:
			"wait": await get_tree().create_timer(float(n[0])).timeout
			"tap":
				_touch(Vector2(float(n[0]), float(n[1])), true)
				await get_tree().create_timer(0.09).timeout
				_touch(Vector2(float(n[0]), float(n[1])), false)
				await get_tree().create_timer(0.25).timeout
			"drag":
				var from := Vector2(float(n[0]), float(n[1])); var to := Vector2(float(n[2]), float(n[3]))
				_touch(from, true)
				for i in 10:
					_move(from.lerp(to, (i + 1) / 10.0)); await get_tree().process_frame
				await get_tree().create_timer(float(n[4])).timeout
				if n.size() < 6: _touch(to, false)
			"shot":
				await RenderingServer.frame_post_draw
				(view if view else get_viewport()).get_texture().get_image().save_png("%s/%s.png" % [out, n[0]])
			"play":  # let the autopilot work
				Save.data.auto = true
				await get_tree().create_timer(float(n[0])).timeout
				Save.data.auto = false
			"win":  # clear this page at once
				main.fight.wave = main.fight.waves.size() - 1
				for f in main.fight.foes.duplicate(): main.fight._damage(f, 999999, "boom")
				for f in main.fight.foes.duplicate(): main.fight._damage(f, 999999, "boom")
			"lose": main.fight.safe = 0.0; main.fight.revived = true; main.fight.hurt(99999)
			"page":
				if main.plan == null: main.begin(main.chapter)
				main.plan.page = int(n[0]) - 1
				main._page()
			"chapter": main.begin(int(n[0]))
			"home": main.chapter = int(n[0]); main.home()
			"hurt": main.fight.safe = 0.0; main.fight.hurt(99999)
			"wardrobe":
				var w := WardrobeScreen.new(); w.main = main; main.open(w)
			"screen":
				var o: Screen = {"grow": GrowScreen, "friends": FriendsScreen, "contents": ContentsScreen, "dungeon": DungeonScreen, "shop": ShopScreen, "settings": SettingsScreen}[n[0]].new(); o.main = main; main.open(o)
			"trial": main.begin_trial(n[0], int(n[1]) if n.size() > 1 else 1)
			"clock": main.fight.clock = float(n[0])
			"score": main.fight.score = int(n[0])
			"knit": main.screen._knit()
			"seed": main.rng.seed = int(n[0])
			"perk": main.plan.take(n[0])
			"call": main.call(q[1])
	get_tree().quit()
func _touch(p: Vector2, on: bool) -> void:
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = on
	e.position = get_viewport().get_screen_transform() * p; e.global_position = e.position; e.button_mask = 1 if on else 0
	Input.parse_input_event(e)
func _move(p: Vector2) -> void:
	var e := InputEventMouseMotion.new(); e.position = get_viewport().get_screen_transform() * p; e.global_position = e.position; e.button_mask = 1
	Input.parse_input_event(e)
