extends RefCounted
## Animated intro and outro cutscene scenes, drawn entirely in code.
## draw(canvas, kind, panel, t, anim): kind is "intro" or "outro"; t is seconds since the panel began.

const W := 1280.0
const TOP := 80.0
const BOT := 640.0
const BEACONS := [Vector2(170, 500), Vector2(410, 420), Vector2(650, 470), Vector2(890, 360), Vector2(1110, 270)]
const REGIONS := ["GROVE", "ARCHIVE", "FORGE", "MARSH", "SUMMIT"]
const CharacterArt := preload("res://scripts/character_art.gd")
const UIArt := preload("res://scripts/ui_art.gd")


static func _rng(i: int) -> float:
	return fposmod(sin(float(i) * 127.1 + 311.7) * 43758.5453, 1.0)


static func _sky(c: CanvasItem, top: Color, bottom: Color) -> void:
	c.draw_polygon(PackedVector2Array([Vector2(0, TOP), Vector2(W, TOP), Vector2(W, BOT), Vector2(0, BOT)]), PackedColorArray([top, top, bottom, bottom]))


static func _stars(c: CanvasItem, anim: float, alpha: float) -> void:
	for i in range(80):
		var p := Vector2(_rng(i) * W, TOP + _rng(i + 99) * (BOT - TOP) * 0.62)
		var tw := 0.5 + 0.5 * sin(anim * (1.0 + _rng(i + 7) * 2.0) + float(i))
		c.draw_circle(p, 0.8 + _rng(i + 3) * 1.2, Color(1, 0.97, 0.88, alpha * (0.25 + 0.6 * tw)))


static func _ridge(c: CanvasItem, y0: float, amp: float, _seed: int, col: Color) -> void:
	var pts := PackedVector2Array([Vector2(0, BOT)])
	for i in range(21):
		pts.append(Vector2(float(i) * 64.0, y0 - amp * (0.3 + 0.7 * _rng(_seed + i))))
	pts.append(Vector2(W, BOT))
	c.draw_colored_polygon(pts, col)


static func _summit(c: CanvasItem, col: Color, snow: Color) -> void:
	c.draw_colored_polygon(PackedVector2Array([Vector2(600, BOT), Vector2(800, 420), Vector2(930, 292), Vector2(1060, 410), Vector2(1260, BOT)]), col)
	c.draw_colored_polygon(PackedVector2Array([Vector2(930, 292), Vector2(965, 340), Vector2(940, 332), Vector2(925, 350), Vector2(905, 335), Vector2(895, 342)]), snow)


## A beacon tower. light 0 = cold stone, 1 = blazing.
static func _tower(c: CanvasItem, p: Vector2, light: float, anim: float, scale: float = 1.0) -> void:
	var s := scale
	c.draw_colored_polygon(PackedVector2Array([
		p + Vector2(-9, 0) * s,
		p + Vector2(9, 0) * s,
		p + Vector2(6, -34) * s,
		p + Vector2(-6, -34) * s
	]), Color("#2b2a3d").lerp(Color("#6c5f58"), light * 0.6))

	c.draw_rect(
		Rect2(p + Vector2(-10, -40) * s, Vector2(20, 7) * s),
		Color("#3b3550").lerp(Color("#8a7060"), light * 0.5)
	)

	if light > 0.02:
		var f := 1.0 + sin(anim * 11.0 + p.x) * 0.08

		c.draw_circle(
			p + Vector2(0, -50) * s,
			46.0 * s * light * f,
			Color(1.0, 0.8, 0.45, 0.10 * light)
		)

		c.draw_circle(
			p + Vector2(0, -50) * s,
			24.0 * s * light * f,
			Color(1.0, 0.82, 0.5, 0.20 * light)
		)

		# Corrected flame polygon: all vertices stay above the base.
		var flame_height := light

		c.draw_colored_polygon(PackedVector2Array([
			p + Vector2(-6, -42) * s,
			p + Vector2(6, -42) * s,
			p + Vector2(4, -42 - 14 * flame_height) * s,
			p + Vector2(0, -42 - 24 * flame_height) * s,
			p + Vector2(-4, -42 - 14 * flame_height) * s
		]), Color("#ffb347").lerp(Color("#fff0b0"), 0.35))

static func _rays(c: CanvasItem, origin: Vector2, strength: float, anim: float) -> void:
	if strength <= 0.01:
		return

	for k in range(14):
		var a := TAU * float(k) / 14.0 + anim * 0.05
		c.draw_colored_polygon(
			PackedVector2Array([
				origin,
				origin + Vector2.from_angle(a - 0.035) * 1100.0,
				origin + Vector2.from_angle(a + 0.035) * 1100.0
			]),
			Color(1.0, 0.86, 0.55, 0.06 * strength)
		)

static func _village(c: CanvasItem, light: float) -> void:
	for i in range(14):
		var p := Vector2(60.0 + float(i) * 44.0 + _rng(i + 50) * 20.0, BOT - 34.0 - _rng(i + 70) * 26.0)
		c.draw_rect(Rect2(p + Vector2(-9, -6), Vector2(18, 12)), Color("#15141f"))
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(-11, -6), p + Vector2(0, -15), p + Vector2(11, -6)]), Color("#1d1b2b"))
		if light > _rng(i + 11) * 0.95:
			c.draw_rect(Rect2(p + Vector2(-2, -2), Vector2(4, 5)), Color("#ffd27a"))
			c.draw_circle(p + Vector2(0, 0), 11.0, Color("#ffd27a", 0.12))


static func _hero(c: CanvasItem, pos: Vector2, moving: bool, anim: float, s: float) -> void:
	c.draw_set_transform(pos, 0.0, Vector2(s, s))
	CharacterArt.draw_player(c, Vector2.ZERO, moving, anim, false, false)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func _wick(c: CanvasItem, p: Vector2, anim: float) -> void:
	var q := p + Vector2(sin(anim * 1.7) * 6.0, sin(anim * 2.6) * 7.0)
	c.draw_circle(q, 34.0, Color("#bfe9ff", 0.08))
	UIArt.mote(c, q, 10.0, Color("#d9f4ff"))


static func _smoke(c: CanvasItem, p: Vector2, t: float) -> void:
	for i in range(5):
		var k := fposmod(t * 0.4 + float(i) * 0.2, 1.0)
		c.draw_circle(p + Vector2(sin(k * 6.0 + float(i)) * 14.0, -k * 90.0), 6.0 + k * 14.0, Color(0.55, 0.55, 0.65, 0.18 * (1.0 - k)))


static func _chain(c: CanvasItem, count: float) -> void:
	for i in range(BEACONS.size() - 1):
		var seg := clampf(count - float(i), 0.0, 1.0)
		var a: Vector2 = BEACONS[i] + Vector2(0, -50)
		var b: Vector2 = BEACONS[i + 1] + Vector2(0, -50)
		c.draw_line(a, b, Color("#3b3550", 0.7), 2.0)
		if seg > 0.0:
			c.draw_line(a, a.lerp(b, seg), Color("#ffd27a", 0.85), 3.0)


static func _ground(c: CanvasItem, y: float, col: Color) -> void:
	c.draw_rect(Rect2(0, y, W, BOT - y), col)
	for i in range(9):
		var x := 70.0 + float(i) * 150.0 + _rng(i + 30) * 50.0
		var h := 90.0 + _rng(i + 40) * 70.0
		c.draw_colored_polygon(PackedVector2Array([Vector2(x - 34, y + 6), Vector2(x, y - h), Vector2(x + 34, y + 6)]), col.darkened(0.35))
		c.draw_rect(Rect2(x - 4, y + 4, 8, 22), col.darkened(0.5))


static func draw(c: CanvasItem, kind: String, panel: int, t: float, anim: float) -> void:
	if kind == "intro":
		_intro(c, panel, t, anim)
	elif kind == "cleanse":
		_cleanse(c, panel, t, anim)
	else:
		_outro(c, panel, t, anim)
	# Cinematic letterbox bars sit on top of the scene.
	c.draw_rect(Rect2(0, 0, W, TOP), Color("#05060d"))
	c.draw_rect(Rect2(0, BOT, W, 720.0 - BOT), Color("#05060d"))


static func _intro(c: CanvasItem, panel: int, t: float, anim: float) -> void:
	match panel:
		0:
			_sky(c, Color("#10163a"), Color("#4a2f55"))
			_stars(c, anim, 0.9)
			_ridge(c, 560.0, 120.0, 5, Color("#241f3d"))
			_summit(c, Color("#1a1830"), Color("#8b86a8"))
			_rays(c, Vector2(930, 232), 1.0, anim)
			_tower(c, Vector2(930, 292), 1.0, anim, 1.2)
			_ridge(c, 640.0, 70.0, 21, Color("#120f20"))
			_village(c, 1.0)
		1:
			var light := clampf(1.0 - t / 3.8, 0.0, 1.0)
			var flick := clampf(light + sin(t * 17.0) * 0.12 * light, 0.0, 1.0)
			_sky(c, Color("#10163a").lerp(Color("#05060f"), 1.0 - light), Color("#4a2f55").lerp(Color("#0b0a18"), 1.0 - light))
			_stars(c, anim, 0.9)
			_ridge(c, 560.0, 120.0, 5, Color("#241f3d").lerp(Color("#0d0c19"), 1.0 - light))
			_summit(c, Color("#1a1830").lerp(Color("#0b0a16"), 1.0 - light), Color("#8b86a8").lerp(Color("#2a2840"), 1.0 - light))
			_rays(c, Vector2(930, 232), flick, anim)
			_tower(c, Vector2(930, 292), flick, anim, 1.2)
			if light < 0.1:
				_smoke(c, Vector2(930, 236), t)
			_ridge(c, 640.0, 70.0, 21, Color("#120f20").lerp(Color("#07060d"), 1.0 - light))
			_village(c, light)
		2:
			_sky(c, Color("#070812"), Color("#17152a"))
			_stars(c, anim, 0.8)
			_ridge(c, 600.0, 160.0, 9, Color("#0f0e1c"))
			_chain(c, 0.0)
			for i in range(BEACONS.size()):
				var dies := 0.5 + float(i) * 0.75
				var l := clampf(1.0 - (t - dies) * 1.6, 0.0, 1.0)
				_tower(c, BEACONS[i], l, anim, 0.9)
				if l <= 0.0 and t > dies + 0.6:
					_smoke(c, BEACONS[i] + Vector2(0, -52), t + float(i))
				UIArt.text(c, REGIONS[i], BEACONS[i] + Vector2(0, 30), 13, Color("#7d86a6", 0.55 + 0.4 * l), 1, true, false)
		_:
			_sky(c, Color("#070812"), Color("#1a1830"))
			_stars(c, anim, 1.0)
			_ridge(c, 520.0, 90.0, 13, Color("#12101f"))
			_ground(c, 470.0, Color("#1c3a36"))
			var x := lerpf(200.0, 520.0, clampf(t / 4.2, 0.0, 1.0))
			c.draw_circle(Vector2(x + 30, 470), 300.0, Color(1.0, 0.82, 0.5, 0.05))
			c.draw_circle(Vector2(x + 30, 470), 190.0, Color(1.0, 0.82, 0.5, 0.07))
			c.draw_circle(Vector2(x + 30, 470), 100.0, Color(1.0, 0.82, 0.5, 0.10))
			_hero(c, Vector2(x, 430), t < 4.2, anim, 2.4)
			_wick(c, Vector2(x + 105, 340), anim)
			var a := clampf((t - 2.4) / 1.4, 0.0, 1.0)
			if a > 0.0:
				c.draw_set_transform(Vector2(0, 0), 0.0, Vector2.ONE)
				UIArt.glow_title(c, "LANTERN KEEPER", Vector2(640, 215), 68, Color(1.0, 0.86, 0.5, a), anim)


static func _cleanse(c: CanvasItem, panel: int, t: float, anim: float) -> void:
	var stages := [1.0, 0.85, 0.45, 0.2, 0.0]
	var spots := [Vector2(820, 380), Vector2(820, 400), Vector2(805, 412), Vector2(750, 405), Vector2(720, 390)]
	var pain := [0.5, 1.0, 0.7, 0.0]
	var k := clampf(t / 5.0, 0.0, 1.0)
	var corrupt := lerpf(float(stages[panel]), float(stages[panel + 1]), k)
	var light := 1.0 - corrupt
	var hurt := float(pain[panel]) * (0.55 + 0.45 * sin(t * 2.6))
	var from_spot: Vector2 = spots[panel]
	var to_spot: Vector2 = spots[panel + 1]
	var body := from_spot.lerp(to_spot, k) + Vector2(sin(t * 43.0), cos(t * 37.0)) * 6.0 * hurt
	var hand := Vector2(478, 474)
	_sky(c, Color("#12040c").lerp(Color("#2a2f5c"), light), Color("#3a0a1c").lerp(Color("#d98a5a"), light))
	_stars(c, anim, 0.7 * light)
	_ridge(c, 560.0, 100.0, 5, Color("#14060e").lerp(Color("#33305a"), light))
	c.draw_rect(Rect2(0, 500, W, BOT - 500.0), Color("#0c0409").lerp(Color("#3a3154"), light))
	_rays(c, body, light * (0.6 + 0.4 * hurt), anim)
	for i in range(22):
		var drift := fposmod(t * 0.45 + _rng(i), 1.0)
		var dir := Vector2.from_angle(TAU * _rng(i + 20))
		var strength := (1.0 - drift) * clampf(corrupt + hurt * 0.5, 0.0, 1.0)
		c.draw_circle(body + dir * (50.0 + drift * 280.0) + Vector2(0, -70.0 * drift), 4.0 + 14.0 * (1.0 - drift), Color(0.10, 0.0, 0.05, 0.75 * strength))
	if panel >= 2:
		var reach := Vector2(640, 428)
		if panel == 2:
			reach = (body + Vector2(-40, 25)).lerp(reach, k)
		else:
			reach = reach.lerp(body + Vector2(-40, 45), clampf((t - 3.0) / 1.5, 0.0, 1.0))
		c.draw_line(body + Vector2(-30, 20), reach, Color("#4a3568").lerp(Color("#2a0d1c"), corrupt), 18.0)
	c.draw_set_transform(body, sin(t * 1.3) * 0.05 * hurt, Vector2(2.8, 2.8))
	CharacterArt.draw_guardian(c, Vector2.ZERO, anim, panel == 3, corrupt)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_hero(c, Vector2(420, 455), false, anim, 2.4)
	if panel == 2:
		_gift(c, (body + Vector2(-40, 25)).lerp(Vector2(620, 420), k), 0.5 + 0.5 * k, anim)
	elif panel == 3:
		var given := clampf(t / 3.0, 0.0, 1.0)
		_gift(c, Vector2(620, 420).lerp(hand, given), 1.0 + given, anim)


static func _gift(c: CanvasItem, p: Vector2, glow: float, anim: float) -> void:
	var beat := 1.0 + sin(anim * 5.0) * 0.08
	c.draw_circle(p, 110.0 * glow * beat, Color(1.0, 0.85, 0.5, 0.08))
	c.draw_circle(p, 60.0 * glow * beat, Color(1.0, 0.88, 0.55, 0.14))
	UIArt.mote(c, p, 16.0, Color("#fff0b0"))


static func _outro(c: CanvasItem, panel: int, t: float, anim: float) -> void:
	match panel:
		0:
			var light := clampf(t / 2.4, 0.0, 1.0)
			_sky(c, Color("#070812").lerp(Color("#1b1f4a"), light), Color("#17152a").lerp(Color("#7a4560"), light))
			_stars(c, anim, 1.0)
			_ridge(c, 560.0, 120.0, 5, Color("#15132a"))
			_summit(c, Color("#1a1830"), Color("#a6a2c4"))
			_rays(c, Vector2(930, 232), light * 1.4, anim)
			for r in range(3):
				var k := fposmod(t * 0.5 + float(r) * 0.33, 1.0)
				if t > 0.4:
					c.draw_arc(Vector2(930, 236), 40.0 + k * 520.0, 0, TAU, 64, Color("#ffe3a0", 0.5 * (1.0 - k) * light), 3.0)
			_tower(c, Vector2(930, 292), light, anim, 1.2)
			_ridge(c, 640.0, 70.0, 21, Color("#120f20"))
			_village(c, light)
		1:
			var count := clampf(t / 0.8, 0.0, 5.0)
			_sky(c, Color("#0b0c1c").lerp(Color("#27285a"), count / 5.0), Color("#17152a").lerp(Color("#8a5470"), count / 5.0))
			_stars(c, anim, 0.9)
			_ridge(c, 600.0, 160.0, 9, Color("#0f0e1c"))
			_chain(c, count)
			for i in range(BEACONS.size()):
				var l := clampf(count - float(i), 0.0, 1.0)
				_tower(c, BEACONS[i], l, anim, 0.9)
				if l > 0.0 and l < 0.5:
					c.draw_arc(BEACONS[i] + Vector2(0, -50), 20.0 + l * 140.0, 0, TAU, 40, Color("#ffe3a0", 0.6 * (0.5 - l)), 3.0)
				UIArt.text(c, REGIONS[i], BEACONS[i] + Vector2(0, 30), 13, Color("#7d86a6").lerp(Color("#ffe3a0"), l), 1, true, false)
		2:
			var rise := clampf(t / 5.0, 0.0, 1.0)
			_sky(c, Color("#2a2f5c").lerp(Color("#5c78b8"), rise), Color("#f2a56a").lerp(Color("#ffe0a6"), rise))
			_stars(c, anim, 0.6 * (1.0 - rise))
			var sun := Vector2(850, 560.0 - rise * 190.0)
			c.draw_circle(sun, 190.0, Color(1.0, 0.85, 0.5, 0.10))
			c.draw_circle(sun, 120.0, Color(1.0, 0.88, 0.55, 0.16))
			c.draw_circle(sun, 72.0, Color("#fff1c2"))
			_ridge(c, 560.0, 100.0, 5, Color("#4b5a8a").lerp(Color("#6f7fae"), rise))
			_ground(c, 500.0, Color("#2c5a4a"))
			_hero(c, Vector2(470, 462), false, anim, 2.4)
			_wick(c, Vector2(580, 372), anim)
		_:
			_sky(c, Color("#5c78b8"), Color("#ffe0a6"))
			c.draw_circle(Vector2(850, 370), 190.0, Color(1.0, 0.85, 0.5, 0.10))
			c.draw_circle(Vector2(850, 370), 72.0, Color("#fff1c2"))
			_ridge(c, 560.0, 100.0, 5, Color("#6f7fae"))
			_ground(c, 500.0, Color("#2c5a4a"))
			_hero(c, Vector2(470, 462), false, anim, 2.4)
			_wick(c, Vector2(580, 372), anim)
			var a := clampf((t - 1.8) / 1.5, 0.0, 1.0)
			if a > 0.0:
				UIArt.glow_title(c, "THE END", Vector2(640, 190), 70, Color(0.14, 0.12, 0.3, a), anim)
