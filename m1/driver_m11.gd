extends SceneTree
## Driver tes M1.1 — tinta pembatas, timer-cut wajib weak, feedback pendek
## vs goyah, tebasan terasa. Main pakai method scene langsung (tanpa input
## sintetis). Tulis step3.txt, capturer jepret, ack3.txt buat lanjut.

var main: Node
var t := 0.0
var phase := 0
var phase_t := 0.0
var waiting_ack := false
var cur_step := ""
var acted := false

const STEP_FILE := "/home/hatch/workspace/paper-warrior/m1/shots/step3.txt"
const ACK_FILE := "/home/hatch/workspace/paper-warrior/m1/shots/ack3.txt"


func _initialize() -> void:
	var ps: PackedScene = load("res://main.tscn")
	main = ps.instantiate()
	root.add_child(main)


func _straight_line() -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(31):
		pts.append(Vector2(150.0 + float(i) * 10.0, 400.0))
	return pts


func _short_line() -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(16):
		pts.append(Vector2(150.0 + float(i) * 10.0, 400.0))
	return pts


func _zigzag() -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(31):
		var y := 400.0 + (25.0 if i % 2 == 0 else -25.0)
		pts.append(Vector2(150.0 + float(i) * 10.0, y))
	return pts


func _arc() -> PackedVector2Array:
	var pts := PackedVector2Array()
	var center := Vector2(300.0, 500.0)
	for i in range(21):
		var a := deg_to_rad(-90.0 + float(i) * 6.0)
		pts.append(center + Vector2(cos(a), sin(a)) * 150.0)
	return pts


func _circle() -> PackedVector2Array:
	var pts := PackedVector2Array()
	var center := Vector2(300.0, 420.0)
	for i in range(17):
		var a := deg_to_rad(float(i) * 22.5)
		pts.append(center + Vector2(cos(a), sin(a)) * 60.0)
	return pts


func _feedback() -> String:
	return String(main.get("feedback_label").text)


func _weapon() -> Dictionary:
	return Dictionary(main.get("weapon"))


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
			# tinta-habis: gambar senjata dulu, lalu tinta diset 0
			if phase_t >= 1.0:
				main.debug_draw_stroke(_straight_line())
				var w: Dictionary = _weapon()
				print("INK-SETUP weapon kind=%s attack=%.2f ink=%.1f" % [
					String(w.get("kind", "?")),
					float(Dictionary(w.get("result", {})).get("attack", 0.0)),
					float(main.get("ink"))])
				main.debug_set_ink(0.0)
				_next(2)
		2:
			if phase_t >= 0.5 and not acted:
				acted = true
				main.get("canvas").begin_stroke(Vector2(200.0, 400.0))
				print("INK-BLOCK active=%s ink=%.1f feedback=[%s]" % [
					str(bool(main.get("canvas").active)), float(main.get("ink")), _feedback()])
				_write_step("m1-1-tinta-habis")
				waiting_ack = true
				cur_step = "m1-1-tinta-habis"
		3:
			# buang senjata terakhir saat tinta 0 -> harus KALAH
			if phase_t >= 0.5 and not acted:
				acted = true
				main._on_buang_pressed()
				print("INK-BUANG state=%s" % String(main.get("state")))
			if String(main.get("state")) == "LOSE" and acted:
				_write_step("m1-1-tinta-habis-kalah")
				waiting_ack = true
				cur_step = "m1-1-tinta-habis-kalah"
			elif acted and phase_t > 5.0:
				print("INK-BUANG-FAIL state=%s (harusnya LOSE)" % String(main.get("state")))
				quit()
				return true
		4:
			# kasus tepi: goresan terakhir menghabiskan tinta persis
			if phase_t >= 0.5 and not acted:
				acted = true
				main.start_fight()
				var cost := float(PaperWarriorScoring.score_stroke(_straight_line())["ink_cost"])
				main.debug_set_ink(cost)
				main.debug_draw_stroke(_straight_line())
				print("INK-EDGE cost=%.2f ink=%.2f state=%s weapon_empty=%s" % [
					cost, float(main.get("ink")), String(main.get("state")), str(_weapon().is_empty())])
			# PENTING: cek LOSE hanya sesudah acted — state LOSE dari fase 3
			# (kalah tinta-habis) masih nempel saat fase 4 mulai.
			if acted and String(main.get("state")) == "LOSE":
				_write_step("m1-1-tinta-pas")
				waiting_ack = true
				cur_step = "m1-1-tinta-pas"
			elif acted and phase_t > 5.0:
				print("INK-EDGE-FAIL state=%s (harusnya LOSE)" % String(main.get("state")))
				quit()
				return true
		5:
			if phase_t >= 0.5:
				main.start_fight()
				main.get("canvas").debug_begin_stroke(_straight_line())
				_next(6)
		6:
			# tunggu timer 3 dtk habis sendiri (cut end-to-end beneran)
			if not _weapon().is_empty():
				var r: Dictionary = Dictionary(_weapon().get("result", {}))
				print("CUT-SLASH attack=%.2f kind=%s durability=%.1f cut=%s feedback=[%s]" % [
					float(r.get("attack", 0.0)), String(_weapon().get("kind", "?")),
					float(r.get("durability", 0.0)), str(bool(_weapon().get("cut", false))), _feedback()])
				_write_step("m1-1-cut-slash-weak")
				waiting_ack = true
				cur_step = "m1-1-cut-slash-weak"
			elif phase_t > 6.0:
				print("CUT-SLASH-TIMEOUT weapon kosong")
				quit()
				return true
		7:
			if phase_t >= 0.5:
				main.start_fight()
				main.get("canvas").debug_begin_stroke(_arc())
				_next(8)
		8:
			if not _weapon().is_empty():
				var r: Dictionary = Dictionary(_weapon().get("result", {}))
				print("CUT-ARC attack=%.2f kind=%s charm=%s durability=%.1f feedback=[%s]" % [
					float(r.get("attack", 0.0)), String(_weapon().get("kind", "?")),
					String(_weapon().get("charm", "?")), float(r.get("durability", 0.0)), _feedback()])
				_write_step("m1-1-cut-arc")
				waiting_ack = true
				cur_step = "m1-1-cut-arc"
			elif phase_t > 6.0:
				print("CUT-ARC-TIMEOUT weapon kosong")
				quit()
				return true
		9:
			if phase_t >= 0.5:
				main.start_fight()
				main.get("canvas").debug_begin_stroke(_circle())
				_next(10)
		10:
			if not _weapon().is_empty():
				var r: Dictionary = Dictionary(_weapon().get("result", {}))
				print("CUT-SHIELD kind=%s block_hp=%.1f shield_hp=%.1f feedback=[%s]" % [
					String(_weapon().get("kind", "?")), float(r.get("block_hp", 0.0)),
					float(main.get("shield_hp")), _feedback()])
				_write_step("m1-1-cut-shield")
				waiting_ack = true
				cur_step = "m1-1-cut-shield"
			elif phase_t > 6.0:
				print("CUT-SHIELD-TIMEOUT weapon kosong")
				quit()
				return true
		11:
			if phase_t >= 0.5:
				main.start_fight()
				main.debug_draw_stroke(_short_line())
				print("FEEDBACK-PENDEK [%s]" % _feedback())
				_write_step("m1-1-feedback-pendek")
				waiting_ack = true
				cur_step = "m1-1-feedback-pendek"
		12:
			if phase_t >= 0.5:
				main.start_fight()
				main.debug_draw_stroke(_zigzag())
				print("FEEDBACK-GOYAH [%s]" % _feedback())
				_write_step("m1-1-feedback-goyah")
				waiting_ack = true
				cur_step = "m1-1-feedback-goyah"
		13:
			if phase_t >= 0.5:
				main.start_fight()
				main.debug_draw_stroke(_straight_line())
				main._on_tebas_pressed()
				_next(14)
		14:
			# jepret sedini mungkin saat tebasan mulai (sapuan + knockback
			# masih jalan; capture tidur 0,15 dtk jadi jepretan ~0,4 dtk
			# sesudah tebas ditekan).
			if bool(main.get("slashing")):
				_write_step("m1-1-tebas-kena")
				waiting_ack = true
				cur_step = "m1-1-tebas-kena"
			elif phase_t > 3.0:
				print("TEBAS-TIMEOUT slashing=%s" % str(bool(main.get("slashing"))))
				quit()
				return true
		15:
			if not bool(main.get("slashing")):
				print("TEBAS-SESUDAH enemy_hp=%.1f knock_t=%.2f" % [
					float(main.get("enemy_hp")), float(main.get("enemy").knock_t)])
				_write_step("m1-1-tebas-sesudah")
				waiting_ack = true
				cur_step = "m1-1-tebas-sesudah"
			elif phase_t > 3.0:
				print("TEBAS-SESUDAH-TIMEOUT")
				quit()
				return true
		16:
			print("M11-DRIVER-DONE")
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
