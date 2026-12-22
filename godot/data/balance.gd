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
	"tangle": {"hp": 760.0, "dmg": 22.0, "speed": 1.0, "r": 0.85, "cost": 0.0, "yarn": 30},
	"mothqueen": {"hp": 760.0, "dmg": 16.0, "speed": 2.2, "r": 0.75, "cost": 0.0, "yarn": 45},
	"wolf": {"hp": 860.0, "dmg": 18.0, "speed": 1.7, "r": 0.8, "cost": 0.0, "yarn": 60},
}

const CHAPTERS := [
	{"id": "meadow", "boss": "tangle", "foes": ["pompom", "beetle", "spool", "sock"], "hp": 1.0, "dmg": 1.0},
	{"id": "attic", "boss": "mothqueen", "foes": ["moth", "spool", "beetle", "cushion"], "hp": 1.45, "dmg": 1.3},
	{"id": "winter", "boss": "wolf", "foes": ["sock", "cushion", "moth", "beetle", "spool", "pompom"], "hp": 1.95, "dmg": 1.55},
]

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
	"heart": {"stat": "hp", "v": 8.0, "max": 10, "icon": "heart"},
	"claw": {"stat": "damage", "v": 0.7, "max": 10, "icon": "paw"},
	"thread": {"stat": "snap", "v": 0.8, "max": 10, "icon": "knot"},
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


static func duplicates_needed(level: int) -> int:
	return level


static func gear_value(slot: String, rarity: int, level: int) -> float:
	var s: Dictionary = SLOTS[slot]
	return (s.base + s.lv * (level - 1)) * RARITY[rarity].mul
