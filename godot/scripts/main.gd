extends Node
## The whole game loop: home -> pages of a run -> result -> home.

var arena: Arena
var ui: CanvasLayer
var hud: Hud
var screen: Control  # whatever is open on top (home, patches, wardrobe, ...)
var curl: ColorRect
var plan: RunPlan
var fight: Fight
var state := "home"  # home, fight, between, menu
var chapter := 0
var slow := 0.0
var after := -1.0
var chain := 0
var touch := -1
var touch_from := Vector2.ZERO
var touch_at := 0.0
var touch_moved := 0.0
var clock := 0.0
var walked := 0.0
var rng := RandomNumberGenerator.new()
var top := 0.0
var turning := false
var spun := 0  # yarn just collected at home, may be doubled by a clip
var quality := 0
var slow_reads := 0
var frames := 0
var watched := 0.0


func _ready() -> void:
	rng.randomize()
	arena = Arena.new()
	add_child(arena)
	arena.still = Save.data.calm
	ui = CanvasLayer.new()
	add_child(ui)
	hud = Hud.new()
	hud.arena = arena
	hud.visible = false
	hud.pause_pressed.connect(_pause)
	hud.auto_pressed.connect(func() -> void:
		Save.data.auto = not Save.data.auto
		hud.set_auto(Save.data.auto)
		if fight:
			fight.move = Vector2.ZERO)
	ui.add_child(hud)
	curl = ColorRect.new()
	curl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	curl.material = ShaderMaterial.new()
	curl.material.shader = preload("res://shaders/curl.gdshader")
	curl.visible = false
	var over := CanvasLayer.new()
	over.layer = 5
	add_child(over)
	over.add_child(curl)
	get_viewport().size_changed.connect(_fit)
	_fit()
	chapter = int(Save.data.open) - 1
	if Save.data.runs == 0:
		begin(0)
	else:
		home()


func _fit() -> void:
	var v := get_viewport().get_visible_rect().size
	arena.fit(v)
	top = 0.0
	if OS.has_feature("mobile"):
		var safe := DisplayServer.get_display_safe_area()
		top = maxf(0.0, safe.position.y) * v.y / maxf(1.0, DisplayServer.window_get_size().y)
	hud.top = top
	hud._place()


# --- turning pages ----------------------------------------------------------------

## Shows `change` under the old picture, then rolls the old picture away.
func turn(change: Callable) -> void:
	turning = true
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	var m := curl.material as ShaderMaterial
	m.set_shader_parameter("page", ImageTexture.create_from_image(im))
	m.set_shader_parameter("ratio", im.get_height() / float(im.get_width()))
	m.set_shader_parameter("t", 0.0)
	curl.visible = true
	change.call()
	Sound.play("page")
	await get_tree().process_frame
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void: m.set_shader_parameter("t", t), 0.0, 1.0, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	curl.visible = false
	turning = false


func open(s: Control) -> void:
	close()
	screen = s
	ui.add_child(s)


func close() -> void:
	if screen:
		screen.queue_free()
		screen = null


# --- home ----------------------------------------------------------------------------

func home() -> void:
	state = "home"
	fight = null
	hud.visible = false
	show_chapter(chapter)
	var h := HomeScreen.new()
	h.main = self
	open(h)
	Sound.music("home")
	Shop.wake()


func show_chapter(c: int) -> void:
	chapter = c
	var w := c if c < Balance.ENDLESS else 0
	arena.set_theme(Balance.CHAPTERS[w].id, 11 + c)
	arena.show_home(Save.look(), Balance.CHAPTERS[w].boss, int(Save.data.won[w]) > 0)


# --- a run ------------------------------------------------------------------------------

func begin(c: int) -> void:
	plan = RunPlan.new()
	plan.tutorial = Save.data.runs == 0
	plan.worlds = int(Save.data.open)
	plan.start(c % Balance.ENDLESS, Save.stats(), c == Balance.ENDLESS)
	hud.plan = plan
	hud.set_goods()
	hud.set_yarn(0)
	hud.set_auto(Save.data.auto)
	hud.hp = 1.0
	_page()


## One round in a daily dungeon. The run is spent at the door.
func begin_trial(id: String, tier: int) -> bool:
	var day := Save.today()
	if not Save.trial_enter(id, tier, day):
		return false
	plan = RunPlan.new()
	plan.start_trial(id, tier, Save.stats(), day)
	hud.plan = plan
	hud.set_goods()
	hud.set_yarn(0)
	hud.set_auto(Save.data.auto)
	hud.hp = 1.0
	_page()
	return true


## Back from a dungeon to the list of them.
func dungeons() -> void:
	home()
	var d := DungeonScreen.new()
	d.main = self
	if plan and plan.trial != "":
		d.picked = plan.trial
	open(d)


func _page() -> void:
	close()
	var c: Dictionary = Balance.CHAPTERS[plan.world()]
	arena.set_theme(plan.set_name(), plan.page * 7 + plan.chapter + 1)
	fight = plan.make_fight()
	_listen(fight)
	arena.show_fight(fight, Save.look())
	hud.visible = true
	hud.hint = ""
	state = "fight"
	slow = 0.0
	after = -1.0
	touch = -1
	hud.holding = false
	walked = 0.0
	if plan.tutorial and plan.page == 0:
		hud.hint = "drag"
	if plan.trial != "":
		Sound.music({"vault": "boss", "meteor": "stars"}.get(plan.trial, "daily"))
		hud.shout(T.t(plan.trial + "_go"))
		return
	Sound.music(("last" if c.boss == "unraveler" else "boss") if plan.is_boss() else c.id)
	if plan.is_boss():
		Sound.play("boss")
	else:
		hud.shout(T.t("page", plan.page + 1))


func next_page() -> void:
	plan.page += 1
	turn(_page)


func _listen(f: Fight) -> void:
	f.ball_thrown.connect(func(_b: Fight.Ball) -> void: Sound.play("throw", randf_range(0.94, 1.08), 0.7))
	f.ball_bounced.connect(func(b: Fight.Ball) -> void:
		Sound.play("hit%d" % clampi(b.links.size() - 1, 0, 5))
		Sound.buzz(6))
	f.snapped.connect(func(_p: PackedVector2Array, n: int, _d: float) -> void:
		Sound.play("snap%d" % clampi(n - 1, 0, 2), 1.0, 0.75 + 0.1 * minf(n, 3))
		Sound.buzz(10 + 8 * n))
	f.foe_spawned.connect(func(_f: Fight.Foe) -> void: Sound.play("sprout", randf_range(0.85, 1.2)))
	f.foe_died.connect(func(e: Fight.Foe) -> void:
		Sound.play("pop" if not e.boss else "boom", randf_range(0.9, 1.15))
		plan.kills += 1
		if plan.trial == "":
			plan.yarn += ceili(e.yarn * Save.yarn_scale(plan.world()))
		if plan.trial == "" and f.foes.filter(func(o: Fight.Foe) -> bool: return not o.dead).is_empty() and f.wave >= f.waves.size() - 1:
			slow = 0.55)
	f.shot_fired.connect(func(_s: Fight.Shot) -> void: Sound.play("shoot", randf_range(0.9, 1.1), 0.7))
	f.hero_hurt.connect(func(_a: float) -> void:
		Sound.play("hurt")
		Sound.buzz(45))
	f.hero_pounced.connect(func() -> void:
		Sound.play("pounce")
		if hud.hint == "tap":
			Save.data.seen["tap"] = true
			hud.hint = "")
	f.hero_revived.connect(func() -> void: Sound.play("reveal3"))
	f.hero_shielded.connect(func() -> void:
		Sound.play("shield")
		Sound.buzz(20))
	f.friend_acted.connect(func(_p: Fight.Friend, _a: Vector2, _r: float) -> void: Sound.play("friend", randf_range(0.9, 1.15), 0.6))
	f.zone_landed.connect(func(z: Fight.Zone) -> void:
		if z.kind in ["lob", "bolt", "bomb", "stomp", "star"]:
			Sound.play("land", randf_range(0.85, 1.1), 0.8 if z.kind == "stomp" else 0.5))
	f.pick_gone.connect(func(p: Fight.Pick, taken: bool) -> void:
		if taken:
			Sound.play("yarn" if p.worth == 1 else "reveal1", 1.0 + 0.04 * (f.score % 8))
			Sound.buzz(8))
	f.scored.connect(func(_a: Vector2, n: int) -> void:
		if n > 1 and f.rule == "rush":
			Sound.play("reveal1", 1.1))
	f.basket_changed.connect(func(n: int) -> void:
		Sound.play("munch" if n < hud.score else "yarn", 1.2, 0.8))
	f.boom.connect(func(_a: Vector2, _r: float) -> void: Sound.play("boom", 1.2, 0.6))
	f.boss_phase.connect(func(_b: Fight.Foe, _n: int) -> void: Sound.play("boss", 1.2))
	f.wave_started.connect(func(i: int, _n: int) -> void:
		if plan.tutorial and plan.page == 0 and i == 1 and not Save.data.seen.has("tap"):
			hud.hint = "tap")
	f.ended.connect(_ended)


func _ended(won: bool) -> void:
	plan.after(fight)
	hud.hint = ""
	hud.holding = false
	state = "between"
	if won:
		after = 1.5 if plan.trial != "" else 1.15 if not plan.is_boss() else 2.4
		arena.outro = "win"
		Sound.play("patch" if not plan.is_boss() and plan.trial == "" else "win")
	else:
		after = 1.3
		arena.outro = "lose"
		Sound.music("")
		Sound.play("lose")


func _after() -> void:
	if not fight or state != "between":
		return
	hud.visible = false
	if fight.hp <= 0.0:
		var how: String = Shop.offer("revive") if plan.trial == "" and not plan.stood_up else ""
		if how == "":
			_finish(false)
			return
		var f := FellScreen.new()
		f.main = self
		f.how = how
		open(f)
	elif plan.last_page():
		_finish(true)
	elif plan.is_treasure():
		var r := RestScreen.new()
		r.main = self
		open(r)
	else:
		pick()


func pick() -> void:
	if plan.perk_choices(1).is_empty():  # deep in the Endless Tale every patch is sewn on
		plan.mend(0.15)
		next_page()
		return
	var p := PatchScreen.new()
	p.main = self
	open(p)


## Back on its feet, on the same page.
func stand_up() -> void:
	close()
	plan.stood_up = true
	arena.outro = ""
	fight.stand_up()
	hud.visible = true
	state = "fight"
	slow = 0.0
	touch = -1
	var c: Dictionary = Balance.CHAPTERS[plan.world()]
	Sound.music(("last" if c.boss == "unraveler" else "boss") if plan.is_boss() else c.id)


## Adds up what the run brought home and shows it.
func _finish(won: bool) -> void:
	if plan.trial != "":
		var got: Dictionary = Save.trial_finish(plan.trial, plan.tier, Trials.result(fight))
		hud.visible = false
		state = "menu"
		show_loot(got)
		return
	var out: Dictionary = Save.finish(plan, won)
	if out.opened != "":
		chapter = plan.chapter + 1
	hud.visible = false
	state = "menu"
	var r := ResultScreen.new()
	r.main = self
	r.out = out
	open(r)


func show_loot(got: Dictionary) -> void:
	var l := LootScreen.new()
	l.main = self
	l.out = got
	open(l)


func _pause() -> void:
	if state != "fight" or turning:
		return
	state = "paused"
	hud.holding = false
	fight.move = Vector2.ZERO
	var p := PauseScreen.new()
	p.main = self
	open(p)


func resume() -> void:
	close()
	state = "fight"


func give_up() -> void:
	close()
	_finish(false)


# --- every frame ---------------------------------------------------------------------------

## Weaker phones: draw the 3D world a little smaller until it runs smoothly.
## The interface always stays sharp.
func _watch(real: float) -> void:
	if turning or Shop.busy or real > 0.25 or DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MINIMIZED:
		return
	frames += 1
	watched += real
	if watched < 2.0:
		return
	var fps := frames / watched
	frames = 0
	watched = 0.0
	if OS.is_debug_build() and OS.has_feature("mobile"):
		print("fps %.0f quality %d" % [fps, quality])
	slow_reads = slow_reads + 1 if fps < 50.0 else 0
	if slow_reads >= 2 and quality < 4:
		slow_reads = 0
		quality += 1
		var v := get_viewport()
		v.scaling_3d_scale = [1.0, 0.8, 0.7, 0.7, 0.55][quality]
		if quality >= 3:
			v.msaa_3d = Viewport.MSAA_DISABLED


var kept := 0


func _process(real: float) -> void:
	_watch(real)
	var dt := minf(real, 0.05)
	clock += dt
	match state:
		"home", "menu" when arena.home:
			arena.tick_home(dt)
		"fight", "between", "menu":
			if fight == null:
				return
			var k := 1.0
			if slow > 0.0:
				slow -= dt
				k = 0.3
			if arena.freeze > 0.0:
				k *= 0.1
			if state == "fight" and not turning:
				_steer(dt)
				var left := dt * k
				while left > 0.0001 and not fight.over:
					var s := minf(left, 1.0 / 60.0)
					if Save.data.auto and not hud.holding:
						fight.autopilot(0.75)
					fight.step(s)
					left -= s
				if plan.trial != "" and int(fight.time / 4.0) != kept:  # a browser tab closes without a word
					kept = int(fight.time / 4.0)
					_keep()
					Save.write()
			arena.tick(dt * (k if arena.freeze <= 0.0 else 1.0))
			hud.set_yarn(plan.yarn if plan.trial == "" else Balance.trial_pay(plan.trial, plan.tier, Trials.result(fight)))
			hud.tick(dt)
			if after > 0.0 and state == "between":
				after -= dt
				if after <= 0.0:
					_after()


func _steer(dt: float) -> void:
	var keys := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var wasd := Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	if wasd != Vector2.ZERO:
		keys = wasd.normalized()
	if hud.holding:
		fight.move = hud.stick if hud.stick.length() > 0.12 else Vector2.ZERO
	elif keys != Vector2.ZERO or not Save.data.auto:
		fight.move = keys
	walked += fight.move.length() * dt
	if hud.hint == "drag" and walked > 1.1:
		hud.hint = ""


func _unhandled_input(e: InputEvent) -> void:
	if state != "fight" or turning:
		if e is InputEventScreenTouch and not e.pressed:
			touch = -1
			hud.holding = false
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			if touch >= 0:
				fight.pounce()  # a second finger taps
				return
			touch = e.index
			touch_from = e.position
			touch_at = clock
			touch_moved = 0.0
			hud.thumb = e.position
			hud.stick = Vector2.ZERO
		elif e.index == touch:
			if clock - touch_at < 0.24 and touch_moved < 34.0:
				fight.pounce()
			touch = -1
			hud.holding = false
			fight.move = Vector2.ZERO
	elif e is InputEventScreenDrag and e.index == touch:
		var d: Vector2 = e.position - hud.thumb
		touch_moved = maxf(touch_moved, e.position.distance_to(touch_from))
		if touch_moved > 22.0:
			hud.holding = true
		if d.length() > 130.0:  # the ring follows a thumb that wanders off
			hud.thumb = e.position - d.normalized() * 130.0
			d = e.position - hud.thumb
		hud.stick = (d / 95.0).limit_length(1.0)
	elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_SPACE:
		fight.pounce()


## The score so far in a dungeon: paid out next time if the phone or the browser closes the game.
func _keep() -> void:
	if fight and not Save.data.pend.is_empty():
		Save.data.pend.score = Trials.result(fight)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if Shop.busy:  # a clip or a payment is in front of the game
			return
		if state == "fight":
			_pause()
		elif state == "paused":
			resume()
		elif state == "home" and screen is HomeScreen:
			Save.write()
			get_tree().quit()
		elif state == "home":
			home()
	elif what == NOTIFICATION_APPLICATION_PAUSED and plan and state in ["fight", "paused", "between"]:
		if plan.trial == "":
			Save.data.carry = plan.yarn
		else:
			_keep()
		Save.write()
		_pause()
