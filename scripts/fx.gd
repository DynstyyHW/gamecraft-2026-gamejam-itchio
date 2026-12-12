extends Node2D
## Pixel particle bursts and expanding shock rings.

var _parts: Array = []
var _rings: Array = []


func burst(pos: Vector2, color: Color, n: int = 12, speed: float = 70.0, life: float = 0.6) -> void:
	for i in n:
		var a := randf() * TAU
		_parts.append({
			"p": pos,
			"v": Vector2.from_angle(a) * randf_range(0.25, 1.0) * speed,
			"life": randf_range(life * 0.5, life),
			"g": 0.0,
			"c": color,
		})
	_trim()


func debris(rect: Rect2, color: Color) -> void:
	var n := clampi(int(rect.get_area() / 8.0), 8, 60)
	for i in n:
		var p := rect.position + Vector2(randf() * rect.size.x, randf() * rect.size.y)
		_parts.append({
			"p": p,
			"v": Vector2(randf_range(-50.0, 50.0), randf_range(-60.0, 10.0)),
			"life": randf_range(0.4, 0.9),
			"g": 160.0,
			"c": color if randf() < 0.7 else Pal.DARK,
		})
	_trim()


func ring(pos: Vector2, color: Color, max_r: float = 18.0) -> void:
	_rings.append({"p": pos, "r": 2.0, "max": max_r, "c": color})


func _trim() -> void:
	if _parts.size() > 500:
		_parts = _parts.slice(_parts.size() - 500)


func _process(delta: float) -> void:
	var damp := pow(0.04, delta)
	for p in _parts:
		var v: Vector2 = p["v"] * damp
		v.y += float(p["g"]) * delta
		p["v"] = v
		p["p"] = p["p"] + v * delta
		p["life"] = float(p["life"]) - delta
	_parts = _parts.filter(func(p): return float(p["life"]) > 0.0)
	for r in _rings:
		r["r"] = float(r["r"]) + delta * 70.0
	_rings = _rings.filter(func(r): return float(r["r"]) < float(r["max"]))
	queue_redraw()


func _draw() -> void:
	for p in _parts:
		var s := 2.0 if float(p["life"]) > 0.35 else 1.0
		draw_rect(Rect2((p["p"] as Vector2).floor(), Vector2(s, s)), p["c"])
	for r in _rings:
		var every := 1 if float(r["r"]) < float(r["max"]) * 0.6 else 2
		Px.ring(self, (r["p"] as Vector2).round(), float(r["r"]), r["c"], every)
