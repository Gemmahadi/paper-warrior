extends Control
## Paper Warrior M1 — game utama.
## Alur: judul -> gambar pedang -> tebas 1 musuh coretan -> menang/kalah.
## Dunia beku saat menggambar (musuh diam). Timer 3 detik PER goresan.
## Tinta longgar di M1 (Ren): maks 100, garis lurus 300px ~6 tinta.

const INK_MAX := 100.0
const PLAYER_HP_MAX := 100.0
const ENEMY_HP_MAX := 30.0
const DAMAGE_SCALE := 10.0
const SLASH_DURABILITY_COST := 34.0
const ENEMY_SPEED := 42.0
const ENEMY_TOUCH_DMG := 8.0
const ENEMY_WINDUP := 0.6
const ENEMY_RECOVER := 1.2
const ENEMY_ATTACK_X := 260.0
const ENEMY_START_X := 470.0
const SLASH_TIME := 0.85  # M1.1: sapuan bertahan lebih lama (dulu 0.55)
const SLASH_HIT_AT := 0.25

const COL_PAPER := Color(0.961, 0.933, 0.851)
const COL_INK := Color(0.82, 0.24, 0.18)
const COL_GOLD := Color(0.96, 0.78, 0.32)
const COL_GOLD_D := Color(0.62, 0.45, 0.16)
const COL_DARK := Color(0.16, 0.09, 0.05)
const COL_GRAPHITE := Color(0.23, 0.23, 0.25)

var state := "TITLE"  # TITLE / FIGHT / WIN / LOSE
var ink := INK_MAX
var player_hp := PLAYER_HP_MAX
var enemy_hp := ENEMY_HP_MAX
var weapon := {}          # {points, result, durability, kind, charm, cut}
var shield_hp := 0.0
var parry_ready := false
var slashing := false
var slash_t := 0.0
var slash_hit_done := false
var win_pending := false
var weapon_broke_pending := false
var enemy_mode := "approach"  # approach / windup / recover
var enemy_timer := 0.0
var fight_time := 0.0
var lose_reason := ""

# node-node
var bg: PaperBG
var boy: BoyView
var enemy: EnemyView
var canvas: DrawCanvas
var fx: FXLayer
var ink_fill: ColorRect
var ink_label: Label
var timer_label: Label
var feedback_label: Label
var feedback_t := 0.0
var btn_tebas: Button
var btn_buang: Button
var btn_batal: Button
var title_screen: Control
var win_screen: Control
var lose_screen: Control
var win_stats_label: Label
var lose_reason_label: Label


func _ready() -> void:
	# --- latar ---
	bg = PaperBG.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	# --- anak + musuh ---
	boy = BoyView.new()
	boy.position = Vector2(40, 620)
	boy.size = Vector2(220, 300)
	add_child(boy)
	enemy = EnemyView.new()
	enemy.position = Vector2(ENEMY_START_X, 620)
	enemy.size = Vector2(220, 300)
	add_child(enemy)
	# --- kanvas gambar (di atas karakter, di bawah HUD) ---
	canvas = DrawCanvas.new()
	canvas.position = Vector2(0, 120)
	canvas.size = Vector2(720, 960)
	canvas.stroke_finished.connect(_on_stroke_finished)
	canvas.empty_ink_tapped.connect(_on_empty_ink_tapped)
	add_child(canvas)
	# --- lapisan efek ---
	fx = FXLayer.new()
	fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fx)
	# --- HUD ---
	_build_hud()
	# --- layar judul / menang / kalah ---
	_build_title_screen()
	_build_end_screens()
	_show_state()


func _build_hud() -> void:
	# label TINTA
	var ink_title := Label.new()
	ink_title.text = "TINTA"
	ink_title.position = Vector2(24, 18)
	ink_title.add_theme_font_size_override("font_size", 24)
	ink_title.add_theme_color_override("font_color", COL_DARK)
	add_child(ink_title)
	# bar tinta
	var ink_bg := ColorRect.new()
	ink_bg.position = Vector2(110, 20)
	ink_bg.size = Vector2(300, 28)
	ink_bg.color = Color(0.2, 0.2, 0.2, 0.75)
	add_child(ink_bg)
	ink_fill = ColorRect.new()
	ink_fill.position = Vector2(112, 22)
	ink_fill.size = Vector2(296, 24)
	ink_fill.color = COL_INK
	add_child(ink_fill)
	ink_label = Label.new()
	ink_label.position = Vector2(418, 18)
	ink_label.add_theme_font_size_override("font_size", 24)
	ink_label.add_theme_color_override("font_color", COL_DARK)
	add_child(ink_label)
	# stopwatch 3 detik
	timer_label = Label.new()
	timer_label.position = Vector2(560, 12)
	timer_label.size = Vector2(136, 48)
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_label.add_theme_font_size_override("font_size", 36)
	timer_label.add_theme_color_override("font_color", COL_DARK)
	add_child(timer_label)
	# teks umpan balik (di atas area gambar)
	feedback_label = Label.new()
	feedback_label.position = Vector2(24, 128)
	feedback_label.size = Vector2(672, 64)
	feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback_label.add_theme_font_size_override("font_size", 26)
	feedback_label.add_theme_color_override("font_color", Color(0.45, 0.15, 0.10))
	add_child(feedback_label)
	# label halaman di bawah
	var page := Label.new()
	page.text = "Halaman 0 — Latihan"
	page.position = Vector2(0, 1216)
	page.size = Vector2(720, 40)
	page.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page.add_theme_font_size_override("font_size", 22)
	page.add_theme_color_override("font_color", Color(0.45, 0.42, 0.36))
	add_child(page)
	# tombol TEBAS
	btn_tebas = Button.new()
	btn_tebas.text = "TEBAS!"
	btn_tebas.position = Vector2(468, 1096)
	btn_tebas.size = Vector2(228, 72)
	btn_tebas.add_theme_font_size_override("font_size", 34)
	btn_tebas.pressed.connect(_on_tebas_pressed)
	add_child(btn_tebas)
	# tombol BUANG (buang senjata)
	btn_buang = Button.new()
	btn_buang.text = "BUANG"
	btn_buang.position = Vector2(24, 1096)
	btn_buang.size = Vector2(150, 72)
	btn_buang.add_theme_font_size_override("font_size", 26)
	btn_buang.pressed.connect(_on_buang_pressed)
	add_child(btn_buang)
	# tombol BATAL (batalkan goresan yang sedang digambar)
	btn_batal = Button.new()
	btn_batal.text = "BATAL"
	btn_batal.position = Vector2(192, 1096)
	btn_batal.size = Vector2(150, 72)
	btn_batal.add_theme_font_size_override("font_size", 26)
	btn_batal.pressed.connect(_on_batal_pressed)
	add_child(btn_batal)


func _gold_button(b: Button) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = COL_GOLD
	sb.border_color = COL_GOLD_D
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(10)
	sb.content_margin_top = 6
	b.add_theme_stylebox_override("normal", sb)
	var sb2 := StyleBoxFlat.new()
	sb2.bg_color = Color(0.85, 0.65, 0.22)
	sb2.border_color = COL_GOLD_D
	sb2.set_border_width_all(3)
	sb2.set_corner_radius_all(10)
	b.add_theme_stylebox_override("pressed", sb2)
	b.add_theme_color_override("font_color", COL_DARK)


func _build_title_screen() -> void:
	title_screen = Control.new()
	title_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(title_screen)
	var panel := ColorRect.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.color = Color(0.961, 0.933, 0.851, 1.0)
	title_screen.add_child(panel)
	var title := Label.new()
	title.text = "PAPER\nWARRIOR"
	title.position = Vector2(0, 150)
	title.size = Vector2(720, 220)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 88)
	title.add_theme_color_override("font_color", COL_DARK)
	title_screen.add_child(title)
	var sub := Label.new()
	sub.text = "Apa yang lo gambar, itu senjata lo."
	sub.position = Vector2(0, 380)
	sub.size = Vector2(720, 40)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 28)
	sub.add_theme_color_override("font_color", Color(0.45, 0.15, 0.10))
	title_screen.add_child(sub)
	# anak + pensil di tengah (sketsa)
	var hero_boy := BoyView.new()
	hero_boy.show_hp_bar = false
	hero_boy.position = Vector2(250, 460)
	hero_boy.size = Vector2(220, 300)
	title_screen.add_child(hero_boy)
	var name_tag := Label.new()
	name_tag.text = "Si Anak — nama sementara"
	name_tag.position = Vector2(0, 770)
	name_tag.size = Vector2(720, 36)
	name_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_tag.add_theme_font_size_override("font_size", 24)
	name_tag.add_theme_color_override("font_color", Color(0.55, 0.52, 0.46))
	title_screen.add_child(name_tag)
	# pita judul kosong (menunggu nama anak dari Adi — sengaja dibiarkan kosong)
	var ribbon := Label.new()
	ribbon.text = "— — —"
	ribbon.position = Vector2(0, 820)
	ribbon.size = Vector2(720, 40)
	ribbon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ribbon.add_theme_font_size_override("font_size", 28)
	ribbon.add_theme_color_override("font_color", Color(0.55, 0.52, 0.46))
	title_screen.add_child(ribbon)
	var play := Button.new()
	play.text = "MAIN"
	play.position = Vector2(210, 920)
	play.size = Vector2(300, 96)
	play.add_theme_font_size_override("font_size", 44)
	_gold_button(play)
	play.pressed.connect(start_fight)
	title_screen.add_child(play)
	var proto := Label.new()
	proto.text = "M1 — prototipe"
	proto.position = Vector2(0, 1060)
	proto.size = Vector2(720, 36)
	proto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	proto.add_theme_font_size_override("font_size", 22)
	proto.add_theme_color_override("font_color", Color(0.55, 0.52, 0.46))
	title_screen.add_child(proto)

func _build_end_screens() -> void:
	win_screen = _make_end_screen("MENANG!", Color(0.25, 0.6, 0.3))
	win_stats_label = Label.new()
	win_stats_label.position = Vector2(100, 560)
	win_stats_label.size = Vector2(520, 100)
	win_stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	win_stats_label.add_theme_font_size_override("font_size", 28)
	win_stats_label.add_theme_color_override("font_color", COL_DARK)
	win_screen.add_child(win_stats_label)
	var again := Button.new()
	again.text = "MAIN LAGI"
	again.position = Vector2(210, 700)
	again.size = Vector2(300, 88)
	again.add_theme_font_size_override("font_size", 36)
	_gold_button(again)
	again.pressed.connect(start_fight)
	win_screen.add_child(again)
	lose_screen = _make_end_screen("KALAH", COL_INK)
	lose_reason_label = Label.new()
	lose_reason_label.position = Vector2(100, 560)
	lose_reason_label.size = Vector2(520, 100)
	lose_reason_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lose_reason_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lose_reason_label.add_theme_font_size_override("font_size", 28)
	lose_reason_label.add_theme_color_override("font_color", COL_DARK)
	lose_screen.add_child(lose_reason_label)
	var retry := Button.new()
	retry.text = "COBA LAGI"
	retry.position = Vector2(210, 700)
	retry.size = Vector2(300, 88)
	retry.add_theme_font_size_override("font_size", 36)
	_gold_button(retry)
	retry.pressed.connect(start_fight)
	lose_screen.add_child(retry)


func _make_end_screen(title_text: String, col: Color) -> Control:
	var sc := Control.new()
	sc.set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.1, 0.08, 0.05, 0.55)
	sc.add_child(dim)
	var panel := Panel.new()
	panel.position = Vector2(80, 420)
	panel.size = Vector2(560, 420)
	var sb := StyleBoxFlat.new()
	sb.bg_color = COL_PAPER
	sb.border_color = COL_GOLD_D
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(16)
	panel.add_theme_stylebox_override("panel", sb)
	sc.add_child(panel)
	var t := Label.new()
	t.text = title_text
	t.position = Vector2(0, 460)
	t.size = Vector2(720, 90)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 64)
	t.add_theme_color_override("font_color", col)
	sc.add_child(t)
	add_child(sc)
	return sc


func _show_state() -> void:
	title_screen.visible = state == "TITLE"
	win_screen.visible = state == "WIN"
	lose_screen.visible = state == "LOSE"
	canvas.input_enabled = state == "FIGHT"
	_refresh_buttons()


func _refresh_buttons() -> void:
	var has_weapon: bool = not weapon.is_empty()
	var is_block: bool = has_weapon and String(weapon.get("kind", "")) == "block"
	btn_tebas.disabled = state != "FIGHT" or not has_weapon or is_block or slashing
	btn_tebas.visible = state == "FIGHT"
	btn_buang.disabled = state != "FIGHT" or not has_weapon or slashing
	btn_buang.visible = state == "FIGHT"
	btn_batal.visible = state == "FIGHT" and canvas.active


func start_fight() -> void:
	state = "FIGHT"
	ink = INK_MAX
	player_hp = PLAYER_HP_MAX
	enemy_hp = ENEMY_HP_MAX
	weapon = {}
	shield_hp = 0.0
	parry_ready = false
	slashing = false
	win_pending = false
	weapon_broke_pending = false
	enemy_mode = "approach"
	enemy_timer = 0.0
	fight_time = 0.0
	lose_reason = ""
	enemy.position = Vector2(ENEMY_START_X, 620)
	enemy.hp = enemy_hp
	enemy.max_hp = ENEMY_HP_MAX
	enemy.windup = false
	enemy.flash = 0.0
	boy.hp = player_hp
	boy.max_hp = PLAYER_HP_MAX
	canvas.clear_weapon()
	canvas.cancel_stroke()
	_set_feedback("Gambar pedangmu — tebas coretan itu!", 5.0)
	_show_state()


func _set_feedback(text: String, dur: float = 3.0) -> void:
	feedback_label.text = text
	feedback_t = dur


func _on_stroke_finished(points: PackedVector2Array, cut: bool) -> void:
	if state != "FIGHT":
		return
	var result: Dictionary = PaperWarriorScoring.score_stroke(points)
	# M1.1 (Ren #2884): SEMUA goresan kepotong timer WAJIB weak.
	# Slash panjang kepotong jadi weak, busur/perisai kepotong ikut melemah x0,5.
	if cut:
		result["attack"] = float(result["attack"]) * 0.5
		result["durability"] = float(result["durability"]) * 0.5
		result["block_hp"] = float(result["block_hp"]) * 0.5
		# Bentuk tertutup tetap jadi perisai (tapi HP-nya setengah — itu
		# "melemah"-nya); selain itu kind dipaksa weak walau serangnya
		# masih di atas ambang tebas.
		if String(result["kind"]) != "block":
			result["kind"] = "weak"
		result["cut"] = true
	# tinta dari panjang ASLI yang digambar (tinta ∝ L)
	ink = maxf(0.0, ink - float(result["ink_cost"]))
	# M1.1b (Ren #2894-#2895): goresan terakhir yang menghabiskan tinta
	# persis TIDAK langsung kalah — senjata TETAP JADI dan bisa dipakai.
	# Alasannya: pemain tidak lihat pratinjau biaya tinta saat gambar,
	# jadi kalah di titik itu terasa bug, bukan kalah yang adil. KALAH baru
	# saat senjata/perisai ini hilang (patah/dibuang/pecah) dan tinta 0 —
	# itu ditutup _check_ink_lose di jalur patah/BUANG/pecah + jaring
	# pengaman di _process. (M1.1 dulu kalah di sini sebelum weapon terisi.)
	if ink <= 0.01:
		print("INK-EDGE-M11B ink=0.00 weapon TETAP JADI (kalah ditunda sampai senjata hilang)")
	# gambar baru menggantikan senjata lama (termasuk perisai)
	shield_hp = 0.0
	parry_ready = false
	var kind: String = result["kind"]
	var charm: String = result["charm"]
	weapon = {"points": points, "result": result,
		"durability": float(result["durability"]), "kind": kind, "charm": charm, "cut": cut}
	canvas.set_weapon(points, kind, charm)
	if kind == "block":
		shield_hp = float(result["block_hp"])
	if charm == "parry":
		parry_ready = true
	# Umpan balik: describe() sudah menangani beda pendek vs goyah (M1.1)
	# dan pesan kepotong timer; "(kepotong timer!)" ditambahkan hanya untuk
	# parry karena describe belum menyebut timer di kasus itu (blok sudah).
	var msg: String = PaperWarriorScoring.describe(result)
	if cut and charm == "parry":
		msg += " (kepotong timer!)"
	_set_feedback(msg, 3.5)
	_refresh_buttons()


func _on_tebas_pressed() -> void:
	if state != "FIGHT" or weapon.is_empty() or slashing:
		return
	if String(weapon.get("kind", "")) == "block":
		return
	slashing = true
	slash_t = 0.0
	slash_hit_done = false
	# senjata (koordinat lokal kanvas -> global layar)
	var pts: PackedVector2Array = weapon["points"]
	var gpts := PackedVector2Array()
	for p in pts:
		gpts.append(p + canvas.position)
	var boy_pos := Vector2(150, 800)
	var enemy_pos := Vector2(enemy.position.x + 110, enemy.position.y + 150)
	fx.play_slash(gpts, boy_pos, enemy_pos)
	_refresh_buttons()


func _on_buang_pressed() -> void:
	if state != "FIGHT" or weapon.is_empty():
		return
	weapon = {}
	shield_hp = 0.0
	parry_ready = false
	canvas.clear_weapon()
	_set_feedback("Senjata dibuang. Gambar lagi!", 2.5)
	_refresh_buttons()
	# M1.1: buang senjata terakhir saat tinta 0 = kalah (tidak bisa gambar lagi).
	_check_ink_lose()


func _on_batal_pressed() -> void:
	canvas.cancel_stroke()
	_set_feedback("Goresan dibatalkan — tidak makan tinta.", 2.0)
	_refresh_buttons()


func _win() -> void:
	if state != "FIGHT":
		return
	state = "WIN"
	var stars := 1
	if player_hp >= 80.0:
		stars = 3
	elif player_hp >= 50.0:
		stars = 2
	var star_text := ""
	for i in range(stars):
		star_text += "★"
	win_stats_label.text = "%s\nWaktu %.0f detik — nyawa tersisa %d" % [star_text, fight_time, int(player_hp)]
	_show_state()


func _lose(reason: String) -> void:
	if state != "FIGHT":
		return
	state = "LOSE"
	lose_reason = reason
	lose_reason_label.text = reason
	_show_state()


func _process(delta: float) -> void:
	# umpan balik memudar
	if feedback_t > 0.0:
		feedback_t -= delta
		if feedback_t <= 0.0:
			feedback_label.text = ""
	# HUD
	ink_fill.size.x = 296.0 * clampf(ink / INK_MAX, 0.0, 1.0)
	ink_label.text = "%d" % int(ink)
	# M1.1: tinta 0 = tidak bisa gambar senjata baru (kanvas dikunci).
	# Senjata yang sudah ada tetap bisa dipakai (tebas tidak butuh tinta).
	canvas.input_enabled = state == "FIGHT" and ink > 0.01
	canvas.ink_empty = ink <= 0.01
	if canvas.active:
		timer_label.text = "%.1f" % maxf(canvas.stroke_time_left, 0.0)
		timer_label.add_theme_color_override("font_color", COL_INK if canvas.stroke_time_left < 1.0 else COL_DARK)
	else:
		timer_label.text = "3.0"
		timer_label.add_theme_color_override("font_color", COL_DARK)
	_refresh_buttons()
	if state != "FIGHT":
		return
	fight_time += delta
	# --- animasi tebasan ---
	if slashing:
		slash_t += delta
		if not slash_hit_done and slash_t >= SLASH_HIT_AT:
			slash_hit_done = true
			_apply_slash_hit()
		if slash_t >= SLASH_TIME:
			slashing = false
			if weapon_broke_pending:
				weapon_broke_pending = false
				weapon = {}
				canvas.clear_weapon()
				_set_feedback("Pedangmu patah! Gambar lagi.", 3.0)
			_refresh_buttons()
			if win_pending:
				win_pending = false
				_win()
			# M1.1: senjata patah saat tinta 0 = kalah (cek sesudah menang,
			# supaya tebasan yang membunuh musuh tetap menang).
			_check_ink_lose()
		return
	# M1.1b: tinta habis + tanpa senjata/perisai = kalah (jaring pengaman;
	# jalur utamanya di senjata patah / BUANG / pecah perisai — BUKAN lagi
	# di goresan terakhir, yang senjatanya tetap jadi). Tidak jalan saat
	# sedang menggambar/tebas.
	if ink <= 0.01 and weapon.is_empty() and shield_hp <= 0.0 and not canvas.active:
		_lose("Tintamu habis — tidak bisa gambar lagi!")
		return
	# --- dunia beku saat menggambar ---
	if canvas.active:
		return
	# --- AI musuh ---
	if enemy_mode == "approach":
		if enemy.position.x > ENEMY_ATTACK_X:
			enemy.position.x = maxf(ENEMY_ATTACK_X, enemy.position.x - ENEMY_SPEED * delta)
		else:
			enemy_mode = "windup"
			enemy_timer = ENEMY_WINDUP
			enemy.windup = true
	elif enemy_mode == "windup":
		enemy_timer -= delta
		if enemy_timer <= 0.0:
			enemy.windup = false
			_enemy_hit()
			enemy_mode = "recover"
			enemy_timer = ENEMY_RECOVER
	elif enemy_mode == "recover":
		enemy_timer -= delta
		if enemy_timer <= 0.0:
			enemy_mode = "approach"


func _apply_slash_hit() -> void:
	if weapon.is_empty():
		return
	var result: Dictionary = weapon["result"]
	var dmg := int(round(float(result["attack"]) * DAMAGE_SCALE))
	enemy_hp = maxf(0.0, enemy_hp - float(dmg))
	enemy.hp = enemy_hp
	enemy.flash = 1.0
	enemy.play_hit()  # M1.1: musuh terpental/goyang saat kena tebas
	fx.add_floater(Vector2(enemy.position.x + 50, enemy.position.y + 60), "-%d" % dmg, COL_INK)
	weapon["durability"] = float(weapon["durability"]) - SLASH_DURABILITY_COST
	if float(weapon["durability"]) <= 0.0:
		weapon_broke_pending = true
	if enemy_hp <= 0.0:
		win_pending = true


func _enemy_hit() -> void:
	if state != "FIGHT":
		return
	var dmg := ENEMY_TOUCH_DMG
	if shield_hp > 0.0:
		shield_hp = maxf(0.0, shield_hp - dmg)
		fx.add_floater(Vector2(150, 640), "Diserap!", Color(0.25, 0.5, 0.9))
		_set_feedback("Perisaimu menahan serangan! (sisa %d)" % int(shield_hp), 2.0)
		if shield_hp <= 0.0:
			weapon = {}
			canvas.clear_weapon()
			# M1.1: perisai pecah saat tinta 0 = kalah.
			_check_ink_lose()
		return
	if parry_ready and String(weapon.get("charm", "")) == "parry":
		parry_ready = false
		weapon["charm"] = ""
		enemy_hp = maxf(0.0, enemy_hp - 5.0)
		enemy.hp = enemy_hp
		enemy.flash = 1.0
		fx.add_floater(Vector2(enemy.position.x + 50, enemy.position.y + 60), "DITANGKIS! -5", COL_GOLD)
		_set_feedback("DITANGKIS! Pedang melengkungmu menangkis serangan.", 2.5)
		if enemy_hp <= 0.0:
			_win()
		return
	player_hp = maxf(0.0, player_hp - dmg)
	boy.hp = player_hp
	boy.hurt_flash = 1.0
	fx.add_floater(Vector2(110, 640), "-%d" % int(dmg), COL_INK)
	if player_hp <= 0.0:
		_lose("Coretan itu mengalahkanmu — gambar pedang yang lebih bagus!")


# M1.1: tinta habis + tanpa senjata/perisai = kalah. Dipanggil setiap kali
# pemain berakhir tanpa senjata (senjata patah, BUANG, perisai pecah) +
# jaring pengaman di _process. M1.1b: goresan terakhir yang menghabiskan
# tinta TIDAK memanggil ini — senjatanya tetap jadi dulu.
func _check_ink_lose() -> void:
	if state == "FIGHT" and ink <= 0.01 and weapon.is_empty() and shield_hp <= 0.0:
		_lose("Tintamu habis — tidak bisa gambar lagi!")


# M1.1: pemain mengetuk kanvas saat tinta 0 (kanvas dikunci).
func _on_empty_ink_tapped() -> void:
	_set_feedback("Tinta habis! Tidak bisa gambar senjata baru.", 2.5)


# --- bantuan debug buat driver tes (tanpa event input sintetis) ---
func debug_draw_stroke(points: PackedVector2Array) -> void:
	_on_stroke_finished(points, false)


func debug_set_player_hp(v: float) -> void:
	player_hp = v
	boy.hp = v


func debug_set_ink(v: float) -> void:
	ink = v
