extends Node2D
## Title screen with a glowing emblem and a PLAY button.

const BackgroundScript := preload("res://scripts/background.gd")
const SparklesScript := preload("res://scripts/sparkles.gd")

const BUTTON := Rect2(130, 140, 60, 15)

var _t := 0.0
var _hover := false
var _orbit: Array[Vector2] = []


func _ready() -> void:
	add_child(BackgroundScript.new())
	add_child(SparklesScript.new())
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


func _process(delta: float) -> void:
	_t += delta
	_hover = BUTTON.has_point(get_local_mouse_position())
	var p := Vector2(160, 98) + Vector2(cos(_t * 1.6) * 52.0, sin(_t * 1.6) * 30.0)
	_orbit.push_front(p)
	if _orbit.size() > 14:
		_orbit.pop_back()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if BUTTON.has_point(get_local_mouse_position()):
			_start()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			_start()


func _start() -> void:
	Game.play("bang")
	Game.start_game()


func _draw() -> void:
	var c := Vector2(160, 98)
	# halo
	Px.dither_disc(self, c, 40.0, Pal.MINT, 1)
	Px.dither_disc(self, c, 32.0, Pal.MINT, 2)
	Px.dither_disc(self, c, 25.0, Pal.MINT, 3)
	# emblem: a dark diamond with a target inside
	for y in range(-20, 21):
		var w := 20 - absi(y)
		draw_rect(Rect2(c.x - w, c.y + y, w * 2 + 1, 1), Pal.EDGE)
		if w > 1:
			draw_rect(Rect2(c.x - w + 1, c.y + y, w * 2 - 1, 1), Pal.DARK)
	var pulse := 1.0 if fmod(_t, 1.0) < 0.5 else 0.0
	Px.dither_disc(self, c, 9.0 + pulse, Pal.AMBER, 1)
	Px.disc(self, c, 5.0, Pal.AMBER)
	Px.disc(self, c, 3.0, Pal.DARK)
	Px.disc(self, c, 1.0, Pal.CREAM)
	# orbiting shot
	for i in range(_orbit.size() - 1, 0, -1):
		if i > 6 and i % 2 == 1:
			continue
		draw_rect(Rect2(_orbit[i].floor(), Vector2.ONE), Pal.AMBER if i < 7 else Pal.CORAL)
	if _orbit.size() > 0:
		var h := _orbit[0].floor()
		draw_rect(Rect2(h - Vector2(1, 1), Vector2(3, 3)), Pal.CREAM)
	# title
	var bob := 1.0 if fmod(_t, 1.6) < 0.8 else 0.0
	PixelFont.draw_centered(self, "RICOCHET", 160, 16 + bob, Pal.CREAM, 5, Pal.CORAL)
	PixelFont.draw_centered(self, "ONE SHOT. EVERY TARGET.", 160, 46, Pal.AMBER)
	# button
	var bc := Pal.AMBER if _hover else Pal.CREAM
	draw_rect(BUTTON, Pal.DARK)
	draw_rect(Rect2(BUTTON.position, Vector2(BUTTON.size.x, 1)), bc)
	draw_rect(Rect2(BUTTON.position + Vector2(0, BUTTON.size.y - 1), Vector2(BUTTON.size.x, 1)), bc)
	draw_rect(Rect2(BUTTON.position, Vector2(1, BUTTON.size.y)), bc)
	draw_rect(Rect2(BUTTON.position + Vector2(BUTTON.size.x - 1, 0), Vector2(1, BUTTON.size.y)), bc)
	PixelFont.draw_centered(self, "> PLAY <" if _hover else "PLAY", 160, BUTTON.position.y + 5, bc)
	PixelFont.draw_centered(self, "AIM WITH MOUSE - CLICK TO FIRE - R TO RETRY", 160, 162, Pal.MINT)
	PixelFont.draw_centered(self, "GAMECRAFT! 2026 - THEME: BANG!", 160, 171, Pal.EDGE)
	Px.crosshair(self, get_local_mouse_position(), Pal.CREAM)
