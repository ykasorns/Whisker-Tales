class_name T
## All words of the game, in Thai and English.

static var lang := "en"

const W := {
	"play": ["ออกผจญภัย", "Play"], "endless": ["นิทานไม่รู้จบ", "Endless Tale"], "locked": ["ชนะบอสบทก่อนหน้าเพื่อเปิดบทนี้", "Beat the boss before this one"],
	"meadow": ["ทุ่งสักหลาด", "Felt Meadow"], "attic": ["ห้องใต้หลังคายามดึก", "Midnight Attic"], "winter": ["เหมันต์ไหมพรม", "Wool Winter"],
	"chapter": ["บทที่ %d", "Chapter %d"], "best": ["ไปได้ไกลสุด หน้า %d", "Best: page %d"], "done": ["เย็บครบเล่มแล้ว", "All sewn up"], "fresh": ["ยังไม่เคยเปิดอ่าน", "Not opened yet"],
	"tangle": ["เจ้าก้อนพันกัน", "Old Tangle"], "mothqueen": ["ราชินีผีเสื้อกลางคืน", "Moth Queen"], "wolf": ["หมาป่ากรรไกร", "Scissor Wolf"],
	"wardrobe": ["ตู้เสื้อผ้า", "Wardrobe"], "sewing": ["กล่องเย็บผ้า", "Sewing Box"], "settings": ["ตั้งค่า", "Settings"],
	"knit": ["ถักเลย", "Knit"], "need_yarn": ["ไหมยังไม่พอ ออกไปเก็บเพิ่มกัน", "Not enough yarn yet. Go find some!"], "again": ["ถักอีกชิ้น", "Knit again"], "ok": ["ตกลง", "OK"],
	"new": ["ใหม่!", "New!"], "level_up": ["เลเวลอัป! เลเวล %d", "Level up! Level %d"], "dup": ["แข็งแรงขึ้นอีกนิด", "A little stronger"],
	"pick": ["เลือกผ้าปะ 1 ชิ้น", "Pick a patch"], "rest_q": ["เจอมุมพักระหว่างหน้า", "A quiet corner"], "rest": ["งีบสักตื่น", "Take a nap"], "rest_d": ["ฟื้นพลังชีวิตครึ่งหนึ่ง", "Heal half of your health"],
	"basket": ["รื้อตะกร้าไหม", "Dig in the basket"], "basket_d": ["ได้ผ้าปะเพิ่ม 1 ชิ้น กับไหมอีกกำ", "One more patch and some yarn"],
	"win": ["เย็บครบเล่มแล้ว!", "All sewn up!"], "lose": ["ไหมหมดม้วนแล้ว", "Out of thread"], "lose_d": ["ไหมที่เก็บได้ยังอยู่ครบ", "You keep all your yarn"], "to_page": ["ไปถึงหน้า %d", "Reached page %d"],
	"opened": ["เปิดบทใหม่แล้ว: %s", "New chapter: %s"], "opened_endless": ["เปิดนิทานไม่รู้จบแล้ว", "Endless Tale is open"], "record": ["สถิติใหม่!", "New record!"],
	"home": ["กลับบ้าน", "Home"], "retry": ["เล่นอีกรอบ", "Try again"], "resume": ["เล่นต่อ", "Resume"], "paused": ["พักก่อน", "Paused"], "quit": ["จบรอบนี้", "End this run"],
	"music": ["เพลง", "Music"], "sfx": ["เสียงเอฟเฟกต์", "Sounds"], "buzz": ["สั่นตอนโจมตี", "Vibration"], "calm": ["ลดการสั่นของภาพ", "Calm screen"], "language": ["ภาษา", "Language"],
	"on": ["เปิด", "On"], "off": ["ปิด", "Off"], "credits": ["ฟอนต์ Mali โดย Cadson Demak (OFL) · สร้างด้วย Godot Engine (MIT)", "Mali font by Cadson Demak (OFL) · Made with Godot Engine (MIT)"],
	"away": ["ระหว่างที่ไม่อยู่ โมจิปั่นไหมไว้ให้", "Mochi spun this while you were away"], "drag": ["ลากเพื่อเดิน", "Drag to move"], "tap": ["แตะเพื่อกระโจนหลบ", "Tap to pounce"], "auto": ["ออโต้", "Auto"],
	"max": ["เต็มแล้ว", "Full"], "page": ["หน้า %d", "Page %d"], "common": ["ธรรมดา", "Plain"], "nice": ["ดี", "Nice"], "rare": ["หายาก", "Rare"], "epic": ["วิเศษ", "Epic"], "legend": ["ตำนาน", "Legend"],
	"hat": ["หมวก", "Hats"], "scarf": ["ผ้าพันคอ", "Scarves"], "mitt": ["ถุงมือ", "Mittens"], "charm": ["เครื่องราง", "Charms"],
	"s_hp": ["พลังชีวิต +%s", "Health +%s"], "s_damage": ["แรงปา +%s", "Throw +%s"], "s_snap": ["แรงดึงไหม +%s", "Snap +%s"], "s_crit": ["โอกาสตีแรง +%s%%", "Big hit +%s%%"],
	"hat0": ["หมวกลูกโอ๊ก", "Acorn cap"], "hat1": ["หมวกปอมปอม", "Bobble hat"], "hat2": ["หมวกกบ", "Frog hat"], "hat3": ["หมวกแม่มด", "Witch hat"], "hat4": ["มงกุฎเข็มหมุด", "Pin crown"],
	"scarf0": ["ผ้าพันคอข้าวโอ๊ต", "Oat scarf"], "scarf1": ["ผ้าพันคอใบโคลเวอร์", "Clover scarf"], "scarf2": ["ผ้าพันคอทะเลสาบ", "Lake scarf"], "scarf3": ["ผ้าพันคอองุ่น", "Grape scarf"], "scarf4": ["ผ้าพันคอตะวัน", "Sun scarf"],
	"mitt0": ["ถุงมือข้าวโอ๊ต", "Oat mitten"], "mitt1": ["ถุงมือใบโคลเวอร์", "Clover mitten"], "mitt2": ["ถุงมือทะเลสาบ", "Lake mitten"], "mitt3": ["ถุงมือองุ่น", "Grape mitten"], "mitt4": ["ถุงมือตะวัน", "Sun mitten"],
	"charm0": ["กระดุมเก่า", "Old button"], "charm1": ["ปลานำโชค", "Lucky fish"], "charm2": ["กระดิ่งน้ำค้าง", "Dew bell"], "charm3": ["จันทร์เสี้ยว", "Crescent moon"], "charm4": ["หัวใจถัก", "Knitted heart"],
	"w_heart": ["ใจสู้", "Big heart"], "w_claw": ["แขนแม่น", "Strong arm"], "w_thread": ["ไหมเหนียว", "Tough thread"], "w_feet": ["เท้าเบา", "Light feet"], "w_purse": ["กระเป๋าไหม", "Yarn purse"], "w_nap": ["ปั่นในฝัน", "Dream spinning"],
	"w_heart_d": ["พลังชีวิต +8", "+8 health"], "w_claw_d": ["แรงปา +0.7", "+0.7 throw"], "w_thread_d": ["แรงดึงไหม +0.8", "+0.8 snap"], "w_feet_d": ["วิ่งเร็วขึ้น", "Run a bit faster"], "w_purse_d": ["ได้ไหมเพิ่ม 10%", "10% more yarn"], "w_nap_d": ["ไหมตอนไม่อยู่ +20%", "20% more while away"],
	"p_bounce": ["เด้งอีกที", "One more bounce"], "p_bounce_d": ["ไหมเด้งต่อไปอีก 1 ตัว", "The ball bounces to 1 more enemy"],
	"p_twin": ["ไหมคู่แฝด", "Twin yarn"], "p_twin_d": ["ปาไหมเพิ่มอีกลูก", "Throw one more ball"],
	"p_hot": ["ด้ายร้อน", "Hot thread"], "p_hot_d": ["ตัวที่โดนไหมจะไหม้ต่ออีก 3 วินาที", "Hit enemies burn for 3 seconds"],
	"p_frost": ["ไหมน้ำแข็ง", "Frost wool"], "p_frost_d": ["ตัวที่โดนไหมจะเดินช้าลง", "Hit enemies slow down"],
	"p_knot": ["ปมแน่น", "Tight knot"], "p_knot_d": ["ตอนดึงไหม แรงขึ้น 40%", "Snaps hurt 40% more"],
	"p_paws": ["อุ้งเท้าไว", "Quick paws"], "p_paws_d": ["ปาไหมถี่ขึ้น 16%", "Throw 16% faster"],
	"p_big": ["ก้อนยักษ์", "Big ball"], "p_big_d": ["ไหมลูกใหญ่ขึ้น ปาแรงขึ้น 24%", "A bigger ball, 24% stronger"],
	"p_needles": ["เข็มถักวน", "Spinning needles"], "p_needles_d": ["เข็มหมุนรอบตัว ใครเข้าใกล้โดนแทง", "Needles circle Mochi and poke"],
	"p_bomb": ["กระดุมระเบิด", "Button bomb"], "p_bomb_d": ["ทุกครั้งที่ 4 ที่ตีโดน จะระเบิด", "Every 4th hit explodes"],
	"p_fluffy": ["ขนฟู", "Extra fluffy"], "p_fluffy_d": ["พลังชีวิต +25 และฟื้นทันที", "+25 health, healed right away"],
	"p_catnip": ["แคทนิป", "Catnip"], "p_catnip_d": ["วิ่งเร็วขึ้น 12%", "Run 12% faster"],
	"p_lives": ["แมวเก้าชีวิต", "Nine lives"], "p_lives_d": ["ล้มแล้วลุกได้ 1 ครั้ง", "Get back up once"],
	"p_static": ["ไฟฟ้าสถิต", "Static"], "p_static_d": ["แรงดึงไหมกระโดดไปหาตัวข้างๆ", "Snaps jump to one more nearby"],
	"p_moonlit": ["แสงจันทร์", "Moonlit"], "p_moonlit_d": ["โอกาสตีแรง 2 เท่า +10%", "+10% chance to hit twice as hard"],
}


static func t(k: String, v: Variant = null) -> String:
	var w: Array = W.get(k, [k, k])
	var s: String = w[0 if lang == "th" else 1]
	return s % v if v != null else s
