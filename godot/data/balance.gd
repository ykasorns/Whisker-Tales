class_name Balance
## Every number of the game in one place.

const ARENA := Vector2(3.9, 5.6)  # half width, half length
const PAGES := 8

const HERO := {"hp": 100.0, "speed": 4.6, "radius": 0.34, "damage": 10.0, "snap": 9.0, "throw_every": 1.15,
	"bounces": 2, "ball_speed": 17.0, "reach": 6.5, "hop_range": 5.0, "pounce_cd": 1.6, "pounce_time": 0.26, "pounce_speed": 13.0, "hurt_safe": 0.8}

## hp, contact damage, speed, radius, cost in the wave budget, yarn dropped
const FOES := {
	"pompom": {"hp": 24.0, "dmg": 11.0, "speed": 1.9, "r": 0.42, "cost": 1.0, "yarn": 1},
	"beetle": {"hp": 38.0, "dmg": 17.0, "speed": 1.2, "r": 0.48, "cost": 1.6, "yarn": 2},
	"spool": {"hp": 30.0, "dmg": 11.0, "speed": 1.3, "r": 0.4, "cost": 1.7, "yarn": 2},
	"sock": {"hp": 50.0, "dmg": 13.0, "speed": 1.15, "r": 0.44, "cost": 2.0, "yarn": 2},
	"moth": {"hp": 24.0, "dmg": 11.0, "speed": 2.7, "r": 0.38, "cost": 1.4, "yarn": 1},
	"cushion": {"hp": 46.0, "dmg": 13.0, "speed": 1.0, "r": 0.46, "cost": 2.2, "yarn": 3},
	# 1 meadow
	"bee": {"hp": 20.0, "dmg": 10.0, "speed": 2.0, "r": 0.36, "cost": 1.2, "yarn": 1, "fly": true, "ai": "charge", "walk": 1.1, "range": 4.6, "tell": 0.5, "dash": 0.38, "v": 9.5, "rest": 0.35},
	"snail": {"hp": 34.0, "dmg": 12.0, "speed": 0.85, "r": 0.46, "cost": 1.6, "yarn": 2, "ai": "shell"},
	# 2 attic
	"spider": {"hp": 30.0, "dmg": 9.0, "speed": 1.7, "r": 0.42, "cost": 1.6, "yarn": 2, "ai": "shoot", "far": 4.4, "near": 2.6, "every": 2.0, "tell": 0.5, "n": 1, "spread": 0.3, "v": 4.8, "shot": "web", "size": 0.24},
	# 3 winter
	"penguin": {"hp": 42.0, "dmg": 14.0, "speed": 1.1, "r": 0.44, "cost": 1.7, "yarn": 2, "ai": "charge", "walk": 1.5, "range": 6.0, "tell": 0.7, "dash": 1.0, "v": 7.0, "rest": 0.8, "bounce": true},
	"snowlet": {"hp": 34.0, "dmg": 11.0, "speed": 1.45, "r": 0.44, "cost": 1.6, "yarn": 2, "ai": "chase", "burst": 6, "v": 3.4, "shot": "snow"},
	# 4 beach
	"crab": {"hp": 44.0, "dmg": 13.7, "speed": 2.0, "r": 0.48, "cost": 1.8, "yarn": 2, "ai": "strafe", "every": 1.9, "tell": 0.5, "n": 1, "spread": 0.4, "v": 3.3, "shot": "bubble", "size": 0.3},
	"jelly": {"hp": 30.0, "dmg": 11.6, "speed": 1.5, "r": 0.42, "cost": 1.6, "yarn": 2, "fly": true, "ai": "drift", "every": 1.3, "zone": 0.6, "delay": 0.6, "stay": 1.4},
	"puffer": {"hp": 48.0, "dmg": 13.7, "speed": 1.2, "r": 0.46, "cost": 2.2, "yarn": 3, "fly": true, "ai": "ring", "walk": 2.0, "range": 4.0, "tell": 0.85, "n": 11, "v": 3.8, "shot": "pin", "rest": 0.9},
	# 5 bakery
	"gummy": {"hp": 40.0, "dmg": 11.2, "speed": 1.7, "r": 0.44, "cost": 1.9, "yarn": 2, "ai": "hop", "split": true},
	"donut": {"hp": 38.0, "dmg": 12.1, "speed": 3.4, "r": 0.46, "cost": 1.8, "yarn": 2, "ai": "roll", "walk": 2.6, "tell": 0.6, "curve": 0.0},
	"cupcake": {"hp": 34.0, "dmg": 11.2, "speed": 1.3, "r": 0.42, "cost": 1.9, "yarn": 3, "ai": "lob", "far": 4.8, "near": 3.0, "every": 2.3, "tell": 0.5, "n": 1, "zone": 0.85, "delay": 0.95},
	# 6 hollow
	"bat": {"hp": 24.0, "dmg": 12.0, "speed": 3.1, "r": 0.36, "cost": 1.3, "yarn": 1, "fly": true, "ai": "flutter"},
	"ghost": {"hp": 36.0, "dmg": 14.0, "speed": 1.5, "r": 0.44, "cost": 1.8, "yarn": 2, "fly": true, "ai": "phase", "seen": 2.6, "gone": 1.3},
	"pumpkin": {"hp": 58.0, "dmg": 17.0, "speed": 0.8, "r": 0.5, "cost": 2.4, "yarn": 3, "ai": "leap", "walk": 1.4, "range": 5.5, "tell": 0.6, "air": 0.55, "zone": 1.05, "rest": 0.9},
	# 7 toybox
	"robot": {"hp": 58.0, "dmg": 14.0, "speed": 1.6, "r": 0.46, "cost": 2.2, "yarn": 3, "ai": "march", "every": 2.3, "tell": 0.55, "v": 4.4, "shot": "bolt"},
	"top": {"hp": 34.0, "dmg": 15.0, "speed": 4.6, "r": 0.4, "cost": 1.7, "yarn": 2, "ai": "roll", "walk": 2.2, "tell": 0.5, "curve": 1.5},
	"jackbox": {"hp": 50.0, "dmg": 14.0, "speed": 0.0, "r": 0.48, "cost": 2.1, "yarn": 3, "ai": "jack", "hide": 1.7, "show": 1.9, "n": 3, "spread": 0.34, "v": 4.8, "shot": "loop"},
	# 8 desert
	"snake": {"hp": 40.0, "dmg": 16.1, "speed": 2.4, "r": 0.4, "cost": 1.6, "yarn": 2, "ai": "slither"},
	"cactus": {"hp": 62.0, "dmg": 16.1, "speed": 0.0, "r": 0.46, "cost": 2.2, "yarn": 3, "ai": "ring", "walk": 1.7, "range": 99.0, "tell": 0.7, "n": 8, "v": 3.7, "shot": "pin", "rest": 0.5},
	"scorpion": {"hp": 52.0, "dmg": 18.4, "speed": 1.4, "r": 0.48, "cost": 2.2, "yarn": 3, "ai": "charge", "walk": 1.4, "range": 5.0, "tell": 0.65, "dash": 0.45, "v": 9.0, "rest": 0.9, "after": 3, "shot": "pin"},
	# 9 sky
	"crane": {"hp": 38.0, "dmg": 20.2, "speed": 2.0, "r": 0.4, "cost": 1.8, "yarn": 2, "fly": true, "ai": "charge", "walk": 1.2, "range": 6.5, "tell": 0.55, "dash": 0.55, "v": 11.0, "rest": 0.5},
	"storm": {"hp": 48.0, "dmg": 21.6, "speed": 1.6, "r": 0.48, "cost": 2.3, "yarn": 3, "fly": true, "ai": "lob", "far": 3.4, "near": 1.8, "every": 2.2, "tell": 0.5, "n": 3, "zone": 0.75, "delay": 0.85},
	"balloon": {"hp": 54.0, "dmg": 21.6, "speed": 1.2, "r": 0.48, "cost": 2.3, "yarn": 3, "fly": true, "ai": "drift", "every": 1.5, "zone": 0.9, "delay": 0.9, "stay": 0.15},
	# 10 stars
	"alien": {"hp": 42.0, "dmg": 13.2, "speed": 1.4, "r": 0.42, "cost": 2.0, "yarn": 3, "ai": "blink", "walk": 1.7, "tell": 0.55, "n": 3, "spread": 0.3, "v": 5.2, "shot": "orb"},
	"ufo": {"hp": 58.0, "dmg": 13.2, "speed": 2.0, "r": 0.5, "cost": 2.5, "yarn": 3, "fly": true, "ai": "ufo", "walk": 1.8, "cast": 1.6, "v": 3.5, "shot": "orb"},
	"comet": {"hp": 48.0, "dmg": 15.0, "speed": 1.5, "r": 0.44, "cost": 2.2, "yarn": 3, "fly": true, "ai": "charge", "walk": 1.4, "range": 6.5, "tell": 0.7, "dash": 0.6, "v": 10.0, "rest": 0.9, "trail": 0.5},
	# the daily dungeons
	"goldpom": {"hp": 34.0, "dmg": 0.0, "speed": 3.5, "r": 0.42, "cost": 1.5, "yarn": 0, "ai": "flee", "stay": 9.0},
	"ant": {"hp": 24.0, "dmg": 7.0, "speed": 1.45, "r": 0.38, "cost": 1.0, "yarn": 0, "ai": "thief"},
	"mimic": {"hp": 640.0, "dmg": 15.0, "speed": 1.1, "r": 0.85, "cost": 0.0, "yarn": 0, "ai": "mimic", "tell": 0.6, "air": 0.6, "zone": 1.45},
	# bosses
	"tangle": {"hp": 760.0, "dmg": 22.0, "speed": 1.0, "r": 0.85, "cost": 0.0, "yarn": 30},
	"mothqueen": {"hp": 760.0, "dmg": 16.0, "speed": 2.2, "r": 0.75, "cost": 0.0, "yarn": 45},
	"wolf": {"hp": 860.0, "dmg": 18.0, "speed": 1.7, "r": 0.8, "cost": 0.0, "yarn": 60},
	"octopus": {"hp": 900.0, "dmg": 17.9, "speed": 1.5, "r": 0.85, "cost": 0.0, "yarn": 70, "ai": "boss"},
	"gingerking": {"hp": 960.0, "dmg": 17.7, "speed": 1.3, "r": 0.8, "cost": 0.0, "yarn": 80, "ai": "boss"},
	"scarecrow": {"hp": 900.0, "dmg": 17.0, "speed": 1.7, "r": 0.7, "cost": 0.0, "yarn": 90, "ai": "boss"},
	"nutcracker": {"hp": 980.0, "dmg": 18.0, "speed": 1.4, "r": 0.75, "cost": 0.0, "yarn": 100, "ai": "boss"},
	"cobra": {"hp": 960.0, "dmg": 20.7, "speed": 1.9, "r": 0.78, "cost": 0.0, "yarn": 110, "ai": "boss"},
	"kite": {"hp": 960.0, "dmg": 23.0, "speed": 2.3, "r": 0.8, "cost": 0.0, "yarn": 120, "ai": "boss", "fly": true},
	"unraveler": {"hp": 1250.0, "dmg": 16.7, "speed": 1.8, "r": 0.85, "cost": 0.0, "yarn": 160, "ai": "boss", "cuts": true},
}

## The newer bosses are lists of moves played in order. dash: how a charge goes.
const BOSSES := {
	"octopus": {"walk": 1.6, "moves": ["fan", "ink", "ring", "arms"], "helpers": ["jelly", "jelly"], "shot": "bubble"},
	"gingerking": {"walk": 1.5, "moves": ["leap", "ring", "lob"], "helpers": ["gummy", "gummy"], "shot": "candy"},
	"scarecrow": {"walk": 1.5, "moves": ["scythe", "blink", "swarm", "fan"], "helpers": ["bat", "bat", "bat"], "shot": "blade"},
	"nutcracker": {"walk": 1.4, "moves": ["charge", "volley", "wall", "lob"], "helpers": ["top", "top"], "shot": "loop"},
	"cobra": {"walk": 1.4, "moves": ["charge", "spiral", "charge", "fan"], "helpers": ["snake", "snake"], "shot": "venom", "orbit": 0.9},
	"kite": {"walk": 1.8, "moves": ["rain", "charge", "wall", "spiral"], "helpers": ["crane", "crane"], "shot": "bolt", "orbit": 1.2, "trail": 0.6},
	"unraveler": {"walk": 1.3, "moves": ["charge", "wall", "rain", "blink", "spiral", "ring"], "helpers": ["alien", "comet"], "shot": "blade", "orbit": 0.8},
}

const CHAPTERS := [
	{"id": "meadow", "boss": "tangle", "friend": "chick", "foes": ["pompom", "beetle", "bee", "snail"], "hp": 1.0, "dmg": 1.0},
	{"id": "attic", "boss": "mothqueen", "friend": "mouse", "foes": ["moth", "spool", "spider", "sock", "cushion"], "hp": 1.5, "dmg": 1.65},
	{"id": "winter", "boss": "wolf", "friend": "seal", "foes": ["snowlet", "penguin", "sock"], "hp": 1.95, "dmg": 1.95},
	{"id": "beach", "boss": "octopus", "friend": "turtle", "foes": ["crab", "jelly", "puffer"], "hp": 2.6, "dmg": 2.5},
	{"id": "bakery", "boss": "gingerking", "friend": "piglet", "foes": ["gummy", "donut", "cupcake"], "hp": 3.2, "dmg": 2.8},
	{"id": "hollow", "boss": "scarecrow", "friend": "owl", "foes": ["bat", "ghost", "pumpkin"], "hp": 4.2, "dmg": 3.5},
	{"id": "toybox", "boss": "nutcracker", "friend": "pup", "foes": ["top", "robot", "jackbox"], "hp": 5.0, "dmg": 4.1},
	{"id": "desert", "boss": "cobra", "friend": "fennec", "foes": ["snake", "scorpion", "cactus"], "hp": 6.6, "dmg": 5.5},
	{"id": "sky", "boss": "kite", "friend": "dragonet", "foes": ["crane", "storm", "balloon"], "hp": 8.2, "dmg": 7.0},
	{"id": "stars", "boss": "unraveler", "friend": "starfox", "foes": ["alien", "comet", "ufo"], "hp": 9.2, "dmg": 7.2},
]
const ENDLESS := 10  # its place on the shelf, after the ten chapters
const ENDLESS_AFTER := 3  # opens once this many chapters are sewn up

## Friends: one trick each. cd: seconds between tricks, v: strength at level 1.
const PETS := {
	"chick": {"cd": 1.7, "v": 0.9},
	"mouse": {"cd": 2.6, "v": 0.8},
	"seal": {"cd": 7.0, "v": 0.45},
	"turtle": {"cd": 15.0, "v": 1.0},
	"piglet": {"cd": 9.0, "v": 0.03},
	"owl": {"cd": 9.0, "v": 1.2},
	"pup": {"cd": 4.6, "v": 1.3},
	"fennec": {"cd": 8.0, "v": 0.3},
	"dragonet": {"cd": 5.0, "v": 0.6},
	"starfox": {"cd": 9.0, "v": 1.4},
}
## The daily dungeons: one for every resource, and each is played its own way.
## rush: beat as many as you can. break: crack the chest open, layer by layer.
## stars: no fighting, catch and dodge. guard: keep the ants off the basket.
## goals: score for one, two and three stars. pool: patches a day can lend.
const TRIALS := {
	"cave": {"rule": "rush", "gives": "yarn", "time": 60.0, "hp": 2.2, "dmg": 1.2, "goals": [55, 100, 145], "pool": ["bounce", "twin", "paws", "big", "hot", "knot", "needles"]},
	"vault": {"rule": "break", "gives": "buttons", "time": 60.0, "hp": 3.0, "dmg": 1.3, "goals": [34, 67, 100], "pool": ["knot", "paws", "hot", "needles", "moonlit", "twin", "fluffy"]},
	"meteor": {"rule": "stars", "gives": "xp", "time": 45.0, "hp": 1.0, "dmg": 1.8, "goals": [24, 42, 60], "pool": ["catnip", "fluffy", "lives"]},
	"picnic": {"rule": "guard", "gives": "treats", "time": 80.0, "hp": 2.2, "dmg": 1.3, "goals": [8, 14, 18], "pool": ["bounce", "frost", "knot", "paws", "twin", "hot"]},
}
const TRIAL_RUNS := 3  # a day, for each of them
const TRIAL_TIERS := 10
const TRIAL_STEP := 1.21  # how much stronger every level is
const TRIAL_AFTER := 1  # they open once this many chapters are sewn up
const PICNIC := 20  # cookies in the basket


## What three stars pay.
static func trial_full(id: String, tier: int) -> int:
	match TRIALS[id].gives:
		"yarn": return roundi(70 * (1.0 + 0.5 * (tier - 1)))
		"buttons": return 2 + tier
		"xp": return roundi(36 * (1.0 + 0.5 * (tier - 1)))
	return 6 + 3 * tier


## Part of the full pay for a score. Every bit counts, even without a star.
static func trial_pay(id: String, tier: int, score: int) -> int:
	var k := clampf(score / float(TRIALS[id].goals[2]), 0.0, 1.0)
	return maxi(1 if score > 0 else 0, roundi(trial_full(id, tier) * k))


static func trial_stars(id: String, score: int) -> int:
	return TRIALS[id].goals.filter(func(g: int) -> bool: return score >= g).size()


## The patches lent today: three from the dungeon's own pool, other ones tomorrow.
static func trial_perks(id: String, day: int) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = hash("%s %d" % [id, day])
	var pool: Array = TRIALS[id].pool.duplicate()
	var out := {}
	while out.size() < 3:  # the first of the pool always comes along: the dungeon is made for it
		var p: String = pool.pop_at(0 if out.is_empty() else r.randi() % pool.size())
		out[p] = mini(2, PERKS[p].max)
	return out


## Treats a beaten boss leaves behind.
static func boss_treats(chapter: int) -> int:
	return 3 + chapter


## The shop. baht: the price asked of the test store; the real one comes from Google Play.
## keep: bought once, for good. once: bought once, goods inside. basket: see baskets_max.
## Yarn is never sold: knitting is luck, and luck is not for sale.
const GOODS := {
	"noads": {"baht": 149, "keep": true},
	"welcome": {"baht": 29, "once": true, "buttons": 25, "treats": 50},
	"sakura": {"baht": 79, "keep": true},
	"night": {"baht": 79, "keep": true},
	"matcha": {"baht": 79, "keep": true},
	"lunch": {"baht": 99, "meals": 30, "buttons": 4, "treats": 8},
	"basket_s": {"baht": 29, "basket": true, "buttons": 10, "treats": 20},
	"basket_l": {"baht": 99, "basket": true, "buttons": 40, "treats": 80},
}
## Outfits: another yarn for all of Mochi, a hat, and the thread to throw. Looks only.
const SKINS := {
	"sakura": {"dye": "#FFA6BA", "hat": "hat_sakura", "scarf": "#FFF1E4", "yarn": "#FF8FB0"},
	"night": {"dye": "#5B6CB8", "hat": "hat_night", "scarf": "#F3C14B", "yarn": "#FFD25E"},
	"matcha": {"dye": "#A9CF7E", "hat": "hat_matcha", "scarf": "#FBF3DC", "yarn": "#8CC152"},
}
## Clips the player may ask for, times a day. In a dungeon one clip is one more run.
const CLIPS := {"revive": 3, "yarn": 3, "away": 1, "cave": 1, "vault": 1, "meteor": 1, "picnic": 1}
const SHOP_AFTER := 1  # the shop opens once this many chapters are sewn up

const PET_MAX := 10
const PET_STAR := 5  # here the trick grows a second part
const SECOND_PET := 5  # friends at home before two may come along

## The skill quilt: three strips, sewn from the top. v is per rank.
const SKILLS := {
	"y_quick": {"strip": 0, "max": 3, "v": 0.06, "icon": "paw"},
	"y_open": {"strip": 0, "max": 1, "v": 1.0, "icon": "yarn"},
	"y_arm": {"strip": 0, "max": 3, "v": 0.07, "icon": "mitt"},
	"y_hop": {"strip": 0, "max": 1, "v": 1.0, "icon": "spring"},
	"y_storm": {"strip": 0, "max": 1, "v": 2.0, "icon": "twin"},
	"k_tight": {"strip": 1, "max": 3, "v": 0.08, "icon": "knot"},
	"k_grip": {"strip": 1, "max": 1, "v": 0.6, "icon": "flake"},
	"k_crit": {"strip": 1, "max": 3, "v": 0.07, "icon": "moon"},
	"k_mend": {"strip": 1, "max": 1, "v": 0.01, "icon": "heart"},
	"k_burst": {"strip": 1, "max": 1, "v": 0.7, "icon": "button"},
	"p_soft": {"strip": 2, "max": 3, "v": 0.07, "icon": "heart"},
	"p_claw": {"strip": 2, "max": 1, "v": 1.3, "icon": "needle"},
	"p_spry": {"strip": 2, "max": 3, "v": 0.09, "icon": "fish"},
	"p_ready": {"strip": 2, "max": 1, "v": 1.0, "icon": "bolt"},
	"p_quilt": {"strip": 2, "max": 1, "v": 1.0, "icon": "bell"},
}
const LEVEL_MAX := 40
const LEVEL_GAIN := 0.025  # health, throw and snap, per level

## Patches: how much one rank gives, and how many ranks there are.
const PERKS := {
	"bounce": {"max": 3, "icon": "spring", "v": 1},
	"twin": {"max": 2, "icon": "twin", "v": 1},
	"hot": {"max": 3, "icon": "flame", "v": 5.0},
	"frost": {"max": 3, "icon": "flake", "v": 0.18},
	"knot": {"max": 3, "icon": "knot", "v": 0.4},
	"paws": {"max": 3, "icon": "paw", "v": 0.16},
	"big": {"max": 3, "icon": "yarn", "v": 0.3},
	"needles": {"max": 3, "icon": "needle", "v": 7.0},
	"bomb": {"max": 3, "icon": "button", "v": 16.0},
	"fluffy": {"max": 3, "icon": "heart", "v": 25.0},
	"catnip": {"max": 2, "icon": "fish", "v": 0.12},
	"lives": {"max": 1, "icon": "bell", "v": 1},
	"static": {"max": 3, "icon": "bolt", "v": 0.5},
	"moonlit": {"max": 3, "icon": "moon", "v": 0.1},
}

const RARITY := [
	{"id": "common", "color": "#B9A58A", "w": 58.0, "mul": 1.0},
	{"id": "nice", "color": "#7FB04F", "w": 26.0, "mul": 1.6},
	{"id": "rare", "color": "#3F9FC4", "w": 11.0, "mul": 2.4},
	{"id": "epic", "color": "#9A62B8", "w": 4.0, "mul": 3.6},
	{"id": "legend", "color": "#F0A92E", "w": 1.0, "mul": 5.0},
]

## slot -> what it raises, base per rarity step and per level
const SLOTS := {
	"hat": {"stat": "hp", "base": 8.0, "lv": 2.5},
	"scarf": {"stat": "damage", "base": 0.8, "lv": 0.25},
	"mitt": {"stat": "snap", "base": 0.9, "lv": 0.3},
	"charm": {"stat": "crit", "base": 0.02, "lv": 0.006},
}
const HATS := ["hat_acorn", "hat_beanie", "hat_frog", "hat_witch", "hat_crown"]
const CLOTH := ["#CDB694", "#8CC060", "#4FB0D0", "#A873C8", "#F3B23C"]

## permanent upgrades bought with buttons
const SEWING := {
	"heart": {"stat": "hp", "v": 8.0, "max": 20, "icon": "heart"},
	"claw": {"stat": "damage", "v": 0.7, "max": 20, "icon": "paw"},
	"thread": {"stat": "snap", "v": 0.8, "max": 20, "icon": "knot"},
	"feet": {"stat": "speed", "v": 0.08, "max": 5, "icon": "fish"},
	"purse": {"stat": "yarn", "v": 0.1, "max": 10, "icon": "yarn"},
	"nap": {"stat": "away", "v": 0.2, "max": 5, "icon": "moon"},
}

const AWAY_PER_HOUR := 12.0
const AWAY_MAX_HOURS := 8.0


static func knit_cost(knits: int) -> int:
	return 20 + mini(knits, 60) * 3


static func sewing_cost(rank: int) -> int:
	return 1 + rank


## Experience from level n to n + 1.
static func level_cost(n: int) -> int:
	return 24 + (n - 1) * 16


static func page_xp(chapter: int, boss: bool) -> int:
	return roundi(6.0 * (1.0 + 0.5 * chapter) * (3.0 if boss else 1.0))


static func feed_cost(level: int) -> int:
	return 2 + level * level


static func duplicates_needed(level: int) -> int:
	return level


static func gear_value(slot: String, rarity: int, level: int) -> float:
	var s: Dictionary = SLOTS[slot]
	return (s.base + s.lv * (level - 1)) * RARITY[rarity].mul
