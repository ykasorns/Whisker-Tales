class_name HomeScreen
extends Screen
## Mochi's shelf: pick a book, dress up, sew, go.

var name_: Label
var info: Label
var number: Label
var play: Btn
var left: Btn
var right: Btn
var yarn: Label
var buttons: Label
var away := 0
var away_btn: Btn
var twice_btn: Btn
var purse: Control
var foot: Control
var title: Control
var busy := false


func build() -> void:
	mouse_filter = MOUSE_FILTER_PASS
	yarn = Kit.text("", 46)
	buttons = Kit.text("", 46)
	var pill := Cloth.new(Kit.LINEN, Color("#E5C9A2"), 50.0, 14)
	pill.add_theme_constant_override("margin_left", 26)
	pill.add_theme_constant_override("margin_right", 34)
	pill.add_child(Kit.row([Kit.pic(Kit.icon("yarn"), 72), yarn, Kit.gap(16), Kit.pic(Kit.icon("button"), 66), buttons], 12))
	var gear := Btn.make("", "", Kit.LINEN, Vector2(116, 104), 34)
	gear.add_child(Sliders.new())
	gear.pressed.connect(func() -> void: main.open(_with(SettingsScreen.new())))
	var fill := Control.new()
	fill.size_flags_horizontal = SIZE_EXPAND_FILL
	purse = Kit.row([pill, fill, gear], 0)
	if Shop.sells():
		var stall := Btn.make("", "", Kit.SUN, Vector2(132, 104), 34)
		stall.add_child(Awning.new())
		stall.pressed.connect(func() -> void: main.open(_with(ShopScreen.new())))
		if not Save.data.seen.has("shop") or Save.meal_ready(Save.today()):
			_dot(stall)
		purse.add_child(stall)
		purse.add_child(Kit.gap(18))
		purse.move_child(gear, -1)
	add_child(purse)
	title = Title.new()
	add_child(title)

	number = Kit.text("", 36, Kit.SOFT)
	name_ = Kit.text("", 58)
	info = Kit.text("", 36, Kit.SOFT)
	left = Btn.make("<", "", Kit.LINEN, Vector2(104, 130), 56)
	right = Btn.make(">", "", Kit.LINEN, Vector2(104, 130), 56)
	left.pressed.connect(_go.bind(-1))
	right.pressed.connect(_go.bind(1))
	var mid := Kit.col([number, name_, info], 5)
	mid.custom_minimum_size.x = 600
	mid.size_flags_horizontal = SIZE_EXPAND_FILL
	var card := Cloth.new(Kit.LINEN, Color("#D98A6C"), 60.0, 30)
	card.add_theme_constant_override("margin_top", 22)
	card.add_theme_constant_override("margin_bottom", 24)
	card.add_child(Kit.row([left, mid, right], 12))
	mid.mouse_filter = MOUSE_FILTER_STOP
	mid.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and not main.turning:
			Sound.play("tap")
			main.open(_with(ContentsScreen.new())))
	play = Btn.make(T.t("play"), "", Kit.CORAL, Vector2(960, 176), 70)
	play.sound = "patch"
	play.pressed.connect(func() -> void:
		if not main.turning and Save.is_open(main.chapter):
			main.turn(func() -> void: main.begin(main.chapter)))
	var top_row: Control = play
	if Save.trials_open():
		play.custom_minimum_size.x = 700
		play.size_flags_horizontal = SIZE_EXPAND_FILL
		var daily := Btn.make(T.t("daily"), "mimic", Kit.SUN, Vector2(236, 176), 34, true)
		daily.pressed.connect(func() -> void: main.open(_with(DungeonScreen.new())))
		if _news("daily"):
			_dot(daily)
		top_row = Kit.row([play, daily], 24)
	var row := []
	for d: Array in [["grow", "paw", GrowScreen], ["friends", Save.data.with[0] if not Save.data.with.is_empty() else "chick", FriendsScreen], ["wardrobe", "hat_beanie", WardrobeScreen]]:
		var b := Btn.make(T.t(d[0]), d[1], Kit.LINEN, Vector2(300, 190), 42, true)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void: main.open(_with(d[2].new())))
		if _news(d[0]):
			_dot(b)
		row.append(b)
	foot = Kit.col([card, top_row, Kit.row(row, 24)], 26)
	add_child(foot)

	away = Save.away_yarn(int(Time.get_unix_time_from_system()))
	if away == 0 and main.spun > 0:
		_offer_away()
	if away > 0:
		away_btn = Btn.make("+%d" % away, "chest", Kit.LINEN, Vector2(230, 230), 46, true)
		away_btn.tooltip_text = T.t("away")
		away_btn.pressed.connect(_collect)
		add_child(away_btn)
	resized.connect(_place)
	_show()
	_place()
	deal([title, card, top_row] + row + ([away_btn] if away > 0 else []), 0.05)


func _with(s: Screen) -> Screen:
	s.main = main
	return s


## Is there something to do behind this button?
func _news(id: String) -> bool:
	match id:
		"wardrobe":
			return Save.data.yarn >= Balance.knit_cost(Save.data.knits)
		"daily":
			for d: String in Balance.TRIALS:
				if Save.trial_left(d, Save.today()) > 0:
					return true
			return false
		"friends":
			for f: String in Save.data.friends:
				if Save.friend(f) < Balance.PET_MAX and Save.data.treats >= Balance.feed_cost(Save.friend(f)):
					return true
			return Save.data.with.size() < mini(Save.room(), Save.data.friends.size())
		"grow":
			if Save.stitches() > 0:
				return true
			for w: String in Balance.SEWING:
				var r := int(Save.data.sewing.get(w, 0))
				if r < Balance.SEWING[w].max and Save.data.buttons >= Balance.sewing_cost(r):
					return true
	return false


func _dot(b: Btn) -> void:
	var d := Dot.new()
	b.add_child(d)


func _place() -> void:
	var w := minf(size.x - 60.0, 1000.0)
	var x := (size.x - w) / 2.0
	purse.position = Vector2(x, main.top + 36)
	purse.size = Vector2(w, 104)
	title.position = Vector2(size.x / 2.0, main.top + 300)
	foot.size = Vector2(w, 0)
	var h := foot.get_combined_minimum_size().y
	foot.position = Vector2(x, size.y - h - 70.0)
	foot.size = Vector2(w, h)
	if away_btn:
		away_btn.position = Vector2(x + 6, foot.position.y - 290.0)
		away_btn.size = Vector2(230, 230)
	if twice_btn:
		twice_btn.position = Vector2(x + 6, foot.position.y - 190.0)
		twice_btn.size = Vector2(250, 130)


func _show() -> void:
	yarn.text = str(int(Save.data.yarn))
	buttons.text = str(int(Save.data.buttons))
	var c: int = main.chapter
	var is_open := Save.is_open(c)
	left.visible = true
	left.modulate.a = 1.0 if c > 0 else 0.0
	right.modulate.a = 1.0 if c < Balance.ENDLESS else 0.0
	if c == Balance.ENDLESS:
		number.text = "∞"
		name_.text = T.t("endless")
		info.text = (T.t("best", int(Save.data.endless)) if int(Save.data.endless) > 0 else T.t("fresh")) if is_open else T.t("locked")
	else:
		number.text = "%s / %d" % [T.t("chapter", c + 1), Balance.CHAPTERS.size()]
		name_.text = T.t(Balance.CHAPTERS[c].id)
		info.text = T.t("locked") if not is_open else (T.t("done") if int(Save.data.won[c]) > 0 else (T.t("best", int(Save.data.best[c])) if int(Save.data.best[c]) > 0 else T.t("fresh")))
	play.disabled = not is_open
	play.paint(Kit.CORAL)


func _go(d: int) -> void:
	var c := clampi(main.chapter + d, 0, Balance.ENDLESS)
	if c == main.chapter or busy or main.turning:
		return
	busy = true
	main.chapter = c
	_show()
	await main.turn(func() -> void: main.show_chapter(c))
	busy = false


func _collect() -> void:
	Save.data.yarn = int(Save.data.yarn) + away
	Save.data.last = int(Time.get_unix_time_from_system())
	Save.write()
	Sound.play("reveal1")
	main.arena.drop_yarn(Vector3(-1.0, 0.5, 1.6), mini(away, 24))
	main.arena.hero.squash_v += 6.0
	away_btn.queue_free()
	away_btn = null
	main.spun = away
	_offer_away()
	_place()
	_show()
	Kit.pulse(yarn, 0.3)


## After the basket is emptied: the same again for a clip, if the player likes.
func _offer_away() -> void:
	var how := Shop.offer("away")
	if how == "" or main.spun < 12:
		return
	twice_btn = Btn.clip(how, "+%d" % main.spun, "yarn" if how == "free" else "", Vector2(250, 130), 46)
	twice_btn.pressed.connect(func() -> void:
		var n: int = main.spun
		if n > 0 and await Shop.claim("away"):
			main.spun = 0
			Save.data.yarn = int(Save.data.yarn) + n
			Save.write()
			if is_inside_tree():
				Sound.play("reveal2")
				main.arena.drop_yarn(Vector3(-1.0, 0.5, 1.6), mini(n, 24))
				twice_btn.queue_free()
				twice_btn = null
				_show()
				Kit.pulse(yarn, 0.3))
	add_child(twice_btn)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and main.arena.home:
		var p: Vector2 = main.arena.cam.unproject_position(main.arena.hero.position + Vector3(0, 0.7, 0))
		if p.distance_to(e.position) < 260.0:  # everyone will poke the cat
			main.arena.hero.squash_v += [7.0, -8.0][randi() % 2]
			main.arena.puff(main.arena.hero.position + Vector3(0, 1.3, 0.2), Color("#F28C7A"), 6, 2.4)
			main.arena.home_state = "win"
			Sound.play("purr")
			get_tree().create_timer(1.1).timeout.connect(func() -> void: main.arena.home_state = "")


## The name, letter by letter, like felt letters pinned on a line.
class Title:
	extends Control
	var t := 0.0

	func _ready() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE

	func _process(dt: float) -> void:
		t += dt
		queue_redraw()

	func _draw() -> void:
		var f := Kit.font()
		for line in 2:
			var s: String = ["Whisker", "Tales"][line]
			var fs := 148 if line == 0 else 128
			var w := 0.0
			for ch in s:
				w += f.get_string_size(ch, 0, -1, fs).x + 2.0
			var x := -w / 2.0
			for i in s.length():
				var cw := f.get_string_size(s[i], 0, -1, fs).x
				var a := sin(t * 1.4 + i * 0.8 + line * 2.0) * 0.045
				draw_set_transform(Vector2(x + cw / 2.0, line * 124.0 + sin(t * 1.8 + i * 0.7) * 4.0), a)
				var at := Vector2(-cw / 2.0, fs * 0.3)
				var col: Color = [Kit.CORAL, Kit.SUN, Kit.TEAL, Color("#F2F0E4"), Color("#B682C9")][(i + line * 3) % 5]
				draw_string_outline(f, at + Vector2(0, 9), s[i], 0, -1, fs, 44, Color(0.24, 0.14, 0.09, 0.35))
				draw_string_outline(f, at, s[i], 0, -1, fs, 40, Kit.INK)
				draw_string_outline(f, at, s[i], 0, -1, fs, 16, Color("#FFF8E8"))
				draw_string(f, at, s[i], 0, -1, fs, col)
				x += cw + 2.0


## Three little sliders: settings.
class Sliders:
	extends Control

	func _ready() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for i in 3:
			var y := 31.0 + i * 17.0
			draw_line(Vector2(34, y), Vector2(82, y), Kit.INK, 6.0, true)
			draw_circle(Vector2([46, 70, 54][i], y), 8.5, Kit.CORAL)


## A striped awning: the shop.
class Awning:
	extends Control

	func _ready() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_rect(Rect2(38, 48, 56, 30), Color("#FFF8E8"))
		draw_rect(Rect2(38, 48, 56, 30), Kit.INK, false, 5.0)
		draw_rect(Rect2(60, 56, 14, 22), Kit.INK)
		for i in 5:
			var c := Kit.CORAL if i % 2 == 0 else Color("#FFF8E8")
			draw_rect(Rect2(28 + i * 15.2, 22, 15.2, 22), c)
			draw_circle(Vector2(35.6 + i * 15.2, 44), 7.6, c, true, -1.0, true)
		draw_line(Vector2(26, 21), Vector2(106, 21), Kit.INK, 6.0, true)


class Dot:
	extends Control
	var t := 0.0

	func _ready() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)

	func _process(dt: float) -> void:
		t += dt
		queue_redraw()

	func _draw() -> void:
		var r := 19.0 + sin(t * 5.0) * 2.5
		draw_circle(Vector2(-18, 14), r + 6.0, Color("#FFF8E8"))
		draw_circle(Vector2(-18, 14), r, Kit.CORAL)
