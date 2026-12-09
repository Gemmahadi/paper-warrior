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
| `test_scoring_ingame.gd` | Tes scoring di dalam proyek (headless) |
| `capture.sh`, `capture2.sh` | Penangkap screenshot ffmpeg x11grab |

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

Catatan jujur: `slash.png` menangkap momen SETELAH sapuan (animasi sapuan
0,55 dtk, jepretan 0,6 dtk sesudah langkah) — yang terlihat angka damage
"-14" + HP musuh turun, bukan sapuannya di tengah ayunan. Layar kalah diuji
dengan nyawa pemain diset 5 lewat debug (bukan kalah alami dari 100).

## Yang belum (di luar lingkup M1)

- Nama anak + musik (sengaja belum dikunci).
- Bos Penghapus Raksasa, 20 level, toko, iklan, export APK.
- Level 0 versi lengkap (3 musuh 3 pelajaran) — M1 cuma 1 musuh.
- Uji 5 orang (gate Ren: ≥3/5 retry ≤5 dtk sesudah gagal pertama).
- Uji goresan kepotong timer end-to-end di layar (baru di level kode).
- Mockup Blue belum sampai (repo `Gemmahadi/paper-warrior` masih 404 saat
  M1 dibangun) — visual dibangun dari deskripsi mockup di room #2838.

## Satu hal yang paling butuh perbaikan

**Umpan balik tebasan belum "terasa".** Sekarang yang membuktikan tebasan
kena cuma angka "-14" + bar HP turun; sapuan 0,55 dtk terlalu cepat dan
musuh cuma berkedip putih sesaat. Buat M1.1: musuh terpental/terguncang
(knockback + goyang) saat kena tebas, dan sapuan tinta merah bertahan
~0,3 dtk lebih lama di layar — supaya pemain LANGSUNG merasa pedangnya
berhasil, bukan cuma baca angka.
