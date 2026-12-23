extends RefCounted
## AdMob ids. They are not secret: every app carries its own in plain sight.
## YK fills in APP and CLIP from the AdMob page (both look like ca-app-pub-..., APP has a ~, CLIP a /).
## Debug builds always show Google's test ads, so nobody taps a real one while testing.

const APP := ""
const CLIP := ""
const TEST_APP := "ca-app-pub-3940256099942544~3347511713"
const TEST_CLIP := "ca-app-pub-3940256099942544/5224354917"


static func ready() -> bool:
	return APP != "" and CLIP != ""


static func clip() -> String:
	return TEST_CLIP if OS.is_debug_build() else CLIP
