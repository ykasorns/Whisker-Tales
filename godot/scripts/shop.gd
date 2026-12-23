extends Node
## The counter between the game and whoever takes the money or shows the clips.
## The game only asks this node. Behind it stand a store (today only the test store,
## scripts/test_store.gd, which costs nothing; Google Play comes in later with the same calls)
## and someone who shows clips: Google (scripts/google_ads.gd) on Android, else the test store.
## Without a store the game has no shop, without clips it has no clip buttons.
##
## A store has: price(id) -> String, buy(id) [signal paid(receipt, id), refused(id)],
## finish(receipt, id), orders() -> [[receipt, id]] still owned or not handed over yet.
## Whoever shows clips has: clip_ready() -> bool, clip() -> bool (coroutine: true = watched to the end).

const Google := preload("res://scripts/google_ads.gd")

signal changed  # goods came in
signal bought(id: String)

var store: Node
var ads: Node
var gifts := false  # what a clip would give is simply given (the web, YK 2026-11-25)
var busy := false


func _ready() -> void:
	match _which():
		"test":
			store = load("res://scripts/test_store.gd").new()
			add_child(store)
			store.paid.connect(_on_paid)
			store.refused.connect(func(_id: String) -> void:
				busy = false
				changed.emit())
			ads = store
			_collect()
		"web":
			gifts = true
	if Google.here():
		ads = Google.new()
		add_child(ads)


## The player is home and nothing is going on: the moment for a consent form, if one is due.
## Nothing is asked before the first run has been played, nor of those who paid for no ads.
func wake() -> void:
	if ads is Google and int(Save.data.runs) > 0 and not Save.owns("noads"):
		ads.wake()


## The test store never opens in a build made for players.
func _which() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shop=") and OS.is_debug_build():
			return a.substr(7)
	if "--test" in OS.get_cmdline_user_args():
		return ""
	if OS.has_feature("web"):
		var at := str(JavaScriptBridge.eval("location.hostname + location.search"))
		return "test" if at in ["localhost", "127.0.0.1"] else "web"
	return "test" if OS.is_debug_build() else ""


# --- buying ---------------------------------------------------------------------------

func sells() -> bool:
	return store != null and Save.shop_open()


func price(id: String) -> String:
	return store.price(id) if store else ""


func buy(id: String) -> void:
	if store == null or busy or not Save.can_buy(id):
		return
	busy = true
	store.buy(id)


func _on_paid(receipt: String, id: String) -> void:
	busy = false
	_hand_over(receipt, id)
	changed.emit()


func _hand_over(receipt: String, id: String) -> bool:
	var fresh: bool = Save.deliver(receipt, id)
	if fresh:
		bought.emit(id)
	store.finish(receipt, id)  # also when known: the store may have missed it the first time
	return fresh


## Orders the store still holds: cut off halfway, or bought on another phone.
func _collect() -> int:
	var n := 0
	for o: Array in store.orders():
		if _hand_over(o[0], o[1]):
			n += 1
	return n


func restore() -> int:
	var n := _collect() if store else 0
	changed.emit()
	return n


# --- clips ----------------------------------------------------------------------------

## "" = nothing to offer now, "clip" = for watching one, "free" = just take it.
func offer(spot: String) -> String:
	if int(Save.data.runs) == 0 or Save.clips_left(spot, Save.today()) < 1:
		return ""
	if gifts or Save.owns("noads"):
		return "free"
	return "clip" if ads != null and ads.clip_ready() else ""


## True once the player has earned it. Nothing is used up by a clip closed too early.
func claim(spot: String) -> bool:
	var how := offer(spot)
	if how == "" or busy:
		return false
	if how == "clip":
		busy = true
		var seen: bool = await ads.clip()
		busy = false
		if not seen:
			return false
	return Save.clip_used(spot, Save.today())
