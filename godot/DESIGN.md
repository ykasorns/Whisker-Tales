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
Dead = the run ends, you keep all yarn. No energy, no timers, no ads in version 1.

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
