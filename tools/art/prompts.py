"""The whole art order. Writes docs/art-prompts.csv (one complete prompt per image) and docs/art-prompts.md (the same order, compact). Run: python3 tools/art/prompts.py"""
import csv, os
from collections import Counter
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
STYLE = ("semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, "
         "historically grounded ancient Rome, 1st century AD, premium mobile game asset")

# ------------------------------------------------------------------ faces
FACE = ("Character portrait of one gladiator, {who}. {look} Mood: {mood} Wearing {wear}. "
        "Framing: head, neck and upper chest, square, head turned slightly to the {side}, both eyes visible, eyes at 40 percent from the top, "
        "small empty space above the hair, shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. "
        "Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. "
        + STYLE + ". No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.")
NATION = {
 "roman": "Roman from Italy, olive skin", "thracian": "Thracian from the Balkans, weathered fair-tan skin",
 "gaul": "Gaul from Celtic France, fair ruddy skin", "german": "Germanic tribesman from the Rhine, pale skin reddened by wind",
 "nubian": "Nubian from the upper Nile, very dark brown skin", "greek": "Greek from the Aegean islands, sun-bronzed skin",
 "syrian": "Syrian from Palmyra, warm brown skin", "briton": "Briton from Celtic Britain, very pale freckled skin"}
ARCH = {  # key: (who, mood, wear)
 "rookie": ("man of about 22, new to the arena, lean", "nervous but determined, trying not to show fear.", "a rough undyed linen tunic with a torn neckline"),
 "veteran": ("man of about 45, survivor of many fights, thick scarred body", "tired, calm and dangerous, has seen everything.", "a worn leather strap across a bare chest"),
 "brute": ("huge man of about 32, giant neck and trapezius muscles, heavy bones", "slow burning threat, looking down at the viewer.", "a bare chest with a wide studded leather harness"),
 "swift": ("man of about 25, wiry, light and quick, sharp cheekbones", "alert and playful, about to move.", "a thin sleeveless tunic tied with cord"),
 "cunning": ("man of about 34, clever survivor with narrow watchful eyes", "half smile, one eyebrow slightly raised, hiding a plan.", "a dark hooded cloak pushed back on the shoulders"),
 "showman": ("very handsome man of about 28, the favourite of the crowd, athletic", "proud smile, chin up, enjoying the attention.", "a crimson cloak held by a bronze brooch over a bare shoulder"),
 "fury": ("man of about 30, wild and bloodthirsty fighter, veins on the neck", "barely controlled rage, clenched teeth, burning stare.", "a bare chest with a rough fur strip on one shoulder"),
 "stoic": ("man of about 36, disciplined former soldier with upright posture", "quiet, honourable, unshakable.", "a plain leather chest band over a clean dark tunic"),
 "lioness": ("woman of about 28, strong arena fighter with athletic shoulders", "fierce and fearless, direct stare.", "a high-necked linen tunic under a leather shoulder guard"),
 "shadow": ("woman of about 33, lean and silent fighter", "cold, patient, impossible to read.", "a dark high-necked tunic and a loose scarf")}
LOOK = {
"roman": ["Oval face, soft jaw, large hooked nose, thick straight brows, short black curls, first thin beard, ears that stick out.",
 "Square face, deep forehead lines, broken nose, grey cropped hair receding at the temples, grey stubble, long old scar through the left brow.",
 "Massive square jaw, small deep-set dark eyes, flat wide nose, shaved head, one cauliflower ear, short black beard.",
 "Narrow face, long straight nose, dark brown eyes, short messy brown hair pushed forward, clean-shaven, small scar on the chin.",
 "Thin triangular face, hollow cheeks, crooked long nose, oily black hair combed back, thin moustache, heavy eyelids.",
 "Classical statue features, straight nose, full lips, perfect brown curls falling on the forehead, clean-shaven, dimple in the chin.",
 "Wide cheekbones, brows that meet in the middle, bulging dark eyes, uneven hacked black hair, patchy beard, bitten lower lip.",
 "Long rectangular face, high forehead, hazel eyes, neat grey-brown Caesar haircut, clean-shaven, burn mark on the left cheek.",
 "Strong straight nose, thick dark brows, brown eyes, dark hair in one tight braid around the head, small scar on the upper lip.",
 "Long pale face, thin lips, very dark hair cut at the jaw, sharp chin, mole under the right eye."],
"thracian": ["Round boyish face, light brown eyes, snub nose, straw-brown bowl of hair, a few freckles, no beard.",
 "Long bony face, drooping grey moustache, shaved scalp with a single grey topknot, faded blue tattoo lines on the neck, missing part of one ear.",
 "Bull-like head, tiny grey eyes, thick red-brown beard divided in two knots, shaved head, tattooed bands on the shoulders.",
 "Fox-like face, pointed chin, green eyes, long brown topknot with shaved sides, short goatee, tattoo dots under one eye.",
 "Narrow eyes of different colours, one brown and one grey, sharp nose, shoulder-length brown hair, short trimmed beard.",
 "Strong cheekbones, honey-coloured eyes, long wavy chestnut hair, short well-kept beard, single gold earring.",
 "Wild brown hair in greasy ropes, broken teeth, spiral tattoos on the forehead, wide nostrils, scar across the nose.",
 "Heavy brow, calm grey eyes, straight nose, short brown hair, full square beard with a few grey hairs, tattooed snake on the neck.",
 "Wide face, high cheekbones, amber eyes, two thick brown braids, tattoo lines on the chin, crooked nose.",
 "Narrow face, pale grey eyes, ash-brown hair shaved on one side, tattooed band across both cheeks, thin mouth."],
"gaul": ["Freckled long face, bright blue eyes, big ears, untidy copper hair, soft red down on the upper lip.",
 "Red-nosed broad face, long drooping white-ginger moustache, thinning ginger hair tied back, deep crow's feet, bronze torc at the neck.",
 "Enormous round head, huge red moustache with braided ends, double chin of muscle, small blue eyes, lime-stiffened spiky hair.",
 "Slim face, turned-up nose, light green eyes, blond hair spiked back with lime, clean chin, thin blond moustache.",
 "Long crooked jaw, sly blue-grey eyes, strawberry-blond hair in a loose tail, short ginger beard, scar at the corner of the mouth.",
 "Broad smile, straight white teeth, sea-blue eyes, golden-red long hair, proud thick moustache, polished torc.",
 "Bright red wild mane, blue war paint smeared over half of the face, pale staring eyes, broken nose, short red beard.",
 "Strong square face, deep blue eyes, long ginger-brown hair with two thin braids at the temples, full moustache, clean chin.",
 "Freckled strong face, blue eyes, thick copper braid over the shoulder, square chin, small scar on the cheekbone.",
 "Slender face, icy green eyes, long straight dark red hair, high forehead, thin faded blue painted line down the face."],
"german": ["Pink-cheeked wide face, pale blue eyes, white-blond short hair, almost invisible brows, wispy blond beard.",
 "Weathered face like old wood, one blind milky eye, long grey-blond beard with bone beads, bald crown.",
 "Giant with a heavy ridge over the eyes, blond beard down to the chest, side knot of hair above the ear, wide flat nose.",
 "Lean face, long nose, light grey eyes, dark blond hair in a tight knot on the side of the head, short stubble.",
 "Sunken cheeks, pale green eyes, thin ash-blond hair to the jaw, sparse beard, a nose bent to the left.",
 "Bright blue eyes, strong jaw, thick golden hair to the shoulders, short golden beard, small scar that only adds charm.",
 "Shaved sides and matted blond crest, bloodshot blue eyes, black soot around the eyes, bared teeth, forked beard.",
 "Long solemn face, grey eyes, brown-blond hair tied back, neat full beard, vertical scar on the forehead.",
 "Broad shoulders, round strong face, steel-blue eyes, two long blond braids, wind-burned cheeks, broken nose.",
 "Sharp face, nearly white hair pulled back, pale lashes, light grey eyes, long scar along the jaw."],
"nubian": ["Smooth round face, big dark eyes, full lips, very short natural hair, no beard, small gap between the front teeth.",
 "Lined noble face, short white hair and white beard, heavy eyelids, three old ritual scars on each cheek.",
 "Colossal neck, shaved head, broad nose, short dense beard, thick lips, thick copper ring in one ear.",
 "Slim long face, high cheekbones, almond eyes, short twisted locks on top with shaved sides, clean chin.",
 "Oval face, gold-brown narrow eyes, neat goatee, tightly braided rows of hair, small silver nose ring.",
 "Perfect symmetrical bones, bright white smile, short shaped hair, thin trimmed beard, gold ear cuffs.",
 "White clay painted across the eyes, wide open eyes, loose thick locks, scarified dots on the forehead, flared nostrils.",
 "Tall forehead, straight noble nose, calm black eyes, close-cropped hair with grey at the temples, short square beard.",
 "Strong wide cheekbones, long tight braids tied high, full lips, copper hoops, small scar through one brow.",
 "Very long elegant neck, shaved head, sharp cheekbones, narrow dark eyes, thin line of dotted scars above the brows."],
"greek": ["Curly dark brown hair, long lashes, straight nose, soft first beard, sunburned nose.",
 "Philosopher-like face, long grey curls and beard, broken straight nose, deep-set brown eyes, scar on the temple.",
 "Wrestler's face, crushed ears, thick neck, short dark curls, curly black beard, nose broken twice.",
 "Runner's lean face, light brown eyes, short sun-bleached curls, clean-shaven, thin leather band round the head.",
 "Long clever face, arched brows, thin curled beard without moustache, green-brown eyes, bald front with curls behind.",
 "Young-god beauty, golden-brown curls, straight nose in one line with the forehead, clean-shaven, warm brown eyes.",
 "Dark tangled curls, wild black beard, wide amber eyes, old burn on the neck, one chipped tooth.",
 "Square bearded face, combed dark curls, straight nose, steady hazel eyes, deep line between the brows.",
 "Straight nose, dark curls tied up with a leather cord, brown eyes, strong jaw, sun freckles on the nose.",
 "Oval face, heavy eyelids, black wavy hair in a low knot, grey-green eyes, thin scar on the neck."],
"syrian": ["Slim face, very large dark eyes, thick lashes, joined thin brows, black wavy hair, faint moustache.",
 "Hawk nose, silver-black beard, wrinkled desert skin, black eyes, a grey head wrap loose on the shoulders, scar on the lip.",
 "Barrel neck, thick black curled beard, shaved upper lip, heavy brows, dark ringed eyes, bald head.",
 "Narrow face, long curved nose, bright brown eyes, short black hair, thin line beard, small earring.",
 "Kohl around narrow black eyes, pointed oiled beard, long oiled black hair, high cheekbones, amused mouth.",
 "Elegant face, long lashes, full styled black beard, wavy shoulder-length hair, honey eyes, gold ring in the ear.",
 "Gaunt burning face, black eyes with white visible all round, tangled long black hair, uneven beard, rope scar on the neck.",
 "Archer's calm face, deep-set dark eyes, eagle nose, short black beard with grey stripes, neat short hair.",
 "Strong aquiline nose, thick black brows, kohl-lined eyes, long black wavy hair tied back, small tattoo on the chin.",
 "Slim brown face, hazel eyes, long black braid, thin arched brows, scar from the ear to the cheek."],
"briton": ["Very freckled narrow face, watery blue eyes, short rusty hair, pointed nose, no beard.",
 "Craggy face, long tangled grey hair, faded blue swirl tattoos on the cheeks, bushy grey brows, one missing tooth.",
 "Bear-like man, wild dark-red beard, long unkempt hair, blue tattoo over the shoulders, small green eyes.",
 "Sharp thin face, dark blue eyes, black hair cropped short and uneven, blue woad stripe over the nose, clean chin.",
 "Pale long face, crafty light green eyes, long nose, brown hair to the shoulders, thin beard, blue painted swirl on the temple.",
 "Dark wavy hair, bright grey-blue eyes, dimples, short dark beard, fine blue band painted on the forehead.",
 "Whole face painted with blue woad, only eyes and teeth bright, hair stiff and spiked, heavy scarred brow.",
 "Gentle strong face, brown long hair tied back, full brown beard, grey eyes, old axe scar on the collarbone.",
 "Mane of curly red hair, freckles, green eyes, blue woad spirals on one cheek, strong jaw.",
 "Raven-black long hair, white skin, pale blue eyes, blue painted dots below the eyes, narrow chin."]}

# ------------------------------------------------------------------ weapons and armour
ITEM = ("Game item illustration: {what} {tier} One single object, complete and not cut, three-quarter view, {pose}, filling about 80 percent of the square, readable at small size. "
        "Studio light from the upper left, clear highlights and dark accents. " + STYLE + ". Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor, no gradient. "
        "Nothing green on the object. No person, no hand, no text, no frame, not medieval, not fantasy, not 3D render.")
DIAG = "lying diagonally with the handle at the bottom left and the striking end at the top right"
UP = "standing upright and turned slightly to the right"
METAL = ["Condition: the poorest scrap. Pitted rusty iron, chips and dents along the edge, handle of cracked bone and rough wood tied with frayed rope.",
 "Condition: a cheap village-made piece. Dull hammered iron with visible hammer marks, plain wood handle wrapped with worn brown leather, small copper rivets.",
 "Condition: a good soldier's piece. Clean sharp steel, solid bronze fittings, turned hardwood handle, one simple engraved line pattern.",
 "Condition: a master's work. Mirror-polished noric steel, Corinthian bronze fittings with laurel reliefs, dyed dark red leather grip with bronze wire.",
 "Condition: a gift from the emperor. Flowing damascus steel pattern, gold inlay of lions and eagles, carved ivory grip, one deep red garnet; luxurious but still a real weapon."]
SHIELD = ["Condition: the poorest scrap. Uneven cracked planks held with rope and bent nails, splintered rim, no paint.",
 "Condition: a cheap village-made piece. Plain wood covered with patched rawhide, dented iron centre boss, faded single-colour paint.",
 "Condition: a good soldier's piece. Smooth painted red leather face, clean bronze rim and boss, simple yellow wing pattern.",
 "Condition: a master's work. Deep red lacquer, wide polished bronze rim, boss shaped as a lion head, embossed laurel wreaths.",
 "Condition: a gift from the emperor. Black and crimson enamel, gold rim, golden eagle relief around the boss, small garnets; luxurious but battle-ready."]
ARMOR = ["Condition: the poorest scrap. Rusty dented copper sheets and stiff cracked leather, holes tied with rope, mismatched pieces.",
 "Condition: a cheap village-made piece. Dull hammered iron, uneven edges, plain brown leather straps, visible repairs.",
 "Condition: a good soldier's piece. Clean polished bronze, neat rivets, new leather straps, simple engraved border.",
 "Condition: a master's work. Silvery noric steel with Corinthian bronze borders, embossed scenes of beasts and laurel, dark red leather lining.",
 "Condition: a gift from the emperor. Blackened steel with raised gold reliefs of an eagle and lions, small garnets, crimson silk edge; luxurious but battle-ready."]
NETS = ["Condition: the poorest scrap. Old frayed fishing net with torn holes, small stones tied as weights.",
 "Condition: a cheap village-made piece. Rough hemp net, uneven knots, clay weights.", "Condition: a good arena piece. Strong tight hemp net, neat knots, lead weights.",
 "Condition: a master's work. Dark red waxed cord, bronze weights shaped like small shells.", "Condition: a gift from the emperor. Black silk cord woven with gold thread, golden dolphin-shaped weights."]
TYPES = [("gladius", METAL, DIAG, "a Roman gladius, short straight wide double-edged sword with a round pommel."),
 ("spatha", METAL, DIAG, "a Roman spatha, long slim straight double-edged cavalry sword."),
 ("sica", METAL, DIAG, "a Thracian sica, short sword with a blade curved forward like a claw."),
 ("pugio", METAL, DIAG, "a Roman pugio, wide leaf-shaped dagger with a raised centre rib."),
 ("hasta", METAL, DIAG, "a hasta, thrusting spear with a leaf-shaped head; the shaft is shortened so that the large head is easy to see."),
 ("trident", METAL, DIAG, "a gladiator's trident with three barbed prongs; the shaft is shortened so that the large head is easy to see."),
 ("axe", METAL, DIAG, "a one-handed war axe with a broad curved single blade."),
 ("mace", METAL, DIAG, "a one-handed war mace with a heavy flanged metal head."),
 ("net", NETS, "folded in a loose hanging bundle with the weights visible", "a retiarius throwing net."),
 ("scutum", SHIELD, UP, "a scutum, tall curved rectangular Roman shield with a centre boss."),
 ("parma", SHIELD, UP, "a parma, small round convex shield with a centre boss."),
 ("helmet_murmillo", ARMOR, "facing three-quarters to the right", "an empty murmillo gladiator helmet with a broad brim, tall crest and a full face grille."),
 ("helmet_thraex", ARMOR, "facing three-quarters to the right", "an empty Thracian gladiator helmet with a crest that ends in a griffin head and a face grille."),
 ("cuirass", ARMOR, UP, "an empty chest armour for a gladiator, breastplate with shoulder straps."),
 ("manica", ARMOR, "slightly bent and diagonal", "an empty manica, arm guard of overlapping curved plates from shoulder to wrist."),
 ("greaves", ARMOR, "standing side by side", "a pair of empty shin guards for a gladiator.")]
PIT = [("wraps", "resting one on the other", "a pair of rolled dirty linen fist wraps, frayed and stained with dust, tied with thin cord, used for bare-knuckle fights."),
 ("stick", DIAG, "a plain fighting stick, a thick knotty olive branch with bark still on one end and a worn hand grip."),
 ("cudgel", DIAG, "a heavy wooden cudgel, thick knotted root head, cracked and dented, grip wrapped with an old rag."),
 ("nail_club", DIAG, "a brutal home-made club, heavy wooden head with long bent rusty iron nails driven through it, held together by a rusty iron band, rope grip."),
 ("stone_hammer", DIAG, "a crude hammer made of a rough river stone tied into a split branch with rawhide strips."),
 ("board", UP, "a crude shield made from a broken cart board with a rope handle, one bent iron hinge still on it.")]



CLOTH = ["Condition: the poorest scrap. Coarse undyed sackcloth, stains, torn edges, patches sewn with thick thread.",
 "Condition: a cheap village-made piece. Plain brown wool and thin leather, simple stitching, one patch.",
 "Condition: a good arena piece. Clean dyed red linen and firm new leather, bronze studs, simple woven border.",
 "Condition: a master's work. Fine crimson wool and padded dark leather, polished bronze plates, embroidered laurel border.",
 "Condition: a gift from the emperor. Black and purple silk with gold thread, soft dark leather, gold lion fittings, small garnets; luxurious but still made for fighting."]
TYPES += [
 ("helmet_open", ARMOR, "facing three-quarters to the right", "an empty simple open-faced gladiator helmet, round bowl with cheek guards, no crest, no grille."),
 ("tunic", CLOTH, "shown from the front as if worn by an invisible person", "an empty short sleeveless gladiator tunic with a wide belt."),
 ("trousers", CLOTH, "shown from the front as if worn by an invisible person", "empty padded knee-length fighting trousers with leather straps around the thighs."),
 ("bracer", ARMOR, "standing side by side", "a pair of empty wrist guards that cover the forearm from wrist to mid-forearm, laced on the inside."),
 ("gloves", CLOTH, "resting one slightly over the other", "a pair of empty fingerless leather fighting gloves with protected knuckles."),
 ("sandals", CLOTH, "standing side by side, toes to the lower right", "a pair of empty Roman fighting sandals, laced high above the ankle, hobnailed soles.")]

# ------------------------------------------------------------------ everything else
SCENE = "Background painting for a phone game screen. {what} Eye-level view. Main point of interest in the top third. The middle 60 percent is calm and a little darker, because buttons and text go on top of it. No people in the foreground. Warm late-afternoon Mediterranean light, deep golden sand, Pompeian red, aged bronze, ivory marble, dark olive shadows. " + STYLE + ". No text, no letters, no frame, no modern objects."
ARENA = "Background painting for a phone game battle screen. {what} The camera looks down at about 35 degrees. Empty flat sand fills the lower 65 percent of the picture with nothing on it, spectators and walls only in the upper 35 percent. Warm late-afternoon light, dust in the air. " + STYLE + ". No fighters, no text, no letters, no frame."
PEOPLE = "Character portrait for game dialogue. {what} From head to mid-chest, looking slightly past the viewer, sharp eyes, eyes at 35 percent from the top. Soft dark umber painted background, warm key light from the upper left, golden rim light. " + STYLE + ". One person, clearly adult, no text, no frame, not a known actor."
EVENT = "Wide story illustration for a game event. {what} Dramatic warm light, clear silhouettes, one readable action, the lower quarter is darker and calm. " + STYLE + ". All people clearly adult, fully clothed or in historical fighting dress, no blood, no text, no letters, no frame."
ICON = "Game icon illustration: {what} One single object or group, centred, three-quarter view, filling about 80 percent of the square, very clear shape that reads at 48 pixels. Studio light from the upper left. " + STYLE + ". Background: perfectly flat solid pure green #00FF00, no shadow, no glow, no floor. Nothing green on the object. No text, no numbers, no frame."
MORE = [
 (3, "places", "1080x1920", SCENE, {
  "title": "A lone gladiator seen small from behind walks through a dark gate into a huge sunlit colosseum, sand in the air, empty bright sky at the top for a logo.",
  "ludus_1": "Poor gladiator school: dusty training yard, leaning wooden posts, patched canvas shade, mud-brick walls.",
  "ludus_2": "Respectable gladiator school: stone yard with columns, wooden practice posts, weapon racks, clean sand.",
  "ludus_3": "Famous gladiator school: marble courtyard, statues of champions, small garden and pool, red banners without symbols.",
  "market": "Roman market square where fighters are hired: wooden platform, awnings, hanging lanterns, temple behind.",
  "shop": "Inside an arms merchant's stall: shelves and hooks with helmets, shields and blades at the sides, wooden counter, oil lamps.",
  "infirmary": "Roman physician's room: stone table, bronze tools, jars of herbs, clean linen, light from a high window.",
  "barracks": "Gladiator sleeping quarters: stone cells, straw beds, torchlight, scratched marks on the wall.",
  "smithy": "Roman weapon forge at dusk: glowing coals, anvil, hammers, half-finished blades, sparks.",
  "memorial": "Quiet marble hall of memory: wooden swords and laurel wreaths on the walls, candles, one beam of light."}),
 (3, "places", "1080x1920", ARENA, {
  "arena_5": "Village sand pit with a crooked wooden fence, a few farmers watching, hay and carts.",
  "arena_4": "Small-town timber arena with wooden benches, some coloured awnings, a modest crowd.",
  "arena_3": "Provincial stone arena, full rows of people, plain arches, red awnings.",
  "arena_2": "Large grand arena in Capua, high stone rows, statues, huge cheering crowd, petals in the air.",
  "arena_1": "The Colosseum in Rome, enormous full stands, marble imperial box, giant awnings, golden dust."}),
 (4, "people", "1024x1536", PEOPLE, {
  "merchant": "Smiling arms dealer of about 50, round belly, rings, rich striped robe, clever eyes, short grey beard.",
  "physician": "Greek doctor of about 60, kind tired face, white beard, simple blue tunic, leather tool roll on the shoulder.",
  "scout": "Shrewd talent scout, woman of about 40, travel cloak, sun-dark skin, wax tablet in hand, sharp smile.",
  "senator": "Elegant and dangerous senator of about 55, silver hair, white toga with a purple stripe, cold polite smile.",
  "announcer": "Arena announcer of about 35, mid-shout, arms open, bright red and gold costume, joyful face.",
  "rival": "Arrogant rival school owner of about 38, oiled black curls, expensive dark tunic, gold chain, mocking look.",
  "trainer": "Old head trainer of about 58, one eye covered with a leather patch, bald, grey beard, wooden practice sword on the shoulder."}),
 (6, "events", "1920x1080", EVENT, {
  "feast": "Victory feast at night in a school yard, long table, laughing gladiators, lamps, roast meat.",
  "escape": "Two gladiators climb the school wall by rope at night, moonlight, a guard's torch in the distance.",
  "bribe": "A purse of coins slides over a dark table from a gloved hand to a hesitating man, candlelight.",
  "omen": "An old augur points at a flock of black birds over the arena, worried fighters watch.",
  "brothers": "Two scarred fighters clasp forearms before the arena gate, light behind them.",
  "freedom": "A gladiator on one knee receives a wooden sword in the sunlit arena, crowd throws petals.",
  "champion": "A school owner lifts a golden laurel wreath with three gladiators around, cheering crowd, golden light.",
  "mourning": "Fighters stand silent around a wooden sword and a wreath lying on the sand at sunset."}),
 (4, "ui", "1024x1024", ICON, {
  "coin": "one thick Roman gold coin with an engraved gladiator helmet, no letters.",
  "gem": "one large cut red garnet with bright inner light in a thin gold setting.",
  "gems_1": "three small cut red garnets.", "gems_2": "a small leather pouch, open, full of red garnets.",
  "gems_3": "a bronze bowl heaped with red garnets.", "gems_4": "an iron-bound wooden chest, open, full of glowing red garnets.",
  "gems_5": "a huge golden imperial chest with lion feet, overflowing with glowing red garnets.",
  "gift": "a small wooden crate tied with a red ribbon and a wax seal without letters."}),
 (4, "buildings", "1024x1024", ICON, {
  "yard": "a miniature gladiator training yard, round sand floor, wooden posts and weapon rack, seen from above at an angle.",
  "infirmary": "a miniature Roman clinic building, white walls, red tile roof, jars of herbs by the door, seen from above at an angle.",
  "barracks": "a miniature stone barracks with small windows and heavy door, red tile roof, seen from above at an angle.",
  "kitchen": "a miniature Roman kitchen house with smoking dome oven, amphorae and bread, seen from above at an angle.",
  "smithy": "a miniature open forge with glowing coals, anvil and chimney, seen from above at an angle.",
  "stands": "a miniature piece of wooden arena stands with red awning, seen from above at an angle."}),
 (6, "emblems", "1024x1024", ICON.replace("three-quarter view", "flat front view"), {k: v + " Round bronze medallion relief for a gladiator school, dark red enamel field, front view." for k, v in {
  "lion": "roaring lion head.", "wolf": "howling wolf head.", "eagle": "eagle with spread wings.", "bull": "charging bull.", "boar": "wild boar with big tusks.", "snake": "coiled snake ready to strike.",
  "scorpion": "scorpion seen from above.", "bear": "standing bear.", "horse": "rearing horse.", "raven": "raven on a spear.", "trident": "trident between two dolphins.", "swords": "two crossed gladius swords over a laurel wreath."}.items()}),
 (6, "trophies", "1024x1024", ICON, {
  "cup_5": "a simple clay cup with a rope handle and a small dry wreath, prize of a village sand pit.", "cup_4": "a dented copper cup with a laurel branch, prize of a town league.",
  "cup_3": "a clean bronze cup with two handles and an engraved gladiator.", "cup_2": "a tall silver cup with lion handles and gold details.", "cup_1": "a magnificent golden imperial cup with an eagle, garnets and a golden laurel wreath."}),
 (0, "brand", "1024x1024", "App icon for a mobile game. {what} Strong simple shape that reads at 48 pixels, full-bleed square. " + STYLE + ". No text, no letters, no frame.", {
  "icon": "Murmillo gladiator helmet facing the viewer, glowing eyes in the dark grille, tall red crest, burning golden sand and sun behind."}),
]
LOCK = {"faces/nubian_veteran", "faces/gaul_showman", "faces/german_brute", "faces/thracian_lioness", "items/nail_club", "items/scutum_t5", "items/sandals_t3", "brand/icon"}
DONE = {"items/helmet_murmillo_t4", "items/sica_t1"}      # already made and approved
PHASES = ["style check", "home-made weapons and all tier 1 gear", "faces, first half", "places and arenas; tier 2 gear", "people, shop icons, buildings; tier 3 gear", "faces, second half", "events, emblems, trophies; tier 4 gear", "tier 5 gear"]


def rows():
    """(phase, id, size, full prompt, short line for the compact file)"""
    pit = "Condition: made by a poor man from what was lying around, dirty and used."
    for t, pose, what in PIT:
        yield 1, f"items/{t}", "1024x1024", ITEM.format(what=what, tier=pit, pose=pose), what + " " + pit
    for t, mats, pose, what in TYPES:
        for i in range(5):
            yield [1, 3, 4, 6, 7][i], f"items/{t}_t{i + 1}", "1024x1024", ITEM.format(what=what, tier=mats[i], pose=pose), ""
    for ni, n in enumerate(NATION):
        for ai, (a, (who, mood, wear)) in enumerate(ARCH.items()):
            yield 2 if ai % 2 == ni % 2 else 5, f"faces/{n}_{a}", "1024x1024", FACE.format(who=who + ", " + NATION[n], look=LOOK[n][ai], mood=mood, wear=wear, side="right" if (ni + ai) % 2 else "left"), ""
    for ph, folder, size, tpl, d in MORE:
        for k, what in d.items():
            yield ph, f"{folder}/{k}", size, tpl.format(what=what[0].upper() + what[1:] if "icon illustration" not in tpl else what), ""


if __name__ == "__main__":
    out = [((0 if k in LOCK else ph), k, size, p) for ph, k, size, p, _ in rows() if k not in DONE]
    out.sort(key=lambda r: r[0])
    assert all(len(v) == 10 for v in LOOK.values()) and len({r[1] for r in out}) == len(out)
    assert LOCK <= {r[1] for r in out} and not any("{" in r[3] for r in out)
    with open(os.path.join(ROOT, "docs/art-prompts.csv"), "w", newline="", encoding="utf-8") as fh:
        w = csv.writer(fh); w.writerow(["phase", "file", "size", "prompt"]); w.writerows((a, f"final/{b}.png", c, d) for a, b, c, d in out)
    brief = open(os.path.join(ROOT, "docs/art-agent-brief.md"), encoding="utf-8").read().split("<!-- prompts -->")[0]
    n = Counter(r[0] for r in out)
    md = [brief + "<!-- prompts -->\n\n## 6. All prompts\n\nTotal: %d images. Each line in a code block is one complete prompt.\n" % len(out)]
    for ph, title in enumerate(PHASES):
        md.append(f"\n### Phase {ph}: {title} ({n[ph]} images)\n")
        md += [f"**`final/{k}.png`** ({size})\n```text\n{p}\n```\n" for a, k, size, p in out if a == ph]
    open(os.path.join(ROOT, "docs/art-prompts.md"), "w", encoding="utf-8").write("\n".join(md))
    print(len(out), sorted(n.items()), Counter(r[1].split("/")[0] for r in out))
