The Android half of the Poing Studios AdMob plugin v5.1.0 (MIT, see LICENSE), nothing else of it.
Source: github.com/poingstudios/godot-admob-plugin, release v5.1.0, android-template-v4.8.0.zip, folder ads/libs
sha256 of that zip: f7fdf644d50c0e231d8f02ae044057e489d0bcafcf50e908a4858477e7ee05ee
The full plugin is left out on purpose: it downloads files during headless exports and adds 5 MB of samples.
plugin.gd (ours) puts the libraries into Android exports; scripts/google_ads.gd (ours) talks to them.
