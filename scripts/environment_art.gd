extends RefCounted

# Reusable procedural environment renderer. All coordinates use the 1280x720 game canvas.
static func draw_environment(canvas: CanvasItem, level_index: int, world: Rect2, accent: Color, phase: float, route: PackedVector2Array = PackedVector2Array()) -> void:
	var palettes := [
		{"ground": Color("#183d3c"), "path": Color("#8a8060"), "tree": Color("#102b2c"), "leaf": Color("#286052"), "stone": Color("#536d68")},
		{"ground": Color("#1b3850"), "path": Color("#527080"), "tree": Color("#142b42"), "leaf": Color("#286078"), "stone": Color("#617d91")},
		{"ground": Color("#3a2420"), "path": Color("#7a5a48"), "tree": Color("#2a1614"), "leaf": Color("#6b3a2a"), "stone": Color("#7a625a")},
		{"ground": Color("#2c3a2b"), "path": Color("#6f7a4a"), "tree": Color("#1b2a1b"), "leaf": Color("#4a6b3a"), "stone": Color("#6c7a62")},
		{"ground": Color("#373452"), "path": Color("#82745f"), "tree": Color("#24243d"), "leaf": Color("#51496d"), "stone": Color("#77718b")}
	]
	var p: Dictionary = palettes[clampi(level_index, 0, palettes.size() - 1)]
	# Ground: vertical gradient plus a faint checker so the floor has depth instead of one flat fill.
	var top: Color = p.ground.lightened(0.10)
	var bottom: Color = p.ground.darkened(0.22)
	canvas.draw_polygon(PackedVector2Array([world.position, Vector2(world.end.x, world.position.y), world.end, Vector2(world.position.x, world.end.y)]), PackedColorArray([top, top, bottom, bottom]))
	var tile := 60.0
	for tx in range(int(world.size.x / tile) + 1):
		for ty in range(int(world.size.y / tile) + 1):
			if (tx + ty) % 2 == 0:
				var tr := Rect2(world.position + Vector2(tx, ty) * tile, Vector2(tile, tile)).intersection(world)
				canvas.draw_rect(tr, Color(1, 1, 1, 0.016))
	# Subtle ground texture and a winding path connecting the start and beacon.
	for i in range(26):
		var x := 62.0 + float((i * 97) % 1140)
		var y := 125.0 + float((i * 137) % 520)
		canvas.draw_circle(Vector2(x, y), 2.0 + float(i % 3), Color(0.82, 0.88, 0.84, 0.055))
	# Guide trail: the real walkable route from the start to the beacon (built by A* in game.gd).
	_draw_route(canvas, route, p.path, accent, phase)
	# Very light ground decoration. Nothing here is tall, outlined or solid-looking, so it never reads as an obstacle.
	for i in range(7):
		var pos := Vector2(120.0 + float((i * 331) % 1000), 150.0 + float((i * 197) % 470))
		pos += Vector2(sin(float(level_index) * 2.1 + float(i)) * 80.0, cos(float(level_index) * 1.3 + float(i) * 1.7) * 40.0)
		canvas.draw_circle(pos, 46.0 + float(i % 3) * 14.0, Color(p.tree, 0.10))
	for i in range(16):
		var pos := Vector2(80.0 + float((i * 181) % 1110), 130.0 + float((i * 113) % 520))
		canvas.draw_line(pos, pos + Vector2(-3, -6), Color("#8bb58b", 0.16), 1.5)
		canvas.draw_line(pos, pos + Vector2(3, -7), Color("#8bb58b", 0.12), 1.5)
	# Flat rune rings painted on the floor instead of pillars.
	var runes := [Vector2(300, 245), Vector2(965, 520)]
	if level_index == 1:
		runes = [Vector2(300, 520), Vector2(1000, 210)]
	elif level_index == 2:
		runes = [Vector2(580, 200), Vector2(1180, 420)]
	elif level_index == 3:
		runes = [Vector2(420, 500), Vector2(1100, 520)]
	elif level_index == 4:
		runes = [Vector2(320, 190), Vector2(650, 610)]
	for r in runes:
		canvas.draw_arc(r, 28.0, 0, TAU, 40, Color(accent, 0.07), 2.0)
		canvas.draw_arc(r, 18.0, phase * 0.2, phase * 0.2 + TAU * 0.6, 20, Color(accent, 0.06), 2.0)


static func _draw_route(canvas: CanvasItem, route: PackedVector2Array, col: Color, accent: Color, phase: float) -> void:
	if route.size() < 2:
		return
	# Soft footpath band with a lighter core.
	canvas.draw_polyline(route, Color(col, 0.10), 46.0, true)
	canvas.draw_polyline(route, Color(col, 0.10), 30.0, true)
	# Little dashes flow toward the beacon so the direction is obvious without any solid-looking markers.
	var total := 0.0
	for i in range(route.size() - 1):
		total += route[i].distance_to(route[i + 1])
	var spacing := 54.0
	var offset := fposmod(phase * 26.0, spacing)
	var walked := 0.0
	var next_mark := offset
	for i in range(route.size() - 1):
		var a := route[i]
		var b := route[i + 1]
		var seg := a.distance_to(b)
		while next_mark <= walked + seg:
			var f := (next_mark - walked) / maxf(seg, 0.01)
			var pt := a.lerp(b, f)
			var dir := (b - a).normalized()
			var fade := clampf(next_mark / 120.0, 0.0, 1.0) * clampf((total - next_mark) / 120.0, 0.0, 1.0)
			canvas.draw_line(pt - dir * 7.0, pt + dir * 7.0, Color(accent.lightened(0.25), 0.26 * fade), 3.0, true)
			next_mark += spacing
		walked += seg


static func wall_color(level_index: int) -> Color:
	var cols := [Color("#6f8a82"), Color("#7d96ab"), Color("#8f7266"), Color("#7b8c6c"), Color("#8c85a6")]
	return cols[clampi(level_index, 0, cols.size() - 1)]


static var _radial: GradientTexture2D = null
static var _radial_warm: GradientTexture2D = null

static func _make_radial(colors: PackedColorArray, offsets: PackedFloat32Array) -> GradientTexture2D:
	var gt := GradientTexture2D.new()
	gt.gradient = Gradient.new()
	gt.gradient.offsets = offsets
	gt.gradient.colors = colors
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 256
	gt.height = 256
	return gt

## Lantern lighting: darken the playfield except for a soft pool of warm light around the player, then add a gentle frame.
static func draw_lighting(canvas: CanvasItem, world: Rect2, center: Vector2, accent: Color, phase: float) -> void:
	if _radial == null:
		_radial = _make_radial(PackedColorArray([Color(0.02, 0.03, 0.09, 0.0), Color(0.02, 0.03, 0.09, 0.0), Color(0.02, 0.03, 0.09, 0.24), Color(0.02, 0.03, 0.09, 0.24)]), PackedFloat32Array([0.0, 0.18, 0.5, 1.0]))
		_radial_warm = _make_radial(PackedColorArray([Color(1.0, 0.82, 0.45, 0.20), Color(1.0, 0.75, 0.35, 0.07), Color(1.0, 0.7, 0.3, 0.0)]), PackedFloat32Array([0.0, 0.5, 1.0]))
	var flicker := 1.0 + sin(phase * 5.0) * 0.015 + sin(phase * 8.3) * 0.01
	# One large gradient: clear near the lantern, easing to a soft shade far away (no seams).
	var r := 1500.0 * flicker
	canvas.draw_texture_rect(_radial, Rect2(center - Vector2(r, r), Vector2(r, r) * 2.0), false)
	var wr := 190.0 * flicker
	canvas.draw_texture_rect(_radial_warm, Rect2(center - Vector2(wr, wr), Vector2(wr, wr) * 2.0), false)
	# Drifting fireflies tinted by the region accent.
	for i in range(6):
		var fx := world.position.x + fposmod(float(i) * 197.0 + sin(phase * 0.35 + float(i) * 1.7) * 60.0 + phase * 6.0, world.size.x)
		var fy := world.position.y + fposmod(float(i) * 83.0 + cos(phase * 0.28 + float(i) * 2.1) * 45.0, world.size.y)
		var fa := 0.25 + 0.35 * (0.5 + 0.5 * sin(phase * 1.8 + float(i) * 1.3))
		canvas.draw_circle(Vector2(fx, fy), 7.0, Color(accent.lightened(0.3), fa * 0.18))
		canvas.draw_circle(Vector2(fx, fy), 1.8, Color(accent.lightened(0.55), fa * 0.6))
	# Frame: soft inner shade along the edges and an accent hairline.
	for k in range(6):
		var a := 0.10 * (1.0 - float(k) / 6.0)
		canvas.draw_rect(world.grow(-float(k) * 3.0), Color(0, 0, 0, a), false, 3.0)
	canvas.draw_rect(world, Color(accent, 0.35), false, 2.0)
