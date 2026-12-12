@tool
extends Wall
## Cracked wall: the shot bounces off it once, and it shatters.

var broken := false


func on_shot_hit(_shot: Node) -> void:
	if broken:
		return
	broken = true
	collision_layer = 0
	var lvl := Game.level_of(self)
	if lvl != null and lvl.has_method("on_breakable_broken"):
		lvl.on_breakable_broken(self)
	hide()
	queue_free()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Pal.DARK)
	draw_rect(Rect2(Vector2.ONE, size - Vector2(2, 2)), Pal.CORAL)
	# dithered shading
	for y in range(1, int(size.y) - 1):
		for x in range(1, int(size.x) - 1):
			if (x + y * 2) % 4 == 0 and (x * 7 + y * 3) % 5 < 2:
				draw_rect(Rect2(x, y, 1, 1), Pal.AMBER)
	# zig-zag crack along the long side
	if size.y >= size.x:
		var cx := int(size.x / 2)
		for y in range(1, int(size.y) - 1):
			var off := 1 if (y / 3) % 2 == 0 else -1
			draw_rect(Rect2(cx + (off if size.x > 4 else 0), y, 1, 1), Pal.DARK)
	else:
		var cy := int(size.y / 2)
		for x in range(1, int(size.x) - 1):
			var off2 := 1 if (x / 3) % 2 == 0 else -1
			draw_rect(Rect2(x, cy + (off2 if size.y > 4 else 0), 1, 1), Pal.DARK)
