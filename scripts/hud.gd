extends Node2D
## Top bar (level, bounces, targets, retry), bottom tip bar and big messages.

var level: Node2D


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if level == null:
		return
	draw_rect(Rect2(0, 0, 320, 12), Pal.DARK)
	draw_rect(Rect2(0, 172, 320, 8), Pal.DARK)
	var num := "%02d" % (Game.current + 1)
	PixelFont.draw(self, num, Vector2(4, 4), Pal.AMBER)
	PixelFont.draw(self, level.level_name, Vector2(16, 4), Pal.CREAM)
	# bounces as text + pips
	var b: int = level.max_bounces
	if level.shot != null:
		b = level.shot.bounces_left
	var bx := 150.0
	PixelFont.draw(self, "BOUNCE", Vector2(bx, 4), Pal.MINT)
	PixelFont.draw(self, str(b), Vector2(bx + 26, 4), Pal.CREAM)
	PixelFont.draw(self, "TARGET", Vector2(bx + 40, 4), Pal.MINT)
	PixelFont.draw(self, str(level.targets_left), Vector2(bx + 66, 4), Pal.CREAM)
	var rt := "R RETRY"
	PixelFont.draw(self, rt, Vector2(316 - PixelFont.width(rt), 4), Pal.EDGE)
	# tip line
	if level.tip != "" and level.state == "aim":
		PixelFont.draw_centered(self, level.tip, 160, 174, Pal.MINT)
	elif level.state == "flying":
		PixelFont.draw_centered(self, "BANG!", 160, 174, Pal.AMBER)
	# intro banner
	if level.intro_t > 0.0 and (level.intro_t > 0.5 or fmod(level.intro_t, 0.2) < 0.1):
		draw_rect(Rect2(0, 64, 320, 34), Color(Pal.DARK, 0.92))
		draw_rect(Rect2(0, 64, 320, 1), Pal.EDGE)
		draw_rect(Rect2(0, 97, 320, 1), Pal.EDGE)
		PixelFont.draw_centered(self, "LEVEL " + str(Game.current + 1), 160, 69, Pal.MINT)
		if PixelFont.width(level.level_name, 3) < 310:
			PixelFont.draw_centered(self, level.level_name, 160, 79, Pal.CREAM, 3, Pal.CORAL)
		else:
			PixelFont.draw_centered(self, level.level_name, 160, 81, Pal.CREAM, 2, Pal.CORAL)
	# win / miss message
	if level.message != "":
		var t: float = level.message_t
		var scale := 5 if level.message == "BANG!" else 3
		if t < 0.08:
			scale += 1
		var w := PixelFont.width(level.message, scale)
		var h := 5 * scale
		var y := 90.0 - h / 2.0
		draw_rect(Rect2(160 - w / 2.0 - 6, y - 5, w + 12, h + 10), Pal.DARK)
		draw_rect(Rect2(160 - w / 2.0 - 6, y - 5, w + 12, 1), level.message_color)
		draw_rect(Rect2(160 - w / 2.0 - 6, y + h + 4, w + 12, 1), level.message_color)
		PixelFont.draw_centered(self, level.message, 160, y, level.message_color, scale, Pal.CORAL if level.message == "BANG!" else Pal.EDGE)
