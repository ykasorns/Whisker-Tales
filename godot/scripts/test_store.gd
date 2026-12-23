extends Node
## A store made of cardboard: no money, no ads, no network. It behaves like the real ones
## where that matters: a window over the game, orders that wait until they are finished,
## and things bought for good that can be asked for again.

signal paid(receipt: String, id: String)
signal refused(id: String)

var book := []  # [receipt, id, finished]
var path := "user://test_store.json"
var hands_off := false  # unit tests: every window answers yes by itself
var says := true


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--save="):
			path = "user://test_store_%s.json" % a.substr(7)
			if "--fresh" in OS.get_cmdline_user_args():
				DirAccess.remove_absolute(path)
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if d is Array:
		book = d


func price(id: String) -> String:
	return "฿%d" % Balance.GOODS[id].baht


func buy(id: String) -> void:
	if not (says if hands_off else await _ask("%s  %s" % [T.t("g_" + id), price(id)], false)):
		refused.emit(id)
		return
	var receipt := "test-%d-%d" % [int(Time.get_unix_time_from_system()), randi()]
	book.append([receipt, id, false])
	_write()
	paid.emit(receipt, id)


func finish(receipt: String, id: String) -> void:
	for o: Array in book:
		if o[0] == receipt:
			o[2] = true
	if not (Balance.GOODS[id].has("keep") or Balance.GOODS[id].has("once")):
		book = book.filter(func(o: Array) -> bool: return o[0] != receipt)  # used up, may be bought again
	_write()


func orders() -> Array:
	return book.map(func(o: Array) -> Array: return [o[0], o[1]])


func clip_ready() -> bool:
	return true


func clip() -> bool:
	return says if hands_off else await _ask("", true)


func _write() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(book))


func _ask(what: String, is_clip: bool) -> bool:
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	var w := Window_.new()
	w.what = what
	w.is_clip = is_clip
	layer.add_child(w)
	var yes: bool = await w.answer
	layer.queue_free()
	return yes


class Window_:
	extends Screen
	signal answer(yes: bool)
	var what := ""
	var is_clip := false
	var left := 3.0
	var count: Label
	var yes: Btn

	func build() -> void:
		shade.color = Color(0.08, 0.07, 0.1, 0.94 if is_clip else 0.6)
		var c := Cloth.new(Color("#E9EDF2"), Color("#8A94A6"), 40.0, 50)
		c.custom_minimum_size = Vector2(860, 0)
		yes = Btn.make(T.t("test_done") if is_clip else T.t("test_yes"), "", Kit.TEAL, Vector2(340, 130), 44)
		yes.pressed.connect(func() -> void: answer.emit(true))
		var no := Btn.make(T.t("test_close"), "", Kit.LINEN, Vector2(340, 130), 44)
		no.pressed.connect(func() -> void: answer.emit(false))
		count = Kit.text("", 90)
		var note := Kit.wrap(T.t("test_clip_d") if is_clip else T.t("test_buy_d"), 36)
		note.custom_minimum_size.x = 740
		c.add_child(Kit.col([Kit.text(T.t("test_clip") if is_clip else T.t("test_buy"), 40, Kit.SOFT), count if is_clip else Kit.text(what, 52), note, Kit.row([no, yes], 30)], 26))
		column().add_child(c)
		if is_clip:
			yes.disabled = true
			yes.paint(Kit.TEAL)

	func _process(dt: float) -> void:
		if is_clip and yes.disabled:
			left -= dt
			count.text = str(ceili(maxf(left, 0.0)))
			if left <= 0.0:
				yes.disabled = false
				yes.paint(Kit.TEAL)
