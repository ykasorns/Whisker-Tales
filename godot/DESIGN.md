# Whisker Tales — design (Godot rebuild)

## One line
Mochi, a knitted cat, dives into torn storybook pages and sews them back together
with a bouncing ball of yarn. One thumb, one page at a time, five-minute runs.

## Why this and not the old game
The old idle RPG was mostly watching: numbers, frames and menus on top of a small fight.
Whatever polish went in, the player's hand did nothing. The new game is about the feel of
one action, throwing yarn, and every system feeds that action.
Kept: Mochi, the storybook, knitting your own gear, being able to let it play by itself.

## Look
A tabletop stop-motion set: needle felt, knitted yarn, linen, buttons. Everything is real
3D, modelled by code (smooth-blended SDF shapes turned into meshes) with one felt/knit
shader, so every character belongs to the same world. Camera about 50° down.
Characters are plush puppets with a small rig (body, head, ears, arms, feet, tail) moved by
springs: hop, squash, lean, wobble. No picture frames, always smooth.
No generated images (YK, 2026-12-22): all art is made in code.
UI is linen cards with blanket stitching and wooden buttons. Few elements, big, lots of air.
Never more than one number that matters on screen at a time.

## Core action: throw, link, SNAP
- Drag anywhere to move. Mochi throws by itself at the nearest enemy.
- The ball bounces enemy to enemy (3 at first) and leaves its thread between them.
- When it comes back to Mochi the thread is pulled tight: every linked enemy is yanked
  toward the middle and takes snap damage. More links = bigger snap.
- Tap = pounce: a short leap through danger (invulnerable), 1.6 s cooldown.
- AUTO switch: Mochi steers and pounces by itself (well enough for easy pages, not bosses).

## Run
Book → chapter → 8 pages (about 20–35 s each). Enemies pop up out of the paper like a
pop-up book. Clear the page → pick 1 of 3 patches → the page turns (real page curl).
Page 4 is a rest/treasure page after a harder wave, page 8 is the boss.
Dead = the run ends, you keep all yarn. No energy, no timers, no ads. (Chapters are never limited. Only the daily dungeons count runs, see below.)

### Chapters
1. Felt Meadow — boss: Old Tangle (a huge knot that rolls and spits loops)
2. Midnight Attic — boss: Moth Queen (circles, dust rings, calls moths)
3. Wool Winter — boss: Scissor Wolf (dash cuts, cuts your thread)
After chapter 3: Endless Tale (loops through the worlds, gets harder, best page is kept).

### Enemies
| id | behaviour |
|---|---|
| pompom | hops at you |
| beetle (button ladybird) | stops, shakes, charges in a line |
| spool | keeps distance, shoots pins (telegraphed) |
| sock | slow, splits into two small ones |
| moth | flies in arcs, hard to line up |
| cushion (pincushion hedgehog) | puffs up, then a ring of pins |

### Patches (perks), each up to 3 ranks
bounce +1 · second ball · hot thread (burns) · frost wool (slows) · tight knot (snap ×)
· quick paws (throw speed) · big ball · needles (orbit Mochi) · button bomb (every 4th hit
explodes) · fluffy (max HP + heal) · catnip (move speed) · nine lives (one revive)
· static (snap jumps to a near enemy) · magnet and luck.

## Between runs
- Yarn from runs → **Knit**: pull the thread and Mochi knits one item: hat, scarf, mitts,
  charm; 5 rarities. Hats and scarves are seen on Mochi in the fight.
- A duplicate strengthens the item you have (level up). Nothing to sort, nothing to sell.
- Buttons from bosses → **Sewing box**: 6 permanent upgrades.
- Away yarn: Mochi knits while you are away (max 8 h), collected with one tap.

## First minute
No text wall. The game opens straight on page 1 with one enemy, a hand draws a circle:
"drag". First kill → second enemy → link and snap happen by themselves. Home appears
only after the first run.

## Technical
Godot 4.8, GDScript, Compatibility renderer, portrait 1080×2400 base, stretch expand.
Fight rules in plain scripts that also run headless (for balance bots and tests).
Data in one file (`data/balance.gd`). Save: JSON with backup copy in user://.
TH + EN. Only the VIBRATE permission (no prompt), no network, no SDKs: the store's data form is "nothing collected".
Package id proposal: `com.kasorns.whiskertales` (YK must confirm before the first upload).


# Version 2: ten chapters, growing Mochi, friends (YK, 2026-12-23)

YK asked: think up a character upgrade system and a pet system, then go from 3 to 10
chapters with monsters that fit each chapter's theme.

## Story in one breath
Someone pulled the threads out of the storybook: the Unraveler. Each boss keeps one of
Mochi's friends shut in its chapter. Beat the boss, the friend comes home. Chapter 10 is
the Unraveler.

## Chapters (order of 1-3 is unchanged, old saves keep everything)
| # | id | theme | foes (all fit the theme) | boss | friend |
|---|---|---|---|---|---|
| 1 | meadow | felt meadow | pompom, beetle, bee, snail | tangle | chick |
| 2 | attic | midnight attic | moth, spool, spider, sock, cushion | mothqueen | mouse |
| 3 | winter | wool winter | penguin, snowlet, sock (winter wool) | wolf | seal |
| 4 | beach | button beach | crab, jelly, puffer | octopus | turtle |
| 5 | bakery | sugar bakery | gummy, donut, cupcake | gingerking | piglet |
| 6 | hollow | pumpkin hollow | bat, ghost, pumpkin | scarecrow | owl |
| 7 | toybox | clockwork toy box | robot, top, jackbox | nutcracker | pup |
| 8 | desert | needle desert | snake, cactus, scorpion | cobra (measuring tape) | fennec |
| 9 | sky | cloud castle | crane, storm, balloon | kite dragon | dragonet |
| 10 | stars | knitted stars | alien, ufo, comet | unraveler | starfox |
Endless Tale opens after chapter 3 and walks through every chapter opened so far.

## New fight pieces
- Zone: a stitched circle that warns, then hurts (stomps, lobs, lightning, puddles). Always
  a warning first; never more than the player can walk out of.
- Behaviours are shared and set by numbers in balance.gd: hop, chase, charge, shoot, ring,
  fly, roll, lob, leap, turret, blink, phase, strafe, march. Bosses are lists of moves.
- Armour (snail, jack in his closed box): thrown yarn does 30%, a snap goes straight through.

## Growing Mochi (one screen, "Mochi")
1. Level: every page gives experience. A level gives a little of everything and 1 stitch.
2. Skill quilt: 3 strips x 5 patches, bought with stitches, top to bottom. Each strip
   changes how one verb feels: Throw, Snap, Pounce. No wrong choices: level 28 fills it.
3. Sewing box: as before, buttons from bosses, now deeper (max 20).
Gear (wardrobe) stays as it is: luck. Level is time. Quilt is choice. Buttons are bosses.

## Friends
One walks with Mochi, two once five are home. Each does one thing by itself, and it has to
help the link-and-snap: gather, hold, open, heal, shield.
Fed with treats, from the picnic dungeon and from every boss. Level 1-10; at 5 a bow and a stronger trick.

# Daily dungeons (YK, 2026-12-23)
One dungeon for every resource. Open after the first boss. Three runs a day in each, reset at
the phone's midnight. The run is spent at the door; whatever was won is always paid, also when
the player leaves early, falls, or the phone closes the game. The score is saved every 4 s, so a
closed browser tab loses a few seconds at most. No tickets, no re-rolls. One more run a day in each
for a clip, see "Shop and clips".

| id | gives | used for | how it is played |
|---|---|---|---|
| cave | yarn | wardrobe | 60 s of enemies without end. Score = beaten. Golden pompoms flee and count 6 |
| vault | buttons | sewing box | 60 s against one hungry chest. Shut = armoured, only a snap gets in. Open = hit it |
| meteor | xp | Mochi's level | 45 s, no enemies and no throwing. Catch falling stars, keep out of the red circles |
| picnic | treats | friends | 80 s. Ants carry off 20 cookies. Beat a carrier and the cookie comes back. Score = left |

- 10 levels each, own strength (not the chapter's): every level x1.21. Two stars open the next.
- Three stars once = that level can be collected without playing (it still costs a run).
- Three patches are lent for the day, the same for everyone that day, the first fits the dungeon.
- Leaving the picnic early pays by the share of the time that was guarded.
- Never needed: bots finish all ten chapters without dungeons (18-33 runs), with them in 16-20.
- Code: rules `scripts/trials.gd`, numbers `Balance.TRIALS`, state in `Save` (daily, trials, pend).

# Shop and clips (YK, 2026-12-23)
Prices, reasons and balance numbers: `MONETIZATION.md`. Buying goes to a test store (no real money). Clips on Android come from AdMob.

- Clips are always the player's choice: get up after a fall, yarn x2, one more dungeon run, away yarn x2.
- The shop opens after the first boss. Yarn is never sold, because knitting is a draw. Outfits give no power.
- Baskets are capped by chapters won. Every order number is kept in the save before the store is told
  it was handed over, so an order pays exactly once even if the phone dies in between.
- Where it opens (`Shop._which`): debug builds and localhost = test store; other web hosts = no shop,
  clip rewards free; release builds = no shop, and clips only once `data/ad_ids.gd` is filled in. `--shop=test|web` forces one in debug builds.
- On Android the clips are Google's (`scripts/google_ads.gd`); debug builds always get Google's test ads.
  Nothing is asked before the first run is played. Consent form only at home, never over a fight.
  Asks for G-rated, non-personalised ads. No network = no button. The game is muted under a clip.
  `addons/google_ads/plugin.gd` leaves the ad code, INTERNET and AD_ID out of a release without ids.
- Code: `scripts/shop.gd` (what the game asks), `scripts/test_store.gd` (stand-in for Play and ads),
  `Balance.GOODS / SKINS / CLIPS`, state in `Save`. `arena.gd` and `fight.gd` must not touch `Shop` or `Save`.
