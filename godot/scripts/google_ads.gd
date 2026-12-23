extends Node
## Rewarded clips from Google AdMob, Android only. Stands behind Shop like the test store does:
## clip_ready() and clip(). One clip is kept loaded; without network there is none, and no button.
## Asks only for calm ads: rated for everyone, not chosen by who the player is.

const Ids := preload("res://data/ad_ids.gd")
const FRESH := 50 * 60  # seconds a loaded clip is trusted
enum {UNKNOWN, NOT_NEEDED, NEEDED, GIVEN}  # the player's consent, as Google counts it

var ads: Object
var reward: Object
var consent: Object
var forms: Object
var asked := false
var begun := false
var form := -1
var uid := -1
var loaded := false
var loaded_at := 0.0
var again := 30.0
var patience := 10.0
var shown := false
var closed := false
var earned := false


static func here() -> bool:
	return Engine.has_singleton("PoingGodotAdMobRewardedAd") and Ids.clip() != ""


func _init() -> void:
	ads = Engine.get_singleton("PoingGodotAdMob")
	reward = Engine.get_singleton("PoingGodotAdMobRewardedAd")
	consent = Engine.get_singleton("PoingGodotAdMobConsentInformation")
	forms = Engine.get_singleton("PoingGodotAdMobUserMessagingPlatform")
	var on := func(who: Object, what: String, f: Callable) -> void: who.connect(what, f, CONNECT_DEFERRED)
	on.call(consent, "on_consent_info_updated_success", _consent_known)
	on.call(consent, "on_consent_info_updated_failure", func(e: Dictionary) -> void:
		_log("consent", e)
		asked = false  # no network, most likely: ask again next time the player is home
		_begin())
	on.call(forms, "on_consent_form_load_success_listener", func(id: int) -> void: form = id; wake())
	on.call(forms, "on_consent_form_load_failure_listener", func(e: Dictionary) -> void: _log("form", e); _begin())
	on.call(forms, "on_consent_form_dismissed", func(_id: int, _e: Dictionary) -> void: _begin())
	on.call(ads, "on_initialization_complete", func(_d: Dictionary) -> void: _load())
	on.call(reward, "on_rewarded_ad_loaded", _loaded)
	on.call(reward, "on_rewarded_ad_failed_to_load", _failed)
	on.call(reward, "on_rewarded_ad_showed_full_screen_content", func(id: int) -> void: if id == uid: shown = true)
	on.call(reward, "on_rewarded_ad_user_earned_reward", func(id: int, _d: Dictionary) -> void: if id == uid: earned = true)
	on.call(reward, "on_rewarded_ad_dismissed_full_screen_content", func(id: int) -> void: if id == uid: closed = true)
	on.call(reward, "on_rewarded_ad_failed_to_show_full_screen_content", func(id: int, e: Dictionary) -> void:
		_log("show", e)
		if id == uid: closed = true)


## Called every time the player comes home. The first time asks Google about consent; a form,
## where the law wants one, is only ever shown here and never over a fight.
func wake() -> void:
	if not asked:
		asked = true
		var how: Variant = {"debug_geography": 1, "test_device_hashed_ids": []} if OS.is_debug_build() and "--eea" in OS.get_cmdline_user_args() else null
		consent.update({"tag_for_under_age_of_consent": false, "consent_debug_settings": how})
	elif form >= 0 and get_tree().current_scene.get("state") == "home":
		var id := form
		form = -1
		forms.show(id)


func _consent_known() -> void:
	if consent.get_consent_status() == NEEDED and consent.get_is_consent_form_available():
		forms.load_consent_form()
	else:
		_begin()


func _begin() -> void:
	# Google's test ads need no consent, and its test app has no form to give one with.
	if begun or not (consent.get_consent_status() in [NOT_NEEDED, GIVEN] or OS.is_debug_build()):
		return
	begun = true
	ads.initialize()


## Players in some countries may change their mind later: Settings shows a button for it.
func may_change_mind() -> bool:
	return asked and consent.get_privacy_options_requirement_status() == 2


func change_mind() -> void:
	forms.show_privacy_options_form()


func _load() -> void:
	if Save.owns("noads"):
		return
	loaded = false
	ads.set_publisher_first_party_id_enabled(false)
	var none: Array[String] = []
	ads.set_request_configuration({"max_ad_content_rating": "G", "tag_for_child_directed_treatment": -1, "tag_for_under_age_of_consent": -1}, none)
	uid = reward.create()
	reward.load(Ids.clip(), {"mediation_extras": {}, "extras": {"npa": "1"}, "google_request_agent": "Godot-PoingStudios-5.1.0"}, none, uid)


func _loaded(id: int) -> void:
	if id != uid:
		return
	loaded = true
	loaded_at = Time.get_unix_time_from_system()
	again = 30.0
	_log("clip ready", {})


func _failed(id: int, e: Dictionary) -> void:
	if id != uid:
		return
	_log("load", e)
	await get_tree().create_timer(again).timeout
	again = minf(again * 2.0, 480.0)
	_load()


func clip_ready() -> bool:
	if loaded and absf(Time.get_unix_time_from_system() - loaded_at) > FRESH:
		reward.destroy(uid)
		_load()
	return loaded


## True once Google says the reward was earned. The game keeps running under the clip, unheard.
func clip() -> bool:
	loaded = false
	shown = false
	closed = false
	earned = false
	var id := uid
	Sound.hushed = true
	reward.show(id)
	var t := 0.0
	while not closed and (shown or t < patience):  # a clip that never opens must not lock the game
		await get_tree().process_frame
		t += minf(get_process_delta_time(), 0.1)
	t = 0.0
	while not earned and t < 1.0:  # SDK 1.4.0 may tell of the reward after the clip has closed
		await get_tree().process_frame
		t += minf(get_process_delta_time(), 0.1)
	Sound.hushed = false
	var won := earned
	reward.destroy(id)
	_load()
	return won


func _log(what: String, e: Dictionary) -> void:
	if OS.is_debug_build():
		print("ads: ", what, " ", e.get("code", e.get("error_code", "")), " ", e.get("message", ""))
