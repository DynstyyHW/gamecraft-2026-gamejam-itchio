extends Node2D
## Slowly drifting, twinkling pixel motes floating over the background.

var _motes: Array = []
var _t := 0.0


func _ready() -> void:
	z_index = -90
	for i in 34:
		_motes.append({
			"p": Vector2(randf() * 320.0, randf() * 180.0),
			"v": Vector2(randf_range(-2.0, 2.0), randf_range(-5.0, -1.5)),
			"ph": randf() * TAU,
			"sp": randf_range(1.0, 2.6),
			"c": Pal.MINT if randf() < 0.55 else Pal.CREAM,
		})


func _process(delta: float) -> void:
	_t += delta
	for m in _motes:
		var p: Vector2 = m["p"] + m["v"] * delta
		if p.y < -3.0:
			p.y = 183.0
			p.x = randf() * 320.0
		p.x = fposmod(p.x, 320.0)
		m["p"] = p
	queue_redraw()


func _draw() -> void:
	for m in _motes:
		var b := sin(_t * float(m["sp"]) + float(m["ph"]))
		var p: Vector2 = (m["p"] as Vector2).floor()
		var c: Color = m["c"]
		if b > 0.75:
			draw_rect(Rect2(p, Vector2.ONE), c)
			draw_rect(Rect2(p + Vector2(1, 0), Vector2.ONE), c)
			draw_rect(Rect2(p + Vector2(-1, 0), Vector2.ONE), c)
			draw_rect(Rect2(p + Vector2(0, 1), Vector2.ONE), c)
			draw_rect(Rect2(p + Vector2(0, -1), Vector2.ONE), c)
		elif b > -0.2:
			draw_rect(Rect2(p, Vector2.ONE), Color(c, 0.85))
