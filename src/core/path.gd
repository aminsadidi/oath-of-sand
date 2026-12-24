class_name Path
extends RefCounted
## The road of a gladiator: at level 3, 5 and 7 he learns one of two things of his class, for good.
## x["path"] = the choices so far (0 or 1).

const AT: Array[int] = [3, 5, 7]
const ALL: Dictionary = {
	"murmillo": [
		[["سپر زنده", "دفاع +۶٪", {"block": 6}], ["کوبه‌ی سپر", "۶٪ شانس گیج کردن حریف", {"stun": 6}]],
		[["ریشه در شن", "جان +۸٪", {"hp": 8}], ["گام سنگین", "ضربه +۶٪", {"dmg": 6}]],
		[["قلعه", "زره +۳۵، دفاع +۳٪", {"armor": 35, "block": 3}], ["خشم کهنه", "ضربه +۴٪، ضربه‌ی سنگین +۶٪", {"dmg": 4, "crit": 6}]]],
	"thraex": [
		[["داس تیز", "زخم‌ها ۱۰٪ بیشتر خون می‌ریزند", {"bleed": 10}], ["چشم شکارچی", "ضربه‌ی سنگین +۵٪", {"crit": 5}]],
		[["پای سبک", "جاخالی +۵٪", {"dodge": 5}], ["تیغ بی‌امان", "سرعت ضربه +۷", {"speed": 7}]],
		[["قصاب", "ضربه +۴٪، خون‌ریزی +۱۲٪", {"dmg": 4, "bleed": 12}], ["رقص مرگ", "جاخالی +۵٪، ضربه‌ی سنگین +۴٪", {"dodge": 5, "crit": 4}]]],
	"hoplomachus": [
		[["نیزه‌ی بلند", "از دورتر می‌زند", {"reach": 3}], ["نوک فولادی", "۱۵٪ از زره حریف رد می‌شود", {"pierce": 15}]],
		[["صف آهنین", "دفاع +۶٪", {"block": 6}], ["دست مطمئن", "حریف ۶٪ کمتر جاخالی می‌دهد", {"precise": 6}]],
		[["نیزه‌ی خورشید", "ضربه +۸٪", {"dmg": 8}], ["نفس دراز", "نفس +۲۵، جان +۴٪", {"stamina": 25, "hp": 4}]]],
	"secutor": [
		[["تعقیب", "سرعت ضربه +۶", {"speed": 6}], ["کلاه صاف", "تور به او نمی‌گیرد، دفاع +۳٪", {"antinet": 1, "block": 3}]],
		[["شش آهنین", "نفس +۲۵", {"stamina": 25}], ["ضربه‌ی کوتاه", "ضربه‌ی سنگین +۵٪", {"crit": 5}]],
		[["شکارچی", "ضربه +۸٪", {"dmg": 8}], ["سایه", "جاخالی +۷٪", {"dodge": 7}]]],
	"retiarius": [
		[["گره کور", "۵٪ شانس گیج کردن حریف", {"stun": 5}], ["پای موج", "جاخالی +۵٪", {"dodge": 5}]],
		[["سه زخم", "زخم‌ها ۱۲٪ بیشتر خون می‌ریزند", {"bleed": 12}], ["دم دریا", "نفس +۲۵", {"stamina": 25}]],
		[["خشم نپتون", "ضربه +۸٪", {"dmg": 8}], ["شبح آب", "جاخالی +۶٪، سرعت ضربه +۴", {"dodge": 6, "speed": 4}]]],
}


static func taken(x: Dictionary) -> Array:
	return x.get("path", [])


## True when he waits for a decision.
static func due(x: Dictionary) -> bool:
	var n: int = taken(x).size()
	return not x.has("beast") and n < AT.size() and Renown.of(x) >= AT[n]


static func choices(x: Dictionary, step: int = -1) -> Array:
	return ALL[x["cls"]][taken(x).size() if step < 0 else step]


static func learn(x: Dictionary, k: int) -> String:
	if not due(x) or k < 0 or k > 1:
		return "هنوز وقتش نیست."
	x["path"] = taken(x) + [k]
	return ""


static func names(x: Dictionary) -> Array:
	var out: Array = []
	for i: int in taken(x).size():
		out.append(ALL[x["cls"]][i][int(taken(x)[i])])
	return out


## The people of the other schools decide for themselves.
static func auto(x: Dictionary) -> void:
	while due(x):
		learn(x, (int(x["id"]) / (1 + taken(x).size() * 3)) % 2)
