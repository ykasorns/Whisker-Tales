# Signed bundle for Play. The key and its password belong to YK: they are only typed here, never saved.
# First time only, make the key (keep the file and password somewhere safe):
#   keytool -genkeypair -v -keystore ~/whisker-upload.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
# Raise version/code in export_presets.cfg for every upload.
cd "$(dirname "$0")/.." && . tools/env.sh && gdx_setup
grep -q '^const APP := "ca-app' data/ad_ids.gd && grep -q '^const CLIP := "ca-app' data/ad_ids.gd && echo "Ads: ON. Check the ads and data answers in store/LISTING.md." || echo "Ads: OFF (data/ad_ids.gd is empty). This bundle has no ads and no clip rewards."
read -r -p "Keystore file [$HOME/whisker-upload.jks]: " k; read -r -p "Alias [upload]: " u; read -r -s -p "Password: " p; echo
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="${k:-$HOME/whisker-upload.jks}" GODOT_ANDROID_KEYSTORE_RELEASE_USER="${u:-upload}" GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$p"
t=(); [ -d android/build ] || t=(--install-android-build-template)
gdx --headless --path . ${t[@]+"${t[@]}"} --export-release "Android Play" build/android/whisker-tales-release.aab && ls -la build/android/whisker-tales-release.aab
