@tool
class_name Wall
extends StaticBody2D
## Plain wall. Position is the top-left corner; size is in pixels.

@export var size := Vector2(32, 8):
	set(v):
		size = v
		_refresh()

var _shape: CollisionShape2D


func _ready() -> void:
	_refresh()


func _refresh() -> void:
	if not is_inside_tree():
		return
	if _shape == null:
		_shape = CollisionShape2D.new()
		add_child(_shape)
	var r := RectangleShape2D.new()
	r.size = size
	_shape.shape = r
	_shape.position = size * 0.5
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Pal.EDGE)
	draw_rect(Rect2(Vector2.ONE, size - Vector2(2, 2)), Pal.DARK)
