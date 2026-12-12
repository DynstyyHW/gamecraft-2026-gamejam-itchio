@tool
class_name Target
extends Area2D
## A target the shot must touch. Set move_offset to make it slide back and
## forth between its start position and start + move_offset.

signal hit(target: Target)

const RADIUS := 6.0

@export var move_offset := Vector2.ZERO:
	set(v):
		move_offset = v
		queue_redraw()
@export var move_time := 2.0

var is_hit := false
var _origin := Vector2.ZERO
var _t := 0.0


func _ready() -> void:
	_origin = position
	if Engine.is_editor_hint():
		return
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = RADIUS
	cs.shape = c
	add_child(cs)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_t += delta
	if move_offset != Vector2.ZERO and not is_hit:
		var f := pingpong(_t / move_time, 1.0)
		f = 0.5 - 0.5 * cos(f * PI)
		position = _origin + move_offset * f
	queue_redraw()


func _on_body_entered(body: Node) -> void:
	if is_hit or not (body is Shot):
		return
	is_hit = true
	hide()
	set_deferred("monitoring", false)
	hit.emit(self)


func _draw() -> void:
	var o := Vector2.ZERO
	var rail_a := Vector2.ZERO
	var rail_b := move_offset
	if not Engine.is_editor_hint():
		o = global_position.floor() - global_position
		rail_a = _origin - position
		rail_b = _origin + move_offset - position
	var moving := move_offset != Vector2.ZERO
	if moving:
		var L := rail_a.distance_to(rail_b)
		var steps := maxi(1, int(L / 3.0))
		for i in steps + 1:
			draw_rect(Rect2((rail_a.lerp(rail_b, float(i) / steps) + o).floor(), Vector2.ONE), Pal.EDGE)
	var pulse := 1 if fmod(_t, 1.2) < 0.6 else 0
	Px.dither_disc(self, o, 9.0 + pulse, Pal.AMBER, 1)
	Px.disc(self, o, 5.0, Pal.AMBER)
	Px.disc(self, o, 3.0, Pal.DARK)
	Px.disc(self, o, 1.0, Pal.CORAL if moving else Pal.CREAM)
