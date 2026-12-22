export GD=/Users/kolupy/Developer/guild-master-manager/.tools/Godot.app/Contents/MacOS/Godot
export S=/private/tmp/claude-501/-Users-kolupy-whisker-tales/36d69ec7-8888-483b-9f77-2e6399a0fbca/scratchpad/gd
export V=$S/venv/bin/python
export ANDROID_HOME=/opt/homebrew/share/android-commandlinetools JAVA_HOME=/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home
# A private Godot config for exports: YK's shared editor settings stay untouched.
export X=$S/home REAL="$HOME/Library/Application Support/Godot"
gdx() { HOME=$X "$GD" "$@"; }
# Godot 4.8 looks for build-tools 36.1.0; the SDK here has 36.0.0, which does the same job.
# A private folder of links stands in, so the shared SDK is not changed.
export SDK=$S/sdk
gdx_setup() { mkdir -p $SDK/build-tools; for d in $ANDROID_HOME/*; do [ $(basename $d) = build-tools ] || ln -sfn $d $SDK/$(basename $d); done; for d in $ANDROID_HOME/build-tools/*; do ln -sfn $d $SDK/build-tools/$(basename $d); done; [ -e $SDK/build-tools/36.1.0 ] || ln -sfn $ANDROID_HOME/build-tools/36.0.0 $SDK/build-tools/36.1.0
G="$X/Library/Application Support/Godot"; mkdir -p "$G" $X/Library/Caches; ln -sfn "$REAL/export_templates" "$G/export_templates"
printf '[gd_resource type="EditorSettings" format=3]\n\n[resource]\nexport/android/java_sdk_path = "%s"\nexport/android/android_sdk_path = "%s"\nexport/android/debug_keystore = "%s"\nexport/android/debug_keystore_user = "androiddebugkey"\nexport/android/debug_keystore_pass = "android"\n' "$JAVA_HOME" "$SDK" "$HOME/.android/debug.keystore" > "$G/editor_settings-4.8.tres"; }
