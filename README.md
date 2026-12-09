# Paper Warrior — Godot 4.3 prototype

Apa yang lo gambar, itu senjata lo. Anak laki-laki dengan pensil raksasa
terdampar di dunia kertas; yang digambar jadi senjata.

## M1 (9 Des 2026, terverifikasi bisa dimainkan)
- Proyek: `m1/` (Godot 4.3, portrait 720x1280).
- Loop: menu judul → gambar pedang → TEBAS! → musuh mati → MENANG ★★★.
  Kalah (nyawa/tinta habis) → KALAH + COBA LAGI.
- Scoring v2.2 verbatim: lurus 2.81, zigzag 0.93 weak, busur 2.02 + parry,
  lingkaran = perisai. Timer 3 dtk/goresan, dunia beku saat menggambar,
  tinta longgar di awal, goresan kepotong timer = WEAK bukan nol.
- Semua aset digambar pakai kode (kertas gading bergaris, grafit, pensil
  kuning, tinta merah). Nama anak placeholder, tanpa musik (belum diputus).
- Bukti: `m1/REPORT.md` + `m1/shots/` (9 screenshot, 0 script error).
- Catatan jujur: umpan balik tebasan belum "terasa" (cuma angka + HP turun)
  — M1.1: musuh terpental/goyang + sapuan bertahan lebih lama. Layar kalah
  diuji via nyawa debug 5; jalur goresan kepotong timer baru di level kode.

## Opsi nama anak + musik
Lihat `nama-musik-opsi.md` — BELUM diputuskan, dilempar ke Adi/Ren dulu.
