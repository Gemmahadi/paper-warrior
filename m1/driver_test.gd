extends SceneTree
## Driver tes M1 Paper Warrior: mainkan loop pakai method scene langsung
## (TANPA Input.parse_input_event). Menulis step.txt, capturer jepret.

var main: Node
var t := 0.0
var idx := 0
var waiting_ack := false
var cur_step := ""
var lose_armed := false

const STEP_FILE := "/home/hatch/workspace/paper-warrior/m1/shots/step.txt"
const ACK_FILE := "/home/hatch/workspace/paper-warrior/m1/shots/ack.txt"

# [nama, waktu, aksi] — nama "" = aksi tanpa screenshot
var steps: Array = [
	["title", 1.0, ""],
	["draw-empty", 3.5, "start"],
	["drawing", 6.0, "begin_stroke"],
	["slash", 8.0, "end_slash"],
	["", 11.5, "win_slash"],
	["win", 12.8, ""],
	["lose", 14.5, "restart_lose"],
]


func _initialize() -> void:
	var ps: PackedScene = load("res://main.tscn")
	main = ps.instantiate()
	root.add_child(main)


func _straight_line() -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(31):
		pts.append(Vector2(150.0 + float(i) * 10.0, 400.0))
	return pts


func _partial_line() -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(16):
		pts.append(Vector2(150.0 + float(i) * 10.0, 400.0))
	return pts


func _process(dt: float) -> bool:
	t += dt
	# langkah lose: tulis step begitu state LOSE tercapai
	if lose_armed and String(main.get("state")) == "LOSE":
		lose_armed = false
		_write_step("lose")
		waiting_ack = true
		cur_step = "lose"
		return false
	if waiting_ack:
		if _read_file(ACK_FILE) == cur_step:
			waiting_ack = false
			idx += 1
			if idx >= steps.size():
				quit()
				return true
		return false
	if idx < steps.size() and t >= float(steps[idx][1]):
		var nm: String = steps[idx][0]
		var act: String = steps[idx][2]
		match act:
			"start":
				main.start_fight()
			"begin_stroke":
				main.get("canvas").debug_begin_stroke(_partial_line())
			"end_slash":
				main.get("canvas").debug_end_stroke(false)
				main._on_tebas_pressed()
			"win_slash":
				main.debug_draw_stroke(_straight_line())
				main._on_tebas_pressed()
			"restart_lose":
				main.start_fight()
				main.debug_set_player_hp(5.0)
		if nm == "lose":
			lose_armed = true
			idx += 1
			return false
		if nm == "":
			idx += 1
			return false
		_write_step(nm)
		waiting_ack = true
		cur_step = nm
	return false


func _write_step(s: String) -> void:
	var f := FileAccess.open(STEP_FILE, FileAccess.WRITE)
	if f:
		f.store_string(s)
		f.close()


func _read_file(p: String) -> String:
	if not FileAccess.file_exists(p):
		return ""
	var f := FileAccess.open(p, FileAccess.READ)
	if f == null:
		return ""
	var s: String = f.get_as_text()
	f.close()
	return s.strip_edges()
