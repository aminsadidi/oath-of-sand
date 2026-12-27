extends GdUnitTestSuite
## A school leaves the phone and comes back; the bell before a fight.

const FILE: String = "user://test.sand"
var _kept: Game


class Bridge extends RefCounted:
	var bells_: Array = []
	var asked: int = 0
	var allowed: bool = false
	func bells(_a: Object, l: String) -> void: bells_ = JSON.parse_string(l)
	func here(_a: Object, _is: bool) -> void: pass
	func may(_a: Object) -> bool: return allowed
	func ask(_a: Object) -> void: asked += 1


func before_test() -> void:
	_kept = App.game
	Clock.at = 20000 * Clock.DAY - Clock.EAST + 9 * 3600
	App.game = _school(7, 5)


func after_test() -> void:
	App.game = _kept
	App.bell = Device.UNASKED
	App.wipe()
	Clock.at = 0
	for p: String in [FILE, Device.SEEN]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _school(rnd: int, days: int) -> Game:
	var g: Game = Game.start("شیر", 0, 0, rnd)
	for k: int in days:
		Night.end_day(g)
	Clock.begin(g)
	return g


func test_the_whole_school_comes_back_on_a_new_phone() -> void:
	App.game.s["gems"] = 321
	App.game.s["paid"] = ["token-1"]
	var before: String = JSON.stringify(App.game.to_save())
	assert_bool(App.device.write_backup(FILE)).is_true()
	App.game = null
	App.wipe()
	assert_str(App.device.read_backup(FILE)).is_empty()
	App.game.s.erase("backed")
	assert_str(JSON.stringify(App.game.to_save())).is_equal(before)
	App.game = null
	assert_bool(App.load_save()).is_true()          # and it is written down on this phone
	assert_int(int(App.game.s["gems"])).is_equal(321)
	assert_array(App.game.s["paid"]).is_equal(["token-1"])


func test_torn_altered_and_foreign_files_change_nothing() -> void:
	App.device.write_backup(FILE)
	var b: PackedByteArray = FileAccess.get_file_as_bytes(FILE)
	var bad: Array[PackedByteArray] = [PackedByteArray(), b.slice(0, 20), b.slice(0, b.size() - 1), "hello world, this is only a letter to a friend".to_utf8_buffer()]
	for at: int in [0, 4, 9, 60, b.size() - 3]:
		var c: PackedByteArray = b.duplicate()
		c[at] = c[at] ^ 1
		bad.append(c)
	bad.append(Backup.pack({"game": {"rng": 1}}))
	bad.append(Backup.pack({}))
	App.game = _school(8, 1)
	var mine: Game = App.game
	for c: PackedByteArray in bad:
		App.device.put(FILE, c)
		assert_str(App.device.read_backup(FILE)).is_not_empty()
		assert_object(App.game).is_same(mine)
	assert_str(App.device.read_backup("user://not_there.sand")).is_not_empty()


func test_a_lost_day_cannot_be_undone() -> void:
	App.device.write_backup(FILE)
	assert_str(App.device.read_backup(FILE)).is_not_empty()          # the same day already
	Night.end_day(App.game)
	assert_str(App.device.read_backup(FILE)).contains("جلوتر")


func test_diamonds_are_not_spent_twice() -> void:
	App.game.s["gems"] = 500
	App.device.write_backup(FILE)
	App.game.s["gems"] = 20
	App.device.remember()
	App.game = null
	App.wipe()
	assert_str(App.device.read_backup(FILE)).is_empty()
	assert_int(int(App.game.s["gems"])).is_equal(20)
	App.device.remember()
	App.game = null
	assert_str(App.device.read_backup(FILE)).contains("7 روز")
	Clock.at += 7 * Clock.DAY
	assert_str(App.device.read_backup(FILE)).is_empty()


func test_another_school_and_a_further_one_may_come() -> void:
	var late: Game = _school(7, 9)
	App.device.put(FILE, Backup.pack({"game": late.to_save()}))
	assert_str(App.device.read_backup(FILE)).is_empty()              # played on on the other phone
	assert_int(int(App.game.s["day"])).is_equal(10)
	App.device.put(FILE, Backup.pack({"game": _school(9, 2).to_save()}))
	assert_str(App.device.read_backup(FILE)).is_empty()
	var future: Dictionary = _school(10, 2).to_save()
	future["v"] = Game.FORM + 1
	App.device.put(FILE, Backup.pack({"game": future}))
	assert_str(App.device.read_backup(FILE)).contains("به‌روز")


## What is announced for tomorrow and the day after is what really comes.
func test_the_bell_knows_the_next_fights() -> void:
	var g: Game = _school(3, 0)
	for d: int in Game.DAYS * 2:
		Clock.at = (int(g.s["real"]) + 1) * Clock.DAY - Clock.EAST + 60          # just after midnight
		var told: Dictionary = {}
		g.s["real"] = Clock.today()
		for b: Dictionary in Bell.plan(g):
			told[(int(b["fight"]) + Clock.EAST) / Clock.DAY] = b
			assert_int(int(b["fight"]) - int(b["at"])).is_equal(Bell.EARLY)
		assert_bool(told.has(int(g.s["real"]))).is_equal(not Clock.is_free(g))
		var season: int = int(g.s["season"])
		Night.end_day(g)
		g.s["real"] = int(g.s["real"]) + 1
		var next: Dictionary = told.get(int(g.s["real"]), {})
		assert_dict(next).is_not_empty()
		if season == int(g.s["season"]):
			var pair: Array = g.my_pair()
			assert_int(int(next["fight"]) - Clock.now()).is_equal(Clock.left(g, pair))
			assert_str(next["text"]).contains(g.party(pair[1 - pair.find(0)])["name"])
		else:
			assert_str(next["head"]).is_equal("فصل تازه")


func test_no_bell_for_what_is_over_and_a_late_one_when_little_is_left() -> void:
	var g: Game = App.game
	g.s["free_day"] = 0
	var fight: int = Clock.now() + Clock.left(g, g.my_pair())
	Clock.at = fight - 900
	assert_int(int(Bell.plan(g)[0]["at"])).is_equal(fight - Bell.LATE)
	Clock.at = fight - 200
	assert_bool(Bell.plan(g).any(func(b: Dictionary) -> bool: return b["fight"] == fight)).is_false()
	Clock.at = fight - 7200
	Field.play_pair(g, g.my_pair())
	assert_bool(Bell.plan(g).any(func(b: Dictionary) -> bool: return b["fight"] == fight)).is_false()


func test_silence_until_wanted() -> void:
	var d: Device = auto_free(Device.new())
	var b: Bridge = Bridge.new()
	d.bridge = b
	add_child(d)
	App.game.s["free_day"] = 0
	assert_bool(d.wants_to_ask()).is_true()
	d.ring()
	assert_array(b.bells_).is_empty()
	d.set_bell(true)
	assert_int(b.bells_.size()).is_greater_equal(2)
	assert_int(b.asked).is_equal(1)
	assert_bool(d.muted()).is_true()
	assert_bool(d.wants_to_ask()).is_false()
	d.set_bell(false)
	assert_array(b.bells_).is_empty()
	assert_int(b.asked).is_equal(1)


## A finger that is quicker than the screen after the return must not open anything.
func test_no_touch_before_the_first_picture_after_a_return() -> void:
	var root: Window = get_tree().root
	App.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	App._process(0.0)
	assert_bool(root.is_input_disabled()).is_true()
	App.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	assert_bool(root.is_input_disabled()).is_true()
	App._process(0.0)
	assert_bool(root.is_input_disabled()).is_false()
