# paper_warrior_scoring.gd — Penilaian gambar Paper Warrior (M1) — v2.2
#
# ATURAN KUNCI: game TIDAK PERNAH menebak bentuk.
# Tidak ada pengenalan "ini tank / ini pedang". Yang diukur cuma GEOMETRI
# garisnya (panjang, lurus, goyah, runcing, tertutup). "Tank", "pedang",
# "heli" itu LABEL pemain — efeknya datang dari garisnya, bukan dari
# namanya. Jauh lebih murah daripada recognizer bentuk, dan tetap sesuai
# pitch: "apa yang lo gambar, itu senjata lo."
#
# v2.2 — satu baris fix dari koreksi review 8 Des 15:38 (angka ~1.05 yang
# disebut di review v2.1 itu SALAH — dihitung dari titik SEBELUM smoothing,
# padahal S/R dihitung dari titik yang sudah di-smooth; smoothing 3 titik
# ngeratain zigzag, amplitudo 25 -> ~8, jadi zigzag sebenarnya 2.40, bukan
# 1.05):
#   GOYAH NGURANGIN SERANG, BUKAN CUMA AWET. Zigzag 2.40 itu 85% dari pedang
#   lurus 2.81, jadi kind-nya masih "slash" — kurang sesuai aturan kunci
#   "coretan = lemah". Fix: attack *= (1 - J). Hasilnya zigzag ~0.93 (di
#   bawah ambang tebas 1.5, kind weak). Garis lurus (J = 0) tidak berubah,
#   busur turun tipis ke ~2.0, jitter jari 1.5px praktis tidak kena (J ~0.01).
#
# v2.1 — dua patch dari review 8 Des 15:29 (angka dicek Claude lewat port
# Python; v2 udah bener di hampir semua: zigzag 2.40 di bawah lurus 2.81,
# busur kena parry, jitter 1.5px masih awet ~99):
#   1) TERTUTUP BUTUH KEPADATAN, BUKAN CUMA LUAS. Garis 300px dibalikin dengan
#      selisih 3px dapat luas ~378-900px² (di atas ambang luas) -> v2 sempat
#      jadi blok kecil HP ~7. v2.1: tertutup butuh luas/panjang² >= 0.02.
#      Lingkaran 0.08, kotak 0.06, garis bolak-balik ~0.003 -> ketolak.
#   2) PARRY DIBATASI KE GOYAH SEDANG. Zigzag ekstrem awetnya 2.6 (lolos
#      syarat awet > 0) dan sempat dapat pesan "bisa menangkis" padahal itu
#      coretan kusut. v2.1: parry cuma kalau J < 0.25. Gelombang halus
#      (J ~0.15) dan busur tetap parry; zigzag jatuh ke pesan "coretan goyah".
#      Pesan feedback juga dibetulin: pesan "pedang lurus" cuma kalau S > 0.92,
#      kalau tidak, coretan goyah dapat pesan goyah walau serangnya >= ambang.
#
# v2 — perbaikan dari review 8 Des 15:24 (angka dicek Claude lewat port
# Python, cocok persis sama hasil jalan Godot v1: lurus 3.0/100/6,
# zigzag 5.6/2/30.6):
#   1) SERANG PAKAI TALI BUSUR, BUKAN PANJANG JALUR. v1: serang = L x S x (1+R).
#      Zigzag jalurnya 5x lipat + R tinggi -> serang 5.6, ngalahin pedang lurus
#      3.0. Itu BUG, bukan trade-off: aturan kunci bilang garis lurus = kuat,
#      coretan = lemah. v2: serang = tali_busur x S x (1+R). Tali busur zigzag
#      sama dengan pedang lurus (300px), tapi S-nya kecil -> serang jatuh
#      di bawah pedang lurus. Coretan tetap lemah + rapuh + tinta mahal.
#   2) PARRY KETRIGGER PEDANG BENGKOK, BUKAN CUMA ZIGZAG EKSTREM. v1: parry
#      butuh goyah tinggi + bengkok — busur halus (S 0.90, J 0.01) nggak kena,
#      padahal "pedang bengkok bisa menangkis" itu inti pesona gambar jelek.
#      v2: parry kalau garisnya BENGKOK (S <= 0.92), J berapapun. Lurus = serang,
#      bengkok = menangkis. Itu trade-off yang kebaca pemain.
#   3) TERTUTUP BUTUH LUAS. v1: garis bolak-balik (balik ke titik awal, luas 0)
#      kebaca tertutup -> jadi blok HP 0. v2: tertutup cuma kalau luasnya di
#      atas ambang minimum.
#   4) SEMUA UKURAN DINORMALISASI. v1: semua dalam piksel -> kekuatan beda
#      antar resolusi HP. v2: panjang/luas dibagi ukuran referensi (tinggi
#      area gambar, default 1280) -> angka sama di HP manapun.
#   5) SMOOTHING DIPAKAI LAGI, TAPI BENAR. v1 sempat buang smoothing karena
#      geser titik ujung -> kotak kebaca tidak tertutup. v2: tertutup + luas
#      dihitung dari titik resample yang BELUM di-smooth; S/J/R dihitung dari
#      titik yang di-smooth (ujung dipertahankan, tidak digeser).
#
# Rumus v2.1 (semua dari titik-titik sentuhan, ternormalisasi):
#   L (panjang)  = total panjang jalur goresan. Basis biaya tinta (tinta ∝ L).
#   S (lurus)    = tali busur / panjang jalur (0..1).
#   J (goyah)    = rata-rata perubahan arah antar segmen (0..1).
#   R (runcing)  = ketajaman belokan di ujung goresan (0..1). Nambah damage tusuk.
#   C (tertutup) = jarak awal-akhir kecil dibanding L DAN luas di atas ambang
#                  DAN kepadatan (luas/panjang²) di atas ambang. Luas jadi HP
#                  blok / perisai.
#   Kekuatan   ~= tali_busur x S x (1 + R) x (1 - J)
#   Daya tahan ~= S x (1 - J)
#   Gambar tertutup -> jalur blok, HP dari luas.
#
# Pesona gambar jelek (SATU aturan): garis BENGKOK dan goyahnya SEDANG ->
# pedang melengkung bisa MENANGKIS (parry). Bukan hukuman melulu.
#
# CATATAN REFERENCE_PX: default 1280 cuma benar kalau project pakai stretch
# mode canvas_items dengan base 720x1280. Kalau tidak, kirim tinggi area
# gambar yang sebenarnya ke score_stroke/score_drawing.
#
# SEMUA koefisien di bawah ini angka TUNING, jangan dikunci dulu.
# Dipakai M1 buat ngetes: apakah menggambar itu seru dan adil.

class_name PaperWarriorScoring
extends RefCounted

# --- Angka tuning (boleh diubah, jangan dikunci dulu) ---
const REFERENCE_PX := 1280.0     # tinggi area gambar desain; semua ukuran dibagi ini
const MIN_POINT_DIST := 4.0      # px, jarak minimum antar titik (buang jitter sentuhan)
const SMOOTH_WINDOW := 3         # lebar rata-rata bergerak buat halusin garis
const STROKE_TIME_LIMIT := 3.0   # detik, timer PER GORESAN (bukan per gambar)
const INK_PER_UNIT := 25.0       # tinta per satuan panjang ternormalisasi
const ATTACK_SCALE := 12.0       # skala serang (lurus 300px @1280 -> ~2.8)
const DURABILITY_SCALE := 100.0  # skala daya tahan (0..100)
const BLOCK_HP_SCALE := 32000.0  # HP blok per satuan luas ternormalisasi
const CLOSED_GAP_RATIO := 0.15   # awal-akhir / L di bawah ini = kandidat tertutup
const MIN_BLOCK_AREA_NORM := 0.0002  # luas ternormalisasi minimum buat blok
const MIN_CLOSED_COMPACTNESS := 0.02  # luas / panjang²; lingkaran 0.08, kotak 0.06, retrace ~0.003
const TIP_REGION := 0.25         # 25% terakhir goresan = daerah ujung (runcing)
const PARRY_STRAIGHT_MAX := 0.92 # lurus di bawah ini = bengkok -> parry
const PARRY_WOBBLE_MAX := 0.25   # parry cuma kalau goyahnya sedang; zigzag ekstrem nggak
const PARRY_DURABILITY_MIN := 10.0  # parry butuh daya tahan segini; pedang sekali sentuh hancur nggak bisa menangkis
const SLASH_ATTACK_MIN := 1.5    # serang di atas ini = jenis tebas


# --- Bersihin titik sentuhan mentah ---
# resample: buang titik yang terlalu rapat (jitter jari di bawah 4px hilang).
static func resample(points: PackedVector2Array, min_dist: float = MIN_POINT_DIST) -> PackedVector2Array:
	var out := PackedVector2Array()
	if points.size() < 2:
		return points
	out.append(points[0])
	for i in range(1, points.size()):
		if out[out.size() - 1].distance_to(points[i]) >= min_dist:
			out.append(points[i])
	if out[out.size() - 1] != points[points.size() - 1]:
		out.append(points[points.size() - 1])
	return out


# smooth: rata-rata bergerak. UJUNG DIPERTAHANKAN — v1 sempat geser titik
# awal/akhir, itu yang bikin kotak kebaca tidak tertutup.
static func smooth(points: PackedVector2Array, window: int = SMOOTH_WINDOW) -> PackedVector2Array:
	if points.size() < 3 or window < 2:
		return points
	var half := window / 2
	var out := PackedVector2Array()
	out.append(points[0])
	for i in range(1, points.size() - 1):
		var sum := Vector2.ZERO
		var n := 0
		for k in range(maxi(0, i - half), mini(points.size(), i + half + 1)):
			sum += points[k]
			n += 1
		out.append(sum / float(n))
	out.append(points[points.size() - 1])
	return out


# --- Statistik dasar satu goresan ---
static func path_length(points: PackedVector2Array) -> float:
	var total := 0.0
	for i in range(points.size() - 1):
		total += points[i].distance_to(points[i + 1])
	return total


static func chord_length(points: PackedVector2Array) -> float:
	if points.size() < 2:
		return 0.0
	return points[0].distance_to(points[points.size() - 1])


# S: tali busur / panjang jalur. 1 = lurus sempurna, ~0 = balik ke awal.
static func straightness(points: PackedVector2Array) -> float:
	var length := path_length(points)
	if length <= 0.01:
		return 0.0
	return clampf(chord_length(points) / length, 0.0, 1.0)


# J: rata-rata belokan antar segmen, dinormalisasi 0..1 (dibagi PI).
static func wobble(points: PackedVector2Array) -> float:
	if points.size() < 3:
		return 0.0
	var total_turn := 0.0
	var count := 0
	for i in range(points.size() - 2):
		var d1: Vector2 = points[i + 1] - points[i]
		var d2: Vector2 = points[i + 2] - points[i + 1]
		if d1.length() < 0.01 or d2.length() < 0.01:
			continue
		total_turn += absf(d1.normalized().angle_to(d2.normalized()))
		count += 1
	if count == 0:
		return 0.0
	return clampf((total_turn / float(count)) / PI, 0.0, 1.0)


# R: belokan paling tajam di daerah ujung (25% terakhir). Garis lurus = 0,
# ujung berbentuk V / lancip = mendekati 1. Proxy runcing dari sudut ujung —
# bukan lebar garis (data lebar/pressure belum direkam).
static func pointedness(points: PackedVector2Array) -> float:
	if points.size() < 4:
		return 0.0
	var start := int(float(points.size()) * (1.0 - TIP_REGION))
	var max_turn := 0.0
	for i in range(maxi(1, start), points.size() - 1):
		var d1: Vector2 = points[i] - points[i - 1]
		var d2: Vector2 = points[i + 1] - points[i]
		if d1.length() < 0.01 or d2.length() < 0.01:
			continue
		max_turn = maxf(max_turn, absf(d1.normalized().angle_to(d2.normalized())))
	return clampf(max_turn / PI, 0.0, 1.0)


# C: tertutup kalau awal dan akhir hampir ketemu dibanding panjangnya DAN
# luasnya di atas ambang DAN kepadatannya (luas/panjang²) di atas ambang.
# Garis bolak-balik (luas 0) TIDAK tertutup; garis dibalikin dengan selisih
# 3px (luas absolut lolos ambang, tapi tipis) juga TIDAK tertutup.
static func is_closed(points: PackedVector2Array, reference_px: float = REFERENCE_PX) -> bool:
	var length := path_length(points)
	if length <= 0.01:
		return false
	if (chord_length(points) / length) >= CLOSED_GAP_RATIO:
		return false
	var area_norm := polygon_area_norm(points, reference_px)
	if area_norm < MIN_BLOCK_AREA_NORM:
		return false
	var len_norm := length / reference_px
	return area_norm / (len_norm * len_norm) >= MIN_CLOSED_COMPACTNESS


# Luas bentuk tertutup (shoelace), ternormalisasi 0..~1.
static func polygon_area_norm(points: PackedVector2Array, reference_px: float = REFERENCE_PX) -> float:
	if points.size() < 3:
		return 0.0
	var area := 0.0
	for i in range(points.size()):
		var a: Vector2 = points[i]
		var b: Vector2 = points[(i + 1) % points.size()]
		area += a.x * b.y - b.x * a.y
	return absf(area) * 0.5 / (reference_px * reference_px)


# --- Nilai satu goresan ---
# Kembali: {length, straightness, wobble, pointed, closed, area,
#            attack, durability, block_hp, ink_cost, charm, kind}
# length/area di sini sudah ternormalisasi (satuan referensi, bukan px).
static func score_stroke(raw_points: PackedVector2Array, reference_px: float = REFERENCE_PX) -> Dictionary:
	var raw := resample(raw_points)
	# Tertutup + luas dihitung dari titik resample yang BELUM di-smooth
	# (smoothing bisa geser ujung dan ngerusak deteksi tutup).
	var closed := is_closed(raw, reference_px)
	var area := polygon_area_norm(raw, reference_px) if closed else 0.0
	# S/J/R dari titik yang di-smooth (ujung dipertahankan) — tahan jitter.
	var points := smooth(raw)
	var chord := chord_length(points)
	var s := straightness(points)
	var j := wobble(points)
	var r := pointedness(points)

	# v2: serang pakai TALI BUSUR (chord x S x (1+R)), bukan panjang jalur.
	# Coretan jalurnya panjang tapi tali busurnya pendek + S kecil -> lemah.
	# v2.2: dikali (1 - J) lagi — goyah ngurangin serang, bukan cuma awet.
	# Zigzag 2.40 -> ~0.93 (kind weak); lurus J=0 tidak berubah; busur ~2.0.
	var attack := (chord / reference_px) * s * (1.0 + r) * ATTACK_SCALE
	attack *= (1.0 - j)  # goyah ngurangin serang, bukan cuma awet
	var durability := maxf(0.0, s * (1.0 - j)) * DURABILITY_SCALE
	var block_hp := area * BLOCK_HP_SCALE if closed else 0.0
	# Tinta dari panjang ASLI yang digambar jari (bukan yang di-smooth).
	var ink_cost := (path_length(raw) / reference_px) * INK_PER_UNIT

	# Pesona gambar jelek v2.1: BENGKOK + goyah SEDANG + cukup awet -> menangkis.
	# Zigzag ekstrem (J tinggi) bukan pedang melengkung, itu coretan kusut.
	# Dan pedang yang daya tahannya di bawah 10 (sekali sentuh hancur, misal
	# garis bolak-balik) tidak bisa menangkis apa-apa — ambang > 0 saja tidak
	# cukup, karena awet 0.5 sempat lolos dan pesannya jadi "parry, daya tahan 0".
	var charm := ""
	if not closed and s <= PARRY_STRAIGHT_MAX and j < PARRY_WOBBLE_MAX and durability >= PARRY_DURABILITY_MIN:
		charm = "parry"

	var kind := "weak"
	if closed:
		kind = "block"
	elif attack >= SLASH_ATTACK_MIN:
		kind = "slash"

	return {
		"length": path_length(raw) / reference_px,
		"straightness": s,
		"wobble": j,
		"pointed": r,
		"closed": closed,
		"area": area,
		"attack": attack,
		"durability": durability,
		"block_hp": block_hp,
		"ink_cost": ink_cost,
		"charm": charm,
		"kind": kind,
	}


# --- Nilai satu gambar (bisa banyak goresan) ---
# Panjang dijumlah, S/J dirata-rata berbobot panjang, R diambil yang max,
# tertutup kalau ada satu goresan tertutup (luas terbesar yang dipakai).
static func score_drawing(raw_strokes: Array, reference_px: float = REFERENCE_PX) -> Dictionary:
	var total_length := 0.0
	var weighted_s := 0.0
	var weighted_j := 0.0
	var max_r := 0.0
	var best_area := 0.0
	var closed := false
	var total_ink := 0.0
	var total_chord := 0.0

	for raw in raw_strokes:
		var st: Dictionary = score_stroke(raw, reference_px)
		var l: float = st["length"]
		total_length += l
		weighted_s += l * float(st["straightness"])
		weighted_j += l * float(st["wobble"])
		max_r = maxf(max_r, float(st["pointed"]))
		total_ink += float(st["ink_cost"])
		if bool(st["closed"]):
			closed = true
			best_area = maxf(best_area, float(st["area"]))
		# Tali busur gabungan didekati dari jumlah chord tiap goresan.
		var raw_resampled := resample(raw)
		total_chord += chord_length(smooth(raw_resampled)) / reference_px

	if total_length <= 0.0001:
		return {
			"length": 0.0, "straightness": 0.0, "wobble": 0.0, "pointed": 0.0,
			"closed": false, "area": 0.0, "attack": 0.0, "durability": 0.0,
			"block_hp": 0.0, "ink_cost": 0.0, "charm": "", "kind": "weak",
		}

	var s := weighted_s / total_length
	var j := weighted_j / total_length
	var attack := total_chord * s * (1.0 + max_r) * ATTACK_SCALE
	attack *= (1.0 - j)  # goyah ngurangin serang, bukan cuma awet
	var durability := maxf(0.0, s * (1.0 - j)) * DURABILITY_SCALE
	var block_hp := best_area * BLOCK_HP_SCALE if closed else 0.0

	var charm := ""
	if not closed and s <= PARRY_STRAIGHT_MAX and j < PARRY_WOBBLE_MAX and durability >= PARRY_DURABILITY_MIN:
		charm = "parry"

	var kind := "weak"
	if closed:
		kind = "block"
	elif attack >= SLASH_ATTACK_MIN:
		kind = "slash"

	return {
		"length": total_length,
		"straightness": s,
		"wobble": j,
		"pointed": max_r,
		"closed": closed,
		"area": best_area,
		"attack": attack,
		"durability": durability,
		"block_hp": block_hp,
		"ink_cost": total_ink,
		"charm": charm,
		"kind": kind,
	}


# --- Umpan balik buat pemain (M1: gambar jelek harus terasa lucu, bukan frustrasi) ---
# Pesan "pedang lurus" cuma kalau garisnya memang lurus (S > 0.92); coretan
# goyah dapat pesan goyah walau serangnya di atas ambang tebas.
# M1.1: bedakan PENDEK vs GOYAH — garis lurus pendek (J rendah) dibilang
# "terlalu pendek", "goyah" hanya kalau J tinggi (J >= 0.25). Goresan
# kepotong timer (result["cut"] == true, diset main.gd) dapat pesan timer
# sendiri, supaya garis panjang yang kepotong tidak dibilang "terlalu pendek".
static func describe(result: Dictionary) -> String:
	var kind: String = result["kind"]
	var attack: float = result["attack"]
	var durability: float = result["durability"]
	var s: float = result["straightness"]
	var j: float = result["wobble"]
	var cut: bool = bool(result.get("cut", false))
	if kind == "block":
		if cut:
			return "Kepotong timer — perisainya lemah! HP blok %d." % int(result["block_hp"])
		return "Bentuk tertutup! Jadi perisai — HP blok %d." % int(result["block_hp"])
	if String(result["charm"]) == "parry":
		return "Pedangnya melengkung... tapi bisa menangkis! (parry, daya tahan %d)" % int(durability)
	if cut:
		return "Kepotong timer — senjatanya jadi lemah! (serang %.1f, awet %d)" % [attack, int(durability)]
	if kind == "slash" and s > PARRY_STRAIGHT_MAX:
		return "Pedang lurus dan panjang — tebasan kuat! (serang %.1f, awet %d)" % [attack, int(durability)]
	if kind == "slash":
		return "Pedang bengkok tapi panjang — tebasan lumayan! (serang %.1f, awet %d)" % [attack, int(durability)]
	if j >= PARRY_WOBBLE_MAX:
		return "Coretan goyah — senjata rapuh, tapi masih bisa dipakai. (serang %.1f, awet %d)" % [attack, int(durability)]
	return "Terlalu pendek — garisnya lurus tapi kurang panjang. Gambar lebih panjang! (serang %.1f, awet %d)" % [attack, int(durability)]


# --- Titik contoh buat tes cepat di scene tes ---
# Garis lurus 300px (harusnya: S~1, J~0, serang ~2.8, awet 100).
static func test_line_straight() -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(31):
		pts.append(Vector2(float(i) * 10.0, 100.0))
	return pts


# Garis zigzag ekstrem 300px (harusnya: S rendah, J tinggi, TANPA parry,
# kind weak, serang ~0.93 di bawah ambang tebas, awet kecil, tinta mahal).
static func test_line_wobbly() -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(31):
		var y := 100.0 + (25.0 if i % 2 == 0 else -25.0)
		pts.append(Vector2(float(i) * 10.0, y))
	return pts


# Busur halus 314px, jari-jari 150, 120° (20 langkah x 6° -> S ~0.83, J ~0.03,
# charm parry — ini "pedang bengkok" yang digambar orang beneran).
static func test_arc() -> PackedVector2Array:
	var pts := PackedVector2Array()
	var center := Vector2(150.0, 250.0)
	for i in range(21):
		var a := deg_to_rad(-90.0 + float(i) * 6.0)
		pts.append(center + Vector2(cos(a), sin(a)) * 150.0)
	return pts


# Garis bolak-balik (harusnya: closed=false, kind weak — BUKAN blok HP 0).
static func test_back_forth() -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.append(Vector2(0.0, 0.0))
	pts.append(Vector2(100.0, 0.0))
	pts.append(Vector2(0.0, 0.0))
	return pts


# Garis 300px dibalikin dengan selisih 3px — yang digambar jari beneran
# (harusnya: closed=false walau luas absolutnya di atas ambang, karena
# kepadatannya ~0.003 < 0.02).
static func test_retrace_offset() -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(31):
		pts.append(Vector2(float(i) * 10.0, 0.0))
	for i in range(30, -1, -1):
		pts.append(Vector2(float(i) * 10.0, 3.0))
	return pts


# Lingkaran jari-jari 50px (harusnya: closed=true, blok — kepadatan ~0.08,
# jadi ambang kepadatan tidak membunuh bentuk tertutup beneran).
static func test_circle() -> PackedVector2Array:
	var pts := PackedVector2Array()
	var center := Vector2(100.0, 100.0)
	for i in range(17):
		var a := deg_to_rad(float(i) * 22.5)
		pts.append(center + Vector2(cos(a), sin(a)) * 50.0)
	return pts


# Garis lurus 300px dengan jitter jari ±1.5px (harusnya: awet ~99 — resample
# 4px + smoothing 3 titik aman buat input beneran).
static func test_line_jitter() -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(31):
		var y := 100.0 + sin(float(i) * 2.3) * 1.5
		pts.append(Vector2(float(i) * 10.0, y))
	return pts
