class_name SafePage
extends RefCounted
## Keeping the school outside the game and bringing it back.

const PARCEL: String = "user://backup.sand"


static func open(m: Main) -> void:
	var g: Game = App.game
	var box: VBoxContainer = m.pop("پشتیبان مدرسه")
	box.add_child(NightView.emblem("chest", true))
	box.add_child(UI.wrap("مدرسه و الماس‌هایت فقط روی همین گوشی است. پشتیبان یک فایل کوچک است که با آن همه چیز روی گوشی تازه برمی‌گردد.", 24, UI.SAND, UI.BOLD))
	box.add_child(UI.wrap(_last(g), 21, UI.MUTED))
	if App.device.bridge:
		box.add_child(UI.button("فرستادن در پیام‌رسان یا ایمیل", func() -> void: _send(m), "gold", 26, "scroll"))
	if App.device.picker:
		box.add_child(UI.button("نگه‌داشتن در حافظه‌ی گوشی", func() -> void: _keep(m), "dark", 24))
		box.add_child(UI.button("برگرداندن از پشتیبان", func() -> void: back(m), "dark", 24))
	box.add_child(UI.wrap("فایل را جایی بگذار که با گوشی از بین نرود، مثلاً در «پیام‌های ذخیره‌شده»ی پیام‌رسانت.", 20, UI.MUTED))


static func _last(g: Game) -> String:
	if not g.s.has("backed"):
		return "هنوز پشتیبان نگرفته‌ای."
	var n: int = Clock.today() - int(g.s["backed"])
	return "آخرین پشتیبان: امروز" if n <= 0 else "آخرین پشتیبان: %d روز پیش" % n


static func _send(m: Main) -> void:
	if not App.device.write_backup(PARCEL) or not App.device.send(PARCEL, "application/octet-stream", "پشتیبان سوگند شن"):
		m.toast("پشتیبان ساخته نشد. شاید حافظه‌ی گوشی پر است.", true)
		return
	_kept()


static func _keep(m: Main) -> void:
	App.device.pick("پشتیبان سوگند شن", App.device.backup_name(), func(path: String) -> void:
		if path == "" or not is_instance_valid(m):
			return
		if not App.device.write_backup(path):
			m.toast("فایل نوشته نشد. جای دیگری را انتخاب کن.", true)
			return
		_kept()
		m.close_all()
		m.toast("پشتیبان نوشته شد."))


static func _kept() -> void:
	App.game.s["backed"] = Clock.today()
	App.save()


## Also from the first page, where there is no school yet.
static func back(m: Main) -> void:
	var go: Callable = func() -> void:
		App.device.pick("پشتیبان سوگند شن", "", func(path: String) -> void:
			if path != "" and is_instance_valid(m):
				_arrive(m, path))
	if App.game:
		m.ask("برگرداندن پشتیبان", "مدرسه‌ی توی فایل جای مدرسه‌ی «%s» را می‌گیرد. مطمئنی؟" % App.game.s["school"], "فایل را انتخاب می‌کنم", go, "red")
	else:
		go.call()


static func _arrive(m: Main, path: String) -> void:
	var why: String = App.device.read_backup(path)
	if why != "":
		m.toast(why, true)
		return
	m.close_all()
	m.tab = "home"
	m.sub.clear()
	m.enter()
	App.sfx("win", -6.0)
	m.toast("مدرسه‌ی «%s» برگشت." % App.game.s["school"])
