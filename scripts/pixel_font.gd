@tool
class_name PixelFont
extends RefCounted
## A tiny hand-made 3x5 pixel font, drawn with rectangles.

const W := 3
const H := 5

const GLYPHS := {
	"0": "####.##.##.####",
	"1": ".#.##..#..#.###",
	"2": "##...#.#.#..###",
	"3": "##...#.#...###.",
	"4": "#.##.####..#..#",
	"5": "####..##...###.",
	"6": ".###..####.####",
	"7": "###..#.#..#..#.",
	"8": "####.#####.####",
	"9": "####.####..###.",
	"A": ".#.#.#####.##.#",
	"B": "##.#.###.#.###.",
	"C": ".###..#..#...##",
	"D": "##.#.##.##.###.",
	"E": "####..##.#..###",
	"F": "####..##.#..#..",
	"G": ".###..#.##.#.##",
	"H": "#.##.#####.##.#",
	"I": "###.#..#..#.###",
	"J": "..#..#..##.#.#.",
	"K": "#.##.###.#.##.#",
	"L": "#..#..#..#..###",
	"M": "#.########.##.#",
	"N": "##.#.##.##.##.#",
	"O": ".#.#.##.##.#.#.",
	"P": "##.#.###.#..#..",
	"Q": ".#.#.##.###..##",
	"R": "##.#.###.#.##.#",
	"S": ".###...#...###.",
	"T": "###.#..#..#..#.",
	"U": "#.##.##.##.####",
	"V": "#.##.##.##.#.#.",
	"W": "#.##.########.#",
	"X": "#.##.#.#.#.##.#",
	"Y": "#.##.#.#..#..#.",
	"Z": "###..#.#.#..###",
	"!": ".#..#..#.....#.",
	"?": "##...#.#.....#.",
	".": ".............#.",
	",": "..........#.#..",
	":": "....#.....#....",
	"-": "......###......",
	"/": "..#..#.#.#..#..",
	"'": ".#..#..........",
	">": "#...#...#.#.#..",
	"<": "..#.#.#...#...#",
	"+": "....#.###.#....",
	"x": "...#.#.#.#.#...",
	" ": "...............",
}


static func width(text: String, scale: int = 1) -> int:
	if text.is_empty():
		return 0
	return (text.length() * (W + 1) - 1) * scale


static func draw(ci: CanvasItem, text: String, pos: Vector2, color: Color, scale: int = 1, shadow: Color = Color(0, 0, 0, 0)) -> void:
	if shadow.a > 0.0:
		var so := float(maxi(1, scale / 3))
		_draw_raw(ci, text, pos + Vector2(so, so), shadow, scale)
	_draw_raw(ci, text, pos, color, scale)


static func draw_centered(ci: CanvasItem, text: String, center_x: float, y: float, color: Color, scale: int = 1, shadow: Color = Color(0, 0, 0, 0)) -> void:
	var x := floorf(center_x - width(text, scale) / 2.0)
	draw(ci, text, Vector2(x, y), color, scale, shadow)


static func _draw_raw(ci: CanvasItem, text: String, pos: Vector2, color: Color, scale: int) -> void:
	var x := floorf(pos.x)
	var y := floorf(pos.y)
	for ch in text:
		var key := ch
		if not GLYPHS.has(key):
			key = ch.to_upper()
		if not GLYPHS.has(key):
			key = " "
		var g: String = GLYPHS[key]
		for i in g.length():
			if g[i] == "#":
				var gx := i % W
				var gy := i / W
				ci.draw_rect(Rect2(x + gx * scale, y + gy * scale, scale, scale), color)
		x += (W + 1) * scale
