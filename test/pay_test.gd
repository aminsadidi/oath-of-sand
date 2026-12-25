extends GdUnitTestSuite
## Paying: the store may repeat itself, the phone may die, the player may change his mind.


class Till extends RefCounted:
	var says: Array = []
	var done_: Array = []
	var bought: Array = []
	var looks: int = 0
	func take() -> String: return says.pop_front() if not says.is_empty() else ""
	func look(_a: Object, _key: String) -> void: looks += 1
	func prices(_a: Object, _names: String) -> void: pass
	func buy(_a: Object, id: String) -> void: bought.append(id)
	func done(_a: Object, token: String) -> void: done_.append(token)
	func say(what: String, data: String = "", code: int = 0) -> void: says.append(JSON.stringify({"what": what, "data": data, "code": code}))
	func owned(id: String, token: String, who: String = Store.PACKAGE) -> void:
		say("owned", JSON.stringify({"packageName": who, "productId": id, "purchaseToken": token, "purchaseState": 0}))


var _kept: Game


func before_test() -> void:
	_kept = App.game
	App.game = Game.start("Test", 0, 0, 7)


func after_test() -> void:
	App.game = _kept
	App.wipe()


func _pay() -> Pay:
	var p: Pay = auto_free(Pay.new())
	p.bridge = Till.new()
	add_child(p)
	return p


func _gems() -> int:
	return int(App.game.s["gems"])


func test_a_purchase_is_handed_over_once_and_told_every_time() -> void:
	var p: Pay = _pay()
	var had: int = _gems()
	for i: int in 3:                                  # the answer "done" got lost twice
		p.bridge.owned("gems_1", "a")
	p._process(0.1)
	assert_int(_gems() - had).is_equal(2 * int(Store.PRODUCTS["gems_1"]["gems"]))
	assert_array(p.bridge.done_).is_equal(["a", "a", "a"])
	p.bridge.owned("gems_1", "b")
	p._process(0.1)
	assert_int(_gems() - had).is_equal(3 * int(Store.PRODUCTS["gems_1"]["gems"]))


func test_the_phone_died_before_the_store_was_told() -> void:
	var p: Pay = _pay()
	p.bridge.owned("gems_2", "a")
	p._process(0.1)
	var had: int = _gems()
	assert_bool(App.load_save()).is_true()            # opened again
	assert_int(_gems()).is_equal(had)
	p.bridge.owned("gems_2", "a")
	p._process(0.1)
	assert_int(_gems()).is_equal(had)


func test_foreign_and_broken_answers_bring_nothing() -> void:
	var p: Pay = _pay()
	var had: int = _gems()
	p.bridge.owned("gems_5", "a", "another.game")
	p.bridge.owned("no_such_thing", "b")
	p.bridge.owned("gems_5", "")
	p.bridge.say("owned", "{broken")
	p.bridge.says.append("[]")
	p._process(0.1)
	assert_int(_gems()).is_equal(had)
	assert_array(p.bridge.done_).is_empty()


func test_paid_but_not_possible_any_more_becomes_diamonds() -> void:
	var p: Pay = _pay()
	p.bridge.owned("start", "a")
	p._process(0.1)
	var had: int = _gems()
	p.bridge.owned("start", "b")
	p._process(0.1)
	assert_int(_gems() - had).is_equal(ceili(float(Store.PRODUCTS["start"]["toman"]) / Store.TOMAN_PER_GEM))


func test_changed_his_mind_and_a_second_try() -> void:
	var p: Pay = _pay()
	var m: Main = auto_free(Main.new())
	p.buy(m, "gems_1")
	p._main = null
	p.bridge.say("open", "gems_1")
	p._process(0.1)
	p._notification(NOTIFICATION_APPLICATION_PAUSED)
	p._notification(NOTIFICATION_APPLICATION_RESUMED)
	for i: int in 360:
		p._process(0.1)
	assert_int(p.bridge.looks).is_equal(1 + Pay.AGAIN.size())
	p._buying = "gems_1"
	p.bridge.say("listed")
	p._process(0.1)
	assert_str(p._buying).is_empty()
	p.bridge.owned("gems_1", "late")                  # paid after all: it still comes
	p._process(0.1)
	assert_int(App.game.s["paid"].size()).is_equal(1)
	p.buy(m, "gems_2")
	assert_array(p.bridge.bought).is_equal(["gems_1", "gems_2"])


func test_back_before_the_news_that_the_window_opened() -> void:
	var p: Pay = _pay()
	p.buy(auto_free(Main.new()), "gems_1")
	p._main = null
	p._notification(NOTIFICATION_APPLICATION_PAUSED)      # the game slept before it could read "open"
	p._notification(NOTIFICATION_APPLICATION_RESUMED)
	p.bridge.say("open", "gems_1")
	for i: int in 10:
		p._process(0.1)
	assert_int(p.bridge.looks).is_greater(1)
	p.bridge.owned("gems_1", "a")
	p._process(0.1)
	assert_array(p.bridge.done_).is_equal(["a"])
	assert_str(p._buying).is_empty()


func test_the_system_blocked_the_window() -> void:
	var p: Pay = _pay()
	p.buy(auto_free(Main.new()), "gems_1")
	p._main = null
	p.bridge.say("open", "gems_1")
	for i: int in 130:
		p._process(0.1)
	assert_str(p._buying).is_empty()


func test_a_silent_store_frees_the_button() -> void:
	var p: Pay = _pay()
	p.buy(auto_free(Main.new()), "gems_1")
	p._main = null
	for i: int in 130:
		p._process(0.1)
	assert_str(p._buying).is_empty()


func test_the_price_of_the_store_stands_on_the_button() -> void:
	var p: Pay = _pay()
	assert_str(p.price("gems_1")).contains("تومان")
	p.bridge.say("price", JSON.stringify({"productId": "gems_1", "price": "۳۱٬۰۰۰ تومان"}))
	p._process(0.1)
	assert_str(p.price("gems_1")).is_equal("۳۱٬۰۰۰ تومان")
