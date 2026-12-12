extends Sprite2D
## Patterned pixel backdrop: a mirrored staircase motif with a dithered vignette.

static var _cached: ImageTexture = null

const TILE := [
	"##......",
	".#......",
	".###....",
	"...#....",
	"...###..",
	".....#..",
	".....###",
	".......#",
]


func _ready() -> void:
	centered = false
	z_index = -100
	if _cached == null:
		_cached = _build()
	texture = _cached


static func _build() -> ImageTexture:
	var w := 320
	var h := 180
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Pal.BG)
	var bayer := [0, 2, 3, 1]
	for y in h:
		for x in w:
			var tx := x % 8
			var col := x / 8
			if col % 2 == 1:
				tx = 7 - tx
			var c := Pal.BG
			if TILE[y % 8][tx] == "#":
				c = Pal.BG_PAT
			# dithered vignette towards the corners
			var dx := (float(x) - w * 0.5) / (w * 0.5)
			var dy := (float(y) - h * 0.5) / (h * 0.5)
			var d := sqrt(dx * dx * 0.8 + dy * dy)
			var b: int = bayer[(x & 1) + 2 * (y & 1)]
			if d > 1.05 and b < 3:
				c = Pal.BG_DEEP
			elif d > 0.9 and b < 1:
				c = Pal.BG_DEEP
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)
