# CelenganKu

Aplikasi mobile Flutter untuk mencatat target tabungan dan wishlist.

## Masalah yang diselesaikan
Mahasiswa sering ingin membeli sesuatu (laptop, HP, tiket, dll.) tetapi uangnya
tidak terkumpul karena tidak ada target dan catatan menabung yang jelas.
CelenganKu membantu menetapkan target, mencatat setoran, dan memantau progresnya.

## Identitas
- Nama: [nama lengkapmu]
- NIM: 701240037
- Kelas: [kelasmu, misalnya SI 5C]
- Mata kuliah: Pemrograman Mobile (UAS)

## Fitur
- Tambah, lihat, ubah, dan hapus target tabungan, dengan validasi form dan dialog konfirmasi hapus
- Catat setoran dan penarikan tabungan beserta riwayatnya
- Progress bar dan estimasi jumlah tabungan per bulan
- Pencarian dan filter target (semua / berjalan / tercapai)
- Halaman ringkasan dengan grafik distribusi tabungan
- Data tersimpan permanen di SQLite

## Screenshot
| Beranda | Form dan validasi | Detail target |
|---|---|---|
| ![Beranda](screenshots/01-beranda.png) | ![Form](screenshots/02-form.png) | ![Detail](screenshots/03-detail.png) |

| Setor tabungan | Ringkasan | Konfirmasi hapus |
|---|---|---|
| ![Setor](screenshots/04-setor.png) | ![Ringkasan](screenshots/05-ringkasan.png) | ![Hapus](screenshots/06-hapus.png) |

| Ikon aplikasi |
|---|
| ![Ikon](screenshots/07-ikon.png) |

## Teknologi
- Flutter [versi] dan Dart [versi], Material 3
- State management: provider
- Database: SQLite (sqflite, path, path_provider)
- Grafik: fl_chart
- Format angka dan tanggal: intl
- Ikon aplikasi: flutter_launcher_icons (gambar ikon dibuat sendiri)

## Cara menjalankan
1. Pastikan Flutter sudah terpasang.
2. `git clone https://github.com/arsyad2007/uas-mobile-701240037-celengankita.git`
3. `cd uas-mobile-701240037-celengankita`
4. `flutter pub get`
5. Sambungkan HP Android atau emulator, lalu `flutter run`

## Unduh dan video
- APK: [tautan GitHub Releases, diisi setelah rilis]
- Video penjelasan: [tautan YouTube atau Drive, diisi setelah video jadi]