extends SceneTree
## Driver tes M1.1b — aturan tinta-pas Ren #2894-#2895: goresan terakhir
## yang menghabiskan tinta persis TETAP JADI senjata (bisa dipakai);
## KALAH baru saat senjata itu hilang dan tinta 0. Main pakai method scene
## langsung (tanpa input sintetis). Tulis step4.txt, capturer jepret,
## ack4.txt buat lanjut.

var main: Node
var t := 0.0
var phase := 0
var phase_t := 0.0
var waiting_ack := false
var cur_step := ""
var acted := false

const STEP_FILE := "/home/hatch/workspace/paper-warrior/m1/shots/step4.txt"
const ACK_FILE := "/home/hatch/workspace/paper-warrior/m1/shots/ack4.txt"


func _initialize() -> void:
	var ps: PackedScene = load("res://main.tscn")
	main = ps.instantiate()
	root.add_child(main)


func _straight_line() -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(31):
		pts.append(Vector2(150.0 + float(i) * 10.0, 400.0))
	return pts


func _weapon() -> Dictionary:
	return Dictionary(main.get("weapon"))


func _feedback() -> String:
	return String(main.get("feedback_label").text)


func _next(p: int) -> void:
	phase = p
	phase_t = 0.0
	acted = false


func _process(dt: float) -> bool:
	t += dt
	phase_t += dt
	if waiting_ack:
		if _read_file(ACK_FILE) == cur_step:
			waiting_ack = false
			_next(phase + 1)
		return false
	match phase:
		0:
			if phase_t >= 1.0:
				main.start_fight()
				_next(1)
		1:
			# kasus (a): tinta diset persis biaya garis 300 px, lalu gambar
			if phase_t >= 0.5 and not acted:
				acted = true
				var cost := float(PaperWarriorScoring.score_stroke(_straight_line())["ink_cost"])
				main.debug_set_ink(cost)
				main.debug_draw_stroke(_straight_line())
				var w: Dictionary = _weapon()
				print("M11B-EDGE cost=%.2f ink=%.2f state=%s weapon_empty=%s kind=%s attack=%.2f" % [
					cost, float(main.get("ink")), String(main.get("state")), str(w.is_empty()),
					String(w.get("kind", "?")),
					float(Dictionary(w.get("result", {})).get("attack", 0.0))])
				_next(2)
		2:
			# verifikasi kasus (a): FIGHT (bukan LOSE), senjata ada, tinta 0,
			# kanvas terkunci (ketuk -> "Tinta habis!"), TEBAS! aktif
			if phase_t >= 0.5 and not acted:
				acted = true
				var st := String(main.get("state"))
				if st == "LOSE":
					print("M11B-FAIL kasus (a) langsung KALAH — aturan lama masih aktif!")
					quit()
					return true
				main.get("canvas").begin_stroke(Vector2(200.0, 400.0))
				print("M11B-CASE-A state=%s weapon_empty=%s ink=%.2f canvas_locked=%s canvas_active=%s tebas_disabled=%s feedback=[%s]" % [
					st, str(_weapon().is_empty()), float(main.get("ink")),
					str(not bool(main.get("canvas").input_enabled)),
					str(bool(main.get("canvas").active)),
					str(bool(main.get("btn_tebas").disabled)), _feedback()])
				_write_step("m1-1b-tinta-pas-senjata")
				waiting_ack = true
				cur_step = "m1-1b-tinta-pas-senjata"
		3:
			# senjata terakhir harus BISA DIPAKAI: tebas, musuh harus kena -28
			if phase_t >= 0.5 and not acted:
				acted = true
				main._on_tebas_pressed()
				print("M11B-TEBAS slashing=%s" % str(bool(main.get("slashing"))))
			if acted and not bool(main.get("slashing")) and phase_t > 0.5:
				var w: Dictionary = _weapon()
				print("M11B-TEBAS-DONE enemy_hp=%.1f durability=%.1f state=%s" % [
					float(main.get("enemy_hp")), float(w.get("durability", -1.0)),
					String(main.get("state"))])
				_next(4)
			elif acted and phase_t > 5.0:
				print("M11B-TEBAS-TIMEOUT")
				quit()
				return true
		4:
			# kasus (b): BUANG senjata terakhir saat tinta 0 -> harus KALAH
			if phase_t >= 0.5 and not acted:
				acted = true
				main._on_buang_pressed()
				print("M11B-BUANG state=%s weapon_empty=%s ink=%.2f" % [
					String(main.get("state")), str(_weapon().is_empty()), float(main.get("ink"))])
			if acted and String(main.get("state")) == "LOSE":
				_write_step("m1-1b-tinta-pas-buang-kalah")
				waiting_ack = true
				cur_step = "m1-1b-tinta-pas-buang-kalah"
			elif acted and phase_t > 5.0:
				print("M11B-BUANG-FAIL state=%s (harusnya LOSE)" % String(main.get("state")))
				quit()
				return true
		5:
			print("M11B-DRIVER-DONE")
			quit()
			return true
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
