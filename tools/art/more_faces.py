"""The second art order: many more faces, made by an agent that wakes up every hour.
Writes docs/faces/pack_*.txt (for the agent, its rules are in docs/art-faces.md), docs/art-faces.csv (for the importer) and, through tools/factory/looks.py,
what each of them looks like in the arena. Run: python3 tools/art/more_faces.py

Every person is put together from the pools below. The dice are fixed by the name, so a second run writes the same order;
inside one nation no two people share the same hair together with the same beard."""
import csv, os, random, re
from collections import Counter

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
SETS = [2, 3, 4, 5]                 # <nation>_<type>_2 ... _5: every set is complete in itself
CROWD = range(6, 41)                # and the big crowd after them: 35 sets of 80, for an agent that works until its limit
APART = 6                           # two people of one nation in the crowd differ in at least so many of the twelve features

# the words after every single prompt
COMMON = ("Framing: head, neck and upper chest, square 1:1, head turned slightly to one side, both eyes visible, eyes at 40 percent from the top, small empty space above the hair, "
          "shoulders cut by the bottom edge. Light: warm low sun from the upper left, soft cool fill, strong golden rim light on the far side. "
          "Background: plain dark umber #2A1E18, softly lighter behind the head, nothing else. Natural asymmetrical face, real skin with pores, sweat and dust, an individual person and not a model. "
          "Semi-realistic digital painting, fine confident brushwork, crisp detail, thin dark contour line, rich aged materials, historically grounded ancient Rome, 1st century AD, premium mobile game asset. "
          "No helmet, no weapon, no text, no frame, no blood, no nudity below the chest, no modern haircut, not anime, not 3D render, not a known actor or character.")

# nation: (words, skin of the arena figure, [(hair colour in words, colour of the figure)], eyes, marks and jewellery of this people)
NATION = {
 "roman": ("Roman from Italy, olive skin", "olive", [("black", "black"), ("dark brown", "dark"), ("chestnut brown", "brown")],
  ["dark brown", "hazel", "black", "warm brown", "grey-brown"],
  ["a thin iron slave ring on the neck", "an old burn mark on the cheek", "a small bronze amulet on a cord", "a mole beside the nose", "a scar through one eyebrow", "a notch in one ear", "a deep dimple in the chin", "sunburned nose"]),
 "thracian": ("Thracian from the Balkans, weathered fair-tan skin", "fair", [("brown", "brown"), ("chestnut", "brown"), ("red-brown", "red"), ("dark brown", "dark")],
  ["green", "amber", "light brown", "pale grey", "grey-green"],
  ["tattooed dots under one eye", "faded blue tattoo lines on the neck", "a single gold earring", "a tattooed snake on the shoulder", "a tattooed band across the forehead", "a bone bead necklace", "a scar across the nose", "tattooed lines on the chin"]),
 "gaul": ("Gaul from Celtic France, fair ruddy skin", "fair", [("copper", "ginger"), ("strawberry-blond", "ginger"), ("blond", "blond"), ("dark red", "red")],
  ["bright blue", "sea-green", "blue-grey", "light green", "deep blue"],
  ["a twisted bronze torc", "many freckles", "a stripe of blue war paint on one cheek", "a polished silver torc", "a small scar on the cheekbone", "a boar tooth on a cord", "ruddy wind-burned cheeks", "a scar at the corner of the mouth"]),
 "german": ("Germanic tribesman from the Rhine, pale skin reddened by wind", "pale", [("white-blond", "blond"), ("golden blond", "blond"), ("ash-blond", "blond"), ("light brown", "brown")],
  ["pale blue", "ice-grey", "steel-blue", "light green", "grey"],
  ["black soot smeared around the eyes", "a wolf tooth on a cord", "a long scar along the jaw", "wind-burned cheeks", "bone beads in the hair", "an iron arm ring on the upper arm", "a vertical scar on the forehead", "almost invisible pale brows"]),
 "nubian": ("Nubian from the upper Nile, very dark brown skin", "black", [("black", "black")],
  ["black", "dark brown", "gold-brown", "deep brown", "amber-brown"],
  ["rows of dotted ritual scars on the forehead", "three fine ritual scars on each cheek", "copper hoops in the ears", "a string of blue faience beads", "a small gap between the front teeth", "white clay dots above the brows", "a thin silver nose ring", "a carved ivory pendant"]),
 "greek": ("Greek from the Aegean islands, sun-bronzed skin", "tan", [("dark brown", "dark"), ("black", "black"), ("sun-bleached brown", "brown"), ("golden-brown", "brown")],
  ["hazel", "green-brown", "warm brown", "grey-green", "dark brown"],
  ["crushed wrestler's ears", "a thin leather band around the head", "sun freckles on the nose", "a small silver owl pendant", "an old burn on the neck", "one chipped tooth", "a scar on the temple", "a deep line between the brows"]),
 "syrian": ("Syrian from Palmyra, warm brown skin", "tan", [("black", "black"), ("blue-black", "black"), ("very dark brown", "dark")],
  ["black", "honey-coloured", "bright brown", "dark hazel", "deep brown"],
  ["kohl around the eyes", "a gold ring in one ear", "a small tattoo on the chin", "a rope scar on the neck", "a string of red carnelian beads", "a scar from the ear to the cheek", "deep wrinkles from the desert sun", "brows that meet in the middle"]),
 "briton": ("Briton from Celtic Britain, very pale freckled skin", "pale", [("rusty red", "red"), ("dark brown", "dark"), ("black", "black"), ("light brown", "brown"), ("ginger", "ginger")],
  ["watery blue", "bright green", "grey", "dark blue", "pale grey-blue"],
  ["blue woad spirals on one cheek", "a blue woad band over the eyes", "blue painted dots on the forehead", "very many freckles", "a faded blue tattoo on the neck", "a carved bone ring in one ear", "a blue handprint across the jaw", "an axe scar on the collarbone"]),
}
FACE = ["long narrow face", "broad face with wide cheekbones", "square face with a heavy jaw", "round face", "oval face with high cheekbones", "bony face with hollow cheeks",
        "triangular face with a pointed chin", "rectangular face with a high forehead", "strong face with a cleft chin", "short wide face with a thick neck"]
NOSE = ["straight nose", "large hooked nose", "broken nose bent to one side", "wide flat nose", "long thin nose", "short upturned nose", "eagle nose", "nose with a bump from an old fight"]
MOUTH = ["full lips", "thin lips", "a crooked mouth", "a wide mouth", "a scarred lower lip", "a tight mouth", "a missing front tooth", "a strong chin"]

# words with %s for the colour, name of the hair in the arena
HAIR = [("short messy %s hair", "short"), ("neat close-cropped %s hair", "short"), ("short %s hair combed forward", "short"), ("thick short %s curls", "curls"), ("loose %s curls falling on the forehead", "curls"),
        ("long loose %s hair over the shoulders", "long"), ("long %s hair in greasy ropes", "long"), ("%s hair cut at the jaw", "bob"), ("long %s hair tied back in one tail", "braid"),
        ("one thick %s braid down the back", "braid"), ("two thin %s braids at the temples and long hair behind", "braids"), ("a %s topknot with shaved sides", "topknot"), ("%s hair tied in a high knot", "topknot"),
        ("a stiff %s crest with shaved sides", "crest"), ("shaved head", "shaved"), ("%s hair receding at the temples", "receding")]
HAIR_NUBIAN = [("very short natural %s hair", "short"), ("short shaped %s hair with sharp edges", "short"), ("short twisted %s locks", "curls"), ("a round crown of tight %s curls", "curls"), ("shoulder-length %s locks", "long"),
        ("long %s locks tied behind the head", "braid"), ("tight rows of %s braids close to the head", "braids"), ("thin %s braids gathered high", "topknot"), ("a ridge of %s hair with shaved sides", "crest"),
        ("shaved head", "shaved"), ("close-cropped %s hair receding at the temples", "receding")]
HAIR_WOMAN = [("one tight %s braid around the head", "braid"), ("a thick %s braid over the shoulder", "braid"), ("two long %s braids", "braids"), ("wild loose %s hair", "long"), ("long straight %s hair", "long"),
        ("%s hair cut at the jaw", "bob"), ("short boyish %s hair", "short"), ("short %s curls", "curls"), ("%s hair in a low knot", "topknot"), ("%s hair tied up with a leather cord", "topknot"),
        ("%s hair shaved on one side", "crest"), ("shaved head", "shaved")]
BEARD = [("clean-shaven", "none"), ("dark stubble", "stubble"), ("short trimmed beard", "short"), ("full square beard", "full"), ("thick curled beard", "full"), ("long beard down to the chest", "long"),
         ("forked beard with two knots", "long"), ("goatee", "goatee"), ("pointed chin beard", "goatee"), ("long drooping moustache, bare chin", "moustache"), ("thick moustache, bare chin", "moustache")]
FIRST_BEARD = [("no beard at all", "none"), ("soft first beard", "stubble"), ("faint down on the upper lip", "none"), ("a few thin chin hairs", "none")]

# type: (who, body in the arena, moods, clothes; the 1st, 2nd... for the 1st, 2nd... set)
TYPE = {
 "rookie": ("man of about 22, new to the arena, lean", "lean", ["nervous but determined, trying not to show fear", "wide awake and proud to be here", "homesick, holding back tears of anger", "stubborn, jaw pushed forward"],
  ["a rough undyed linen tunic with a torn neckline", "a patched brown wool tunic", "a farmer's coarse shirt, one shoulder bare", "a faded blue tunic that is too large"]),
 "veteran": ("man of about 45, survivor of many fights, thick scarred body", "man", ["tired, calm and dangerous", "dry humour in the corner of the eyes", "stone-hard, nothing can surprise this man", "sad and proud, thinking of lost friends"],
  ["a worn leather strap across a bare chest", "an old soldier's cloak over a bare shoulder", "a grey wool tunic with a wide leather collar", "a bare scarred chest with a cord of victory tokens"]),
 "brute": ("huge man of about 32, giant neck and trapezius muscles, heavy bones", "brute", ["slow burning threat, looking down at the viewer", "bored and very sure of his strength", "a cruel little smile", "gentle giant, calm heavy eyes"],
  ["a bare chest with a wide studded leather harness", "a thick iron chain across a bare chest", "a bear fur over both shoulders", "a sleeveless ox-hide vest"]),
 "swift": ("man of about 25, wiry, light and quick", "lean", ["alert and playful, about to move", "cocky, chewing on a grin", "concentrated, eyes measuring the distance", "restless and hungry"],
  ["a thin sleeveless tunic tied with cord", "a light green scarf over a bare shoulder", "a runner's short white tunic", "narrow leather bands crossed on a bare chest"]),
 "cunning": ("man of about 34, clever survivor with watchful eyes", "lean", ["half smile, one eyebrow slightly raised, hiding a plan", "listening, eyes to the side", "cold and polite", "amused, as if he already knows the end"],
  ["a dark hooded cloak pushed back on the shoulders", "a wine-red tunic with a loose collar", "a black tunic with a silver pin", "a striped desert shawl"]),
 "showman": ("very handsome man of about 28, the favourite of the crowd, athletic", "man", ["proud smile, chin up, enjoying the attention", "laughing out loud", "a slow charming look", "winning smile, head thrown back a little"],
  ["a crimson cloak held by a bronze brooch over a bare shoulder", "a white and gold sash across a bare chest", "a sea-blue cloak with a silver brooch", "a leopard skin over one shoulder"]),
 "fury": ("man of about 30, wild and bloodthirsty fighter, veins on the neck", "man", ["barely controlled rage, clenched teeth, burning stare", "screaming at the sky", "a mad wide grin", "silent hate, head lowered, eyes up"],
  ["a bare chest with a rough fur strip on one shoulder", "torn rags and a rope around the neck", "a bare chest smeared with ash", "a wolf skin with the paws knotted on the chest"]),
 "stoic": ("man of about 36, disciplined former soldier with upright posture", "man", ["quiet, honourable, unshakable", "patient and kind, a man others follow", "strict, judging the viewer", "at peace before the fight"],
  ["a plain leather chest band over a clean dark tunic", "an old red army tunic", "a simple grey cloak pinned on one shoulder", "a quilted linen under-armour vest"]),
 "lioness": ("woman of about 28, strong arena fighter with athletic shoulders", "woman", ["fierce and fearless, direct stare", "a daring smile", "breathing hard after a win, burning eyes", "proud, chin up"],
  ["a high-necked linen tunic under a leather shoulder guard", "a dark red tunic with crossed leather straps", "a high-necked tunic with a fur collar", "a bronze-studded leather vest over a linen tunic"]),
 "shadow": ("woman of about 33, lean and silent fighter", "woman", ["cold, patient, impossible to read", "watching from the corner of the eyes", "calm like deep water", "a very small dangerous smile"],
  ["a dark high-necked tunic and a loose scarf", "a grey hooded cloak pushed back", "a black wrapped tunic with a leather collar", "a deep blue shawl around the neck"]),
}
# the rare ones: seen from far away that this is somebody
LEGEND = {
 "legend": ("legendary male champion of about 34, magnificent build, known in every city", "man",
  ["absolute calm of a man who has never lost", "royal pride, looking slightly down"],
  ["%s over a bare scarred chest", "%s over one bare shoulder"]),
 "queen": ("legendary female champion of about 31, powerful and graceful, known in every city", "woman",
  ["majestic and dangerous, a queen of the sand", "a calm smile of victory"],
  ["%s over a high-necked white tunic, a thin golden diadem in the hair", "%s over a dark high-necked tunic, golden leaves woven into the hair"]),
}
REGALIA = {                       # what only the great ones of a people wear
 "roman": ["a purple cloak with gold embroidery", "a golden scale collar with an eagle clasp"], "thracian": ["a black panther skin with golden claws", "a wide necklace of hammered gold plates"],
 "gaul": ["a checked crimson and gold cloak with a huge gold torc", "a white boar skin with bronze tusks"], "german": ["a white wolf skin with a silver clasp", "a black bear skin with a chain of amber stones"],
 "nubian": ["a leopard skin with a golden lion clasp", "a broad collar of gold and blue faience"], "greek": ["a lion skin with the paws knotted in front", "a white cloak with a golden wave border"],
 "syrian": ["a midnight-blue silk cloak with silver stars", "a collar of gold coins and red carnelian"], "briton": ["a cloak of black raven feathers with a gold pin", "a deep green cloak with a heavy silver spiral brooch"]}
SPECIAL = ["one eye is milky white and blind", "golden paint in a thin line across both cheeks", "a long pale scar from the forehead over the eye to the jaw", "one eye much paler than the other", "a wide white streak in the hair", "gold dust shining on the skin"]
BEASTS = {
 "beast_bear": "Portrait of a huge brown arena bear, no human. Heavy scarred head, small intelligent dark eyes, wet black nose, mouth half open with yellow teeth, thick matted fur, a wide iron-studded leather collar with a broken chain.",
 "beast_lion": "Portrait of a grown male Barbary lion from the arena, no human. Massive head, dark golden-brown mane that turns black at the chest, amber eyes fixed on the viewer, scars on the nose, mouth slightly open, natural animal anatomy.",
 "beast_wolf": "Portrait of a large grey wolf from the arena, no human. Lean head, yellow eyes, ears turned forward, lips pulled back from white teeth, thick grey and black fur with one torn ear, natural animal anatomy.",
}


def _person(name, nation, kind, turn, seen):
    """(sentence, look in the arena)"""
    words, skin, colours, eyes, marks = NATION[nation]
    who, body, moods, wear = (TYPE.get(kind) or LEGEND[kind])
    woman, d = body == "woman", random.Random("oath of sand " + name)
    for _ in range(400):
        hair, hs = d.choice(HAIR_WOMAN if woman else HAIR_NUBIAN if nation == "nubian" else HAIR)
        beard, bs = ("", "none") if woman else d.choice(FIRST_BEARD if kind == "rookie" else BEARD)
        colour, cs = d.choice(colours)
        if kind == "veteran": colour, cs = d.choice([("grey", "grey"), ("white", "white"), ("grey-streaked " + colour, "grey")])
        if kind == "rookie" and hs == "receding" or kind in ("showman", "legend") and hs in ("receding", "shaved"): continue
        if beard == "dark stubble" and cs in ("blond", "ginger", "red", "white", "grey"): beard = "rough stubble"
        if (hair, beard, colour) not in seen and (hair, beard) not in {s[:2] for s in seen}: break
        if woman and (hair, beard, colour) not in seen: break
    else: raise ValueError("no free look for " + name)
    seen.add((hair, beard, colour))
    faces = [f for f in FACE if not re.search({"lean": "thick neck|heavy jaw", "brute": "narrow|bony|triangular", "woman": "thick neck|heavy jaw"}.get(body, "$^"), f)]
    mouths = [m for m in MOUTH if kind in ("veteran", "brute", "fury", "swift") or "missing" not in m]
    dress = wear[turn].replace("%s", REGALIA[nation][turn if not woman else 1 - turn]) if kind in LEGEND else wear[turn]
    looks = [d.choice(faces), d.choice(NOSE), f"{d.choice(eyes)} eyes", d.choice(mouths), hair.replace("%s", colour)] + ([beard] if beard else []) + [d.choice(marks)]
    if kind in LEGEND: looks.append(d.choice(SPECIAL))
    people = words.replace("tribesman", "tribeswoman") if woman else words
    text = f"Character portrait of one gladiator, {who}, {people}. {', '.join(looks).capitalize()}. Mood: {moods[turn]}. Wearing {dress}."
    return text, {"body": body, "woman": woman, "skin": skin, "hair": hs, "hair_color": cs, "beard": bs, "strap": kind in ("veteran", "brute", "stoic")}


# only for the crowd: more words, so that thousands stay apart
AGE = {"rookie": (22, 25), "veteran": (41, 56), "brute": (26, 40), "swift": (22, 31), "cunning": (27, 48), "showman": (23, 35), "fury": (24, 42), "stoic": (29, 47), "lioness": (22, 38), "shadow": (24, 45)}
WHO = {"rookie": "new to the arena, lean", "veteran": "survivor of many fights, thick scarred body", "brute": "huge, giant neck and heavy bones", "swift": "wiry, light and quick", "cunning": "clever survivor with watchful eyes",
       "showman": "handsome favourite of the crowd, athletic", "fury": "wild fighter, veins on the neck", "stoic": "disciplined, upright posture", "lioness": "strong arena fighter with athletic shoulders", "shadow": "lean and silent fighter"}
BROW = ["thick straight brows", "thin arched brows", "bushy untidy brows", "low heavy brows", "one brow higher than the other", "short pale brows", "brows that almost meet", "a deep crease between the brows"]
EYE = ["deep-set", "large round", "narrow", "almond-shaped", "heavy-lidded", "wide-set", "close-set", "slightly drooping", "sharp upturned"]
BUILD = ["ears that stick out", "small flat ears", "sunken cheeks", "full cheeks", "a long neck", "a prominent Adam's apple", "deep laugh lines", "a crooked jaw", "a double chin", "a weak chin", "very strong cheekbones", "tired bags under the eyes", "a high smooth forehead", "a low forehead"]
SCARS = ["a scar through the upper lip", "a torn ear lobe", "a thin scar under one eye", "pockmarked cheeks", "a crooked scar on the forehead", "a healed cut on the chin", "a claw mark on the neck", "a dark birthmark on the cheek", "a bruise fading on the cheekbone", "smooth clear skin on the cheeks"]
MOODS = {
 "man": ["suspicious", "calm and friendly", "exhausted but unbroken", "mocking", "deep in thought", "cold hate", "quiet joy", "full of pride", "grieving", "fearless", "impatient", "respectful and serious", "wild laughter", "disgusted", "hopeful, looking up", "ready to strike"],
 "woman": ["suspicious", "calm and warm", "exhausted but unbroken", "mocking", "deep in thought", "cold anger", "quiet joy", "full of pride", "grieving", "fearless", "impatient", "respectful and serious", "laughing freely", "contemptuous", "hopeful, looking up", "ready to strike"]}
COLOUR = ["undyed", "rust-red", "ochre", "moss-green", "faded blue", "grey", "dark brown", "wine-red", "cream", "charcoal", "mustard", "dusty purple"]
CLOTH = {
 "poor": ["a torn {} linen tunic", "a patched {} wool tunic", "a {} work shirt with one bare shoulder", "a {} blanket thrown around the shoulders", "a {} tunic with a rope belt over the shoulder"],
 "man": ["a {} tunic with a leather collar", "a {} cloak pinned on one shoulder", "a leather harness over a {} tunic", "a {} scarf around the neck and a bare chest", "a fur strip over a {} tunic", "a {} sash across a bare chest", "a quilted {} vest", "a hooded {} cloak pushed back"],
 "woman": ["a high-necked {} tunic", "a {} cloak pinned over a high-necked tunic", "a leather shoulder guard over a {} tunic", "a {} shawl wrapped around neck and shoulders", "a {} tunic with crossed leather straps", "a fur collar over a {} tunic", "a leather vest over a {} linen tunic", "a hooded {} cloak pushed back over a closed tunic"]}


def _one_of_many(name, nation, kind, others):
    """Like _person, but measured against everybody of this nation: of many throws of the dice the one that is furthest from all others."""
    words, skin, colours, eyes, marks = NATION[nation]
    body = TYPE[kind][1]
    woman, d, best, far = body == "woman", random.Random("oath of sand crowd " + name), None, -1
    faces = [f for f in FACE if not re.search({"lean": "thick neck|heavy jaw", "brute": "narrow|bony|triangular", "woman": "thick neck|heavy jaw"}.get(body, "$^"), f)]
    mouths = [m for m in MOUTH if kind in ("veteran", "brute", "fury", "swift") or "missing" not in m]
    builds = [b for b in BUILD if not (woman and "Adam" in b) and not (body == "lean" and re.search("double|full", b)) and not (body == "brute" and re.search("long neck|sunken", b)) and not (kind == "showman" and re.search("double|weak|bags", b))]
    for _ in range(120):
        hair, hs = d.choice(HAIR_WOMAN if woman else HAIR_NUBIAN if nation == "nubian" else HAIR)
        beard, bs = ("", "none") if woman else d.choice(FIRST_BEARD if kind == "rookie" else BEARD)
        colour, cs = d.choice(colours)
        age = d.randint(*AGE[kind])
        if age >= 41: colour, cs = d.choice([("grey", "grey"), ("white", "white"), ("grey-streaked " + colour, "grey"), (colour, cs)])
        if kind in ("rookie", "showman") and hs == "receding": continue
        if beard == "dark stubble" and cs in ("blond", "ginger", "red", "white", "grey"): beard = "rough stubble"
        cloth, dye = d.choice(CLOTH["poor" if kind == "rookie" else "woman" if woman else "man"]), d.choice(COLOUR)
        t = (d.choice(faces), d.choice([b for b in BROW if "meet" not in b or nation != "syrian"]), d.choice(EYE), d.choice(eyes), d.choice(NOSE), d.choice(mouths), d.choice(builds), hair, beard or age // 4, colour, d.choice(marks), d.choice(SCARS))
        if "forehead" in t[0] and "forehead" in t[6] or "cheek" in t[0] and "cheek" in t[6] or "narrow" in t[0] and "full" in t[6]: continue
        if len({w for x in t[10:] for w in re.findall("cheek|forehead|scar|brow", x)}) < sum(len(re.findall("cheek|forehead|scar|brow", x)) for x in t[10:]): continue      # two marks on one spot
        apart = min((sum(a != b for a, b in zip(t, o)) for o in others), default=99)
        if apart > far: best, far, rest = t, apart, (hs, cs, bs, beard, age, cloth, dye)
    if far < APART: raise ValueError(f"{name} is too close to somebody: {far}")
    others.append(best)
    face, brow, shape, eye, nose, mouth, build, hair, _, colour, mark, scar = best
    hs, cs, bs, beard, age, cloth, dye = rest
    people = words.replace("tribesman", "tribeswoman") if woman else words
    looks = [face, brow, f"{shape} {eye} eyes", nose, mouth, build, hair.replace("%s", colour)] + ([beard] if beard else []) + [mark, scar]
    text = f"Character portrait of one gladiator, {'woman' if woman else 'man'} of about {age}, {WHO[kind]}, {people}. {', '.join(looks).capitalize()}. Mood: {d.choice(MOODS['woman' if woman else 'man'])}. Wearing {cloth.format(dye)}."
    text = re.sub(r"\ba (undyed|ochre)", r"an \1", text)
    return text, {"body": body, "woman": woman, "skin": skin, "hair": hs, "hair_color": cs, "beard": bs, "strap": kind in ("veteran", "brute", "stoic")}


def people():
    """[(name, folder, text, look)] in the order they are to be made: whenever the agent stops, what is there is balanced."""
    out, seen = [], {n: set() for n in NATION}
    out += [(k, "faces_1", v, None) for k, v in BEASTS.items()]
    for turn in range(2):
        for kind in LEGEND:
            for n in NATION:
                name = f"{n}_{kind}" + ("_2" if turn else "")
                out.append((name, "faces_1", *_person(name, n, kind, turn, seen[n])))
    for turn, s in enumerate(SETS):
        for kind in TYPE:
            for n in NATION:
                name = f"{n}_{kind}_{s}"
                out.append((name, f"faces_{s}", *_person(name, n, kind, turn, seen[n])))
    others = {n: [] for n in NATION}
    for s in CROWD:
        for kind in TYPE:
            for n in NATION:
                name = f"{n}_{kind}_{s}"
                out.append((name, f"faces_{s}", *_one_of_many(name, n, kind, others[n])))
    return out


if __name__ == "__main__":
    out = people()
    assert len({p[0] for p in out}) == len(out) and len({p[2] for p in out}) == len(out) and not any("%" in p[2] for p in out)
    with open(ROOT + "/docs/art-faces.csv", "w", newline="", encoding="utf-8") as fh:
        w = csv.writer(fh); w.writerow(["file", "size", "prompt"]); w.writerows((f"final/{f}/{n}.png", "1024x1024", t) for n, f, t, _ in out)
    # one small text file per folder, so that an agent reads only the eighty it is working on
    d = ROOT + "/docs/faces"; os.makedirs(d, exist_ok=True)
    for i, folder in enumerate(dict.fromkeys(p[1] for p in out)):
        l = [p for p in out if p[1] == folder]
        with open(f"{d}/pack_{i + 1:02d}.txt", "w", encoding="utf-8") as fh:
            fh.write(f"PACK {i + 1:02d} | Drive folder: final/{folder} | {len(l)} pictures\n\nCOMMON:\n{COMMON}\n\nLIST:\n" + "".join(f"{n}.jpg | {t}\n" for n, _, t, _ in l))
    print(len(out), Counter(p[1] for p in out))
