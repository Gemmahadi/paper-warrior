class_name FXLayer
extends Control
## Lapisan efek: animasi tebasan (senjata menyapu ke musuh) + angka damage
## yang melayang. Semua digambar pakai kode, mouse diabaikan.

const INK_RED := Color(0.82, 0.24, 0.18)
const GOLD := Color(0.96, 0.78, 0.32)

var slash_active := false
var slash_t := 0.0
var slash_dur := 0.85  # M1.1: sapuan bertahan lebih lama (dulu 0.55)
var slash_points := PackedVector2Array()
var slash_from := Vector2.ZERO
var slash_to := Vector2.ZERO
var _floaters: Array = []  # {pos, text, col, t, life}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func play_slash(points: PackedVector2Array, from_pos: Vector2, to_pos: Vector2) -> void:
	slash_points = points
	slash_from = from_pos
	slash_to = to_pos
	slash_t = 0.0
	slash_active = true


func add_floater(pos: Vector2, text: String, col: Color) -> void:
	_floaters.append({"pos": pos, "text": text, "col": col, "t": 0.0, "life": 1.2})


func _process(delta: float) -> void:
	var dirty := false
	if slash_active:
		slash_t += delta
		if slash_t >= slash_dur:
			slash_active = false
		dirty = true
	if not _floaters.is_empty():
		for f in _floaters:
			f["t"] = float(f["t"]) + delta
		_floaters = _floaters.filter(func(f): return float(f["t"]) < float(f["life"]))
		dirty = true
	if dirty:
		queue_redraw()


func _draw() -> void:
	if slash_active and slash_points.size() >= 2:
		# senjata menyapu: interpolasi posisi + putaran, jejak putih
		var k := clampf(slash_t / slash_dur, 0.0, 1.0)
		var ease := k * k * (3.0 - 2.0 * k)
		var offset: Vector2 = slash_from.lerp(slash_to, ease)
		var angle := -0.9 + ease * 1.8
		var pts := PackedVector2Array()
		var center := _centroid(slash_points)
		# M1.1 FIX: dulu "+ center + offset" — offset sudah posisi global
		# (boy -> musuh), jadi + center mendorong sapuan ~520px ke bawah
		# layar (tidak pernah kelihatan di M1). Sekarang pedang berputar
		# di tempat lalu terbang dari anak ke musuh.
		for p in slash_points:
			pts.append((p - center).rotated(angle) + offset)
		draw_polyline(pts, Color(1, 1, 1, 0.5 * (1.0 - k)), 20.0, true)
		draw_polyline(pts, INK_RED, 10.0, true)
		for p in pts:
			draw_circle(p, 5.0, INK_RED)
		# kilau benturan di ujung sapuan
		if k > 0.35:
			draw_circle(slash_to, 26.0 * (k - 0.35) * 2.0, Color(1, 0.95, 0.6, 0.6 * (1.0 - k)))
	for f in _floaters:
		var t: float = f["t"]
		var life: float = f["life"]
		var a := 1.0 - (t / life)
		var pos: Vector2 = f["pos"] + Vector2(0, -t * 55.0)
		var col: Color = f["col"]
		var fnt: Font = ThemeDB.fallback_font
		draw_string_outline(fnt, pos, String(f["text"]), HORIZONTAL_ALIGNMENT_CENTER, 120, 34, 6, Color(0, 0, 0, a))
		draw_string(fnt, pos, String(f["text"]), HORIZONTAL_ALIGNMENT_CENTER, 120, 34, Color(col.r, col.g, col.b, a))


func _centroid(points: PackedVector2Array) -> Vector2:
	var s := Vector2.ZERO
	for p in points:
		s += p
	return s / float(maxi(points.size(), 1))
