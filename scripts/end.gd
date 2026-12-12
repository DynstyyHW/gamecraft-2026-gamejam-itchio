extends Node2D
## End screen shown after level 10, with fireworks.

const BackgroundScript := preload("res://scripts/background.gd")
const SparklesScript := preload("res://scripts/sparkles.gd")
const FxScript := preload("res://scripts/fx.gd")

var _t := 0.0
var _next_burst := 0.2
var _fx: Node2D


func _ready() -> void:
	add_child(BackgroundScript.new())
	add_child(SparklesScript.new())
	_fx = FxScript.new()
	add_child(_fx)
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	Game.play("win")


func _process(delta: float) -> void:
	_t += delta
	_next_burst -= delta
	if _next_burst <= 0.0:
		_next_burst = randf_range(0.3, 0.7)
		var p := Vector2(randf_range(40, 280), randf_range(30, 110))
		var c: Color = [Pal.AMBER, Pal.CORAL, Pal.CREAM, Pal.MINT][randi() % 4]
		_fx.burst(p, c, 26, 110.0, 1.0)
		_fx.ring(p, c, 18.0)
		Game.play("bang", randf_range(1.2, 1.6))
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if _t < 1.0:
		return
	if (event is InputEventMouseButton and event.pressed) or (event is InputEventKey and event.pressed and not event.echo):
		Game.goto_title()


func _draw() -> void:
	var bob := 1.0 if fmod(_t, 1.0) < 0.5 else 0.0
	draw_rect(Rect2(0, 60, 320, 56), Color(Pal.DARK, 0.9))
	draw_rect(Rect2(0, 60, 320, 1), Pal.AMBER)
	draw_rect(Rect2(0, 115, 320, 1), Pal.AMBER)
	PixelFont.draw_centered(self, "YOU BEAT", 160, 66 + bob, Pal.CREAM, 3, Pal.CORAL)
	PixelFont.draw_centered(self, "RICOCHET!", 160, 86 + bob, Pal.AMBER, 4, Pal.CORAL)
	PixelFont.draw_centered(self, "THANKS FOR PLAYING", 160, 128, Pal.MINT)
	if _t > 1.0 and fmod(_t, 1.0) < 0.7:
		PixelFont.draw_centered(self, "CLICK TO PLAY AGAIN", 160, 150, Pal.CREAM)
	Px.crosshair(self, get_local_mouse_position(), Pal.CREAM)
