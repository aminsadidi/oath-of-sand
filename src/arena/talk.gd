class_name Talk
extends RefCounted
## The announcer. Quiet for ordinary blows, loud for the moments that matter.

const T: Dictionary = {
	"crit": ["{a} یک ضربه‌ی سنگین به {b} نشاند!", "وای! {b} زیر ضربه‌ی {a} تلوتلو خورد!", "چه ضربه‌ای از {a}!"],
	"block": ["", "", "", "{a} محکم جلوی ضربه ایستاد."], "dodge": ["", "", "{a} مثل باد جاخالی داد!"],
	"down": ["{a} روی شن افتاد!", "{a} دیگر بلند نمی‌شود!"], "yield": ["{a} انگشتش را بالا برد؛ تسلیم شد."],
	"stun": ["", "{b} گیج شد!"], "guard": ["{a} خودش را جلوی {b} انداخت!"], "riposte": ["{a} دفاع کرد و همان لحظه زد!"],
	"duo": ["{a} و {b} با هم حمله کردند! این یعنی برادری!"], "net_trap": ["تور {a} روی {b} افتاد!"], "net_fail": ["{b} از تور {a} در رفت."],
	"shield_wall": ["{a} سپرها را به هم چسباند!"], "charge": ["{a} یورش برد!"], "deep_cut": ["{b} زخم عمیقی برداشت."], "war_cry": ["{a} نعره کشید؛ حریف‌ها جا خوردند!"],
	"disarm": ["سلاح {b} از دستش پرید!"], "whirl": ["{a} چرخید و همه را زد!"], "last_breath": ["{a} با آخرین نفس سر پا ماند!"], "second_wind": ["{a} نفس تازه‌ای گرفت!"],
	"apple_head": ["سیب خورد توی سر {a}! مردم از خنده غش کردند!", "تق! سیب درست وسط پیشانی {a}!"], "apple_land": ["یک سیب برای {a} افتاد. می‌رود برش دارد؟!", "{a} چشمش به سیب افتاد!"],
	"apple_take": ["{a} وسط نبرد دارد سیب می‌خورد!"], "apple_eaten": ["{a} سیب را خورد و جان گرفت!"], "apple_lost": ["{b} نگذاشت! سیب از دست {a} افتاد!"],
	"wave_won": ["این دسته تمام شد! از پشت دروازه صدا می‌آید...", "مردم سرپا ایستاده‌اند! هنوز تمام نشده..."],
	"rise": ["{a} خودش را به مردن زده بود!"], "shout": ["{a} صدای اربابش را شنید و جان گرفت!"], "judge": ["وقت تمام شد! داور تصمیم می‌گیرد."],
}


static func line(e: Dictionary, b: Battle) -> String:
	var t: String = e["t"]
	if t == "poem":
		return "%s شعری خواند؛ مردم %s" % [b.units[e["a"]].g["name"], "کف زدند!" if int(e["v"]) == 1 else "هو کردند."]
	if t == "trick":
		return "%s شن توی چشم %s پاشید!" % [b.units[e["a"]].g["name"], b.units[e["b"]].g["name"]]
	if t == "water":
		return "تماشاگران برای «%s» آب انداختند." % b.teams[e["a"]]["name"]
	if t == "end":
		return "«%s» برنده شد!" % b.teams[e["a"]]["name"]
	if not T.has(t):
		return ""
	return str(T[t].pick_random()).format({"a": b.units[e["a"]].g["name"] if int(e["a"]) >= 0 else "", "b": b.units[e["b"]].g["name"] if int(e["b"]) >= 0 else ""})
