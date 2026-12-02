extends RefCounted

# Reusable procedural environment renderer. All coordinates use the 1280x720 game canvas.
static func draw_environment(canvas: CanvasItem, level_index: int, world: Rect2, accent: Color, phase: float) -> void:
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
    var path_points := PackedVector2Array([Vector2(95, 600), Vector2(250, 545), Vector2(420, 575), Vector2(575, 430), Vector2(760, 420), Vector2(900, 290), Vector2(1090, 170)])
    if level_index == 1:
        path_points = PackedVector2Array([Vector2(110, 170), Vector2(280, 220), Vector2(430, 360), Vector2(590, 520), Vector2(780, 470), Vector2(950, 420), Vector2(1100, 570)])
    elif level_index == 2:
        path_points = PackedVector2Array([Vector2(100, 590), Vector2(250, 570), Vector2(420, 610), Vector2(600, 590), Vector2(760, 500), Vector2(900, 380), Vector2(1000, 330), Vector2(1110, 170)])
    elif level_index == 3:
        path_points = PackedVector2Array([Vector2(1130, 590), Vector2(980, 540), Vector2(860, 500), Vector2(700, 520), Vector2(600, 420), Vector2(560, 330), Vector2(420, 290), Vector2(300, 330), Vector2(140, 170)])
    elif level_index == 4:
        path_points = PackedVector2Array([Vector2(105, 570), Vector2(270, 520), Vector2(440, 370), Vector2(610, 410), Vector2(780, 300), Vector2(930, 240), Vector2(1110, 160)])
    for i in range(path_points.size() - 1):
        canvas.draw_line(path_points[i], path_points[i + 1], Color(p.path, 0.09), 34.0, true)
        canvas.draw_line(path_points[i], path_points[i + 1], Color(p.path, 0.05), 24.0, true)
    # Deterministic tree clusters at the edges and in safe clearings.
    var trees := [Vector2(105,150), Vector2(175,250), Vector2(120,440), Vector2(355,150), Vector2(430,640), Vector2(700,150), Vector2(790,630), Vector2(1010,130), Vector2(1170,300), Vector2(1160,625), Vector2(300,650), Vector2(900,650)]
    for i in range(trees.size()):
        # Each region scatters the same tree set differently so the levels do not look identical.
        var shift := Vector2.ZERO
        if level_index > 0:
            shift = Vector2(sin(float(level_index) * 2.3 + float(i)) * 70.0, cos(float(level_index) * 1.7 + float(i) * 1.3) * 45.0)
        var pos: Vector2 = trees[i] + shift + Vector2(sin(phase * 0.45 + i) * 2.0, 0)
        pos.x = clampf(pos.x, 75.0, 1205.0)
        pos.y = clampf(pos.y, 140.0, 645.0)
        # Trees are flat canopy shadows on the ground: faint, small and trunk-less so they never read as obstacles.
        var radius := 14.0 + float(i % 4) * 2.5
        canvas.draw_circle(pos, radius + 4.0, Color(p.tree, 0.38))
        canvas.draw_circle(pos + Vector2(-3, -3), radius * 0.7, Color(p.leaf, 0.22))
    # Rocks, grass tufts, and small flowers.
    for i in range(24):
        var pos := Vector2(75.0 + float((i * 181) % 1120), 125.0 + float((i * 113) % 530))
        if i % 3 == 0:
            canvas.draw_colored_polygon(PackedVector2Array([pos + Vector2(-12, 7), pos + Vector2(-5, -7), pos + Vector2(9, -10), pos + Vector2(15, 5), pos + Vector2(3, 11)]), p.stone.darkened(0.12))
            canvas.draw_line(pos + Vector2(-5, -4), pos + Vector2(7, -6), Color(1, 1, 1, 0.16), 2.0)
        else:
            canvas.draw_line(pos, pos + Vector2(-5, -10), Color("#8bb58b", 0.48), 2.0)
            canvas.draw_line(pos, pos + Vector2(4, -12), Color("#8bb58b", 0.24), 2.0)
            if i % 4 == 0:
                canvas.draw_circle(pos + Vector2(0, -12), 3.0, accent.lightened(0.15))
    # Broken ruin pillars and arch fragments, placed away from core navigation.
    var ruins := [Vector2(300, 245), Vector2(965, 520), Vector2(610, 145)]
    if level_index == 1:
        ruins = [Vector2(300, 520), Vector2(720, 220), Vector2(1000, 210)]
    elif level_index == 2:
        ruins = [Vector2(580, 200), Vector2(850, 600), Vector2(1180, 420)]
    elif level_index == 3:
        ruins = [Vector2(420, 500), Vector2(800, 250), Vector2(1100, 520)]
    elif level_index == 4:
        ruins = [Vector2(320, 190), Vector2(650, 610), Vector2(1000, 450)]
    for i in range(ruins.size()):
        var r: Vector2 = ruins[i]
        canvas.draw_rect(Rect2(r + Vector2(-18, -24), Vector2(36, 48)), p.stone.darkened(0.18))
        canvas.draw_rect(Rect2(r + Vector2(-23, -29), Vector2(46, 9)), p.stone.lightened(0.14))
        canvas.draw_rect(Rect2(r + Vector2(-13, -16), Vector2(5, 31)), Color(1, 1, 1, 0.12))
        if i == 0:
            canvas.draw_arc(r + Vector2(0, -28), 30, PI, TAU, 24, p.stone, 7.0)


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
    for i in range(10):
        var fx := world.position.x + fposmod(float(i) * 197.0 + sin(phase * 0.35 + float(i) * 1.7) * 60.0 + phase * 6.0, world.size.x)
        var fy := world.position.y + fposmod(float(i) * 83.0 + cos(phase * 0.28 + float(i) * 2.1) * 45.0, world.size.y)
        var fa := 0.25 + 0.35 * (0.5 + 0.5 * sin(phase * 1.8 + float(i) * 1.3))
        canvas.draw_circle(Vector2(fx, fy), 7.0, Color(accent.lightened(0.3), fa * 0.18))
        canvas.draw_circle(Vector2(fx, fy), 2.2, Color(accent.lightened(0.55), fa))
    # Frame: soft inner shade along the edges and an accent hairline.
    for k in range(6):
        var a := 0.10 * (1.0 - float(k) / 6.0)
        canvas.draw_rect(world.grow(-float(k) * 3.0), Color(0, 0, 0, a), false, 3.0)
    canvas.draw_rect(world, Color(accent, 0.35), false, 2.0)
