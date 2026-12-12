@tool
extends StaticBody2D
## Round bumper: bounces the shot and speeds it up (x1.5, capped).

const BOOST := 1.5

@export var radius := 8.0:
	set(v):
		radius = v
		_refresh()

var _shape: CollisionShape2D
var _flash := 0.0


func _ready() -> void:
	_refresh()


func _refresh() -> void:
	if not is_inside_tree():
		return
	if _shape == null:
		_shape = CollisionShape2D.new()
		add_child(_shape)
	var c := CircleShape2D.new()
	c.radius = radius
	_shape.shape = c
	queue_redraw()


func on_shot_hit(shot: Node) -> void:
	var v: Vector2 = shot.velocity * BOOST
	if v.length() > Shot.MAX_SPEED:
		v = v.normalized() * Shot.MAX_SPEED
	shot.velocity = v
	_flash = 0.22
	var lvl := Game.level_of(self)
	if lvl != null and lvl.has_method("on_bumper_hit"):
		lvl.on_bumper_hit(self)


func _process(delta: float) -> void:
	if _flash > 0.0:
		_flash -= delta
		queue_redraw()


func _draw() -> void:
	var lit := _flash > 0.0
	var r := radius + (2.0 if lit else 0.0)
	Px.dither_disc(self, Vector2.ZERO, r + 4.0, Pal.CORAL, 2 if lit else 1)
	Px.disc(self, Vector2.ZERO, r, Pal.CREAM if lit else Pal.CORAL)
	Px.disc(self, Vector2.ZERO, r - 2.0, Pal.DARK)
	if r > 6.0:
		Px.disc(self, Vector2.ZERO, r - 4.0, Pal.AMBER if lit else Pal.CORAL)
	Px.disc(self, Vector2.ZERO, 1.0, Pal.CREAM)
