class_name Pay
extends Node
## The till between the game and Myket (tools/android/Shop.java). Asleep while Store.KEY is empty or outside Android.
## The order is always: the store says it is paid -> handed over -> saved -> told to the store. If the phone dies anywhere
## in between, the next start goes on from there: nothing is lost and nothing comes twice (Store.settle).

const AGAIN: Array[float] = [0.3, 2.0, 3.0, 10.0, 20.0]        ## the store needs a moment to write a purchase down
const LATE: int = 2                                            ## the last looks no longer hold up the button
const DEAF: float = 12.0                                       ## no window after so long: the player may try again

var bridge: Object                   ## the Java class; tests put their own in
var prices: Dictionary = {}          ## what the store really asks: name -> text
var _main: Main
var _done: Callable
var _buying: String = ""             ## between the button and the last look afterwards
var _left: bool = false              ## the game went to the back since the button: the window of the store is or was there
var _back: bool = true               ## the game is in front
var _known: bool = false             ## asked once since the game is there
var _wait: float = 0.0
var _looks: Array[float] = []


func _ready() -> void:
	if not bridge and Store.live() and Engine.has_singleton("AndroidRuntime"):
		bridge = JavaClassWrapper.wrap("ir.oathofsand.Shop")
	set_process(bridge != null)


## The text on a button: the price of the store, or our own while it has not answered.
func price(id: String) -> String:
	return prices.get(id, "%s تومان" % RoadPage._price(Store.PRODUCTS[id]["toman"]))


func buy(m: Main, id: String, done: Callable = Callable()) -> void:
	if not bridge:
		m.toast("پرداخت فقط در نسخه‌ی مایکت کار می‌کند.", true)
		return
	if _buying != "":
		m.toast("یک خرید در جریان است.", true)
		return
	App.save()
	_main = m
	_done = done
	_buying = id
	_left = false
	_wait = DEAF
	_looks.clear()
	bridge.buy(_activity(), id)


func look() -> void:
	if bridge:
		bridge.look(_activity(), Store.KEY)


func _process(delta: float) -> void:
	if not App.game:
		return
	if not _known:
		_known = true
		look()
		bridge.prices(_activity(), ",".join(Store.PRODUCTS.keys()))
	var said: String = bridge.take()
	while said != "":
		var a: Variant = JSON.parse_string(said)
		if a is Dictionary:
			_answer(str(a.get("what", "")), str(a.get("data", "")), int(a.get("code", 0)))
		said = bridge.take()
	if _buying != "" and _back and _looks.is_empty():      # no window came, or the last look got no answer: the button is free again
		_wait -= delta
		if _wait <= 0.0:
			_end("مایکت جواب نداد. دوباره امتحان کن.")
			look()
	if not _looks.is_empty():
		_looks[0] -= delta
		if _looks[0] <= 0.0:
			_looks.pop_front()
			look()


func _answer(what: String, data: String, code: int) -> void:
	match what:
		"price":
			var d: Variant = JSON.parse_string(data)
			if d is Dictionary and str(d.get("price", "")) != "":
				prices[str(d.get("productId", ""))] = str(d["price"])
		"owned":
			_owned(data)
		"listed":
			if _buying != "" and _left and _back and _looks.size() <= LATE:
				_end("خرید انجام نشد. اگر پولی کم شده باشد، جنس خودش می‌رسد.")
		"no":
			if data == "buy":
				_end("برای پرداخت باید برنامه‌ی مایکت روی گوشی باشد." if code == -1 else "مایکت این خرید را باز نکرد. کمی بعد دوباره امتحان کن.")


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and bridge and App.game:
		_back = true
		_wait = DEAF
		_looks.assign(AGAIN if _buying != "" else [1.0])       # do not wait for "open": it can arrive after the player is back
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		_back = false
		_left = true


## One paid purchase: hand over, write down, and only then tell the store.
func _owned(data: String) -> void:
	var d: Variant = JSON.parse_string(data)
	if not (d is Dictionary) or str(d.get("packageName", "")) != Store.PACKAGE or int(d.get("purchaseState", 0)) != 0:
		return
	var id: String = str(d.get("productId", ""))
	var token: String = str(d.get("purchaseToken", ""))
	if not Store.PRODUCTS.has(id) or token == "":
		return
	var fresh: bool = Store.settle(App.game, id, token)
	if App.save():                       # a full phone: the store keeps the purchase until a save succeeds
		bridge.done(_activity(), token)
	if not fresh:
		return
	App.sfx("purchase")
	var m: Main = _main if is_instance_valid(_main) else get_tree().current_scene as Main
	if m:
		m.toast("%s رسید." % Store.PRODUCTS[id]["name"])
	if id == _buying:
		var done: Callable = _done
		_end("")
		if done.is_valid():
			done.call()
			m.reward("coin" if id in Store.PURSES else "gem")
		elif m:
			m.close()
	elif m:
		m._top()


func _end(why: String) -> void:
	_buying = ""
	_left = false
	_done = Callable()
	if why != "" and is_instance_valid(_main):
		_main.toast(why, true)


func _activity() -> Object:
	return Engine.get_singleton("AndroidRuntime").getActivity() if Engine.has_singleton("AndroidRuntime") else null
