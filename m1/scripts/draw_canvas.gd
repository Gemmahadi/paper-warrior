class_name DrawCanvas
extends Control
## Kanvas gambar: tangkap goresan (touch/mouse), gambar tinta merah,
## tampilkan senjata yang sudah jadi. Sinyal stroke_finished(points, cut).

signal stroke_finished(points: PackedVector2Array, cut_by_timer: bool)
# M1.1: diketuk saat tinta 0 (kanvas dikunci) — main tampilkan "Tinta habis!".
signal empty_ink_tapped

const INK_RED := Color(0.82, 0.24, 0.18)
const INK_RED_SOFT := Color(0.82, 0.24, 0.18, 0.35)
const STROKE_TIME := 3.0
const MIN_STROKE_LEN := 30.0

var active := false            # lagi menggambar (dunia beku)
var stroke_time_left := STROKE_TIME
var cur_points := PackedVector2Array()
var weapon_points := PackedVector2Array()   # goresan senjata aktif (posisi lokal kanvas)
var weapon_kind := ""                       # "slash" / "weak" / "block" / ""
var weapon_charm := ""
var shield_points := PackedVector2Array()   # bentuk tertutup = perisai
var input_enabled := true
var ink_empty := false   # M1.1: diset main tiap frame; true = tinta 0, kanvas dikunci


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func _process(delta: float) -> void:
	if active:
		stroke_time_left -= delta
		if stroke_time_left <= 0.0:
			_finish_stroke(true)
		queue_redraw()


func begin_stroke(p: Vector2) -> void:
	# M1.1: tinta 0 = tidak bisa gambar senjata baru. Ketukan tetap
	# dilaporkan supaya main bisa menampilkan "Tinta habis!".
	if not input_enabled:
		if ink_empty:
			empty_ink_tapped.emit()
		return
	if active:
		return
	active = true
	cur_points.clear()
	cur_points.append(p)
	stroke_time_left = STROKE_TIME
	queue_redraw()


func add_point(p: Vector2) -> void:
	if not active:
		return
	if cur_points.is_empty() or cur_points[cur_points.size() - 1].distance_to(p) >= 3.0:
		cur_points.append(p)
		queue_redraw()


func cancel_stroke() -> void:
	active = false
	cur_points.clear()
	stroke_time_left = STROKE_TIME
	queue_redraw()


func _finish_stroke(cut: bool) -> void:
	if not active:
		return
	active = false
	var pts := cur_points.duplicate()
	cur_points.clear()
	stroke_time_left = STROKE_TIME
	queue_redraw()
	if PaperWarriorScoring.path_length(PaperWarriorScoring.resample(pts)) < MIN_STROKE_LEN:
		# cuma ketukan / titik — bukan goresan, tidak dihitung
		return
	stroke_finished.emit(pts, cut)


func set_weapon(points: PackedVector2Array, kind: String, charm: String) -> void:
	weapon_points = points
	weapon_kind = kind
	weapon_charm = charm
	if kind == "block":
		shield_points = points
	else:
		shield_points = PackedVector2Array()
	queue_redraw()


func clear_weapon() -> void:
	weapon_points = PackedVector2Array()
	weapon_kind = ""
	weapon_charm = ""
	shield_points = PackedVector2Array()
	queue_redraw()


# --- dipakai driver tes (tanpa event input sintetis) ---
func debug_begin_stroke(points: PackedVector2Array) -> void:
	input_enabled = true
	active = true
	cur_points = points.duplicate()
	stroke_time_left = STROKE_TIME
	queue_redraw()


func debug_end_stroke(cut: bool = false) -> void:
	_finish_stroke(cut)


func _gui_input(event: InputEvent) -> void:
	# begin_stroke sendiri yang menegakkan input_enabled + sinyal tinta
	# habis, jadi _gui_input tidak lagi early-return di sini.
	if event is InputEventScreenTouch:
		if event.pressed:
			begin_stroke(event.position)
		else:
			_finish_stroke(false)
	elif event is InputEventScreenDrag:
		add_point(event.position)


func _draw() -> void:
	# goresan yang sedang digambar: garis tinta merah tebal + kilau
	if active and cur_points.size() >= 2:
		_draw_stroke(cur_points, 16.0, INK_RED_SOFT)
		_draw_stroke(cur_points, 8.0, INK_RED)
		# ujung pensil di titik terakhir
		var last: Vector2 = cur_points[cur_points.size() - 1]
		draw_circle(last, 7.0, INK_RED)
	# senjata aktif (goresan yang sudah jadi): garis tinta + ujung runcing
	if weapon_points.size() >= 2 and weapon_kind != "block":
		_draw_stroke(weapon_points, 18.0, INK_RED_SOFT)
		_draw_stroke(weapon_points, 9.0, INK_RED)
		# panah kecil di ujung arah goresan
		var a: Vector2 = weapon_points[weapon_points.size() - 2]
		var b: Vector2 = weapon_points[weapon_points.size() - 1]
		var d: Vector2 = (b - a).normalized()
		var tip := PackedVector2Array([b, b - d.rotated(2.6) * 18.0, b - d.rotated(-2.6) * 18.0])
		draw_colored_polygon(tip, INK_RED)
	# perisai (bentuk tertutup): isi tembus pandang + garis emas
	if shield_points.size() >= 3:
		draw_colored_polygon(shield_points, Color(0.82, 0.24, 0.18, 0.22))
		var closed := shield_points.duplicate()
		closed.append(shield_points[0])
		draw_polyline(closed, Color(0.96, 0.78, 0.32), 4.0, true)


func _draw_stroke(points: PackedVector2Array, width: float, col: Color) -> void:
	if points.size() < 2:
		return
	draw_polyline(points, col, width, true)
	for p in points:
		draw_circle(p, width * 0.5, col)
