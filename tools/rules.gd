extends RefCounted
## What must hold in every school on every day. Used by the crowd test and by the player that touches the screen.

static func broken(g: Game) -> PackedStringArray:
	var out: PackedStringArray = []
	var s: Dictionary = g.s
	var ids: Dictionary = {}
	for k: String in ["coins", "gems", "fame"]:
		if int(s[k]) < 0:
			out.append(k + " below zero")
	for k: String in ["scroll", "vial"]:
		if int(s["bag"][k]) < 0:
			out.append(k + " below zero")
	if s["glads"].size() > g.capacity() + 1:
		out.append("too many people")
	for x: Dictionary in s["glads"]:
		if ids.has(x["id"]):
			out.append("same id twice")
		ids[x["id"]] = true
		for k: String in ["energy", "morale", "loyalty", "pop"] + Glad.STATS:
			if int(x[k]) < 0 or int(x[k]) > 100:
				out.append(k + " out of 0..100")
		for slot: String in x["gear"]:
			var it: Dictionary = x["gear"][slot]
			if Items.slot(it) != slot:
				out.append("thing in the wrong slot")
			if int(it["id"]) != 0 and ids.has("i%s" % it["id"]):
				out.append("thing exists twice")
			ids["i%s" % it["id"]] = true
		var d: Dictionary = Glad.derive(x)
		if int(d["hp"]) <= 0 or int(d["dmg"]) <= 0 or int(d["speed"]) <= 0 or int(d["dodge"]) > 70:
			out.append("strange numbers")
		if Gift.used(x) > Gift.places(x) or Gift.places(x) > 7:
			out.append("too many abilities")
	for it: Dictionary in s["items"]:
		if ids.has("i%s" % it["id"]):
			out.append("thing exists twice")
		ids["i%s" % it["id"]] = true
	for id: int in s["lineup"]:
		if id != 0 and g.glad(id).is_empty():
			out.append("ghost in the line-up")
	if s["teams"].size() != 10:
		out.append("not ten teams")
	for t: Dictionary in s["teams"].slice(1):
		if t["glads"].size() < 5:
			out.append("rival with less than five people")
	if g.my_pair().is_empty():
		out.append("no fight today")
	if Quest.open(g).size() != 3:
		out.append("not three missions")
	if int(s["league"]) < 1 or int(s["league"]) > Game.LAST:
		out.append("league out of range")
	for k: String in s["bonds"]:
		if absi(int(s["bonds"][k])) > 100:
			out.append("bond out of range")
	var sum: int = 0
	Books.note(g, "other")
	for k: String in s["books"]["now"]:
		sum += int(s["books"]["now"][k])
		if not Books.KINDS.has(k):
			out.append("unknown kind in the books")
	return out
