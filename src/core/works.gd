class_name Works
extends RefCounted
## The buildings of the school.


static func build_cost(g: Game, id: String) -> int:
	if id == "arena":
		return Venue.COST[mini(3, int(g.s["build"][id]))]
	return [120, 300, 700, 1500, 3200][mini(4, int(g.s["build"][id]))]


static func build_days(g: Game, id: String) -> int:
	return 1 + int(g.s["build"][id]) + int(id == "arena")


static func build_max(g: Game, id: String) -> int:
	return 4 if id == "arena" else 5


static func build(g: Game, id: String) -> String:
	if not g.s["work"].is_empty():
		return "بنّاها سرشان شلوغ است."
	if id == "arena" and int(g.s["build"][id]) < 4 and Renown.level(g) < Venue.NEED[int(g.s["build"][id])]:
		return "از سطح %d مدرسه باز می‌شود." % Venue.NEED[int(g.s["build"][id])]
	if int(g.s["build"][id]) >= build_max(g, id):
		return "به آخرین سطح رسیده."
	if not g.pay(build_cost(g, id), "build"):
		return "سکه کافی نیست."
	g.s["work"] = {"id": id, "days": build_days(g, id)}
	return ""


static func finish_build(g: Game) -> String:
	if g.s["work"].is_empty():
		return ""
	if not g.pay_gems(int(g.s["work"]["days"]) * int(Game.COST["build"])):
		return Game.POOR
	_built(g)
	return ""


static func _built(g: Game) -> void:
	var id: String = g.s["work"]["id"]
	g.s["build"][id] = int(g.s["build"][id]) + 1
	g.s["work"] = {}
	if id == "arena":
		g.log_day("star", "ورزشگاه تازه آماده شد: %s با %d صندلی." % [Venue.NAMES[Venue.mine(g) - 1], Venue.SEATS[Venue.mine(g) - 1]])
		g.news("«%s» %s تازه‌اش را باز کرد." % [g.s["school"], Venue.NAMES[Venue.mine(g) - 1]])
		return
	g.log_day("star", "%s به سطح %d رسید." % [DB.c()["buildings"][id]["name"], g.s["build"][id]])
