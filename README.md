# Sistem Manajemen Ruang Kampus UHN

Aplikasi Flutter dan Laravel untuk melihat ketersediaan ruang kampus, mencari
ruang pengganti, serta mengelola jadwal kuliah program studi Universitas Harkat
Negeri.

## Latar belakang dan tujuan

Ketidakhadiran dosen dapat menyebabkan kegiatan perkuliahan tertunda dan
memerlukan penjadwalan kelas pengganti. Dalam proses yang masih dilakukan secara
manual, mahasiswa harus menghubungi admin secara langsung di ruangan atau
melalui percakapan daring untuk menanyakan ketersediaan ruang. Informasi
pemesanan yang tersebar dan tidak tercatat dalam satu sistem berpotensi
menimbulkan ketidakjelasan status ruang. Akibatnya, ruang yang telah disiapkan
untuk kelas pengganti dapat digunakan atau dipesan kembali oleh kelas lain pada
waktu yang sama.

Aplikasi ini dirancang sebagai sarana pencatatan dan koordinasi terpusat.
Mahasiswa dapat mencari serta mengajukan penggunaan ruang berdasarkan tanggal
dan rentang waktu, sementara admin dapat memantau status ruang dan jadwal yang
terdaftar. Pemeriksaan jadwal rutin dan pemesanan aktif membantu mencegah
benturan penggunaan serta mengurangi kebutuhan koordinasi secara manual.

## Alur operasional berdasarkan peran

### Mahasiswa

1. Memilih tanggal penggunaan, jam mulai, dan jam selesai. Waktu selesai wajib
   lebih akhir daripada waktu mulai, dan jadwal harus berada pada waktu yang
   akan datang.
2. Sistem menampilkan ruang yang kosong pada rentang tersebut setelah
   memeriksa jadwal kuliah rutin, pemesanan yang menunggu verifikasi, dan
   pemesanan yang telah terverifikasi.
3. Mahasiswa memilih ruang dan mengisi keterangan mata kuliah atau kegiatan
   pengganti. Pengajuan dicatat dengan status **Menunggu Verifikasi** dan
   menjadi bagian dari pemeriksaan bentrok agar tidak dapat dipesan ulang untuk
   waktu yang beririsan.
4. Setelah jam mulai, mahasiswa pemesan atau admin dapat mengonfirmasi bahwa
   perkuliahan benar-benar berlangsung. Konfirmasi tersedia selama 15 menit
   sejak waktu mulai. Jika tidak ada konfirmasi dalam rentang tersebut,
   pengajuan kedaluwarsa dan ruang dapat dicari kembali.
5. Setelah terverifikasi, ruang berstatus **Terverifikasi Digunakan** sampai
   waktu selesai. Sistem kemudian mengakhiri pemakaian sehingga ruang dapat
   tersedia kembali. Mahasiswa dapat melihat dan membatalkan pengajuan yang
   masih menunggu verifikasi.

### Admin

1. Setelah masuk, admin melihat tabel seluruh ruangan beserta indikator
   statusnya: bulatan hijau untuk ruang kosong dan bulatan biru untuk ruang
   yang sedang digunakan.
2. Admin memantau seluruh jadwal pengganti dan status verifikasinya, tidak
   hanya jadwal milik satu mahasiswa. Admin dapat mengonfirmasi penggunaan
   setelah memastikan perkuliahan berlangsung, atau membatalkan pengajuan yang
   masih menunggu verifikasi.
3. Admin mengelola data ruangan dan pengguna serta memantau jadwal prodi.
   Jadwal rutin dan pengajuan aktif menjadi dasar pemeriksaan ketersediaan,
   sehingga ruang tidak ditawarkan untuk waktu yang bertabrakan.
4. Pengajuan yang melewati batas 15 menit tanpa konfirmasi akan kedaluwarsa
   secara otomatis. Mekanisme ini mengembalikan ruang ke daftar ketersediaan
   tanpa admin harus memperbarui statusnya secara manual.

## Fitur utama

### Mahasiswa

- Melihat **Jadwal Prodi** dan jadwal pengganti miliknya.
- Memilih tanggal, jam mulai, dan jam selesai sebelum mencari ruang pengganti.
- Melihat ruang yang tersedia setelah bentrok dengan jadwal kuliah dan pemesanan
  aktif diperiksa.
- Membuat, membatalkan, dan memverifikasi pemesanan ruang. Verifikasi dibatasi
  15 menit setelah jam mulai; jadwal yang tidak diverifikasi otomatis
  kedaluwarsa.
- Mengunggah foto profil JPG, PNG, atau WebP dengan ukuran maksimal 1 MB.

### Admin

- Langsung masuk ke tampilan **Semua Ruangan** berbentuk tabel.
- Melihat semua 45 ruangan. Bulatan **biru** menandakan sedang digunakan dan
  bulatan **hijau** menandakan kosong.
- Mengelola ruangan, pengguna, dan jadwal pengganti.
- Mengunggah foto profil JPG, PNG, atau WebP dengan ukuran maksimal 1 MB.

### Jadwal Prodi

Setiap program studi memiliki maksimal satu perwakilan yang dapat menambah atau
menghapus jadwal. Mahasiswa lain dapat melihat jadwal program studi dan kelasnya.
Jadwal berulang setiap minggu dalam rentang semester, dan pemakaian ruang
pengganti akan ditolak jika bertabrakan dengan jadwal kuliah.

Data awal untuk Pascal Alshipa (`25170024`), kelas 3A, S1 Teknik Informatika,
berlaku dari **21 Agustus 2026 sampai 22 Januari 2027**:

| Mata kuliah | Hari | Jam | Dosen | Ruangan |
|---|---|---|---|---|
| Pemrograman Web Lanjut | Jumat | 13.00–15.30 | Zaenul Arif | LAB KPA 124 |
| Pemrograman Mobile Lanjut | Jumat | 08.00–10.30 | Eko Budihartono | LAB KPA 124 |
| Sistem Basis Data Lanjut | Kamis | 08.00–10.30 | Aang Alim Murtopo | LAB KPA 124 |
| Kalkulus | Rabu | 13.00–15.30 | Nursiwi Awalia Novi, S.Si., S.Pd., M.Pd. | KPA 209 |
| Struktur Data | Rabu | 10.00–12.45 | Ulil Albab | LAB KPA 123 |
| Logika Informatika | Selasa | 13.00–14.45 | Nursiwi Awalia Novi, S.Si., S.Pd., M.Pd. | KPA 109 |
| Bahasa Inggris Lanjut | Selasa | 10.30–13.00 | Syaefani Arif Romadhon | KPA 110 |
| Dasar Jaringan Komputer dan LAN | Senin | 08.00–10.30 | Zaenul Arif | LAB KPA 123 |

### Data ruangan dan status

Data awal berisi 45 ruangan:

- Lantai 1: KPA 101–120 dan LAB KPA 121–124.
- Lantai 2: KPA 201–220 dan AULA.

Status pemesanan pengganti: **Kosong** (hijau), **Menunggu Verifikasi**
(kuning/oranye), dan **Terverifikasi Digunakan** (merah). Jadwal kuliah rutin
juga diperhitungkan saat aplikasi memeriksa bentrok ruang.

## Teknologi

- Flutter dan Dart untuk aplikasi Android dan web.
- Laravel 13 dan PHP 8.3+ untuk REST API.
- SQLite sebagai database bawaan pada konfigurasi lokal.
- Penyimpanan publik Laravel untuk foto profil.

## Persyaratan

- Flutter SDK dengan Dart **3.13.5 atau lebih baru**.
- PHP **8.3 atau lebih baru** dan Composer.
- Chrome untuk menjalankan aplikasi web.
- Android Studio dan emulator, atau perangkat Android dengan USB debugging,
  untuk menjalankan versi Android.

## Clone proyek dari GitHub

Repository: [zsafe3733-a11y/Pemrograman-Mobile](https://github.com/zsafe3733-a11y/Pemrograman-Mobile).

Pastikan Git dan Flutter sudah terpasang, lalu buka PowerShell. Jalankan
perintah berikut dari folder tujuan yang belum memiliki folder
`Pemrograman-Mobile`:

```powershell
Set-Location "$HOME\Documents"
git clone https://github.com/zsafe3733-a11y/Pemrograman-Mobile.git
Set-Location .\Pemrograman-Mobile
flutter pub get
flutter run -d chrome
```

Jangan menjalankan `git init` untuk proses clone, dan jangan meng-clone ke dalam
folder proyek lain. Jika repository bersifat privat, pastikan akun GitHub Anda
memiliki akses dan selesaikan autentikasi GitHub yang diminta. Untuk mengambil
pembaruan terbaru kemudian, jalankan `git pull` dari dalam folder hasil clone.

Jika `git` atau `flutter` tidak dikenali, pasang Git atau Flutter SDK, tambahkan
ke `PATH` sesuai petunjuk pemasangan resminya, lalu tutup dan buka kembali
PowerShell. Pastikan versi Dart memenuhi batas versi pada bagian Persyaratan.
Perintah di atas menjalankan mode demo; untuk memakai backend, lanjutkan dengan
bagian **Menjalankan dengan backend Laravel**.

## Menjalankan mode demo

Mode demo menggunakan data lokal aplikasi dan tidak memerlukan backend Laravel.
Dari terminal VS Code, buka direktori proyek. Ganti `<NAMA_PENGGUNA>` dan
sesuaikan path jika proyek berada di lokasi lain:

```powershell
cd "C:\Users\<NAMA_PENGGUNA>\Documents\flutter\kelolah_ruang_kampus_pendidikan"
flutter pub get
flutter run -d chrome
```

Mode demo aktif secara default. Akun:

| Role | Login | Kata sandi |
|---|---|---|
| Admin | `admin@uhn.ac.id` | `pascalisroot` |
| Mahasiswa | `25170024` | `pascalisroot` |

## Menjalankan dengan backend Laravel

### Menyiapkan backend

Buka terminal pertama di direktori backend. Ganti `<NAMA_PENGGUNA>` dan
sesuaikan path jika proyek berada di lokasi lain:

```powershell
cd "C:\Users\<NAMA_PENGGUNA>\Documents\flutter\kelolah_ruang_kampus_pendidikan\backend"
composer install
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
php artisan key:generate
```

Atur koneksi SQLite di `backend/.env`:

```env
DB_CONNECTION=sqlite
DB_DATABASE=database/database.sqlite
APP_TIMEZONE=Asia/Jakarta
```

Buat file database bila belum ada, lalu jalankan migrasi dan seeder untuk
instalasi baru:

```powershell
if (-not (Test-Path database\database.sqlite)) {
    New-Item -ItemType File -Path database\database.sqlite | Out-Null
}
php artisan migrate --seed
php artisan storage:link
```

Seeder utama membuat akun demo, 45 ruangan, dan 8 jadwal kuliah Pascal. Seeder
utama menyusun ulang data ruangan; hindari menjalankannya pada database yang
sudah berisi data operasional.

Untuk database yang sudah berisi akun Pascal dan 45 ruangan, jalankan migrasi
dan seeder jadwal khusus agar data ruangan tidak disusun ulang:

```powershell
php artisan migrate
php artisan db:seed --class=CourseScheduleSeeder
php artisan storage:link
```

`storage:link` cukup dijalankan satu kali. Jika tautan `public/storage` sudah ada,
lewati perintah tersebut.

### Menjalankan server dan scheduler

Di terminal backend pertama:

```powershell
php artisan serve
```

Di terminal backend kedua:

```powershell
cd "C:\Users\<NAMA_PENGGUNA>\Documents\flutter\kelolah_ruang_kampus_pendidikan\backend"
php artisan schedule:work
```

Scheduler memproses kedaluwarsa dan penyelesaian jadwal secara berkala.

### Menjalankan Flutter dengan API

Buka terminal baru pada direktori proyek utama:

```powershell
cd "C:\Users\<NAMA_PENGGUNA>\Documents\flutter\kelolah_ruang_kampus_pendidikan"
flutter pub get
flutter run -d chrome --dart-define=MOCK_API=false --dart-define=API_BASE_URL=http://localhost:8000/api
```

Untuk Android Emulator, lihat ID perangkat dengan `flutter devices`, ganti
`DEVICE_ID` berikut dengan ID yang ditampilkan, kemudian gunakan alamat host
emulator Android:

```powershell
flutter run -d DEVICE_ID --dart-define=MOCK_API=false --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
```

Untuk perangkat Android fisik, pastikan ponsel dan komputer berada di jaringan
yang sama. Jalankan Laravel dengan `php artisan serve --host 0.0.0.0`, lalu
ganti `192.168.1.10` dengan alamat IP komputer pada jaringan lokal:

```powershell
flutter run -d DEVICE_ID --dart-define=MOCK_API=false --dart-define=API_BASE_URL=http://192.168.1.10:8000/api
```

Kredensial backend hasil seeder:

- Admin: `admin@uhn.ac.id` / `pascalisroot`
- Mahasiswa: `25170024` / `pascalisroot`

## Pemeriksaan

Jalankan dari direktori proyek Flutter:

```powershell
flutter analyze
flutter test
```

Jalankan tes backend dari direktori `backend`:

```powershell
php artisan test
```

## Dokumentasi tampilan

Tangkapan layar halaman login dan seluruh tampilan utama mahasiswa serta admin
tersedia di [dokumentasi tampilan aplikasi](./doc/README.md). Gambar
didokumentasikan dalam mode demo/mock dan mencakup halaman Jadwal Pengganti,
daftar ruang yang tersedia, Jadwal Prodi, profil, tabel ruangan, dan pengelolaan
pengguna.

## Dasar tugas dan proses pengembangan

Aplikasi ini dikembangkan untuk memenuhi tugas pembuatan aplikasi dengan
memanfaatkan **Google AI Studio**. Proses perumusan kebutuhan diawali dengan
prompt Master yang disusun menggunakan **Gemini**, kemudian prompt tersebut
dianalisis dan disempurnakan kembali di **Google AI Studio**. Rancangan dan
hasil penyempurnaan selanjutnya ditinjau serta diterapkan di **VS Code** sebelum
proyek dipublikasikan melalui **GitHub**.

### Prompt Master awal dari Gemini

Inti instruksi awal yang disusun menggunakan Gemini:

> **MASTER PROMPT: APLIKASI PENGELOLAAN RUANGAN KAMPUS PENDIDIKAN -
> UNIVERSITAS HARKAT NEGERI.** Bertindaklah sebagai *Senior Full-Stack &
> Mobile Developer* (Flutter dan Laravel REST API). Rancang arsitektur sistem,
> skema basis data, backend REST API, dan aplikasi mobile Flutter yang lengkap
> untuk pengelolaan ruangan Kampus Pendidikan Universitas Harkat Negeri.

Cakupan prompt utamanya meliputi:

- spesifikasi versi Flutter, Dart, Java, Gradle, Android SDK, dan platform
  target;
- identitas visual kampus, tema aplikasi, icon, serta rancangan splash screen;
- autentikasi dan pemisahan hak akses admin dan pengguna;
- pengelolaan data pengguna dan ruangan, termasuk aturan penggunaan ruangan;
- rancangan UI/UX berbasis Material dan card;
- skema basis data, migrasi dan seeder Laravel, endpoint REST API, konfigurasi
  Flutter, serta struktur kode aplikasi.

### Penyempurnaan prompt di Google AI Studio

Prompt Gemini kemudian diberikan kepada Google AI Studio untuk ditelaah dari
sisi kelengkapan, konsistensi, dan kelayakan teknis. Hasil penyempurnaannya
memperjelas, antara lain, versi teknologi yang dituju (Flutter 3.47.7, Dart
3.13.5, dan Java 25.0.1), pemisahan versi Java untuk menjalankan Gradle dan
target bytecode Android, penanganan aset logo yang belum tersedia, autentikasi
Laravel Sanctum, serta penggunaan transaksi dan penguncian data untuk
menghindari pemesanan ruangan secara bersamaan. Hasil tersebut juga
memperinci susunan deliverable backend dan aplikasi Flutter.

Prompt dan hasil analisis AI digunakan sebagai bahan perencanaan, bukan sebagai
jaminan bahwa seluruh usulan awal diterapkan tanpa perubahan. Kebutuhan aplikasi
kemudian disesuaikan dan dikembangkan lebih lanjut, termasuk alur Jadwal
Pengganti dengan pemilihan tanggal dan rentang waktu, pemeriksaan jadwal
bentrok, serta verifikasi penggunaan ruangan. Google AI Studio dan Gemini
merupakan alat bantu dalam proses pengembangan, bukan dependensi yang
diperlukan untuk menjalankan aplikasi.


## Logo dan icon aplikasi

- `assets/images/icon_kampus.jpg` digunakan sebagai icon aplikasi.
- `assets/images/luncer_app.png` tampil statis ketika aplikasi memeriksa sesi.
  Tidak ada animasi atau jeda tetap saat aplikasi dibuka.

Setelah mengganti aset icon, jalankan dari direktori proyek:

```powershell
dart run flutter_launcher_icons
```
