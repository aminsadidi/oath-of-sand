# Oath of Sand: art production brief for the image agent

## بخش فارسی (برای صاحب بازی)

این فایل را کامل به ایجنت تصویرساز بده. خودش مرحله به مرحله جلو می‌رود و همه چیز را در پوشه‌ی `oath-of-sand-art` در گوگل درایو می‌گذارد.

- **اول فقط مرحله‌ی ۰** (۴ تصویر) ساخته شود. آن‌ها را ببین؛ اگر سبک را پسندیدی بگو ادامه بدهد. این جلوی هدر رفتن سهمیه را می‌گیرد.
- ترتیب مرحله‌ها مهم است: هر مرحله که تمام شود همان را در بازی می‌گذارم و لازم نیست منتظر بقیه بمانیم.
- ابزار تصویرساز باید اجازه‌ی **استفاده‌ی تجاری** بدهد (برای مایکت). اسم دقیق مدل در `manifest.csv` نوشته شود.
- جمع کل: ۱۴۴ تصویر.

---

## 1. Mission

You are producing all art for **Oath of Sand**, a gladiator-school management game for phones (portrait screen), set in ancient Rome around 80 AD. The player owns a school (ludus), buys, trains and equips gladiators, and watches them fight in a league.

Quality bar: top-tier commercial mobile game. Every image must look like it belongs to the same game. Work through the phases in section 5 in order and stop after phase 0 for the owner's approval.

## 2. Style (applies to every image)

Style sentence, put it in every prompt:

> semi-realistic digital painting, rich oil-paint texture, crisp fine detail, warm late-afternoon Mediterranean light, strong rim light, deep saturated colours: golden sand, Pompeian red, aged bronze, ivory marble, dark olive shadows; ancient Rome, 1st century AD, historically grounded, premium mobile game key art

- Never: text, letters, numbers, logos, watermarks, borders, frames, UI, modern objects, medieval or fantasy armour, anime style, plastic 3D look, pixel art.
- No blood, wounds with gore, severed parts, or nudity. Men may be bare-chested like historical gladiators; women wear a full tunic or armour. All people are clearly adults (22 or older).
- Do not copy any existing game, film or actor's face.

## 3. Delivery (exact; the importer depends on it)

One Google Drive folder named exactly `oath-of-sand-art`, in the owner's Drive or shared with it. No zip files. Upload PNG files.

```
oath-of-sand-art/
  manifest.csv
  candidates/          every variant, named <final name>_v01.png, _v02.png, ...
  final/portraits/     final/items/     final/places/
  final/people/        final/events/    final/brand/
```

- Names are lowercase ASCII, exactly the ids below. `final/` holds only the one chosen image per id, without `_v..`.
- PNG, 8-bit, sRGB. One image per file: no grids, no contact sheets.
- If the model outputs another size, upscale well, then crop. Never stretch.
- `manifest.csv` (UTF-8, header row): `file,phase,model,prompt,seed,notes`

| Kind | Size | Background |
|---|---|---|
| portraits, people | 1024x1536 | painted, soft and dark, no other people |
| items | 1024x1024 | solid flat #00FF00, no shadow on it |
| places, event | places 1080x1920, events 1920x1080 | full scene |

## 4. Rules per kind

**Portraits.** Head to mid-chest, face looking slightly past the camera, eyes sharp, head centred with the eyes about 35% from the top, 8% free space above the hair. **No helmet and no weapon** (the game shows equipment separately). Every person is a distinct individual: different face shape, hair, age, scars, expression. Respectful and dignified for every nation, no caricature.

**Items.** One single object, three-quarter view, filling about 80% of the square, diagonal (handle bottom-left) for weapons, upright for armour. Nothing green on the object. Nobody holding it. The five tiers of one type must be clearly the same type, each one more impressive than the last:

| Tier | Material look |
|---|---|
| t1 | wood, bone, rusty copper, chipped, tied with rope |
| t2 | dull copper and rough iron, dents, plain leather |
| t3 | clean bronze and good iron, simple engraving |
| t4 | polished noric steel and Corinthian bronze, reliefs, dyed leather |
| t5 | damascus steel, gold and silver inlay, gems, an emperor's gift |

**Places.** Seen at eye level. The middle 60% must stay calm and slightly darker, because buttons and text go on top. Main point of interest in the top 35%. No people in the foreground.

## 5. Phases and exact ids

### Phase 0: style lock (4 images, then STOP and ask the owner)
`portraits/nubian_1`, `items/helmet_murmillo_t4`, `items/sica_t1`, `places/ludus_1`

### Phase 1: portraits (32) in `final/portraits/`
Id: `<nation>_<n>`, n = 1..4. n1 = young and hopeful (22-25), n2 = seasoned fighter (28-32), n3 = scarred veteran (36-42), n4 = a woman gladiator (24-32).

| nation | look |
|---|---|
| `roman` | Italian, short cropped hair, a debtor or volunteer |
| `thracian` | Balkan, long moustache or braids, tattoos |
| `gaul` | light skin, thick moustache, long red-brown hair, torc |
| `german` | tall, blond, hair tied in a Suebian side knot |
| `nubian` | dark skin, short curls, gold earring, ivory beads |
| `greek` | olive skin, curly dark hair, athletic, trimmed beard |
| `syrian` | olive-brown skin, dark curls, embroidered collar |
| `briton` | pale, freckled, blue woad patterns on the skin |

### Phase 2: places (14) in `final/places/`
- `title`: a lone gladiator seen from behind entering a sunlit colosseum, sand in the air, room for a logo at the top
- `ludus_1` poor dusty training yard; `ludus_2` proper stone school; `ludus_3` marble school with a garden
- `arena_5` village sand pit with wooden fence; `arena_4` small-town timber arena; `arena_3` stone provincial arena; `arena_2` large arena in Capua; `arena_1` the Colosseum full of people. For arenas the camera looks down at about 35 degrees on **empty sand**, which fills the lower 65%
- `market` gladiator market square; `shop` arms merchant's stall; `infirmary` physician's room; `barracks` cells and torchlight; `memorial` marble hall with wooden swords and wreaths

### Phase 3: items (80) in `final/items/`
Id: `<type>_t1` .. `<type>_t5`.
`gladius` short sword, `spatha` long sword, `sica` curved Thracian sword, `pugio` dagger, `hasta` spear, `trident`, `axe`, `mace`, `net` weighted throwing net, `scutum` big rectangular shield, `parma` small round shield, `helmet_murmillo` broad-brimmed crested helmet with grille, `helmet_thraex` helmet with a griffin crest, `cuirass` chest armour, `manica` segmented arm guard, `greaves` pair of shin guards

### Phase 4: people (6) in `final/people/`
`merchant` smiling arms dealer, `physician` Greek doctor, `scout` shrewd talent scout, `senator` elegant and dangerous, `announcer` arena announcer in mid-shout, `rival` arrogant rival school owner

### Phase 5: events (6) in `final/events/`
`feast` victory feast, `escape` fighters climbing a wall at night, `bribe` a purse of coins sliding over a table, `omen` an augur reading birds, `brothers` two fighters clasping arms, `freedom` a fighter receiving the wooden sword

### Phase 6: brand (2) in `final/brand/`
- `icon` 1024x1024, murmillo helmet facing front, glowing eyes in shadow, red crest, golden sand behind, readable at 48 px
- `emblem` 1024x1024 on #00FF00, a wooden sword crossed with a gladius over a laurel wreath, bronze

## 6. Check before moving a file to `final/`
Right size and name; no text; correct hands and eyes; object complete and not cut; plain green with no spill for items; looks like the same game as phase 0; readable at 120 px wide. If anything fails, make a new variant.
