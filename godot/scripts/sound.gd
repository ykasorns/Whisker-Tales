extends Node
## Sound effects with a small voice pool, and music that fades between tracks.

const RATE := {"throw": 0.05, "yarn": 0.045, "knit": 0.03, "sprout": 0.06, "shoot": 0.05, "pop": 0.03}
var streams := {}
var voices: Array[AudioStreamPlayer] = []
var turn := 0
var last := {}
var tunes: Array[AudioStreamPlayer] = []
var now := ""
var on := 0
var duck := 1.0
var asleep := false
var hushed := false:  # something with its own sound is in front of the game
	set(v):
		hushed = v
		AudioServer.set_bus_mute(0, asleep or hushed)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		voices.append(p)
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.volume_linear = 0.0
		add_child(p)
		tunes.append(p)


func play(id: String, pitch := 1.0, vol := 1.0) -> void:
	var v: float = Save.data.sfx * vol
	if v <= 0.01:
		return
	var t := Time.get_ticks_msec() / 1000.0
	if t - last.get(id, -1.0) < RATE.get(id, 0.02):
		return
	last[id] = t
	if not streams.has(id):
		streams[id] = load("res://assets/audio/%s.wav" % id)
	var p := voices[turn]
	turn = (turn + 1) % voices.size()
	p.stream = streams[id]
	p.pitch_scale = pitch
	p.volume_linear = v
	p.play()


func music(id: String) -> void:
	if id == now:
		return
	now = id
	on = 1 - on
	if id == "":
		return
	var s: AudioStreamOggVorbis = load("res://assets/audio/%s.ogg" % id)
	s.loop = true
	tunes[on].stream = s
	tunes[on].volume_linear = 0.0
	tunes[on].play()


func buzz(ms: int) -> void:
	if Save.data.buzz and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms, 0.45)


func _process(dt: float) -> void:
	duck = move_toward(duck, 1.0, dt * 0.8)
	for i in 2:
		var want: float = Save.data.music * 0.8 * duck if i == on and now != "" else 0.0
		tunes[i].volume_linear = move_toward(tunes[i].volume_linear, want, dt * 1.4)
		if tunes[i].volume_linear <= 0.0 and tunes[i].playing and i != on:
			tunes[i].stop()
		tunes[i].stream_paused = Save.data.music <= 0.01


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		asleep = true
		hushed = hushed
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		asleep = false
		hushed = hushed
