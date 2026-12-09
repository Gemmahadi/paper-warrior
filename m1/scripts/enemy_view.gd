class_name EnemyView
extends Control
## Musuh coretan hidup (scribble blob grafit). Digambar pakai kode.
## Ukuran kontrol: 220x300. Tanah di y lokal 250.

const GRAPHITE := Color(0.23, 0.23, 0.25)
const GRAPHITE_L := Color(0.42, 0.42, 0.46)
const INK := Color(0.82, 0.24, 0.18)

var hp := 30.0
var max_hp := 30.0
var windup := false      # lagi ancang-ancang mukul
var flash := 0.0         # kilau kena tebas (0..1)
var knock_t := 0.0       # M1.1: 1.0 saat kena tebas, meluruh ke 0 (~0,83 dtk)
var bob_t := 0.0
var _blob: PackedVector2Array = PackedVector2Array()
var _seed := 7


func _ready() -> void:
	_seed = 1234
	_build_blob()


func _build_blob() -> void:
	# garis luar blob bergerigi (coretan): titik-titik dengan radius acak
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	_blob.clear()
	var n := 26
	for i in range(n):
		var a := TAU * float(i) / float(n)
		var r := 58.0 + rng.randf_range(-14.0, 14.0)
		_blob.append(Vector2(110 + cos(a) * r, 150 + sin(a) * r * 0.92))


func _process(delta: float) -> void:
	bob_t += delta
	if flash > 0.0:
		flash = maxf(0.0, flash - delta * 3.5)
	if knock_t > 0.0:
		knock_t = maxf(0.0, knock_t - delta * 1.2)
	queue_redraw()


# M1.1: dipanggil main saat tebasan kena — musuh terpental ke kanan + goyang.
func play_hit() -> void:
	knock_t = 1.0


func _draw() -> void:
	var bob := sin(bob_t * 3.0) * 3.0
	var c := Vector2(110, 150 + bob)
	# bayangan di tanah (tetap di tempat — musuhnya yang terpental)
	_draw_ellipse(Vector2(110, 254), 58, 9, Color(0.5, 0.47, 0.38, 0.5))
	# M1.1: terpental + goyang saat kena tebas (bayangan tidak ikut).
	if knock_t > 0.0:
		var sh := sin(knock_t * 55.0) * 6.0 * knock_t
		draw_set_transform(Vector2(52.0 * knock_t + sh, 0.0))
	# kaki coretan
	draw_line(Vector2(88, 210 + bob), Vector2(80, 250), GRAPHITE, 7.0)
	draw_line(Vector2(132, 210 + bob), Vector2(140, 250), GRAPHITE, 7.0)
	# badan blob (offset bob)
	var pts := PackedVector2Array()
	for p in _blob:
		pts.append(p + Vector2(0, bob))
	draw_colored_polygon(pts, GRAPHITE)
	# coretan dalam (garis-garis acak biar terasa "coretan hidup")
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed + 99
	for i in range(7):
		var a1 := Vector2(c.x + rng.randf_range(-34, 34), c.y + rng.randf_range(-30, 30))
		var a2 := a1 + Vector2(rng.randf_range(-26, 26), rng.randf_range(-20, 20))
		draw_line(a1, a2, GRAPHITE_L, 2.0)
	# mata marah: putih + pupil merah
	var e1 := Vector2(88, 132 + bob)
	var e2 := Vector2(132, 132 + bob)
	draw_circle(e1, 13.0, Color(0.95, 0.95, 0.92))
	draw_circle(e2, 13.0, Color(0.95, 0.95, 0.92))
	draw_circle(e1 + Vector2(3, 2), 5.5, INK)
	draw_circle(e2 + Vector2(-3, 2), 5.5, INK)
	# alis miring (marah)
	draw_line(e1 + Vector2(-10, -16), e1 + Vector2(10, -10), GRAPHITE_L, 3.0)
	draw_line(e2 + Vector2(-10, -10), e2 + Vector2(10, -16), GRAPHITE_L, 3.0)
	# mulut bergerigi
	var m := PackedVector2Array()
	for i in range(7):
		m.append(Vector2(88 + float(i) * 7.0, 172 + bob + (5.0 if i % 2 == 0 else -5.0)))
	draw_polyline(m, Color(0.95, 0.95, 0.92), 3.0)
	# kilau kena tebas
	if flash > 0.0:
		draw_circle(c, 66.0, Color(1, 1, 1, flash * 0.45))
	# tanda windup (mau mukul): seru merah di atas kepala
	if windup:
		draw_string(ThemeDB.fallback_font, Vector2(92, 62 + bob), "!", HORIZONTAL_ALIGNMENT_LEFT, 40, 44, INK)
	# bar nyawa di atas kepala
	var bar := Rect2(64, 34, 92, 12)
	draw_rect(bar, Color(0.2, 0.2, 0.2, 0.8))
	var frac := clampf(hp / maxf(max_hp, 1.0), 0.0, 1.0)
	draw_rect(Rect2(bar.position + Vector2(2, 2), Vector2((bar.size.x - 4) * frac, 8)),
		Color(0.85, 0.25, 0.2))
	draw_set_transform(Vector2.ZERO)


func _draw_ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(24):
		var a := TAU * float(i) / 24.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)
