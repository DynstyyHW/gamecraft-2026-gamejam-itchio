extends Node
## Dev tool: prints one simulated shot's path. Args: level angle_deg [delay]
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var lvl = load("res://levels/level_%02d.tscn" % int(a[0])).instantiate()
	lvl.sim_mode = true
	lvl.sim_angle = deg_to_rad(float(a[1]))
	lvl.sim_delay = float(a[2]) if a.size() > 2 else 0.0
	add_child(lvl)
	lvl.finished.connect(func(ok): print("FINISHED ", ok, " left=", lvl.targets_left); get_tree().quit())
	for f in 1500:
		await get_tree().physics_frame
		if lvl.shot != null and f % 6 == 0:
			print(f, " ", lvl.shot.position.round(), " v=", lvl.shot.velocity.round(), " b=", lvl.shot.bounces_left)
	get_tree().quit()
