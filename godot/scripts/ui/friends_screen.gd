class_name FriendsScreen
extends Screen
## Friends found in the book: who comes along, and who gets a treat.

var cells := {}
var picked := ""
var treats: Label
var room: Label
var face: TextureRect
var name_: Label
var words: Label
var star: Label
var take: Btn
var feed: Btn


func build() -> void:
	dim(0.55)
	treats = Kit.text("", 48)
	room = Kit.text("", 32, Kit.SOFT)
	var head := Kit.row([Kit.text(T.t("friends"), 64), Kit.gap(20), Kit.pic(Kit.icon("cookie"), 74), treats], 12)
	var grid := Kit.col([], 16)
	for r in 2:
		var line := Kit.row([], 14)
		for i in 5:
			var c := Cell.new()
			c.n = r * 5 + i
			c.id = Balance.CHAPTERS[c.n].friend
			c.pressed.connect(_pick.bind(c.id))
			cells[c.id] = c
			line.add_child(c)
		grid.add_child(line)
	face = Kit.pic(null, 250)
	name_ = Kit.text("", 48, Kit.INK, false)
	words = Kit.wrap("", 36, Kit.SOFT, false)
	words.custom_minimum_size = Vector2(590, 100)
	star = Kit.wrap("", 32, Color("#B9822B"), false)
	star.custom_minimum_size = Vector2(590, 84)
	take = Btn.make(" ", "", Kit.TEAL, Vector2(400, 130), 44)
	take.pressed.connect(func() -> void:
		Save.walk_with(picked)
		_show()
		Kit.pulse(cells[picked], 0.16))
	feed = Btn.make(" ", "cookie", Kit.CORAL, Vector2(440, 130), 44)
	feed.sound = ""
	feed.pressed.connect(func() -> void:
		if Save.feed(picked):
			Sound.play("munch")
			Sound.buzz(20)
			if Save.friend(picked) == Balance.PET_STAR:
				Sound.play("reveal3")
			Kit.pulse(face, 0.22)
			_show())
	var c := Cloth.new(Kit.LINEN, Color("#D98A6C"), 60.0, 44)
	c.custom_minimum_size = Vector2(980, 0)
	c.add_child(Kit.col([head, room, Kit.gap(2), grid, Kit.gap(4), Kit.row([face, Kit.col([name_, words, star], 4)], 24), Kit.row([take, feed], 30)], 16))
	var back := Btn.make("<", "", Kit.LINEN, Vector2(150, 150), 60)
	back.pressed.connect(func() -> void: main.home())
	column().add_child(Kit.col([c, Kit.row([back])], 50))
	picked = Save.data.with[0] if not Save.data.with.is_empty() else Balance.CHAPTERS[0].friend
	_show()
	deal([c, back], 0.1)


func _pick(id: String) -> void:
	Sound.play("tap")
	picked = id
	_show()
	Kit.pulse(cells[id], 0.1)


func _show() -> void:
	treats.text = str(int(Save.data.treats))
	room.text = T.t("room%d" % Save.room())
	for c: Cell in cells.values():
		c.on = c.id == picked
		c.refresh()
	var lv := Save.friend(picked)
	face.texture = Kit.icon(picked)
	face.modulate = Color.WHITE if lv > 0 else Color(0.3, 0.22, 0.2, 0.35)
	var n: int = cells[picked].n
	if lv == 0:
		name_.text = T.t("lost_in", n + 1)
		words.text = T.t("beat_to_save")
		star.text = ""
	else:
		name_.text = "%s · %d" % [T.t(picked), lv]
		words.text = T.t(picked + "_d")
		star.text = T.t("at5", T.t(picked + "_5"))
		star.modulate.a = 1.0 if lv >= Balance.PET_STAR else 0.6
	take.words(T.t("rest_pet") if picked in Save.data.with else T.t("take"))
	take.disabled = lv == 0
	take.paint(Kit.TEAL)
	var full := lv >= Balance.PET_MAX
	feed.words(T.t("grown") if full else "%s  %d" % [T.t("feed"), Balance.feed_cost(maxi(1, lv))])
	feed.image.visible = not full
	feed.disabled = lv == 0 or full or int(Save.data.treats) < Balance.feed_cost(lv)
	feed.paint(Kit.CORAL)


class Cell:
	extends Button
	var id := ""
	var n := 0
	var on := false
	var image: TextureRect

	func _ready() -> void:
		custom_minimum_size = Vector2(164, 186)
		focus_mode = FOCUS_NONE
		for s in ["normal", "hover", "pressed", "disabled", "focus"]:
			add_theme_stylebox_override(s, StyleBoxEmpty.new())
		image = Kit.pic(Kit.icon(id), 132)
		image.position = Vector2(16, 14)
		image.size = Vector2(132, 132)
		add_child(image)

	func refresh() -> void:
		image.modulate = Color.WHITE if Save.friend(id) > 0 else Color(0.35, 0.26, 0.22, 0.2)
		queue_redraw()

	func _draw() -> void:
		var lv := Save.friend(id)
		var along: bool = id in Save.data.with
		var s := StyleBoxFlat.new()
		s.set_corner_radius_all(36)
		s.bg_color = (Color("#BFE5DC") if along else Color("#FBE3B8")) if lv > 0 else Color("#EFE1C6")
		if on:
			s.set_border_width_all(8)
			s.border_color = Kit.CORAL
		draw_style_box(s, Rect2(Vector2.ZERO, size))
		for i in Balance.PET_MAX if lv > 0 else 0:
			draw_circle(Vector2(22 + i * 13.4, 166), 4.6, (Color("#D9912B") if lv >= Balance.PET_STAR else Kit.CORAL) if i < lv else Color(0.3, 0.2, 0.15, 0.18), true, -1.0, true)
		if along:  # a little paw tag: this one comes along
			draw_circle(Vector2(140, 26), 22, Kit.TEAL, true, -1.0, true)
			draw_texture_rect(Kit.icon("paw"), Rect2(124, 10, 32, 32), false)
