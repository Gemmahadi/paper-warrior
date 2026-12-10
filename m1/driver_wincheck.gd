extends SceneTree
## Driver cek-menang sekali-pakai M1.1c: dua garis lurus + dua tebasan
## harus WIN (musuh 30 HP, -28 per tebas). Print state, lalu quit.

var main: Node
var t := 0.0
var phase := 0
var phase_t := 0.0
var acted := false


func _initialize() -> void:
	var ps: PackedScene = load("res://main.tscn")
	main = ps.instantiate()
	root.add_child(main)


func _straight_line() -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(31):
		pts.append(Vector2(150.0 + float(i) * 10.0, 400.0))
	return pts


func _next(p: int) -> void:
	phase = p
	phase_t = 0.0
	acted = false


func _process(dt: float) -> bool:
	t += dt
	phase_t += dt
	match phase:
		0:
			if phase_t >= 1.0:
				main.start_fight()
				_next(1)
		1:
			if phase_t >= 0.5 and not acted:
				acted = true
				main.debug_draw_stroke(_straight_line())
				main._on_tebas_pressed()
			if acted and not bool(main.get("slashing")) and phase_t > 0.5:
				print("WINCHECK-SLASH1 enemy_hp=%.1f state=%s" % [
					float(main.get("enemy_hp")), String(main.get("state"))])
				_next(2)
			elif acted and phase_t > 5.0:
				print("WINCHECK-TIMEOUT1")
				quit()
				return true
		2:
			if phase_t >= 0.5 and not acted:
				acted = true
				main.debug_draw_stroke(_straight_line())
				main._on_tebas_pressed()
			if acted and not bool(main.get("slashing")) and phase_t > 0.5:
				print("WINCHECK-SLASH2 enemy_hp=%.1f state=%s" % [
					float(main.get("enemy_hp")), String(main.get("state"))])
				_next(3)
			elif acted and phase_t > 5.0:
				print("WINCHECK-TIMEOUT2")
				quit()
				return true
		3:
			if String(main.get("state")) == "WIN":
				print("WINCHECK state=WIN player_hp=%.1f" % float(main.get("player_hp")))
				quit()
				return true
			if phase_t > 3.0:
				print("WINCHECK-FAIL state=%s enemy_hp=%.1f" % [
					String(main.get("state")), float(main.get("enemy_hp"))])
				quit()
				return true
	return false
