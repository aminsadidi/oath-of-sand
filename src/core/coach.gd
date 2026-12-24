class_name Coach
extends RefCounted
## The coach reads a finished fight: why it was won or lost, in numbers of that very fight, and what would have been better.
## For that he lets the same people fight again with every tactic. One scroll opens one fight.

const TRIES: int = 16


## Take this before the result is written: afterwards everybody is tired and hurt.
static func keep(b: Battle) -> Dictionary:
	return {"teams": b.teams.duplicate(true), "opts": b.opts.duplicate(true)}


static func open(g: Game) -> bool:
	if int(g.s["bag"]["scroll"]) <= 0:
		return false
	g.s["bag"]["scroll"] = int(g.s["bag"]["scroll"]) - 1
	return true


## Wins out of n when the same people meet again and we use this tactic; n sees which of the TRIES it is.
static func again(k: Dictionary, me: int, tac: String, n: int) -> bool:
	var t: Array = k["teams"].duplicate(true)
	t[me]["tac"] = tac
	t[me]["know"] = int(t[me].get("knows", {}).get(tac, 0))
	var b: Battle = Battle.new(t[0], t[1], 7001 + n * 37, k["opts"].duplicate(true))
	b.run_all()
	return b.winner == me


static func _mean(b: Battle, side: int, key: Callable) -> float:
	var n: float = 0.0
	var v: float = 0.0
	for u: Battle.Unit in b.units:
		if u.side == side:
			v += float(key.call(u))
			n += 1.0
	return v / maxf(1.0, n)


## What decided it: [{icon, good, head, text, w}], the heaviest first.
static func reasons(k: Dictionary, b: Battle, me: int) -> Array:
	var l: Array = []
	var foe: int = 1 - me
	var add: Callable = func(icon: String, w: float, head: String, text: String) -> void:
		l.append({"icon": icon, "good": w > 0.0, "head": head, "text": text, "w": absf(w)})
	var v: int = Tactic.versus(b.tac_first[me], b.tac_first[foe])
	if v != 0:
		add.call(Tactic.icon(b.tac_first[me]), v * 9.0, "تاکتیک درست" if v > 0 else "تاکتیک اشتباه", "«%s» تو در برابر «%s» آن‌ها %s بود." % [Tactic.name(b.tac_first[me]), Tactic.name(b.tac_first[foe]), "برگ برنده" if v > 0 else "دست پایین"])
	var pw: Array[int] = [0, 0]
	for s: int in 2:
		for x: Dictionary in k["teams"][s]["glads"]:
			pw[s] += Glad.power(x, int(k["teams"][s].get("smithy", 0)))
	var gap: float = (float(pw[me]) / maxf(1.0, pw[foe]) - 1.0) * 100.0
	if absf(gap) >= 4.0:
		add.call("sword", gap * 0.6, "تیم قوی‌تر" if gap > 0 else "تیم ضعیف‌تر", "قدرت تیم تو %d بود، آن‌ها %d." % [pw[me], pw[foe]])
	var tired: Callable = func(s: int) -> float:
		var e: float = 0.0
		for x: Dictionary in k["teams"][s]["glads"]:
			e += float(x["energy"])
		return e / maxf(1.0, k["teams"][s]["glads"].size())
	var en: float = tired.call(me) - tired.call(foe)
	if absf(en) >= 10.0:
		add.call("bolt", en * 0.25, "سرحال‌تر" if en > 0 else "خسته‌تر", "انرژی بچه‌های تو پیش از نبرد %d بود، آن‌ها %d." % [tired.call(me), tired.call(foe)])
	var few: int = k["teams"][me]["glads"].size() - k["teams"][foe]["glads"].size()
	if few != 0:
		add.call("team", few * 14.0, "نفر بیشتر" if few > 0 else "نفر کمتر", "%d نفر در برابر %d نفر." % [k["teams"][me]["glads"].size(), k["teams"][foe]["glads"].size()])
	var cr: int = b.crits[me] - b.crits[foe]
	if absi(cr) >= 2:
		add.call("fist", cr * 2.5, "ضربه‌های سنگین" if cr > 0 else "ضربه‌های سنگین حریف", "تو %d ضربه‌ی سنگین زدی، آن‌ها %d. این تا حدی شانس است." % [b.crits[me], b.crits[foe]])
	var wd: float = float(b.tally[foe].get("winded", 0.0)) - float(b.tally[me].get("winded", 0.0))
	if absf(wd) >= 25.0:
		add.call("t_wear", wd * 0.06, "نفس حریف برید" if wd > 0 else "نفس بچه‌ها برید", "تو %d ثانیه بی‌نفس ماندی، آن‌ها %d ثانیه." % [int(b.tally[me].get("winded", 0)) / 10, int(b.tally[foe].get("winded", 0)) / 10])
	var saved: Callable = func(s: int) -> int: return int(b.tally[s].get("block", 0)) + int(b.tally[s].get("dodge", 0))
	var sv: int = saved.call(me) - saved.call(foe)
	if absi(sv) >= 4:
		add.call("shield", sv * 0.8, "دفاع بهتر" if sv > 0 else "دفاع ضعیف‌تر", "جلوی %d ضربه را گرفتی، آن‌ها جلوی %d تا را." % [saved.call(me), saved.call(foe)])
	if b.fallen.size() > 1 and b.units.size() > 2:
		var u: Battle.Unit = b.units[b.fallen[0][1]]
		add.call("skull", -4.0 if u.side == me else 4.0, "اولین نفری که رفت", "%s در ثانیه‌ی %d از میدان بیرون رفت." % [u.g["name"], int(b.fallen[0][0]) / 10])
	var won: bool = b.winner == me
	# what speaks for the result comes first, then the strongest thing against it
	l.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x["w"]) > float(y["w"]))
	var for_it: Array = l.filter(func(x: Dictionary) -> bool: return x["good"] == won).slice(0, 3)
	var against: Array = l.filter(func(x: Dictionary) -> bool: return x["good"] != won).slice(0, 1)
	if for_it.is_empty():
		for_it = [{"icon": "clock", "good": won, "head": "نبرد مساوی بود", "text": "هیچ چیز فرق بزرگی نگذاشت؛ چند ضربه این طرف و آن طرف.", "w": 0.0}]
	return for_it + against


## The second in which the fight turned most, for or against us: [second, by], [] = there was none.
static func turn(b: Battle, me: int) -> Array:
	var best: Array = []
	var k: float = 1.0 if me == 0 else -1.0
	var side: float = 1.0 if b.winner == me else -1.0
	for i: int in range(4, b.flow.size()):
		var by: float = (b.flow[i] - b.flow[i - 4]) * k
		if by * side > 0.12 and (best.is_empty() or absf(by) > absf(best[1])):
			best = [i + 1, by]
	return best


## One piece of advice. odds: tactic -> percent.
static func advice(k: Dictionary, b: Battle, me: int, odds: Dictionary) -> String:
	var best: String = b.tac_first[me]
	for t: String in odds:
		if int(odds[t]) > int(odds.get(best, 0)):
			best = t
	var by: int = int(odds.get(best, 0)) - int(odds.get(b.tac_first[me], 0))
	if best != b.tac_first[me] and by >= 12:
		return "اگر دوباره همین تیم را دیدی، «%s» بیاور؛ در بازسازی من شانست از %d٪ به %d٪ رسید." % [Tactic.name(best), odds[b.tac_first[me]], odds[best]]
	for x: Dictionary in k["teams"][me]["glads"]:
		if int(x["energy"]) < 50:
			return "%s با انرژی %d به میدان رفت. یک شب استراحتش بده یا کس دیگری را بفرست." % [x["name"], x["energy"]]
	for x: Dictionary in k["teams"][me]["glads"]:
		if not x["gear"].has("weapon"):
			return "%s دست خالی جنگید. حتی یک گرز ارزان هم کمک می‌کند." % x["name"]
	for x: Dictionary in k["teams"][me]["glads"]:
		if not x["gear"].has("off"):
			return "%s سپر نداشت. از هر چیز دیگری زودتر برایش سپر بخر." % x["name"]
	return "تاکتیکت خوب بود. حالا وقت تمرین و وسایل بهتر است." if b.winner != me else "کارت درست بود. همین تاکتیک را مدام تکرار نکن؛ بقیه هم تو را نگاه می‌کنند."
