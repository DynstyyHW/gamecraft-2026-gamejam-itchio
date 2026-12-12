@tool
class_name Px
extends RefCounted
## Pixel drawing helpers. Everything is drawn as whole 1x1 "pixels" in the
## 320x180 base resolution, so the game keeps a crisp, chunky look.

## 2x2 ordered-dither thresholds. A pixel is drawn when its value < level (1..4).
const BAYER := [0, 2, 3, 1]


static func dot(ci: CanvasItem, p: Vector2, c: Color, s: float = 1.0) -> void:
	ci.draw_rect(Rect2(p.floor(), Vector2(s, s)), c)


## Solid pixel disc centred on an integer position.
static func disc(ci: CanvasItem, center: Vector2, r: float, c: Color) -> void:
	var cx := roundi(center.x)
	var cy := roundi(center.y)
	var ri := ceili(r)
	for y in range(-ri, ri + 1):
		var h := r * r - float(y * y)
		if h < 0.0:
			continue
		var w := floori(sqrt(h))
		ci.draw_rect(Rect2(cx - w, cy + y, w * 2 + 1, 1), c)


## Dithered disc (or annulus when inner >= 0). level: 1 = 25%, 2 = 50%, 3 = 75%.
static func dither_disc(ci: CanvasItem, center: Vector2, r: float, c: Color, level: int, inner: float = -1.0) -> void:
	var cx := roundi(center.x)
	var cy := roundi(center.y)
	var ri := ceili(r)
	var r2 := r * r
	var in2 := inner * inner
	for y in range(-ri, ri + 1):
		for x in range(-ri, ri + 1):
			var d2 := float(x * x + y * y)
			if d2 > r2:
				continue
			if inner >= 0.0 and d2 < in2:
				continue
			var b: int = BAYER[((cx + x) & 1) + 2 * ((cy + y) & 1)]
			if b < level:
				ci.draw_rect(Rect2(cx + x, cy + y, 1, 1), c)


## One-pixel ring outline.
static func ring(ci: CanvasItem, center: Vector2, r: float, c: Color, every: int = 1) -> void:
	var n := maxi(8, int(r * 6.5))
	for i in n:
		if i % every != 0:
			continue
		var a := TAU * float(i) / float(n)
		ci.draw_rect(Rect2((center + Vector2(cos(a), sin(a)) * r).round(), Vector2.ONE), c)


## Pixel line between two points.
static func line(ci: CanvasItem, a: Vector2, b: Vector2, c: Color, spacing: float = 1.0) -> void:
	var L := a.distance_to(b)
	var steps := maxi(1, int(L / spacing))
	for i in steps + 1:
		ci.draw_rect(Rect2(a.lerp(b, float(i) / float(steps)).round(), Vector2.ONE), c)


## The aiming crosshair used instead of the system cursor.
static func crosshair(ci: CanvasItem, p: Vector2, c: Color) -> void:
	var q := p.floor()
	for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		ci.draw_rect(Rect2(q + d * 2, Vector2.ONE), c)
		ci.draw_rect(Rect2(q + d * 3, Vector2.ONE), c)
	ci.draw_rect(Rect2(q, Vector2.ONE), c)
