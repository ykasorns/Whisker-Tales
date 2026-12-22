# Google Play listing

Images: `icon_512.png`, `feature_1024x500.png`, `th/phone_1..8.png`, `en/phone_1..8.png` (1080×2160).
All of them are rendered from the game itself. Remake: tours in PROGRESS.md, then `tools/store_art.py`.

## ไทย (th)
**ชื่อ** (≤30): Whisker Tales: แมวไหมพรม
**คำอธิบายสั้น** (≤80): ปาก้อนไหม ร้อยศัตรูเข้าด้วยกัน แล้วดึงให้ตึง! ผจญภัยในหนังสือนิทานเย็บมือ

**คำอธิบายเต็ม**
โมจิ แมวถักไหมพรม กระโดดเข้าไปในหนังสือนิทานที่ขาดวิ่น เพื่อเย็บมันกลับให้เหมือนเดิม

ลากนิ้วเพื่อเดิน โมจิจะปาก้อนไหมเอง ก้อนไหมเด้งจากตัวหนึ่งไปอีกตัว ทิ้งเส้นด้ายไว้ระหว่างทาง พอกลับถึงมือ ด้ายจะตึงแล้วดึงทุกตัวเข้าหากัน ยิ่งร้อยได้เยอะ ยิ่งแรง

• เล่นด้วยนิ้วเดียว รอบละไม่กี่นาที
• 3 บท 3 บอส: ทุ่งสักหลาด ห้องใต้หลังคายามดึก และเหมันต์ไหมพรม
• เลือกผ้าปะหลังจบแต่ละหน้า ผสมพลังไม่ซ้ำกันทุกรอบ
• ถักหมวก ผ้าพันคอ ถุงมือ และเครื่องราง แล้วใส่ให้โมจิเห็นกันจริง ๆ
• นิทานไม่รู้จบ สำหรับคนที่อยากไปให้ไกลที่สุด
• มีปุ่มออโต้ ให้โมจิเดินเอง

ไม่มีโฆษณา ไม่มีการซื้อในแอป เล่นออฟไลน์ได้

## English (en-US)
**Title** (≤30): Whisker Tales: Yarn Cat
**Short description** (≤80): Throw yarn, link your enemies, pull it tight! A hand-stitched storybook action.

**Full description**
Mochi, a knitted cat, jumps into a torn storybook to sew it back together.

Drag to move. Mochi throws the yarn by itself. The ball bounces from enemy to enemy and leaves its thread behind, and when it comes home the thread snaps tight and yanks them all together. The more you link, the harder it hits.

• One thumb, a few minutes per run
• 3 chapters, 3 bosses: Felt Meadow, Midnight Attic and Wool Winter
• Pick a patch after every page and mix a new build each run
• Knit hats, scarves, mittens and charms, and see Mochi wear them
• Endless Tale for those who want to go as far as they can
• Auto button: let Mochi walk by itself

No ads. No in-app purchases. Plays offline.

## Forms in Play Console (answers that match this build)
- App or game: Game · Action · Free
- Ads: No · In-app purchases: No
- Data safety: no data collected, no data shared. The save file stays on the phone. No network permission. Android's own backup is on, so the save can go to the player's own Google backup; it never comes to us.
- Permissions: VIBRATE only
- Target audience: 13+ (YK's earlier choice)
- Content rating form: mild cartoon violence (toys pop into fluff), nothing else
- Random items: knitting gives a random item for yarn earned in play only, never for money
- Privacy policy: Play asks for a URL even when nothing is collected. YK has to host one page.

## Build for upload
Play does not accept the debug-signed file in `build/android`. YK makes the upload key once, then runs `bash tools/release.sh`.
