extends SceneTree
## Driver tes 2 — jalur blok (lingkaran) + parry (busur) di dalam game.
## Fase 1: gambar lingkaran -> perisai, tunggu musuh mukul perisai.
## Fase 2: restart, gambar busur -> parry, tunggu musuh mukul & ketangkis.

var main: Node
var t := 0.0
var phase := 0
var phase_t := 0.0
var waiting_ack := false
var cur_step := ""
var shield_before := 0.0
var parry_armed := false

const STEP_FILE := "/home/hatch/workspace/paper-warrior/m1/shots/step2.txt"
const ACK_FILE := "/home/hatch/workspace/paper-warrior/m1/shots/ack2.txt"


func _initialize() -> void:
	var ps: PackedScene = load("res://main.tscn")
	main = ps.instantiate()
	root.add_child(main)


func _circle() -> PackedVector2Array:
	var pts := PackedVector2Array()
	var center := Vector2(300.0, 420.0)
	for i in range(17):
		var a := deg_to_rad(float(i) * 22.5)
		pts.append(center + Vector2(cos(a), sin(a)) * 60.0)
	return pts


func _arc() -> PackedVector2Array:
	var pts := PackedVector2Array()
	var center := Vector2(300.0, 500.0)
	for i in range(21):
		var a := deg_to_rad(-90.0 + float(i) * 6.0)
		pts.append(center + Vector2(cos(a), sin(a)) * 150.0)
	return pts


func _process(dt: float) -> bool:
	t += dt
	phase_t += dt
	if waiting_ack:
		if _read_file(ACK_FILE) == cur_step:
			waiting_ack = false
			phase += 1
			phase_t = 0.0
		return false
	match phase:
		0:
			if phase_t >= 1.0:
				main.start_fight()
				phase = 1
				phase_t = 0.0
		1:
			if phase_t >= 2.0:
				main.debug_draw_stroke(_circle())
				shield_before = float(main.get("shield_hp"))
				print("BLOCK shield_hp=%.1f kind=%s" % [shield_before, String(Dictionary(main.get("weapon")).get("kind", "?"))])
				_write_step("block")
				waiting_ack = true
				cur_step = "block"
		2:
			# tunggu perisai menyerap satu pukulan (shield_hp turun)
			if float(main.get("shield_hp")) < shield_before - 0.5:
				print("BLOCK-HIT shield_hp=%.1f (sebelum %.1f)" % [float(main.get("shield_hp")), shield_before])
				_write_step("block-hit")
				waiting_ack = true
				cur_step = "block-hit"
			elif phase_t > 25.0:
				print("BLOCK-HIT TIMEOUT shield_hp=%.1f" % float(main.get("shield_hp")))
				quit()
				return true
		3:
			if phase_t >= 1.0:
				main.start_fight()
				phase = 4
				phase_t = 0.0
		4:
			if phase_t >= 2.0:
				main.debug_draw_stroke(_arc())
				var w: Dictionary = main.get("weapon")
				print("PARRY kind=%s charm=%s" % [String(w.get("kind", "?")), String(w.get("charm", "?"))])
				parry_armed = true
				phase = 5
				phase_t = 0.0
		5:
			# tunggu parry kepakai (parry_ready false lagi + musuh kena -5)
			if parry_armed and not bool(main.get("parry_ready")) and float(main.get("enemy_hp")) < 30.0:
				print("PARRY-USED enemy_hp=%.1f player_hp=%.1f" % [float(main.get("enemy_hp")), float(main.get("player_hp"))])
				_write_step("parry")
				waiting_ack = true
				cur_step = "parry"
				parry_armed = false
			elif phase_t > 25.0:
				print("PARRY TIMEOUT parry_ready=%s enemy_hp=%.1f player_hp=%.1f" % [str(bool(main.get("parry_ready"))), float(main.get("enemy_hp")), float(main.get("player_hp"))])
				quit()
				return true
		6:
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
