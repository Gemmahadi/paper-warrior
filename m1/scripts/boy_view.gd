class_name BoyView
extends Control
## Anak ~10 tahun + pensil kuning raksasa. Digambar pakai kode (paper-cutout).
## Ukuran kontrol: 220x300. Tanah di y lokal 250. Anak menghadap kanan.

const SKIN := Color(0.93, 0.78, 0.60)
const SKIN_D := Color(0.85, 0.66, 0.47)
const HAIR := Color(0.20, 0.16, 0.13)
const GRAPHITE := Color(0.23, 0.23, 0.25)
const JACKET := Color(0.25, 0.45, 0.48)
const JACKET_D := Color(0.18, 0.34, 0.37)
const PATCH_A := Color(0.72, 0.45, 0.25)
const PATCH_B := Color(0.85, 0.75, 0.45)
const PANTS := Color(0.35, 0.32, 0.38)
const PENCIL := Color(0.97, 0.79, 0.29)
const PENCIL_D := Color(0.88, 0.66, 0.18)
const WOOD := Color(0.93, 0.80, 0.60)
const ERASER := Color(0.90, 0.55, 0.55)

var hp := 100.0
var max_hp := 100.0
var show_hp_bar := true
var bob_t := 0.0
var hurt_flash := 0.0


func _process(delta: float) -> void:
	bob_t += delta
	if hurt_flash > 0.0:
		hurt_flash = maxf(0.0, hurt_flash - delta * 3.0)
	queue_redraw()


func _draw() -> void:
	var bob := sin(bob_t * 2.2) * 2.0
	var cx := 110.0
	# bayangan di tanah
	_draw_ellipse(cx, 254, 62, 10, Color(0.5, 0.47, 0.38, 0.5))
	# --- kaki ---
	var leg_y := 250.0 + bob * 0.3
	draw_line(Vector2(cx - 16, 200), Vector2(cx - 20, leg_y), PANTS, 13.0)
	draw_line(Vector2(cx + 16, 200), Vector2(cx + 22, leg_y), PANTS, 13.0)
	_draw_ellipse(cx - 20, leg_y + 2, 16, 6, GRAPHITE)
	_draw_ellipse(cx + 22, leg_y + 2, 16, 6, GRAPHITE)
	# --- badan: jaket tambalan ---
	var body := Rect2(cx - 34, 128 + bob, 68, 76)
	draw_rect(body, JACKET)
	draw_rect(Rect2(body.position, Vector2(body.size.x, 10)), JACKET_D)
	# tambalan
	draw_rect(Rect2(cx - 30, 150 + bob, 22, 18), PATCH_A)
	draw_rect(Rect2(cx + 8, 176 + bob, 24, 16), PATCH_B)
	draw_rect(Rect2(cx - 30, 150 + bob, 22, 18), Color(0, 0, 0, 0), false, 1.5)
	draw_rect(Rect2(cx + 8, 176 + bob, 24, 16), Color(0, 0, 0, 0), false, 1.5)
	# kancing
	draw_circle(Vector2(cx, 140 + bob), 3.0, GRAPHITE)
	draw_circle(Vector2(cx, 162 + bob), 3.0, GRAPHITE)
	draw_circle(Vector2(cx, 184 + bob), 3.0, GRAPHITE)
	# --- lengan ke pensil (lengan kanan terulur ke depan-bawah) ---
	draw_line(Vector2(cx + 28, 140 + bob), Vector2(cx + 66, 178 + bob), JACKET, 12.0)
	draw_circle(Vector2(cx + 66, 178 + bob), 8.0, SKIN)
	# --- kepala ---
	var head_c := Vector2(cx, 96 + bob)
	draw_circle(head_c, 34.0, SKIN)
	draw_arc(head_c, 34.0, 0.0, TAU, 32, GRAPHITE, 2.5)
	# rambut acak-acakan (gumpalan zigzag di atas kepala)
	var hair := PackedVector2Array([
		head_c + Vector2(-34, -6), head_c + Vector2(-30, -26), head_c + Vector2(-16, -14),
		head_c + Vector2(-8, -34), head_c + Vector2(4, -16), head_c + Vector2(14, -34),
		head_c + Vector2(24, -14), head_c + Vector2(34, -26), head_c + Vector2(34, -4),
	])
	draw_colored_polygon(hair, HAIR)
	# mata serius (bukan chibi lucu): garis tegas + titik
	draw_line(head_c + Vector2(-16, -2), head_c + Vector2(-4, -2), GRAPHITE, 2.5)
	draw_line(head_c + Vector2(6, -2), head_c + Vector2(18, -2), GRAPHITE, 2.5)
	draw_circle(head_c + Vector2(-10, 2), 2.5, GRAPHITE)
	draw_circle(head_c + Vector2(12, 2), 2.5, GRAPHITE)
	# mulut: garis lurus tegas
	draw_line(head_c + Vector2(-8, 16), head_c + Vector2(8, 16), GRAPHITE, 2.5)
	# pipi sedikit merah (aksen)
	draw_circle(head_c + Vector2(-20, 10), 5.0, Color(0.9, 0.5, 0.4, 0.35))
	# --- pensil raksasa (dipegang miring, ujung ke bawah-depan) ---
	# pangkal (penghapus) di tangan, ujung runcing ke tanah
	var grip := Vector2(cx + 66, 178 + bob)
	var tip := Vector2(cx + 96, 262)
	var dir: Vector2 = (tip - grip).normalized()
	var perp := Vector2(-dir.y, dir.x)
	var half_w := 11.0
	var wood_start: Vector2 = grip + dir * 118.0
	# badan pensil kuning
	var body_pts := PackedVector2Array([
		grip + perp * half_w, grip - perp * half_w,
		wood_start - perp * half_w, wood_start + perp * half_w,
	])
	draw_colored_polygon(body_pts, PENCIL)
	draw_polyline(PackedVector2Array([grip + perp * half_w, wood_start + perp * half_w,
		wood_start - perp * half_w, grip - perp * half_w, grip + perp * half_w]), PENCIL_D, 2.0)
	# garis tengah pensil
	draw_line(grip, wood_start, PENCIL_D, 1.5)
	# ujung kayu + grafit
	var tip_pts := PackedVector2Array([wood_start + perp * half_w, wood_start - perp * half_w, tip])
	draw_colored_polygon(tip_pts, WOOD)
	var g_tip := PackedVector2Array([
		wood_start + dir * 22.0 + perp * 4.0, wood_start + dir * 22.0 - perp * 4.0, tip])
	draw_colored_polygon(g_tip, GRAPHITE)
	# penghapus di pangkal + cincin logam
	var back: Vector2 = grip - dir * 16.0
	var er_pts := PackedVector2Array([
		grip + perp * half_w, grip - perp * half_w,
		back - perp * half_w, back + perp * half_w])
	draw_colored_polygon(er_pts, ERASER)
	draw_line(grip + perp * half_w, grip - perp * half_w, Color(0.75, 0.75, 0.78), 4.0)
	# --- bar nyawa di atas kepala ---
	if show_hp_bar:
		var bar := Rect2(cx - 46, 30, 92, 12)
		draw_rect(bar, Color(0.2, 0.2, 0.2, 0.8))
		var frac := clampf(hp / maxf(max_hp, 1.0), 0.0, 1.0)
		draw_rect(Rect2(bar.position + Vector2(2, 2), Vector2((bar.size.x - 4) * frac, 8)),
			Color(0.25, 0.65, 0.30) if frac > 0.35 else Color(0.85, 0.25, 0.2))
	# kilau kena pukul
	if hurt_flash > 0.0:
		draw_circle(head_c, 40.0, Color(1, 0.3, 0.2, hurt_flash * 0.35))


func _draw_ellipse(c_x: float, c_y: float, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(24):
		var a := TAU * float(i) / 24.0
		pts.append(Vector2(c_x + cos(a) * rx, c_y + sin(a) * ry))
	draw_colored_polygon(pts, col)
