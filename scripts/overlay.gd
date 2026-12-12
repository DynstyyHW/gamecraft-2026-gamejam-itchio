extends Node2D
## Draws the aim line, launcher and cursor above the level geometry.

var level: Node2D


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if level != null:
		level.draw_overlay(self)
