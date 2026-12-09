class_name PaperBG
extends Control
## Latar kertas bergaris (notebook) — digambar pakai kode, tanpa aset.

const PAPER := Color(0.961, 0.933, 0.851)
const PAPER_EDGE := Color(0.918, 0.886, 0.792)
const RULED := Color(0.62, 0.70, 0.80, 0.45)
const MARGIN := Color(0.85, 0.45, 0.42, 0.55)
const GROUND := Color(0.88, 0.84, 0.72)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, PAPER)
	# tepi halaman lebih gelap (efek buku)
	draw_rect(Rect2(0, 0, size.x, 10), PAPER_EDGE)
	draw_rect(Rect2(0, size.y - 10, size.x, 10), PAPER_EDGE)
	# garis-garis buku catatan
	var y := 60.0
	while y < size.y - 20.0:
		draw_line(Vector2(0, y), Vector2(size.x, y), RULED, 1.5)
		y += 44.0
	# garis margin merah muda di kiri
	draw_line(Vector2(52, 0), Vector2(52, size.y), MARGIN, 2.0)
	# strip tanah tempat anak + musuh berdiri
	draw_rect(Rect2(0, 872, size.x, 8), GROUND)
	draw_line(Vector2(0, 872), Vector2(size.x, 872), Color(0.55, 0.52, 0.44, 0.8), 2.0)
	# bayangan lembut di bawah tanah
	draw_rect(Rect2(0, 880, size.x, 26), Color(0.85, 0.81, 0.68, 0.6))
