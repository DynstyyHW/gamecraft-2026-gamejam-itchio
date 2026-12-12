class_name Shot
extends CharacterBody2D
## The single projectile. Moves with move_and_collide and reflects with
## velocity.bounce(normal). Ends when it runs out of bounces.

signal ended
signal bounced(pos: Vector2, collider: Object)

const RADIUS := 2.0
const MAX_SPEED := 360.0
const MAX_LIFETIME := 20.0

var bounces_left := 5
var alive := true
var lifetime := 0.0
var portal_cooldown := 0.0
var _teleport_to: Variant = null
var _trail: Array[Vector2] = []


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	z_index = 5
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = RADIUS
	cs.shape = c
	add_child(cs)


func teleport(to: Vector2) -> void:
	_teleport_to = to


func stop() -> void:
	alive = false
	velocity = Vector2.ZERO
	collision_layer = 0
	hide()


func _end() -> void:
	if not alive:
		return
	stop()
	ended.emit()


func _physics_process(delta: float) -> void:
	if not alive:
		return
	lifetime += delta
	portal_cooldown -= delta
	if _teleport_to != null:
		global_position = _teleport_to
		_teleport_to = null
		_trail.clear()
	var motion := velocity * delta
	var guard := 0
	while guard < 4 and alive:
		guard += 1
		var col := move_and_collide(motion)
		if col == null:
			break
		var collider := col.get_collider()
		velocity = velocity.bounce(col.get_normal())
		var last := bounces_left <= 0
		if not last:
			bounces_left -= 1
		if collider != null and collider.has_method("on_shot_hit"):
			collider.on_shot_hit(self)
		bounced.emit(col.get_position(), collider)
		if last:
			_end()
			return
		motion = velocity.normalized() * col.get_remainder().length()
		if motion.length() < 0.01:
			break
	_trail.push_front(global_position)
	if _trail.size() > 16:
		_trail.pop_back()
	if lifetime > MAX_LIFETIME or position.x < -40 or position.x > 360 or position.y < -40 or position.y > 220:
		_end()
	queue_redraw()


func _draw() -> void:
	var gp := global_position
	for i in range(_trail.size() - 1, 0, -1):
		if i > 7 and i % 2 == 1:
			continue
		var c := Pal.AMBER if i < 7 else Pal.CORAL
		draw_rect(Rect2(_trail[i].floor() - gp, Vector2.ONE), c)
	var o := gp.floor() - gp
	Px.dither_disc(self, o, 4.0, Pal.AMBER, 1)
	draw_rect(Rect2(o + Vector2(-1, -1), Vector2(3, 3)), Pal.CREAM)
	draw_rect(Rect2(o + Vector2(-2, 0), Vector2.ONE), Pal.AMBER)
	draw_rect(Rect2(o + Vector2(2, 0), Vector2.ONE), Pal.AMBER)
	draw_rect(Rect2(o + Vector2(0, -2), Vector2.ONE), Pal.AMBER)
	draw_rect(Rect2(o + Vector2(0, 2), Vector2.ONE), Pal.AMBER)
