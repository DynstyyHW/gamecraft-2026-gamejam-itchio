extends Node2D
## Base script for every level scene. Needs a child Marker2D named "Spawn".
## Finds all Target nodes below it, handles aiming, firing, win and retry.

signal finished(success: bool)

const ShotScript := preload("res://scripts/shot.gd")
const BackgroundScript := preload("res://scripts/background.gd")
const SparklesScript := preload("res://scripts/sparkles.gd")
const FxScript := preload("res://scripts/fx.gd")
const HudScript := preload("res://scripts/hud.gd")
const OverlayScript := preload("res://scripts/overlay.gd")

@export var level_name := "LEVEL"
@export var tip := ""
@export var max_bounces := 5
@export var shot_speed := 150.0

var is_level := true
var sim_mode := false
var sim_angle := 0.0
var sim_delay := -1.0

var state := "aim"  # aim, flying, won, lost
var targets: Array[Target] = []
var targets_left := 0
var shot: Shot = null
var time := 0.0
var aim_dir := Vector2.RIGHT
var aim_path := PackedVector2Array()
var message := ""
var message_color := Pal.AMBER
var message_t := 0.0
var intro_t := 0.0
var recoil := 0.0

var fx: Node2D
var camera: Camera2D
var _shake := 0.0
var _pending := ""
var _pending_t := 0.0
var _query: PhysicsShapeQueryParameters2D

@onready var spawn: Marker2D = $Spawn


func _ready() -> void:
	_collect_targets(self)
	targets_left = targets.size()
	for t in targets:
		t.hit.connect(_on_target_hit)
	if sim_mode:
		return
	var idx := Game.LEVELS.find(scene_file_path)
	if idx >= 0:
		Game.current = idx
	var bg := BackgroundScript.new()
	add_child(bg)
	move_child(bg, 0)
	var sp := SparklesScript.new()
	add_child(sp)
	move_child(sp, 1)
	fx = FxScript.new()
	fx.z_index = 10
	add_child(fx)
	var overlay := OverlayScript.new()
	overlay.level = self
	overlay.z_index = 20
	add_child(overlay)
	camera = Camera2D.new()
	camera.position = Vector2(160, 90)
	add_child(camera)
	camera.make_current()
	var layer := CanvasLayer.new()
	add_child(layer)
	var hud := HudScript.new()
	hud.level = self
	layer.add_child(hud)
	_query = PhysicsShapeQueryParameters2D.new()
	var cs := CircleShape2D.new()
	cs.radius = Shot.RADIUS
	_query.shape = cs
	_query.collision_mask = 1
	_query.collide_with_areas = false
	_query.collide_with_bodies = true
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	if Game.show_intro:
		intro_t = 2.2
		Game.show_intro = false


func _collect_targets(n: Node) -> void:
	for c in n.get_children():
		if c is Target:
			targets.append(c)
		_collect_targets(c)


# --- Loop -------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	time += delta
	if sim_mode:
		if state == "aim" and sim_delay >= 0.0 and time >= sim_delay:
			_fire(Vector2.from_angle(sim_angle))
		return
	if state == "aim":
		_update_aim()


func _process(delta: float) -> void:
	if sim_mode:
		return
	intro_t = maxf(0.0, intro_t - delta)
	message_t += delta
	recoil = maxf(0.0, recoil - delta * 12.0)
	if _shake > 0.0:
		var a := ceili(_shake)
		camera.offset = Vector2(randi_range(-a, a), randi_range(-a, a))
		_shake = maxf(0.0, _shake - delta * 14.0)
	else:
		camera.offset = Vector2.ZERO
	if _pending != "":
		_pending_t -= delta
		if _pending_t <= 0.0:
			var what := _pending
			_pending = ""
			if what == "next":
				Game.next_level()
			elif what == "reset":
				Game.reset_level()


func _unhandled_input(event: InputEvent) -> void:
	if sim_mode:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			Game.reset_level()
		elif event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			Game.goto_title()
		elif event.keycode == KEY_N and event.shift_pressed and OS.is_debug_build():
			Game.next_level()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if state == "aim":
			_update_aim()
			_fire(aim_dir)


# --- Aiming -----------------------------------------------------------------

func _update_aim() -> void:
	var d := get_global_mouse_position() - spawn.global_position
	if d.length() < 1.0:
		return
	aim_dir = d.normalized()
	aim_path = predict(spawn.global_position, aim_dir, 2)


## Casts the shot's circle shape along `dir`, reflecting off bodies, and
## returns the path points (start, bounce 1, bounce 2, short stub).
func predict(from: Vector2, dir: Vector2, bounces: int) -> PackedVector2Array:
	var pts := PackedVector2Array([from])
	var space := get_world_2d().direct_space_state
	var pos := from
	var d := dir
	for i in bounces + 1:
		var motion := d * 700.0
		_query.transform = Transform2D(0.0, pos)
		_query.motion = motion
		var res := space.cast_motion(_query)
		if res.is_empty():
			break
		var safe: float = res[0]
		var unsafe: float = res[1]
		var hit_pos := pos + motion * safe
		if i == bounces:
			# last segment: only a short stub after the final shown bounce
			pts.append(pos + d * minf(22.0, motion.length() * safe))
			break
		pts.append(hit_pos)
		if safe >= 1.0:
			break
		_query.transform = Transform2D(0.0, pos + motion * unsafe)
		_query.motion = Vector2.ZERO
		var info := space.get_rest_info(_query)
		if info.is_empty():
			break
		var n: Vector2 = info["normal"]
		d = d.bounce(n)
		pos = hit_pos
	return pts


# --- Shot -------------------------------------------------------------------

func _fire(dir: Vector2) -> void:
	state = "flying"
	aim_dir = dir
	shot = ShotScript.new()
	shot.bounces_left = max_bounces
	shot.velocity = dir * shot_speed
	shot.position = spawn.position + dir * 3.0
	add_child(shot)
	shot.ended.connect(_on_shot_ended)
	shot.bounced.connect(_on_shot_bounced)
	if sim_mode:
		return
	Game.play("bang")
	shake(3.0)
	recoil = 1.0
	fx.burst(spawn.position + dir * 9.0, Pal.CREAM, 10, 60.0, 0.35)
	fx.ring(spawn.position, Pal.AMBER, 14.0)


func _on_shot_bounced(pos: Vector2, _collider: Object) -> void:
	if sim_mode:
		return
	var used := max_bounces - shot.bounces_left
	Game.play("ping", 1.0 + used * 0.07)
	fx.burst(to_local(pos), Pal.AMBER, 5, 40.0, 0.3)


func _on_shot_ended() -> void:
	if state != "flying":
		return
	_lose()


func _on_target_hit(t: Target) -> void:
	targets_left -= 1
	if not sim_mode:
		Game.play("hit", 1.0 + (targets.size() - targets_left - 1) * 0.12)
		var p := to_local(t.global_position)
		fx.burst(p, Pal.AMBER, 22, 90.0)
		fx.burst(p, Pal.CREAM, 8, 50.0)
		fx.ring(p, Pal.CREAM, 20.0)
		shake(3.0)
	if targets_left <= 0 and state == "flying":
		_win()


func _win() -> void:
	state = "won"
	if shot != null:
		shot.stop()
	if sim_mode:
		finished.emit(true)
		return
	Game.play("win")
	shake(6.0)
	message = "BANG!"
	message_color = Pal.AMBER
	message_t = 0.0
	for i in 5:
		fx.burst(Vector2(randf_range(60, 260), randf_range(40, 140)), [Pal.AMBER, Pal.CORAL, Pal.CREAM, Pal.MINT][i % 4], 18, 100.0, 0.9)
	_pending = "next"
	_pending_t = 1.8


func _lose() -> void:
	state = "lost"
	if sim_mode:
		finished.emit(false)
		return
	Game.play("miss")
	message = "MISSED!"
	message_color = Pal.CORAL
	message_t = 0.0
	_pending = "reset"
	_pending_t = 1.3


# --- Effects called by mechanics ----------------------------------------------

func shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


func on_breakable_broken(w: Node2D) -> void:
	if sim_mode:
		return
	Game.play("break")
	shake(4.0)
	var s: Vector2 = w.size
	fx.debris(Rect2(to_local(w.global_position), s), Pal.CORAL)


func on_bumper_hit(b: Node2D) -> void:
	if sim_mode:
		return
	Game.play("boing", randf_range(0.95, 1.1))
	shake(2.0)
	fx.ring(to_local(b.global_position), Pal.CORAL, 22.0)


func on_portal(a: Node2D, b: Node2D) -> void:
	if sim_mode:
		return
	Game.play("portal")
	fx.ring(to_local(a.global_position), Pal.MINT, 16.0)
	fx.ring(to_local(b.global_position), Pal.MINT, 16.0)
	fx.burst(to_local(b.global_position), Pal.MINT, 10, 50.0, 0.4)


# --- Drawing (called by the overlay node, drawn above the level) ----------------

func draw_overlay(ci: Node2D) -> void:
	var sp := spawn.position.floor()
	# aim line
	if state == "aim" and aim_path.size() >= 2:
		var total := 0.0
		var next := fposmod(time * 14.0, 6.0) + 10.0
		for i in aim_path.size() - 1:
			var a := aim_path[i] - global_position
			var b := aim_path[i + 1] - global_position
			var L := a.distance_to(b)
			var c := Pal.CREAM if i == 0 else (Pal.AMBER if i == 1 else Pal.CORAL)
			while next <= total + L and L > 0.0:
				var p := a.lerp(b, (next - total) / L)
				ci.draw_rect(Rect2(p.floor(), Vector2.ONE), c)
				next += 6.0
			total += L
			if i < aim_path.size() - 2:
				var bp := b.floor()
				ci.draw_rect(Rect2(bp + Vector2(-1, 0), Vector2(3, 1)), c)
				ci.draw_rect(Rect2(bp + Vector2(0, -1), Vector2(1, 3)), c)
	# launcher
	Px.dither_disc(ci, sp, 12.0, Pal.AMBER, 1, 7.0)
	Px.disc(ci, sp, 7.0, Pal.EDGE)
	Px.disc(ci, sp, 6.0, Pal.DARK)
	var back := recoil * 2.0
	for i in range(3, 10):
		var p2 := (sp + aim_dir * (float(i) - back)).floor()
		ci.draw_rect(Rect2(p2, Vector2(2, 2)), Pal.CREAM)
	Px.disc(ci, sp, 2.0, Pal.AMBER if state == "aim" else Pal.CORAL)
	# cursor
	Px.crosshair(ci, ci.get_local_mouse_position(), Pal.CREAM)
