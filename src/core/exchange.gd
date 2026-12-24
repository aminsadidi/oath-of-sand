class_name Exchange
extends RefCounted
## The money changer. Both sides of the counter are shown to the player as plain numbers: so much in, so much out.
## He lives from the gap between his two prices, so going round in a circle never makes money, and whoever wants coins
## or diamonds gets more by buying that very thing. Prices grow with the league; after a change of league the worse
## of the two leagues counts for a season, so that nobody waits with full pockets for the promotion.

const SELL: int = 10                 ## coins (lowest league) he pays for a diamond
const BUY: int = 12                  ## and what he asks for one


static func _leagues(g: Game) -> Array:
	var a: int = Game.MONEY[Game.LAST - int(g.s["league"])]
	var b: int = Game.MONEY[Game.LAST - int(g.s.get("lg_was", g.s["league"]))]
	return [mini(a, b), maxi(a, b)]


## Coins for n diamonds.
static func coins_for(g: Game, n: int) -> int:
	return n * SELL * int(_leagues(g)[0]) / 100


## What n diamonds cost in coins.
static func price_of(g: Game, n: int) -> int:
	return ceili(n * BUY * int(_leagues(g)[1]) / 100.0)


## The most diamonds the purse can buy.
static func most(g: Game) -> int:
	return maxi(0, int(g.s["coins"])) * 100 / (BUY * int(_leagues(g)[1]))


static func to_coins(g: Game, n: int) -> String:
	if n <= 0:
		return "اول مقدار را انتخاب کن."
	if not g.pay_gems(n):
		return Game.POOR
	Books.note(g, "other")
	g.s["coins"] = int(g.s["coins"]) + coins_for(g, n)
	Books.note(g, "swap")
	return ""


static func to_gems(g: Game, n: int) -> String:
	if n <= 0:
		return "اول مقدار را انتخاب کن."
	if not g.pay(price_of(g, n), "swap"):
		return "سکه کافی نیست."
	g.s["gems"] = int(g.s["gems"]) + n
	return ""
