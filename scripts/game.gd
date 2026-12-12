extends Node
## Autoload "Game": tracks the current level, moves between scenes and plays
## the little synthesized sound effects.

const LEVELS := [
	"res://levels/level_01.tscn",
	"res://levels/level_02.tscn",
	"res://levels/level_03.tscn",
	"res://levels/level_04.tscn",
	"res://levels/level_05.tscn",
	"res://levels/level_06.tscn",
	"res://levels/level_07.tscn",
	"res://levels/level_08.tscn",
	"res://levels/level_09.tscn",
	"res://levels/level_10.tscn",
	"res://levels/level_11.tscn",
	"res://levels/level_12.tscn",
	"res://levels/level_13.tscn",
	"res://levels/level_14.tscn",
	"res://levels/level_15.tscn",
]
const TITLE_SCENE := "res://scenes/title.tscn"
const END_SCENE := "res://scenes/end.tscn"
const RATE := 22050

var current := 0
var show_intro := true
var attempts := 0
var _sounds := {}
var _players: Array[AudioStreamPlayer] = []
var _next_player := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for kind in ["bang", "ping", "hit", "break", "boing", "portal", "win", "miss", "click"]:
		_sounds[kind] = _make_wav(_synth(kind))
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.volume_db = -9.0
		add_child(p)
		_players.append(p)


# --- Flow -------------------------------------------------------------------

func start_game() -> void:
	goto_level(0)


func goto_level(i: int) -> void:
	current = clampi(i, 0, LEVELS.size() - 1)
	show_intro = true
	attempts = 0
	get_tree().change_scene_to_file(LEVELS[current])


func reset_level() -> void:
	attempts += 1
	get_tree().reload_current_scene()


func next_level() -> void:
	if current + 1 >= LEVELS.size():
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_tree().change_scene_to_file(END_SCENE)
	else:
		goto_level(current + 1)


func goto_title() -> void:
	get_tree().change_scene_to_file(TITLE_SCENE)


## Finds the Level that owns a node (walls, bumpers... use this for effects).
func level_of(n: Node) -> Node:
	var p := n.get_parent()
	while p != null:
		if "is_level" in p:
			return p
		p = p.get_parent()
	return null


# --- Sound ------------------------------------------------------------------

func play(kind: String, pitch: float = 1.0) -> void:
	if not _sounds.has(kind):
		return
	var p := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	p.stream = _sounds[kind]
	p.pitch_scale = pitch
	p.play()


func _make_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w


func _square(phase: float) -> float:
	return 1.0 if fmod(phase, TAU) < PI else -1.0


func _synth(kind: String) -> PackedFloat32Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	var length := 0.2
	match kind:
		"bang": length = 0.5
		"ping": length = 0.14
		"hit": length = 0.28
		"break": length = 0.22
		"boing": length = 0.32
		"portal": length = 0.32
		"win": length = 0.7
		"miss": length = 0.45
		"click": length = 0.05
	var n := int(length * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / RATE
		var s := 0.0
		match kind:
			"bang":
				# low-passed noise crack plus a falling "boom"
				lp += (rng.randf_range(-1.0, 1.0) - lp) * 0.3
				var f := 40.0 + 120.0 * exp(-t * 9.0)
				phase += TAU * f / RATE
				s = lp * exp(-t * 13.0) * 1.4 + sin(phase) * exp(-t * 7.0) * 0.8
			"ping":
				phase += TAU * 1320.0 / RATE
				s = _square(phase) * 0.22 * exp(-t * 32.0) + sin(phase * 2.0) * 0.12 * exp(-t * 45.0)
			"hit":
				var f2 := 784.0 if t < 0.08 else 1175.0
				var t0 := t if t < 0.08 else t - 0.08
				phase += TAU * f2 / RATE
				s = (_square(phase) * 0.22 + sin(phase) * 0.25) * exp(-t0 * 11.0)
			"break":
				var nz := rng.randf_range(-1.0, 1.0)
				lp += (nz - lp) * 0.6
				s = lp * exp(-t * 16.0) * (0.55 + 0.45 * _square(TAU * 70.0 * t)) * 0.9
			"boing":
				var f3 := 160.0 + 440.0 * (1.0 - exp(-t * 18.0)) + 35.0 * sin(TAU * 16.0 * t)
				phase += TAU * f3 / RATE
				s = sin(phase) * 0.55 * exp(-t * 6.0)
			"portal":
				var f4 := 260.0 + 1600.0 * (t / length)
				phase += TAU * f4 / RATE
				s = (sin(phase) * 0.35 + sin(phase * 1.5) * 0.15) * (1.0 - t / length)
			"win":
				var notes := [523.25, 659.25, 783.99, 1046.5]
				var idx := mini(int(t / 0.1), 3)
				var tn := t - idx * 0.1
				phase += TAU * notes[idx] / RATE
				s = (_square(phase) * 0.18 + sin(phase) * 0.2) * exp(-tn * (3.0 if idx == 3 else 9.0))
			"miss":
				var mnotes := [392.0, 329.63, 261.63]
				var midx := mini(int(t / 0.13), 2)
				var tm := t - midx * 0.13
				phase += TAU * mnotes[midx] / RATE
				var tri := absf(fmod(phase / TAU, 1.0) * 4.0 - 2.0) - 1.0
				s = tri * 0.35 * exp(-tm * 7.0)
			"click":
				phase += TAU * 1600.0 / RATE
				s = _square(phase) * 0.15 * exp(-t * 60.0)
		# soft attack to avoid clicks
		s *= minf(1.0, float(i) / 60.0)
		out[i] = s
	return out
