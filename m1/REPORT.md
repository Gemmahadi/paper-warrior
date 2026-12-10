# Paper Warrior — M1 Prototype — REPORT

**Status: JADI dan terverifikasi bisa dimainkan (menang + kalah).**
Proyek Godot 4.3, portrait 720×1280, stretch canvas_items/expand.
Lokasi: `~/workspace/paper-warrior/m1/`

## Yang dibangun

- **Menu judul** — "PAPER WARRIOR" + tagline "Apa yang lo gambar, itu senjata lo."
  Anak laki-laki (~10 thn, rambut acak-acakan, jaket tambalan, pensil kuning
  raksasa sebesar badan) digambar pakai kode. Pita judul dibiarkan kosong
  ("— — —") + label "Si Anak — nama sementara": **nama anak BELUM dikunci**.
  Tanpa musik (sesuai spek M1).
- **Layar gambar** — kertas bergaris gading + grafit abu-abu, hanya 2 warna
  kuat (pensil kuning, tinta merah). Meter tinta merah + stopwatch 3 detik di
  atas, botol tinta + "Halaman 0 — Latihan" di bawah.
- **Musuh coret-coret** — gumpalan grafit berduri, mata merah, alis marah,
  mulut zigzag, kaki kurus. Jalan mendekat (42 px/dtk), ancang-ancang 0,6 dtk
  (mata menyala), lalu memukul 8 dmg, jeda 1,4 dtk, ulangi.
- **Gambar jadi senjata (scoring v2.2, file ASLI — tidak ditulis ulang)** —
  `scripts/paper_warrior_scoring.gd` disalin verbatim dari
  `~/workspace/pencil-hero-concept/paper_warrior_scoring.gd`. Tanpa
  pengenalan bentuk: hanya geometri (panjang, kelurusan, goyangan,
  ketajaman, tertutup/luas).
  - Garis lurus panjang → pedang, serang 2.81, damage 28/tebas.
  - Garis pendek/goyah/zigzag → senjata rapuh (serang 0.9–1.4, awet rendah).
  - Busur melengkung → parry (menangkis 1 serangan, balas 5 dmg).
  - Bentuk tertutup → perisai, HP blok dari luas.
  - Goresan kepotong timer → dihitung WEAK (bukan nol), sesuai spek Ren.
- **Aturan main** — timer 3 detik PER GORESAN; dunia beku saat menggambar
  (musuh berhenti); tinta 100, biaya ∝ panjang goresan, LONGGAR di awal
  (2–3 goresan gagal masih lolos: 1 goresan lurus 300 px cuma 5,9 tinta).
  Tombol TEBAS! / BUANG / BATAL. Tiap tebasan pakai 34 daya tahan senjata.
- **Menang / kalah** — musuh HP 30 mati → layar MENANG + bintang (3★ kalau
  nyawa ≥80). Nyawa pemain 100 habis / tinta habis tanpa senjata → layar
  KALAH + alasan. Kedua layar punya tombol main lagi / coba lagi.

## File

| File | Isi |
|---|---|
| `project.godot` | Godot 4.3, 720×1280, ada `rendering/textures/vram_compression/import_etc2_astc=true` di bawah `[rendering]` |
| `main.tscn` | Scene utama (Control + main.gd) |
| `scripts/paper_warrior_scoring.gd` | Scoring v2.2 verbatim |
| `scripts/main.gd` | Alur game, HUD, AI musuh, menang/kalah |
| `scripts/draw_canvas.gd` | Area gambar, timer 3 dtk/goresan, tampilkan senjata |
| `scripts/paper_bg.gd` | Kertas bergaris + margin merah + tanah |
| `scripts/boy_view.gd` | Anak + pensil raksasa (kode) |
| `scripts/enemy_view.gd` | Musuh coret-coret (kode) |
| `scripts/fx_layer.gd` | Sapuan tebasan + angka damage melayang |
| `driver_test.gd`, `driver_test2.gd` | Driver tes (method scene langsung — BUKAN input sintetis) |
| `driver_m11.gd` | Driver tes M1.1 (tinta, timer-cut end-to-end, feedback, tebasan) |
| `driver_m11b.gd` | Driver tes M1.1b (tinta-pas: senjata tetap jadi, BUANG saat tinta 0 = KALAH) — EKSPEKTASI USANG sejak M1.1c, arsip |
| `driver_m11c.gd` | Driver tes M1.1c (koreksi Adi: TIDAK ADA kalah tinta; BUANG saat tinta 0 = tetap FIGHT; kalah hanya HP 0) |
| `driver_wincheck.gd` | Driver cek-menang sekali-pakai M1.1c (2 garis lurus + 2 tebasan → WIN) |
| `capture_m11c.sh`, `run_m11c.sh` | Penangkap + pelari tes M1.1c (step5.txt/ack5.txt) |
| `test_scoring_ingame.gd` | Tes scoring di dalam proyek (headless) |
| `capture.sh`, `capture2.sh` | Penangkap screenshot ffmpeg x11grab |
| `capture_m11.sh`, `run_m11.sh` | Penangkap + pelari tes M1.1 (tidur 0,15 dtk) |
| `regression_ack.sh` | Penjawab ack tanpa jepret (regresi driver lama tanpa hapus PNG) |

## Cara jalanin

```bash
cd ~/workspace/paper-warrior/m1
Xvfb :99 -screen 0 720x1280x24 +iglx &
DISPLAY=:99 ~/workspace/dl/godot-4.3/Godot_v4.3-stable_linux.x86_64 --rendering-driver opengl3 .
# (atau buka proyek di editor Godot 4.3, jalankan main.tscn)
```

## Hasil tes (9 Des 2026, ~22:05–22:15 WIB)

- **Parse/import bersih**: `godot --headless --import`, grep SCRIPT ERROR /
  Parse Error = 0. Game exit 0, 0 script error di semua run.
- **Scoring di dalam proyek** (`test_scoring_ingame.gd`, headless):
  lurus 300 px → attack **2.81** ✓ | zigzag → **0.93** weak ✓ |
  busur → **2.02** + parry ✓ | lingkaran → block HP **149** ✓ |
  bolak-balik → 0.00 weak ✓. Semua sama dengan nilai v2.2 terverifikasi.
- **Menang** (driver_test.gd): garis pendek 150 px → serang 1.4, damage -14
  (musuh 30→16); garis lurus 300 px → serang 2.8, musuh mati → layar MENANG,
  ★★★, "Waktu 9 detik — nyawa tersisa 100". Tinta akhir 91.
- **Kalah** (driver_test.gd): restart, nyawa diset 5 (debug) → musuh jalan +
  memukul → layar KALAH "Coretan itu mengalahkanmu — gambar pedang yang
  lebih bagus!" + tombol COBA LAGI.
- **Blok** (driver_test2.gd): lingkaran r=60 → perisai HP blok **215**;
  pukulan musuh diserap penuh (215→207, nyawa pemain tetap 100).
- **Parry** (driver_test2.gd): busur → charm parry; serangan musuh ditangkis,
  musuh -5 (30→25), nyawa pemain tetap 100.
- **Dunia beku saat menggambar**: musuh berhenti selama goresan aktif
  (terlihat di drawing.png: timer 2.1, musuh diam).
- **Timer**: stopwatch menghitung mundur 3.0 → 2.1 saat menggambar; goresan
  kepotong timer tetap jadi senjata WEAK (diuji via logika cut di kode +
  scoring; jalur cut belum diuji end-to-end dengan timer habis di layar).

## M1.1 (10 Des 2026, ~01:20–02:00 WIB) — vonis Ren #2879–#2880 + kunci #2884

Ren cek ulang M1 lawan spek #2871: tinta LOLOS SEBAGIAN (belum berfungsi
sebagai pembatas), timer-cut LOLOS SEBAGIAN (belum semua weak), scoring
v2.2 LOLOS (cuma bahasa feedback), Level 0 BELUM (di luar lingkup). M1.1
mengerjakan 4 isi yang dikunci di #2881/#2884 — baru sesudah ini tes 5 orang.

### 1) Tinta beneran membatasi (`main.gd`, `draw_canvas.gd`)
- **Bug M1:** cek kalah-tinta di `_on_stroke_finished` ada SESUDAH weapon
  diisi, jadi `weapon.is_empty()` selalu false — cek tidak pernah kena.
  Tinta 0 pun pemain masih bisa gambar senjata full.
- **Perbaikan:** tinta dipotong dulu, lalu cek kalah jalan SEBELUM weapon
  terisi (tanpa senjata lama + tinta 0 = KALAH, senjata baru tidak jadi
  terbentuk). Cek yang sama dipanggil tiap pemain berakhir tanpa senjata:
  senjata patah sesudah tebas, BUANG, perisai pecah — plus jaring pengaman
  di `_process`. Tinta 0 juga mengunci kanvas (`input_enabled=false`);
  ketukan saat tinta 0 menampilkan "Tinta habis! Tidak bisa gambar
  senjata baru." (sinyal baru `empty_ink_tapped`).
- **Bukti layar:** `m1-1-tinta-habis.png` (tinta 0, senjata masih ada,
  pesan "Tinta habis!" + TEBAS! tetap aktif) → BUANG → `m1-1-tinta-habis-kalah.png`
  (KALAH). Kasus tepi: `m1-1-tinta-pas.png` — tinta diset persis biaya garis
  300 px (5,86), goresan terakhir menghabiskan tinta → log
  `INK-LOSE-CHECK ink=0.00 senjata_lama=kosong -> KALAH sebelum weapon terisi`
  + layar KALAH "Tintamu habis — tidak bisa gambar lagi!".
- **Catatan tuning (bukan retune diam-diam):** biaya tinta TIDAK diubah —
  garis lurus 300 px = 5,9 dari 100, jadi pemain bisa ~17 goresan sebelum
  tinta habis. Cek kalah praktis hanya kena kalau senjata patah/dibuang
  saat tinta sudah 0, atau goresan terakhir menghabiskan tinta persis.
  Kalau Ren mau tinta lebih ketat di level beneran, yang di-tune adalah
  `INK_PER_UNIT` (25) / `INK_MAX` (100) — logika ceknya sudah benar.

### 2) Timer-cut WAJIB weak, semua (`main.gd`)
- **Perubahan:** goresan apa pun yang kepotong timer 3 dtk = weak.
  Serang ×0,5, awet ×0,5, HP blok ×0,5; kind dipaksa "weak" walau serang
  masih di atas ambang tebas. Pengecualian bentuk: lingkaran kepotong
  tetap jadi perisai (supaya perisainya terbentuk), tapi HP-nya setengah —
  "melemah"-nya diukur dari HP, bukan kind. Busur kepotong tetap bisa
  parry, awetnya setengah.
- **Bukti layar (timer 3 dtk dibiarkan habis sendiri — end-to-end beneran,
  bukan debug_end_stroke):** slash panjang kepotong → serang 2,81→**1,41**,
  kind weak, awet 100→**50** (`m1-1-cut-slash-weak.png`); busur kepotong →
  serang 2,02→**1,01**, awet 80→**40**, charm parry tetap
  (`m1-1-cut-arc.png`); lingkaran kepotong → HP blok 215→**107**
  (`m1-1-cut-shield.png`). Skor akhir tetap rumus v2.2, pengali cut
  diterapkan sesudahnya. Konstanta scoring TIDAK diubah.

### 3) Feedback bedakan pendek vs goyah (`paper_warrior_scoring.gd`, `describe()` saja)
- **Bug M1:** garis lurus PENDEK (150 px, serang 1,4, J=0) dibilang "goyah".
- **Perbaikan:** weak + J ≥ 0,25 → "Coretan goyah…"; weak + J rendah →
  "Terlalu pendek — garisnya lurus tapi kurang panjang. Gambar lebih
  panjang!". Goresan kepotong timer dapat pesan sendiri
  ("Kepotong timer — senjatanya jadi lemah!") supaya garis panjang yang
  kepotong tidak dibilang "terlalu pendek". Rumus skor + konstanta TIDAK
  diubah; hanya fungsi `describe()`.
- **Bukti layar:** `m1-1-feedback-pendek.png` (garis 150 px → "Terlalu
  pendek…", serang 1,4, awet 100) berdampingan `m1-1-feedback-goyah.png`
  (zigzag → "Coretan goyah…", serang 0,9, awet 20).

### 4) Tebasan terasa (`main.gd`, `enemy_view.gd`, `fx_layer.gd`)
- Musuh terpental/goyang saat kena tebas: `play_hit()` → `knock_t` 1,0
  meluruh ~0,83 dtk, offset maks 52 px + goyang ±6 px (bayangan tetap).
  Sapuan merah 0,55 → **0,85 dtk** (`SLASH_TIME` + `slash_dur`).
- **Bug M1 yang ketahuan saat verifikasi M1.1:** sapuan TIDAK PERNAH
  kelihatan di layar — rumus fx `+ center + offset` mendorong sapuan
  ~520 px ke bawah viewport (piksel merah di `slash.png` M1 = garis
  senjata statis, bukan sapuan). Perbaikan satu baris: sapuan sekarang
  berputar lalu terbang dari anak ke musuh.
- **Bukti layar:** `m1-1-tebas-kena.png` — sapuan merah diagonal jelas
  dari anak ke musuh + "-28" + HP musuh nyaris habis; musuh terukur
  terpental ~48 px ke kanan dibanding `m1-1-tebas-sesudah.png` (analisis
  piksel blob). `m1-1-tebas-sesudah.png` — sesudah ayunan, HP musuh 2/30.

### Hasil tes M1.1 (driver baru `driver_m11.gd` + `capture_m11.sh`, 10 Des ~01:50 WIB)
- **Parse/import bersih**: `--headless --import`, 0 SCRIPT ERROR / Parse Error.
- **Scoring di dalam proyek TIDAK berubah**: lurus 300 px 2,81 / zigzag 0,93
  weak / busur 2,02 + parry / lingkaran blok 149 — sama dengan v2.2.
- **Semua 10 screenshot baru** terverifikasi dilihat langsung (bukan cuma log).
- **Regresi M1:** driver lama `driver_test.gd` (menang/kalah) + `driver_test2.gd`
  (blok/parry) jalan lagi sesudah edit — 0 script error; blok 215→207,
  parry musuh 30→25, pemain tetap 100 (angka sama persis dengan M1);
  tes menang khusus: 2 tebasan → state WIN, musuh 0, tinta 88,3.
  Satu-satunya error di log adalah ALSA (tidak ada sound card di VM) +
  warning xkbcomp Xvfb — sama seperti M1, bukan script error.
- **Dua bug driver ketahuan + diperbaiki saat tes:** (1) fase 4 driver
  membaca state LOSE basi dari fase 3 sebelum tes tepi jalan — screenshot
  pertama `m1-1-tinta-pas.png` palsu, diulang dengan guard `acted`;
  (2) bug sapuan off-screen di atas (ketahuan dari hitung piksel).
- **Yang TIDAK berubah:** nama anak masih placeholder "Si Anak", tanpa
  musik (Raka + folk akustik kertas (B) hanya kandidat teratas versi Ren,
  putusan tetap Adi, tidak dikunci di build). Level 0 tetap BELUM —
  M1.1 masih 1 musuh latihan; tiga musuh tiga pelajaran = milestone berikut.

### Screenshot baru (`shots/m1-1-*.png`)

| File | Isi |
|---|---|
| `m1-1-tinta-habis.png` | Tinta 0, senjata masih ada, pesan "Tinta habis!" |
| `m1-1-tinta-habis-kalah.png` | KALAH sesudah BUANG saat tinta 0 |
| `m1-1-tinta-pas.png` | KALAH — goresan terakhir habiskan tinta persis |
| `m1-1-cut-slash-weak.png` | Slash kepotong → weak (serang 1,4, awet 50) |
| `m1-1-cut-arc.png` | Busur kepotong → parry, awet 40 |
| `m1-1-cut-shield.png` | Perisai kepotong → HP blok 107 |
| `m1-1-feedback-pendek.png` | Garis pendek → "Terlalu pendek…" |
| `m1-1-feedback-goyah.png` | Zigzag → "Coretan goyah…" |
| `m1-1-tebas-kena.png` | Sapuan merah + musuh terpental ~48 px + "-28" |
| `m1-1-tebas-sesudah.png` | Sesudah ayunan, HP musuh 2/30 |

## M1.1b (10 Des 2026, ~07:30 WIB) — aturan tepi tinta diganti Ren #2894–#2895

Ren cek ulang M1.1: 3 poin LOLOS penuh (timer-cut, feedback, tebasan);
tinta LOGIKA lolos tapi ATURAN TEPI diganti — goresan terakhir yang
menghabiskan tinta persis lalu langsung KALAH sebelum senjata jadi itu
terasa bug, bukan kalah yang adil (pemain tidak lihat pratinjau biaya
tinta saat gambar). **Aturan final Ren: senjata terakhir TETAP JADI dan
bisa dipakai; KALAH baru saat senjata/perisai itu hilang (patah/dibuang/
pecah) dan tinta 0.**

### Perubahan (cuma `scripts/main.gd`, 16 baris tambah / 14 hapus)
- **Dihapus:** cek kalah di `_on_stroke_finished` yang jalan SEBELUM weapon
  terisi (M1.1: tinta 0 + tanpa senjata lama = KALAH, senjata baru tidak
  jadi). Sekarang goresan terakhir yang menghabiskan tinta — persis
  maupun lebih — tetap membentuk senjata/perisai seperti biasa; cuma log
  `INK-EDGE-M11B ink=0.00 weapon TETAP JADI (kalah ditunda sampai senjata
  hilang)`. Kanvas tetap terkunci saat tinta 0 (`input_enabled=false`,
  ketukan → "Tinta habis! Tidak bisa gambar senjata baru.").
- **Audit jalur kalah (tidak ada yang lolos):** semua jalan pemain berakhir
  tanpa senjata sudah memanggil `_check_ink_lose` — BUANG
  (`_on_buang_pressed`), senjata patah sesudah tebas (`_process`, sesudah
  cek menang supaya tebasan pembunuh tetap menang), perisai pecah
  (`_enemy_hit`) — plus jaring pengaman di `_process` (tinta 0 + tanpa
  senjata/perisai + tidak sedang menggambar/tebas). `start_fight` mereset
  tinta ke 100 jadi bukan jalur kalah. Tidak ada jalur lain yang
  mengosongkan `weapon`.
- **TIDAK diubah:** konstanta scoring v2.2, biaya tinta (garis 300 px tetap
  5,86 — tune nanti pakai data tes 5 orang, sesuai perintah Ren),
  timer-cut, feedback, Level 0, nama anak tetap placeholder "Si Anak",
  tanpa musik.

### Hasil tes (driver baru `driver_m11b.gd` + `capture_m11b.sh` / `run_m11b.sh`)
- **Parse/import bersih**: `--headless --import`, 0 SCRIPT ERROR / Parse Error.
- **Kasus (a) — tinta-pas, senjata tetap jadi:** tinta diset persis biaya
  garis 300 px (5,86) → garis digambar → log `M11B-EDGE cost=5.86 ink=0.00
  state=FIGHT weapon_empty=false kind=slash attack=2.81`; kanvas terkunci
  (`canvas_locked=true`, ketukan tidak memulai goresan), feedback
  "Tinta habis! Tidak bisa gambar senjata baru.", TEBAS! aktif
  (`tebas_disabled=false`). Tebasan dibuktikan bisa dipakai: musuh
  30→**2** (-28), awet senjata 100→**66**, state tetap FIGHT.
- **Kasus (b) — BUANG senjata terakhir saat tinta 0:** langsung layar
  KALAH "Tintamu habis — tidak bisa gambar lagi!" + tombol COBA LAGI.
- **Regresi M1 (angka sama persis):** scoring lurus 2,81 / zigzag 0,93 /
  busur 2,02 + parry / blok 149; menang 2 tebasan → WIN, musuh 0, tinta
  88,3; kalah (driver lama, state-gated) jalan; blok 215,3→207,3; parry
  musuh 30→25, pemain tetap 100. Semua log 0 script error (satu-satunya
  ERROR = ALSA tanpa sound card di VM, sama seperti M1/M1.1).
- **Screenshot baru (dilihat langsung, bukan cuma log):**
  `m1-1b-tinta-pas-senjata.png` (tinta 0, garis senjata merah kelihatan,
  pesan "Tinta habis!", TEBAS! aktif, musuh masih HP penuh — dijepret
  sebelum tebas) dan `m1-1b-tinta-pas-buang-kalah.png` (panel KALAH).
- **Catatan jujur:** `m1-1-tinta-pas.png` dari M1.1 (KALAH langsung) SUDAH
  TIDAK BERLAKU — perilaku itu yang diganti M1.1b; screenshotnya dibiarkan
  sebagai arsip M1.1. Cacat kecil (sudah ada sejak M1.1, bukan dari M1.1b):
  di layar KALAH kasus (b), teks feedback di balik panel yang diredupkan
  masih "Senjata dibuang. Gambar lagi!" — kontradiktif dengan alasan
  kalahnya, tapi tertutup panel + alasan KALAH-nya jelas. Perilaku
  goresan yang biayanya MELEBIHI sisa tinta (bukan persis) tidak diuji
  terpisah — kodenya satu jalur yang sama (cek dihapus total), jadi
  senjatanya juga tetap jadi; kalau Ren mau itu dibedakan, itu spek baru.

## M1.1c (10 Des 2026, ~07:30 WIB) — KOREKSI KONSEP Adi: TIDAK ADA kalah tinta

Adi mengoreksi langsung (10 Des 07:21 WIB): **"kagak ada kalah tinta abis
perasaan konsep kmaren abis yg senjata garis duank kalah klo diserang
monster dan mati"** — tinta habis = TIDAK BISA gambar senjata baru,
senjata yang ada (garis) tetap dipakai; kalah HANYA kalau diserang monster
sampai HP 0 (mati). **Vonis tinta M1.1 (#2884) + M1.1b (#2894–#2895) BATAL
pada bagian kalah-tinta** — aturan itu bukan konsep Adi. Konsep final:
tinta 0 mengunci kanvas, senjata/perisai yang ada tetap bisa dipakai
menyerang/blok/parry, kalah hanya lewat HP 0.

### Perubahan (cuma `scripts/main.gd`)
- **DIHAPUS TOTAL semua jalur kalah-tinta:** pemanggilan `_check_ink_lose()`
  di BUANG (`_on_buang_pressed`), senjata patah sesudah tebas (`_process`),
  perisai pecah (`_enemy_hit`), DAN jaring pengaman di `_process` (tinta 0 +
  tanpa senjata/perisai = kalah). Fungsi `_check_ink_lose()` sendiri
  dihapus, beserta teks kalah "Tintamu habis — tidak bisa gambar lagi!".
  Log `INK-EDGE-M11B` (M1.1b) juga dihapus — framing "kalah ditunda"
  sudah tidak berlaku. Verifikasi grep sesudah edit: `Tintamu habis` = 0,
  `_check_ink_lose` = 0 pemakaian (tinggal 1 komentar yang mendokumentasikan
  penghapusannya), `INK-LOSE` = 0.
- **Yang tersisa:** tinta 0 = kanvas terkunci (`input_enabled=false`,
  ketukan → "Tinta habis! Tidak bisa gambar senjata baru." — pesan kunci
  ini BOLEH tetap, itu pemberitahuan, bukan kalah). Kalah HANYA lewat HP 0
  di `_enemy_hit` ("Coretan itu mengalahkanmu — gambar pedang yang lebih
  bagus!").
- **Perbaikan teks (ikut aturan baru):** sesudah BUANG saat tinta 0,
  feedback bukan lagi "Senjata dibuang. Gambar lagi!" (menyesatkan — tidak
  bisa gambar lagi) melainkan "Senjata dibuang. Tinta habis — tidak bisa
  gambar baru." Perbaikan yang sama diterapkan ke "Pedangmu patah!
  Gambar lagi." (saat tinta 0 → "Pedangmu patah! Tinta habis — tidak bisa
  gambar baru."). Keduanya cuma teks, logika tidak berubah.
- **TIDAK diubah:** konstanta scoring v2.2, biaya tinta (garis 300 px tetap
  5,86 — JANGAN tune, perintah Ren), timer-cut, feedback lain, Level 0,
  nama anak tetap placeholder "Si Anak", tanpa musik.

### Hasil tes (driver baru `driver_m11c.gd` + `capture_m11c.sh` / `run_m11c.sh`)
- **Parse/import bersih**: `--headless --import`, 0 SCRIPT ERROR / Parse Error.
- **Kasus (a) — tinta-pas → BUANG saat tinta 0 → TIDAK KALAH, lalu mati
  karena HP 0:** tinta diset persis biaya garis 300 px (5,86) → garis
  digambar → log `M11C-EDGE cost=5.86 ink=0.00 state=FIGHT weapon_empty=false
  kind=slash attack=2.81`; kanvas terkunci, feedback "Tinta habis! Tidak
  bisa gambar senjata baru.", TEBAS! aktif. BUANG → log `M11C-BUANG
  state=FIGHT weapon_empty=true ink=0.00 feedback=[Senjata dibuang. Tinta
  habis — tidak bisa gambar baru.]` — **tidak ada panel KALAH, state tetap
  FIGHT**. Lalu HP diset 5 (debug, seperti tes kalah M1) → musuh menyerang
  → log `M11C-DEATH state=LOSE lose_reason=[Coretan itu mengalahkanmu —
  gambar pedang yang lebih bagus!]` — **panel KALAH dengan pesan kalah-MATI,
  bukan pesan tinta**.
- **Kasus (b) — tinta 0 + senjata terakhir dipertahankan → TEBAS! tetap
  jalan:** tebasan sebelum BUANG: musuh 30→**2** (-28), awet senjata
  100→**66**, state tetap FIGHT. (Menang penuh 2 tebasan dibuktikan di
  regresi di bawah: `driver_wincheck.gd` → WIN, musuh 0, nyawa 100.)
- **Regresi M1 (angka sama persis):** scoring lurus 2,81 / zigzag 0,93 /
  busur 2,02 + parry / blok 149; menang 2 tebasan → WIN (musuh 0, nyawa
  100); kalah-karena-mati (driver lama `driver_test.gd`, state-gated: langkah
  "lose" baru ditulis saat state LOSE tercapai) jalan; blok 215,3→207,3;
  parry musuh 30→25, pemain tetap 100. Semua log 0 script error
  (satu-satunya ERROR = ALSA tanpa sound card di VM, sama seperti M1/M1.1/M1.1b).
- **Screenshot baru (dilihat langsung, bukan cuma log):**
  `m1-1c-tinta-pas-senjata.png` (tinta 0, garis merah terbentuk, pesan
  "Tinta habis!", TEBAS! aktif), `m1-1c-buang-tinta0-tidak-kalah.png`
  (sesudah BUANG: feedback baru, TIDAK ada panel KALAH, musuh HP 2/30
  sesudah tebasan -28), `m1-1c-mati-hp0-kalah.png` (panel KALAH dengan
  pesan kalah-mati).
- **Catatan jujur:** screenshot KALAH-tinta M1.1b
  (`m1-1b-tinta-pas-buang-kalah.png`) SUDAH TIDAK BERLAKU — perilaku
  kalah-tinta itu yang dihapus M1.1c; filenya dibiarkan sebagai arsip, begitu
  juga `m1-1-tinta-pas.png` (M1.1) dan driver lama `driver_m11.gd` /
  `driver_m11b.gd` (ekspektasi tinta-pas = KALAH di driver itu sudah usang;
  driver yang hidup sekarang `driver_m11c.gd`). Layar kalah M1.1c diuji
  dengan nyawa pemain diset 5 lewat debug (bukan kalah alami dari 100),
  sama seperti M1.

### Nit fix Ren (room #2914/#2921/#2924) — feedback dikosongkan saat KALAH
- **Koreksi atas klaim di atas:** perbaikan teks M1.1c ("Senjata dibuang.
  Tinta habis — tidak bisa gambar baru.") ternyata BELUM menutup nit
  M1.1b — teks itu sendiri masih hidup 2,5 detik, jadi saat pemain mati
  sesudah BUANG, teksnya masih kelihatan redup di balik panel KALAH dan
  isinya bertentangan dengan alasan kalah (mati diserang monster, bukan
  tinta). Ren menangkapnya dari screenshot `m1-1c-mati-hp0-kalah.png`.
- **Fix (cuma `scripts/main.gd`, fungsi `_lose()`):** `feedback_label.text
  = ""` + `feedback_t = 0.0`. Menutup ketiga jalur sekaligus (BUANG /
  senjata patah / perisai pecah) karena semua kalah lewat `_lose()`.
  Logika lain, scoring, biaya tinta, dan timer-cut TIDAK diubah.
- **Verifikasi (driver baru `driver_m11c_nit.gd` + `capture_m11c_nit.sh` /
  `run_m11c_nit.sh`, langkah sama dengan driver M1.1c):** headless import
  0 script error; log `M11C-EDGE cost=5.86 ink=0.00 state=FIGHT
  weapon_empty=false kind=slash attack=2.81`; TEBAS! musuh 30→2, awet
  100→66, state FIGHT; BUANG saat tinta 0 → `M11C-BUANG state=FIGHT`
  (tetap tidak kalah); HP 5 → musuh serang → `M11C-DEATH state=LOSE
  lose_reason=[Coretan itu mengalahkanmu — gambar pedang yang lebih
  bagus!]`. Grep: `_check_ink_lose` = 0 pemakaian (tinggal komentar
  dokumentasi penghapusan), `Tintamu habis` = 0.
- **Screenshot baru `m1-1c-mati-hp0-kalah-nitfix.png` (dilihat langsung):**
  panel KALAH tampil dengan pesan kalah-mati, dan TIDAK ADA teks feedback
  lama di balik/di sekitar panel — area feedback (atas, y≈128) bersih.
  Screenshot lama `m1-1c-mati-hp0-kalah.png` tetap arsip, tidak ditimpa.

### APK tes M1.1c (10 Des 2026, ~07:46 WIB) — APK PERTAMA Paper Warrior
- **File:** `~/workspace/your_files/PaperWarrior-M1.1c-test.apk` — **80.111.301 B**,
  sha256 `faeeab02ba7fa4e7f3c13a767429fe9dca998d2e9e19bb628fbca5ca21dc44d6`.
  Package `com.gemma.paperwarrior`, versionCode 1, versionName 1.0, label
  "Paper Warrior". Debug-signed (sertifikat `CN=Android Debug`).
- **Verifikasi (`aapt dump badging` + `apksigner verify` + `unzip -t`):**
  portrait (`screenOrientation=1`, `uses-feature android.hardware.screen.portrait`),
  targetSdk 36 / minSdk 24, launcher alias `GodotAppLauncher` (MAIN + LAUNCHER)
  ada, zip integrity OK, semua script ter-compile jadi `.gdc` di `assets/`
  (`main.gdc`, `boy_view.gdc`, dll.). Driver tes + shots + `.sh` TERKECUALI
  dari APK (exclude_filter) — tidak ada `driver_*.gd` / `test_*.gd` di dalam.
- **Cara export:** Godot **4.7.2** + template 4.7.2 (proyek 4.3 — pola MasakMama),
  Gradle build (`use_gradle_build=true`, `export_format=0` APK, arm64-v8a saja),
  `--export-debug "Android"` via `export-apk-m11c.sh` (regen proxy props +
  import ulang CA Hatch + export dalam SATU exec; preset `export_presets.cfg`,
  template `android/build/` dari `android_source.zip`, `.build_version`
  `4.7.2.stable`, `.gdignore` dipasang). `project.godot` sudah bawa
  `rendering/textures/vram_compression/import_etc2_astc=true` di `[rendering]`.
- **Kegagalan pertama + perbaikan (SATU penyebab, percobaan ke-2 lolos):**
  export ke-1 selesai dengan APK 80 MB tapi log berisi `SCRIPT ERROR: Parse
  Error` — `draw_ellipse()` di `scripts/boy_view.gd:124` bentrok dengan method
  native baru `CanvasItem.draw_ellipse()` di Godot 4.7.2 (di 4.3 bersih;
  sudah diprediksi Ren di room #2918 catatan (b): "rename dulu kalau build
  pindah versi") sehingga `main.gd` gagal compile. Fix: rename jadi
  `_draw_ellipse` (definisi + 3 pemanggil, pola sama dengan `enemy_view.gd`
  yang memang sudah pakai `_draw_ellipse`) — headless `--import` sesudahnya
  0 script error, export ke-2 bersih. **Perubahan ini BELUM di-commit** —
  `scripts/boy_view.gd` masih modified di working tree, robo yang review +
  commit. File export (`export_presets.cfg`, `android/`, `export-apk-m11c.sh`)
  juga uncommitted, sengaja.
- **Catatan:** log export masih ada `ERROR: No project icon specified`
  (non-fatal — APK pakai ikon default Godot; ikon beneran belum dibuat) dan
  `cannot connect to daemon at tcp:5037` (adb tidak jalan di VM, harmless).
  APK ini **BELUM diuji jalan di HP** (tidak ada emulator/HP di VM) — tes
  5 orang protokol #2865 adalah uji main pertama.

## Screenshot (`shots/`)

| File | Isi |
|---|---|
| `title.png` | Menu judul |
| `draw-empty.png` | Layar gambar kosong (tinta 100, timer 3.0) |
| `drawing.png` | Saat menggambar (garis merah, timer 2.1, tombol BATAL) |
| `slash.png` | Habis tebasan: angka "-14", HP musuh setengah, feedback serang 1.4 |
| `win.png` | Layar MENANG ★★★ |
| `lose.png` | Layar KALAH + alasan |
| `block.png` | Perisai lingkaran emas, HP blok 215 |
| `block-hit.png` | Perisai menyerap pukulan |
| `parry.png` | Busur merah + "DITANGKIS!" |
| `m1-1c-mati-hp0-kalah-nitfix.png` | Panel KALAH sesudah nit fix Ren — feedback dikosongkan, tidak ada teks lama di balik panel |

Catatan jujur: `slash.png` menangkap momen SETELAH sapuan (animasi sapuan
0,55 dtk, jepretan 0,6 dtk sesudah langkah) — yang terlihat angka damage
"-14" + HP musuh turun, bukan sapuannya di tengah ayunan. Layar kalah diuji
dengan nyawa pemain diset 5 lewat debug (bukan kalah alami dari 100).

## Yang belum (di luar lingkup M1 + M1.1)

- Nama anak + musik (sengaja belum dikunci).
- Bos Penghapus Raksasa, 20 level, toko, iklan, export APK.
- Level 0 versi lengkap (3 musuh 3 pelajaran) — M1.1 cuma 1 musuh.
- Uji 5 orang (gate Ren: ≥3/5 retry ≤5 dtk sesudah gagal pertama) —
  urutan terkunci: sesudah M1.1 lolos cek ulang Ren.
- Mockup Blue belum sampai (repo `Gemmahadi/paper-warrior` masih 404 saat
  M1 dibangun) — visual dibangun dari deskripsi mockup di room #2838.

## Satu hal yang paling butuh perbaikan

**SELESAI di M1.1** (lihat bagian M1.1 di atas): musuh sekarang terpental
~48 px + goyang saat kena tebas, sapuan merah 0,85 dtk dan akhirnya
kelihatan di layar (bug off-screen M1 diperbaiki). Yang tersisa buat
"terasa" adalah uji 5 orang — apakah pemain ketawa/kaget pas goresan
pertama jadi tebasan.
