extends Node
## Dev tool (not exported): fires many simulated shots into each level,
## headless, and reports which aim angles / delays solve it.
## Run: godot --headless --fixed-fps 60 res://tools/solver.tscn -- 1 2 3

const ANGLES := 720
const BATCH := 720

var _done := 0
var _hist := {}


func _ready() -> void:
	var paths: Array = Game.LEVELS.duplicate()
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		paths = []
		for a in args:
			paths.append("res://levels/level_%02d.tscn" % int(a))
	for p in paths:
		await _solve(p)
	get_tree().quit()


func _solve(path: String) -> void:
	var scene: PackedScene = load(path)
	var probe := scene.instantiate()
	var max_move := 0.0
	var stack: Array[Node] = [probe]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		if n is Target and n.move_offset != Vector2.ZERO:
			max_move = maxf(max_move, n.move_time * 2.0)
		stack.append_array(n.get_children())
	var lname: String = probe.level_name
	probe.free()
	var delays: Array[float] = [0.0]
	var angles := ANGLES
	if max_move > 0.0:
		delays = []
		var d := 0.0
		while d < max_move:
			delays.append(d)
			d += 0.5
		angles = 240
	var jobs: Array = []
	for d in delays:
		for i in angles:
			jobs.append([TAU * i / angles, d])
	var wins: Array = []
	_hist = {}
	for start in range(0, jobs.size(), BATCH):
		var live: Array[Node] = []
		_done = 0
		var count := mini(BATCH, jobs.size() - start)
		for k in count:
			var job: Array = jobs[start + k]
			var lvl := scene.instantiate()
			lvl.sim_mode = true
			lvl.sim_angle = job[0]
			lvl.sim_delay = job[1]
			lvl.position = Vector2((k % 30) * 1000, (k / 30) * 1000)
			lvl.finished.connect(func(ok: bool) -> void:
				_done += 1
				var left: int = lvl.targets_left
				_hist[left] = int(_hist.get(left, 0)) + 1
				if ok:
					wins.append(job))
			add_child(lvl)
			live.append(lvl)
		var frames := 0
		while _done < count and frames < 60 * 22:
			await get_tree().physics_frame
			frames += 1
		for l in live:
			l.queue_free()
		await get_tree().process_frame
	# report
	var by_delay := {}
	for w in wins:
		var key: float = w[1]
		if not by_delay.has(key):
			by_delay[key] = []
		by_delay[key].append(rad_to_deg(w[0]))
	var line := "%s %s: %d / %d winning shots" % [path.get_file(), lname, wins.size(), jobs.size()]
	print(line, "   targets-left histogram: ", _hist)
	var keys := by_delay.keys()
	keys.sort()
	for key in keys:
		var degs: Array = by_delay[key]
		degs.sort()
		var ranges := []
		var step := 360.0 / angles
		var a0: float = degs[0]
		var prev: float = degs[0]
		for i in range(1, degs.size()):
			if degs[i] - prev > step * 1.5:
				ranges.append("%.1f..%.1f" % [a0, prev])
				a0 = degs[i]
			prev = degs[i]
		ranges.append("%.1f..%.1f" % [a0, prev])
		print("   delay %.2fs: %s" % [key, ", ".join(ranges)])
