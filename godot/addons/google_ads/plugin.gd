@tool
extends EditorPlugin

var out := Out.new()


func _enter_tree() -> void:
	add_export_plugin(out)


func _exit_tree() -> void:
	remove_export_plugin(out)


## A build for players gets the ad code only once the real ids are filled in (data/ad_ids.gd).
## Until then it has no ads, no network permission and no advertising id.
class Out:
	extends EditorExportPlugin
	const Ids := preload("res://data/ad_ids.gd")

	func _get_name() -> String:
		return "GoogleAds"

	func _supports_platform(p: EditorExportPlatform) -> bool:
		return p is EditorExportPlatformAndroid

	func _wanted(debug: bool) -> bool:
		return debug or Ids.ready()

	func _get_android_libraries(_p: EditorExportPlatform, debug: bool) -> PackedStringArray:
		if not _wanted(debug):
			return []
		var kind := "debug" if debug else "release"
		return ["res://addons/google_ads/libs/poing-godot-admob-ads-%s.aar" % kind, "res://addons/google_ads/libs/poing-godot-admob-core-%s.aar" % kind]

	func _get_android_dependencies(_p: EditorExportPlatform, debug: bool) -> PackedStringArray:
		return ["com.google.android.libraries.ads.mobile.sdk:ads-mobile-sdk:1.4.0", "androidx.constraintlayout:constraintlayout:2.2.0"] if _wanted(debug) else []

	func _get_android_manifest_application_element_contents(_p: EditorExportPlatform, debug: bool) -> String:
		return '<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="%s"/>\n' % (Ids.APP if Ids.APP != "" else Ids.TEST_APP) if _wanted(debug) else ""
