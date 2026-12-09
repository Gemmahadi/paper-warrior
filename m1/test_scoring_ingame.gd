extends SceneTree
## Tes scoring v2.2 di dalam proyek M1 (headless, tanpa grafis).
## Membuktikan file scoring di proyek ini memberi angka terverifikasi.

func _initialize() -> void:
	var cases := {
		"lurus 300px": PaperWarriorScoring.test_line_straight(),
		"zigzag": PaperWarriorScoring.test_line_wobbly(),
		"busur": PaperWarriorScoring.test_arc(),
		"lingkaran": PaperWarriorScoring.test_circle(),
		"bolak-balik": PaperWarriorScoring.test_back_forth(),
	}
	for name in cases:
		var r: Dictionary = PaperWarriorScoring.score_stroke(cases[name])
		print("CASE %s | attack=%.2f durability=%.1f kind=%s charm=%s closed=%s block_hp=%d ink=%.1f | %s" % [
			name, float(r["attack"]), float(r["durability"]), String(r["kind"]),
			String(r["charm"]), str(bool(r["closed"])), int(r["block_hp"]),
			float(r["ink_cost"]), PaperWarriorScoring.describe(r)])
	quit()
