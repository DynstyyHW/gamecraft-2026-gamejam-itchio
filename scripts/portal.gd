@tool
extends Area2D
## Portal: a shot entering this portal comes out of `pair`, keeping its
## direction and speed. A short cooldown stops instant re-triggering.

const COOLDOWN := 0.4

@export var pair: NodePath
@export var radius := 5.0:
	set(v):
		radius = v
		queue_redraw()
@export var tint := 0:
	set(v):
		tint = v
		queue_redraw()

var _t := 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = radius
	cs.shape = c
	add_child(cs)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if not (body is Shot):
		return
	var shot := body as Shot
	if not shot.alive or shot.portal_cooldown > 0.0:
		return
	var other := get_node_or_null(pair) as Node2D
	if other == null:
		return
	shot.portal_cooldown = COOLDOWN
	shot.teleport(other.global_position)
	var lvl := Game.level_of(self)
	if lvl != null and lvl.has_method("on_portal"):
		lvl.on_portal(self, other)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var col := Pal.MINT if tint == 0 else Pal.AMBER
	var r := radius + 2.0
	Px.dither_disc(self, Vector2.ZERO, r + 4.0, col, 1)
	Px.disc(self, Vector2.ZERO, r, Pal.DARK)
	Px.ring(self, Vector2.ZERO, r, col)
	for i in 6:
		var a := _t * 3.0 + i * TAU / 6.0
		draw_rect(Rect2((Vector2(cos(a), sin(a)) * (r - 2.5)).round(), Vector2.ONE), col)
	Px.dither_disc(self, Vector2.ZERO, 2.0, Pal.CREAM, 2)
