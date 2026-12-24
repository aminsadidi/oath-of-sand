"""data/looks.json: for every portrait, what its arena figure looks like. Read straight from the words of the portrait prompt, so nobody tags pictures by hand."""
import os, re, sys, json
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE + "/../art")
import more_faces as M
import prompts as P
SKIN = {"roman": "olive", "thracian": "fair", "gaul": "fair", "german": "pale", "nubian": "black", "greek": "tan", "syrian": "tan", "briton": "pale"}
HAIRC = {"roman": "dark", "thracian": "brown", "gaul": "ginger", "german": "blond", "nubian": "black", "greek": "dark", "syrian": "black", "briton": "red"}
BODY = {"brute": "brute", "fury": "man", "swift": "lean", "rookie": "lean", "cunning": "lean", "lioness": "woman", "shadow": "woman"}
COLORS = [("white-blond|golden|blond|straw", "blond"), ("white|silver", "white"), ("grey(?! eyes| stripes| hairs| at)", "grey"), ("ginger|copper|strawberry|golden-red", "ginger"), ("red(?!dened|-nosed)", "red"), ("raven|black(?! eyes| soot)", "black"), ("chestnut|rusty|brown(?! eyes| skin)", "brown"), ("dark", "dark")]


def color(text, default):
    hit = [(m.start(), c) for r, c in COLORS for m in [re.search(r, text)] if m]
    return min(hit)[1] if hit else default


def look(nation, arch):
    raw = P.LOOK[nation][list(P.ARCH).index(arch)].lower()
    parts = [p.strip() for p in raw.strip(".").split(",")]; j = lambda ks, no="$^": " , ".join(p for p in parts if re.search(ks, p) and not re.search(no, p))
    hair = j("hair|curl|braid|lock|topknot|shaved|bald|mane|crop|knot|crest|tail", "beard|moustache|goatee|upper lip|brow|gold hair"); beard = j("beard|moustache|goatee|stubble|shaven|clean chin|down on")
    has = lambda t, r: re.search(r, t) is not None
    h = ("crest" if has(hair, "crest|spiked|shaved sides|shaved on one") else "topknot" if has(hair, "topknot|knot|bun|tied up|tied high") else "shaved" if has(hair, "shaved|bald") else
         "receding" if has(raw, "receding|thinning|bald (front|crown)") else "braids" if has(hair, "two (thick |long )?.*braids") else "braid" if has(hair, "braid|tail|tied back") else
         "long" if has(hair, "long|mane|shoulder|ropes|tangled|matted") else "bob" if has(hair, "jaw|bowl|chin") else "curls" if has(hair, "curl|wav|lock") else "short")
    b = ("none" if arch in ("lioness", "shadow") or has(beard, "clean-shaven|no beard") or not beard else "moustache" if has(beard, "moustache") and not has(beard, "(?<!without )beard") else "goatee" if has(beard, "goatee|clean chin.*moustache") else
         "stubble" if has(beard, "stubble|faint|first|wispy|soft|patchy|sparse|clean chin|thin line") else "long" if has(beard, "long|down to|braided|knots|wild|forked|divided") else "full" if has(beard, "full|thick|bushy|dense|square|curl") else "short")
    return {"body": BODY.get(arch, "man"), "woman": arch in ("lioness", "shadow"), "skin": SKIN[nation], "hair": h, "hair_color": color(hair, color(beard, HAIRC[nation])), "beard": b, "strap": arch in ("veteran", "brute", "stoic")}


if __name__ == "__main__":
    out = {f"{n}_{a}": look(n, a) for n in P.NATION for a in P.ARCH}
    out.update({name: l for name, _, _, l in M.people() if l})
    json.dump(out, open(HERE + "/../../data/looks.json", "w"), indent=1)
    print(len(out), "looks,", len({json.dumps(v) for v in out.values()}), "different"); [print(k, *v.values()) for k, v in list(out.items())[::3]]
