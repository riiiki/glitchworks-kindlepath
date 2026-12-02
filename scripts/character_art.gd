extends RefCounted
## Layered vector art for the Keeper, the three lurker types and the Guardian.
## Every shape gets a dark outline, a base fill, a shade side and a highlight so the sprites read clearly on busy ground.

const OUTLINE := Color("#10182b")


static func _poly(c: CanvasItem, pts: PackedVector2Array, fill: Color, line: Color = OUTLINE, width: float = 2.0) -> void:
    c.draw_colored_polygon(pts, fill)
    if width > 0.0:
        var closed := pts.duplicate()
        closed.append(pts[0])
        c.draw_polyline(closed, line, width, true)


static func _ellipse(c: CanvasItem, center: Vector2, rx: float, ry: float, col: Color) -> void:
    var pts := PackedVector2Array()
    for i in range(20):
        var a := TAU * float(i) / 20.0
        pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
    c.draw_colored_polygon(pts, col)


static func _circle_o(c: CanvasItem, center: Vector2, r: float, fill: Color, line: Color = OUTLINE) -> void:
    c.draw_circle(center, r + 1.6, line)
    c.draw_circle(center, r, fill)


static func _eye(c: CanvasItem, center: Vector2, w: float, h: float, look: Vector2, white: Color, pupil: Color) -> void:
    _ellipse(c, center, w, h, white)
    c.draw_circle(center + look.limit_length(w * 0.4), minf(w, h) * 0.62, pupil)
    c.draw_circle(center + look.limit_length(w * 0.4) + Vector2(-0.8, -1.0), maxf(0.8, minf(w, h) * 0.2), Color(1, 1, 1, 0.9))


# ---------------------------------------------------------------- player
static func draw_player(canvas: CanvasItem, pos: Vector2, moving: bool, anim_time: float, damaged: bool, shielded: bool) -> void:
    var bob := sin(anim_time * (11.0 if moving else 2.2)) * (3.0 if moving else 1.4)
    var lean := 2.0 * sin(anim_time * 11.0) if moving else 0.0
    var b := pos + Vector2(0, bob)
    var flicker := int(anim_time * 12.0) % 2 == 0
    var hit := damaged and not flicker
    var cloak := Color("#f08b91") if hit else Color("#cfe3d0")
    var cloak_shade := Color("#d0626c") if hit else Color("#8fb3a6")
    var trim := Color("#f2c46d")
    if shielded:
        canvas.draw_circle(pos, 38, Color("#b99aff", 0.08))
        canvas.draw_arc(pos, 38, 0, TAU, 48, Color("#b99aff", 0.85), 3.0)
        canvas.draw_arc(pos, 33, anim_time * 2.0, anim_time * 2.0 + 2.0, 16, Color("#e6d8ff", 0.7), 2.0)
    _ellipse(canvas, pos + Vector2(0, 25), 19.0 - bob * 0.5, 6.0, Color(0.0, 0.01, 0.04, 0.40))

    # Boots with a walking cycle.
    var step := sin(anim_time * 11.0) * (6.0 if moving else 0.0)
    for side in [-1.0, 1.0]:
        var sd: float = side
        var foot := b + Vector2(sd * 8.0 + sd * step, 21.0 - maxf(0.0, sd * step) * 0.0)
        _poly(canvas, PackedVector2Array([foot + Vector2(-5, -6), foot + Vector2(4, -6), foot + Vector2(8, 2), foot + Vector2(-6, 2)]), Color("#6b4a36"), OUTLINE, 1.8)
        canvas.draw_line(foot + Vector2(-5, -1), foot + Vector2(7, -1), Color("#f2c46d", 0.7), 1.4)

    # Scarf tail streaming behind the keeper.
    var wave := sin(anim_time * (9.0 if moving else 3.0))
    var scarf := PackedVector2Array([b + Vector2(-8, -4), b + Vector2(-20, -2 + wave * 3.0), b + Vector2(-31, 3 + wave * 6.0), b + Vector2(-27, 8 + wave * 6.0), b + Vector2(-17, 4 + wave * 3.0), b + Vector2(-6, 3)])
    _poly(canvas, scarf, Color("#e0675f"), OUTLINE, 1.8)
    canvas.draw_line(b + Vector2(-20, -1 + wave * 3.0), b + Vector2(-26, 5 + wave * 5.0), Color("#f59a8b"), 1.6)

    # Cloak: bell silhouette, shaded right half, gold hem.
    var body := PackedVector2Array([b + Vector2(lean, -17), b + Vector2(13 + lean, -8), b + Vector2(18, 8), b + Vector2(17, 22), b + Vector2(0, 25), b + Vector2(-17, 22), b + Vector2(-18, 8), b + Vector2(-13 + lean, -8)])
    _poly(canvas, body, cloak)
    canvas.draw_colored_polygon(PackedVector2Array([b + Vector2(3 + lean, -15), b + Vector2(13 + lean, -8), b + Vector2(18, 8), b + Vector2(17, 22), b + Vector2(3, 24)]), cloak_shade)
    canvas.draw_line(b + Vector2(-17, 21), b + Vector2(17, 21), trim, 2.4)
    canvas.draw_line(b + Vector2(-1, -4), b + Vector2(-1, 20), Color(0.1, 0.2, 0.25, 0.25), 1.6)
    # Belt and satchel.
    canvas.draw_rect(Rect2(b + Vector2(-14, 5), Vector2(28, 4)), Color("#6b4a36"))
    canvas.draw_rect(Rect2(b + Vector2(-2, 4), Vector2(5, 6)), trim)
    _poly(canvas, PackedVector2Array([b + Vector2(-17, 8), b + Vector2(-9, 8), b + Vector2(-9, 17), b + Vector2(-17, 17)]), Color("#8a5f40"), OUTLINE, 1.5)

    # Hood, hair, face.
    var head := b + Vector2(lean * 0.6, -17)
    _circle_o(canvas, head, 13.0, Color("#2f5a63") if not hit else Color("#8a3c48"))
    canvas.draw_arc(head + Vector2(0, -2), 11.0, PI * 1.1, PI * 1.9, 14, Color("#4f8691", 0.9), 2.4)
    _poly(canvas, PackedVector2Array([head + Vector2(-6, -10), head + Vector2(1, -22), head + Vector2(8, -10)]), Color("#2f5a63") if not hit else Color("#8a3c48"), OUTLINE, 1.6)
    _ellipse(canvas, head + Vector2(1.5, 1.5), 8.2, 8.0, Color("#e3bf96"))
    canvas.draw_colored_polygon(PackedVector2Array([head + Vector2(-6, -5), head + Vector2(7, -7), head + Vector2(9, -3), head + Vector2(-5, -2)]), Color("#5a3d2e"))
    var blink := fmod(anim_time, 3.6) > 3.45
    if blink:
        canvas.draw_line(head + Vector2(3, 1), head + Vector2(8, 1), Color("#24182a"), 1.6)
    else:
        canvas.draw_circle(head + Vector2(5.5, 1.5), 2.3, Color("#24182a"))
        canvas.draw_circle(head + Vector2(6.2, 0.7), 0.8, Color.WHITE)
    canvas.draw_circle(head + Vector2(8, 5), 2.0, Color("#e89a86", 0.55))

    # Lantern arm, lantern body and animated flame.
    var shoulder := b + Vector2(13, -1)
    var lantern := b + Vector2(24, 5 + sin(anim_time * 3.0) * 1.2)
    canvas.draw_line(shoulder, lantern + Vector2(0, -9), cloak_shade, 5.0)
    canvas.draw_line(shoulder, lantern + Vector2(0, -9), OUTLINE, 1.0)
    canvas.draw_circle(lantern, 20.0 + sin(anim_time * 4.0) * 2.0, Color("#f5d47a", 0.14))
    canvas.draw_circle(lantern, 11.0, Color("#ffe49a", 0.22))
    canvas.draw_arc(lantern + Vector2(0, -9), 5.5, PI, TAU, 14, Color("#d8b46e"), 2.0)
    canvas.draw_rect(Rect2(lantern + Vector2(-6, -8), Vector2(12, 3)), Color("#8a6038"))
    canvas.draw_rect(Rect2(lantern + Vector2(-6, 5), Vector2(12, 3)), Color("#8a6038"))
    canvas.draw_rect(Rect2(lantern + Vector2(-5, -5), Vector2(10, 10)), Color("#ffe9a8"))
    var flame := 3.0 + sin(anim_time * 14.0) * 0.8
    _poly(canvas, PackedVector2Array([lantern + Vector2(0, 3), lantern + Vector2(-3, 0), lantern + Vector2(0, -flame - 1), lantern + Vector2(3, 0)]), Color("#ff9a3c"), Color("#ffd27a"), 0.0)
    canvas.draw_rect(Rect2(lantern + Vector2(-5, -5), Vector2(10, 10)), OUTLINE, false, 1.4)
    canvas.draw_line(lantern + Vector2(0, -5), lantern + Vector2(0, 5), OUTLINE, 1.0)


# ---------------------------------------------------------------- monsters
## kind 0 = Wisp, 1 = Stalker, 2 = Sentinel.  `pos` is the body centre (already bobbed); `look` is a small eye offset toward the player.
static func draw_enemy(canvas: CanvasItem, kind: int, pos: Vector2, t: float, look: Vector2, blink: bool, tint: Color) -> void:
    match kind:
        0: _wisp(canvas, pos, t, look, blink, tint)
        1: _stalker(canvas, pos, t, look, blink, tint)
        _: _sentinel(canvas, pos, t, look, blink, tint)


static func _wisp(c: CanvasItem, p: Vector2, t: float, look: Vector2, blink: bool, tint: Color) -> void:
    # Soft aura, wavy ghost tail, teardrop body, bright core.
    c.draw_circle(p, 30.0 + sin(t * 3.0) * 2.0, Color(tint, 0.10))
    # Right edge down, wavy hem from right to left, left edge back up (kept in order so the outline never self-intersects).
    var body := PackedVector2Array([p + Vector2(0, -26), p + Vector2(8, -14), p + Vector2(14, -2), p + Vector2(13, 6)])
    for i in range(5, -1, -1):
        var k := float(i) / 5.0
        body.append(p + Vector2(-13.0 + k * 26.0, 9.0 + sin(t * 5.0 + k * 6.0) * 4.0))
    body.append(p + Vector2(-14, -2)); body.append(p + Vector2(-8, -14))
    _poly(c, body, tint)
    c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -26), p + Vector2(8, -14), p + Vector2(14, -2), p + Vector2(4, 0), p + Vector2(0, -12)]), tint.lightened(0.25))
    c.draw_circle(p + Vector2(0, -2), 9.0, Color(1, 1, 1, 0.18))
    # Little drifting sparks.
    for i in range(3):
        var a := t * 1.6 + float(i) * 2.1
        c.draw_circle(p + Vector2(cos(a) * 20.0, -8.0 + sin(a * 1.3) * 14.0), 1.8, Color("#e8fbff", 0.85))
    var eh := 1.0 if blink else 4.4
    _eye(c, p + Vector2(-5.5, -4), 3.8, eh, look, Color("#fffbe8"), Color("#1d3550"))
    _eye(c, p + Vector2(5.5, -4), 3.8, eh, look, Color("#fffbe8"), Color("#1d3550"))
    c.draw_arc(p + Vector2(0, 3), 3.0, 0.2, PI - 0.2, 8, Color("#1d3550"), 1.5)


static func _stalker(c: CanvasItem, p: Vector2, t: float, look: Vector2, blink: bool, tint: Color) -> void:
    c.draw_circle(p, 28.0, Color(tint, 0.10))
    var lean := look * 1.4
    var step := sin(t * 8.0) * 3.0
    # Tail flicking behind.
    var tw := sin(t * 4.0) * 5.0
    c.draw_polyline(PackedVector2Array([p + Vector2(14, 10), p + Vector2(24, 6 + tw), p + Vector2(28, -6 + tw * 1.4), p + Vector2(22, -14 + tw)]), OUTLINE, 6.0, true)
    c.draw_polyline(PackedVector2Array([p + Vector2(14, 10), p + Vector2(24, 6 + tw), p + Vector2(28, -6 + tw * 1.4), p + Vector2(22, -14 + tw)]), tint.darkened(0.15), 3.5, true)
    # Paws.
    for s in [-1.0, 1.0]:
        var sd: float = s
        _ellipse(c, p + Vector2(sd * 9.0 + sd * step, 18), 5.5, 3.6, tint.darkened(0.35))
    # Body with back spikes and ears.
    var body := PackedVector2Array([p + Vector2(-6, -24) + lean, p + Vector2(-2, -17) + lean, p + Vector2(6, -24) + lean, p + Vector2(10, -14), p + Vector2(19, -2), p + Vector2(15, 14), p + Vector2(0, 19), p + Vector2(-15, 14), p + Vector2(-19, -2), p + Vector2(-10, -14)])
    _poly(c, body, tint)
    c.draw_colored_polygon(PackedVector2Array([p + Vector2(6, -24) + lean, p + Vector2(10, -14), p + Vector2(19, -2), p + Vector2(15, 14), p + Vector2(0, 19), p + Vector2(2, 0)]), tint.darkened(0.25))
    c.draw_colored_polygon(PackedVector2Array([p + Vector2(-5, -21) + lean, p + Vector2(-3, -18) + lean, p + Vector2(-8, -16) + lean]), Color("#f08aa8"))
    c.draw_colored_polygon(PackedVector2Array([p + Vector2(5, -21) + lean, p + Vector2(3, -18) + lean, p + Vector2(8, -16) + lean]), Color("#f08aa8"))
    # Chest fur marks.
    c.draw_line(p + Vector2(-7, 6), p + Vector2(-3, 12), Color(1, 1, 1, 0.16), 2.0)
    c.draw_line(p + Vector2(3, 6), p + Vector2(7, 12), Color(1, 1, 1, 0.16), 2.0)
    # Glowing slit eyes and fangs.
    var eh := 0.8 if blink else 3.6
    for s in [-1.0, 1.0]:
        var sd: float = s
        var ep := p + Vector2(sd * 7.0, -5) + look * 0.8
        _ellipse(c, ep, 4.2, eh, Color("#ffd78a"))
        c.draw_rect(Rect2(ep + Vector2(-0.9, -eh), Vector2(1.8, eh * 2.0)), Color("#2a0f1f"))
    c.draw_colored_polygon(PackedVector2Array([p + Vector2(-5, 4), p + Vector2(-2, 4), p + Vector2(-3.5, 9)]), Color("#fff2dc"))
    c.draw_colored_polygon(PackedVector2Array([p + Vector2(2, 4), p + Vector2(5, 4), p + Vector2(3.5, 9)]), Color("#fff2dc"))


static func _sentinel(c: CanvasItem, p: Vector2, t: float, look: Vector2, blink: bool, tint: Color) -> void:
    c.draw_circle(p, 32.0, Color(tint, 0.10))
    var pulse := 0.6 + 0.4 * sin(t * 2.5)
    # Stout legs.
    _poly(c, PackedVector2Array([p + Vector2(-13, 10), p + Vector2(-3, 10), p + Vector2(-3, 20), p + Vector2(-15, 20)]), tint.darkened(0.4), OUTLINE, 1.8)
    _poly(c, PackedVector2Array([p + Vector2(3, 10), p + Vector2(13, 10), p + Vector2(15, 20), p + Vector2(3, 20)]), tint.darkened(0.4), OUTLINE, 1.8)
    # Shoulder pads.
    for s in [-1.0, 1.0]:
        var sd: float = s
        _poly(c, PackedVector2Array([p + Vector2(sd * 14.0, -12), p + Vector2(sd * 24.0, -9), p + Vector2(sd * 22.0, 0), p + Vector2(sd * 13.0, -2)]), tint.lightened(0.05), OUTLINE, 1.8)
    # Torso plates.
    _poly(c, PackedVector2Array([p + Vector2(-15, -13), p + Vector2(15, -13), p + Vector2(17, 12), p + Vector2(-17, 12)]), tint)
    c.draw_colored_polygon(PackedVector2Array([p + Vector2(4, -13), p + Vector2(15, -13), p + Vector2(17, 12), p + Vector2(4, 12)]), tint.darkened(0.25))
    c.draw_line(p + Vector2(-16, 4), p + Vector2(16, 4), Color(0, 0, 0, 0.25), 2.0)
    # Chest rune.
    c.draw_circle(p + Vector2(0, 7), 3.6, Color("#ffd78a", 0.35 + 0.5 * pulse))
    c.draw_arc(p + Vector2(0, 7), 5.6, 0, TAU, 14, Color("#ffd78a", 0.5 * pulse + 0.2), 1.4)
    # Helm with crown spikes and a glowing visor.
    var head := p + Vector2(0, -19)
    _poly(c, PackedVector2Array([head + Vector2(-12, 5), head + Vector2(-13, -6), head + Vector2(-8, -17), head + Vector2(-3, -8), head + Vector2(0, -20), head + Vector2(3, -8), head + Vector2(8, -17), head + Vector2(13, -6), head + Vector2(12, 5)]), tint.lightened(0.12))
    c.draw_colored_polygon(PackedVector2Array([head + Vector2(3, -8), head + Vector2(8, -17), head + Vector2(13, -6), head + Vector2(12, 5), head + Vector2(3, 5)]), tint.darkened(0.12))
    c.draw_rect(Rect2(head + Vector2(-10, -4), Vector2(20, 7)), Color("#1a1024"))
    var eh := 0.8 if blink else 2.4
    for s in [-1.0, 1.0]:
        var sd: float = s
        _ellipse(c, head + Vector2(sd * 4.8, -0.5) + look * 0.8, 2.8, eh, Color("#ffe3a0"))


## The boss. `ang_t` drives orbiting shards; `charged` brightens the core while it is vulnerable.
static func draw_guardian(c: CanvasItem, p: Vector2, t: float, charged: bool) -> void:
    var pulse := 1.0 + sin(t * 3.0) * 0.06
    for k in range(4):
        c.draw_circle(p, (66.0 - float(k) * 12.0) * pulse, Color("#b06bce", 0.04 + 0.03 * float(k)))
    # Orbiting shards.
    for i in range(5):
        var a := t * 1.2 + TAU * float(i) / 5.0
        var sp := p + Vector2(cos(a) * 54.0, sin(a) * 18.0 - 6.0)
        _poly(c, PackedVector2Array([sp + Vector2(0, -8), sp + Vector2(4, 0), sp + Vector2(0, 8), sp + Vector2(-4, 0)]), Color("#cba0ee"), OUTLINE, 1.4)
    # Robe.
    var robe := PackedVector2Array([p + Vector2(0, -34), p + Vector2(22, -22), p + Vector2(32, 8), p + Vector2(36, 34), p + Vector2(16, 28), p + Vector2(0, 38), p + Vector2(-16, 28), p + Vector2(-36, 34), p + Vector2(-32, 8), p + Vector2(-22, -22)])
    _poly(c, robe, Color("#4a3568"), OUTLINE, 2.4)
    c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -34), p + Vector2(22, -22), p + Vector2(32, 8), p + Vector2(36, 34), p + Vector2(16, 28), p + Vector2(0, 38)]), Color("#37264f"))
    c.draw_line(p + Vector2(-22, 20), p + Vector2(22, 20), Color("#c8a0ee", 0.6), 2.0)
    # Core crystal in the chest.
    var core_col := Color("#ffe9a0") if charged else Color("#c78be8")
    c.draw_circle(p + Vector2(0, 6), 11.0 * pulse, Color(core_col, 0.25))
    _poly(c, PackedVector2Array([p + Vector2(0, -4), p + Vector2(7, 6), p + Vector2(0, 17), p + Vector2(-7, 6)]), core_col, OUTLINE, 1.6)
    # Horned mask.
    var head := p + Vector2(0, -28)
    _poly(c, PackedVector2Array([head + Vector2(-20, -4), head + Vector2(-26, -26), head + Vector2(-12, -14), head + Vector2(-6, -30), head + Vector2(0, -16), head + Vector2(6, -30), head + Vector2(12, -14), head + Vector2(26, -26), head + Vector2(20, -4), head + Vector2(12, 14), head + Vector2(-12, 14)]), Color("#e4d6f0"), OUTLINE, 2.2)
    c.draw_colored_polygon(PackedVector2Array([head + Vector2(4, -16), head + Vector2(12, -14), head + Vector2(20, -4), head + Vector2(12, 14), head + Vector2(3, 14)]), Color("#b9a6cf"))
    for s in [-1.0, 1.0]:
        var sd: float = s
        var ep := head + Vector2(sd * 8.0, -1)
        c.draw_colored_polygon(PackedVector2Array([ep + Vector2(-5 * sd, -4), ep + Vector2(5 * sd, -1), ep + Vector2(-3 * sd, 5)]), Color("#fff0b0") if charged else Color("#8d4fc0"))
    c.draw_line(head + Vector2(-6, 9), head + Vector2(6, 9), Color("#6b4c8f"), 2.0)
