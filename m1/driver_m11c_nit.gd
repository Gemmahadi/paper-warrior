extends SceneTree
## Driver tes M1.1c — koreksi konsep Adi (10 Des 07:21): TIDAK ADA kalah
## karena tinta habis. Tinta 0 = kanvas terkunci (tidak bisa gambar baru);
## senjata yang ada tetap dipakai; kalah HANYA kalau diserang monster
## sampai HP 0 (mati). Main pakai method scene langsung (tanpa input
## sintetis). Tulis step5.txt, capturer jepret, ack5.txt buat lanjut.

var main: Node
var t := 0.0
var phase := 0
var phase_t := 0.0
var waiting_ack := false
var cur_step := ""
var acted := false

const STEP_FILE := "/home/hatch/workspace/paper-warrior/m1/shots/step5.txt"
const ACK_FILE := "/home/hatch/workspace/paper-warrior/m1/shots/ack5.txt"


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
			# tinta diset persis biaya garis 300 px, lalu gambar
			if phase_t >= 0.5 and not acted:
				acted = true
				var cost := float(PaperWarriorScoring.score_stroke(_straight_line())["ink_cost"])
				main.debug_set_ink(cost)
				main.debug_draw_stroke(_straight_line())
				var w: Dictionary = _weapon()
				print("M11C-EDGE cost=%.2f ink=%.2f state=%s weapon_empty=%s kind=%s attack=%.2f" % [
					cost, float(main.get("ink")), String(main.get("state")), str(w.is_empty()),
					String(w.get("kind", "?")),
					float(Dictionary(w.get("result", {})).get("attack", 0.0))])
				_next(2)
		2:
			# verifikasi: FIGHT (bukan LOSE), senjata ada, tinta 0,
			# kanvas terkunci (ketuk -> "Tinta habis!"), TEBAS! aktif
			if phase_t >= 0.5 and not acted:
				acted = true
				var st := String(main.get("state"))
				if st == "LOSE":
					print("M11C-FAIL senjata terbentuk langsung KALAH — jalur kalah-tinta masih aktif!")
					quit()
					return true
				main.get("canvas").begin_stroke(Vector2(200.0, 400.0))
				print("M11C-CASE-A state=%s weapon_empty=%s ink=%.2f canvas_locked=%s canvas_active=%s tebas_disabled=%s feedback=[%s]" % [
					st, str(_weapon().is_empty()), float(main.get("ink")),
					str(not bool(main.get("canvas").input_enabled)),
					str(bool(main.get("canvas").active)),
					str(bool(main.get("btn_tebas").disabled)), _feedback()])
				_write_step("m1-1c-tinta-pas-senjata-nitfix")
				waiting_ack = true
				cur_step = "m1-1c-tinta-pas-senjata-nitfix"
		3:
			# kasus (b): senjata terakhir dipertahankan saat tinta 0 ->
			# TEBAS! tetap jalan, musuh harus kena -28
			if phase_t >= 0.5 and not acted:
				acted = true
				main._on_tebas_pressed()
				print("M11C-TEBAS slashing=%s" % str(bool(main.get("slashing"))))
			if acted and not bool(main.get("slashing")) and phase_t > 0.5:
				var w: Dictionary = _weapon()
				print("M11C-TEBAS-DONE enemy_hp=%.1f durability=%.1f state=%s" % [
					float(main.get("enemy_hp")), float(w.get("durability", -1.0)),
					String(main.get("state"))])
				_next(4)
			elif acted and phase_t > 5.0:
				print("M11C-TEBAS-TIMEOUT")
				quit()
				return true
		4:
			# kasus (a): BUANG senjata terakhir saat tinta 0 -> TIDAK KALAH
			if phase_t >= 0.5 and not acted:
				acted = true
				main._on_buang_pressed()
				print("M11C-BUANG state=%s weapon_empty=%s ink=%.2f feedback=[%s]" % [
					String(main.get("state")), str(_weapon().is_empty()),
					float(main.get("ink")), _feedback()])
			if acted and phase_t >= 1.0:
				if String(main.get("state")) == "LOSE":
					print("M11C-BUANG-FAIL BUANG saat tinta 0 masih KALAH!")
					quit()
					return true
				_write_step("m1-1c-buang-tinta0-tidak-kalah-nitfix")
				waiting_ack = true
				cur_step = "m1-1c-buang-tinta0-tidak-kalah-nitfix"
		5:
			# biarkan musuh menyerang sampai HP 0 -> KALAH karena MATI
			# (HP diset 5 seperti tes kalah M1 — satu pukulan musuh = 8 dmg)
			if phase_t >= 0.5 and not acted:
				acted = true
				main.debug_set_player_hp(5.0)
				print("M11C-HP-SET player_hp=%.1f (tunggu pukulan musuh)" % float(main.get("player_hp")))
			if acted and String(main.get("state")) == "LOSE":
				print("M11C-DEATH state=%s lose_reason=[%s]" % [
					String(main.get("state")), String(main.get("lose_reason"))])
				_write_step("m1-1c-mati-hp0-kalah-nitfix")
				waiting_ack = true
				cur_step = "m1-1c-mati-hp0-kalah-nitfix"
			elif acted and phase_t > 30.0:
				print("M11C-DEATH-TIMEOUT state=%s player_hp=%.1f" % [
					String(main.get("state")), float(main.get("player_hp"))])
				quit()
				return true
		6:
			print("M11C-DRIVER-DONE")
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
