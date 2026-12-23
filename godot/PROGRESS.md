STATUS: v1 DONE, v2 IN PROGRESS (10 chapters, upgrades, friends: see the end of DESIGN.md)

# Whisker Tales, rebuilt from zero in Godot (YK, 2026-12-22 21:17)

YK's words: scrap the old game completely, redo from 0 in Godot, target the Android
store first, "design it and build it", work through the night until YK looks in the
morning; if a usage limit hits, wait and carry on by itself after the reset.

Rules that still hold: reply in Thai, code/comments English, never commit/push unless
YK asks, no public deploy, no keystore/passwords made for YK, no personal data sent out.
The old Flutter app stays on disk until YK confirms deleting (it has uncommitted work).

- Godot binary: /Users/kolupy/Developer/guild-master-manager/.tools/Godot.app (4.8, use read-only)
- Android SDK: /opt/homebrew/share/android-commandlinetools · JDK: /opt/homebrew/opt/openjdk@17
- ART RULE (YK 2026-12-22): NO Codex or any other image generator. Claude makes every picture itself: models from code (SDF meshes), shaders, SVG. Same for sound.
- `. tools/env.sh` sets GD (Godot), V (python with skimage), S (scratch), ANDROID_HOME, JAVA_HOME. If $S/venv is gone: make a venv, pip install numpy scikit-image pillow
- Models: `$V tools/models.py [names]` (tools/sdf.py = modeller). Look at them: `$GD --path . --resolution 1500x1000 -s tests/lineup.gd -- $S/a.png 25 mochi wolf ...`
- YK watches the web build at http://localhost:8780 (tools/serve.py in their Terminal, serves build/web)
- Auto-resume: session cron every 30 min (delete when STATUS is DONE)

See DESIGN.md for the design. Steps below are ticked as they finish.

## Steps
- [x] 1 toolchain: export templates, Android settings, empty project exports an APK
- [x] 2a 41 models made (2026-12-22 21:30), look great
- [x] 2 rest of art made by code: SDF plush models (Mochi, enemies, props), felt/knit shader, ground, UI, icon
- [x] 3 core fight: move, yarn throw/ricochet/snap, enemies, hits, death, 60 fps
- [x] 4 run: pages, perks, bosses, page turn, results
- [x] 5 home: knit, gear on Mochi, upgrades, settings, save, onboarding, TH/EN
- [x] 6 sound and music
- [x] 7 balance by simulated runs, tests
- [x] 8 Android: APK in emulator, AAB config, icon, store listing text + screenshots
- [x] 9 final review, report

## Architecture
- scripts/fight.gd: rules only, runs headless (step(dt), signals). scripts/arena.gd: 3D view of a Fight.
- scripts/puppet.gd: spring animation of a model's named parts. shaders/plush.gdshader: one cloth shader.
- scripts/ui/*: screens in code. data/balance.gd: every number. scripts/save.gd: autoload Save.
- Exports: `. tools/env.sh; gdx_setup; gdx --headless --path . --export-release Web build/web/index.html` / `--export-debug Android build/android/whisker-tales.apk` (gdx = private HOME so YK's editor settings are untouched). Android uses Gradle: on a fresh checkout add `--install-android-build-template` once, because `android/` is not in git
- Playtest: `bash tools/tour.sh name fresh steps...` (tests/tour.gd lists the steps) -> $S/t_name.png. Balance bots: tests/bots.gd

## Waiting for YK
- Try it on a real phone (never done: only the emulator) and listen to the sound (never heard by ear)
- OK the package id com.kasorns.whiskertales (cannot change after the first upload)
- Upload key + `bash tools/release.sh`, privacy policy page, Play Console forms: see store/LISTING.md
- Decide: delete the old Flutter game (has uncommitted work), commit this folder

## v2 steps (YK 2026-12-23)
- [x] 1 data + rules (fight.gd, foes.gd, friends.gd, save.gd v2 with migration, career bot: tools/career.sh)
- [x] 2 models (tools/models2.py, tools/build2.sh), icons, 10 grounds (webp), 7 chapter tunes + last boss tune
- [x] 3 view: chapters 4-10 and their bosses looked at on screen
- [x] 4 screens looked at in TH and EN: grow_screen, sewing_box, friends_screen, contents_screen, home, result
- [x] 5 final balance (ch7 and ch10 are the hardest), tests, tours, APK + web build, LISTING.md + pictures
- Committed 2026-12-23 (YK said commit). Push only when YK asks.

## Daily dungeons (YK 2026-12-23)
- [x] rules, numbers, save state, 4 grounds, 8 models, tune "daily", dungeon_screen, loot_screen, home button, treats for friends
- Checks: tests/test.tscn (unit), tests/same.gd (chapters unchanged), tests/trial.gd (dungeon scores), tools/career.sh with EXTRA="days=1"
- Store pictures: `bash tools/store.sh`, then `$V tools/store_art.py`
- Committed as d72b347 and pushed 2026-12-23

## Shop and clips (YK 2026-12-23)
- [x] shop, 3 outfits, 4 clip buttons, get-up screen, test store, unit tests, balance bots with the real cap
- [x] bought and worn by real taps in the emulator, still there after the app was killed
- [x] AdMob with Google's test ads, target API 36, seen in the emulator: watched, left halfway, get up in a fight, no network, European consent form
- [ ] Play Billing (needs the products in Play Console first)
- [ ] YK: AdMob account + ids into data/ad_ids.gd, products in Play Console
- Committed and pushed 2026-12-23 (YK said go)
