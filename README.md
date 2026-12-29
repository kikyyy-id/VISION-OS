# Vision OS

> Belajar dan praktikum dalam satu tempat.

Vision OS adalah hasil kustomisasi **Ubuntu 24.04 LTS** dengan desktop **Xfce** untuk kegiatan belajar dan praktikum. Proyek ini dikerjakan untuk Project Akhir Praktikum Sistem Operasi, D4 Teknologi Rekayasa Perangkat Lunak, Politeknik Negeri Banyuwangi, tahun akademik 2026/2027.

**Kelompok 01** · Ahmad Riski

## Daftar Isi

1. [Identitas produk](#identitas-produk)
2. [Fitur dan fungsinya](#fitur-dan-fungsinya)
3. [Project Akhir 1: Perancangan](#project-akhir-1-perancangan-produk)
4. [Project Akhir 2: Prototipe](#project-akhir-2-prototipe-fungsional)
5. [Project Akhir 3: Otomasi](#project-akhir-3-otomasi-aman)
6. [Project Akhir 4: Rilis ISO](#project-akhir-4-rilis-iso)
7. [Uji di VM baru dan error yang muncul](#uji-di-vm-baru-dan-error-yang-muncul)
8. [Cara memasang](#cara-memasang)
9. [Kekurangan yang diketahui](#kekurangan-yang-diketahui)

---

## Identitas Produk

| Item | Nilai |
|---|---|
| Nama | Vision OS |
| Versi | 1.0.0 (release candidate 1) |
| Arsitektur | amd64 |
| Basis | Ubuntu 24.04 LTS (ISO dasar: Kubuntu 24.04.4) |
| Desktop | Xfce |
| Display manager | SDDM |
| Pengguna sasaran | Mahasiswa yang belajar dan praktikum pemrograman |
| File ISO | `vision-os-1.0.0-rc1-amd64.iso` (6.304.714.752 byte) |
| MD5 | `3d4eaa18b8104c28a2f46321dbb7fc3e` |

Kernel, pengelola paket, dan sebagian besar aplikasi berasal dari Ubuntu. Yang dikerjakan kelompok adalah identitas, tampilan, susunan desktop, aplikasi belajar, skrip otomasi, dan resep ISO.

---

## Fitur dan Fungsinya

| Komponen | Fungsi |
|---|---|
| **Splash boot (Plymouth)** | Menutupi pesan boot dengan sambutan "Welcome to my Vision OS", pemandangan malam, dan persentase loading |
| **Layar login (SDDM, tema `vision`)** | Tempat masuk akun. Tombol ‹ › dipakai untuk berpindah akun |
| **Wallpaper** | Identitas visual di desktop dan web |
| **Panel Xfce** | Menu Vision, pengelola file, browser, terminal, pintasan aplikasi, status bahasa, jaringan, dan suara |
| **Jam Conky** | Menampilkan tanggal, jam besar, dan tulisan sambutan di desktop |
| **Terminal** | Prompt dan banner Vision OS berdasarkan nama komputer |
| **Menu Belajar** | Satu jendela pintasan untuk aplikasi belajar |
| **Web Vision OS** | Halaman belajar lokal: jadwal, materi, praktikum, tugas, dan panduan |
| **Layanan `vision-health`** | Service systemd yang berjalan dengan akun khusus, bukan root |
| **Profil `/etc/skel`** | Membuat akun baru langsung memakai tampilan yang sama |

### Menu Belajar (`vision-learning`)

Aplikasi kecil berbasis Python dan GTK. Saat dibuka, ia membuat folder `~/Materi` kalau belum ada, lalu menampilkan tombol:

| Tombol | Kegunaan |
|---|---|
| VS Code | Menulis program |
| Chrome / Firefox | Mencari referensi |
| Writer | Membuat laporan |
| Presentasi | Membuka dan membuat slide |
| PDF | Membaca modul |
| VLC | Memutar video |
| Edlink | Kelas online kampus |
| ChatGPT / Claude | Bantuan memahami materi |

### Web Vision OS (`vision-web`)

Server kecil Python yang hanya bisa diakses dari komputer sendiri (`127.0.0.1`).

Isi halaman:
- **Beranda:** progres tugas, timer fokus, dan catatan cepat.
- **Jadwal Kuliah:** menambah dan menghapus jadwal.
- **Materi:** menampilkan isi folder `~/Materi`.
- **Ruang Praktikum:** menampilkan isi folder `~/Praktikum`, bisa dibuka lewat terminal atau VS Code.
- **Daftar Tugas:** judul, deadline, dan centang selesai.
- **Buku Panduan:** cara memakai dan mengatasi masalah.

Fungsi di `server.py`:

| Fungsi | Yang dilakukan |
|---|---|
| `listing(root)` | Membaca daftar folder dan file, file tersembunyi dilewati |
| `state()` | Mengumpulkan nama pengguna, nama komputer, data tersimpan, dan daftar materi |
| `buka(what, root, rel)` | Membuka file, terminal, atau VS Code, hanya di dalam folder Materi dan Praktikum |
| `ok()` | Memeriksa token rahasia; tanpa token, permintaan ditolak (403) |
| `do_GET()` | Mengirim halaman, gambar latar, dan data |
| `do_POST()` | Menyimpan data dan menjalankan perintah buka |

Data disimpan di `~/.local/share/vision-web/data.json`. Tiap akun punya port sendiri (8700, 8701, dan seterusnya).

---

## Project Akhir 1: Perancangan Produk

**Tujuan:** menentukan pengguna, identitas, fitur utama, dan rencana uji sebelum mengubah sistem.

Yang dikerjakan:
1. Menentukan nama **Vision OS** dan arah produk untuk belajar dan praktikum.
2. Menyiapkan kit kustomisasi dari dosen di repository tim.
3. Menentukan identitas visual dan rancangan desktop.
4. Menyusun rencana pengujian dan pembagian pekerjaan.

Alat pada kit: `studio.py check` memeriksa konfigurasi, sedangkan `studio.py build` membuat pratinjau aset (wallpaper, logo, halaman sambutan, banner, launcher, checksum) tanpa mengubah sistem.

---

## Project Akhir 2: Prototipe Fungsional

**Tujuan:** menerapkan rancangan di VM Ubuntu.

1. Memasang Xfce dan menata panel serta menu.
2. Mengatur tema, ikon, wallpaper, dan jam Conky.
3. Memberi identitas pada terminal (banner dan neofetch).
4. Membuat layar login SDDM sendiri dengan tombol pindah akun.
5. Membuat splash boot Plymouth dan menyamakan persentasenya dengan proses boot.
6. Membuat Menu Belajar dan Web Vision OS.
7. Membuat akun baru otomatis mendapat tampilan yang sama.

| Masalah | Penyelesaian |
|---|---|
| Loading splash berhenti di 83% | Skala progres disesuaikan dan ditutup di 100% |
| Tulisan "OS" terpotong | Font Bebas Neue dipasang, gambar dibuat ulang |
| Terminal akun baru berbeda | Pengaturan dconf terminal ikut disalin |
| PDF terbuka di LibreOffice Draw | Evince dijadikan pembaca PDF bawaan |

---

## Project Akhir 3: Otomasi Aman

**Tujuan:** kustomisasi bisa diulang lewat skrip, bukan diklik satu per satu.

### Alur

```
kumpulkan.sh  →  install.sh  →  configure.sh  →  custom-test.sh
```

### `scripts/kumpulkan.sh` (tanpa sudo)
Menyalin kustomisasi dari akun desain ke `configs/custom/`, menulis daftar paket `packages/vision.list`, dan membuat `manifest.sha256`. Fungsi `ambil()` menyalin file sistem dengan alamat yang sama.

### `scripts/install.sh`
Memasang semua paket pada `packages/vision.list`.

### `scripts/configure.sh`
1. Memeriksa checksum semua sumber sebelum mengubah apa pun.
2. Menjalankan resep tim.
3. Menyalin hanya file yang berbeda, file lama dicadangkan ke `/var/backups/vision-os/`.
4. Mengaktifkan SDDM, dconf, Plymouth, initramfs, dan GRUB bila ada perubahan.
5. Menonaktifkan cara lama yang menyalin seluruh folder home.

### `scripts/lib/vision.sh` (fungsi bersama)

| Fungsi | Kegunaan |
|---|---|
| `die` | Menampilkan pesan `GAGAL` lalu berhenti |
| `parse_args` | Membaca `--dry-run` dan `--confirm-snapshot NAMA` |
| `require_supported_target` | Memastikan Ubuntu 24.04, sistem sedang berjalan, dan memakai sudo |
| `run_cmd` | Menjalankan perintah, atau hanya menampilkannya saat dry run |

### Cara menjalankan

```bash
bash scripts/kumpulkan.sh
sudo bash scripts/install.sh --confirm-snapshot sebelum-pa3
bash scripts/configure.sh --dry-run --confirm-snapshot sebelum-pa3
sudo bash scripts/configure.sh --confirm-snapshot sebelum-pa3
bash tests/custom-test.sh
```

### Hasil uji

| Uji | Hasil |
|---|---|
| Dry run | Rencana 30 perubahan, sistem tidak diubah |
| Penerapan pertama | 33 perubahan |
| Penerapan kedua | 0 perubahan (idempoten) |
| Sumber dirusak | Ditolak dengan pesan `GAGAL` |
| Akun baru | Tampilan tersalin |
| Reboot | Konfigurasi bertahan |
| `custom-test.sh` | 7 PASS, 0 FAIL |

`custom-test.sh` memeriksa: web menjawab, web menolak tanpa token, akses di luar folder ditolak, profil panel ada, SDDM aktif, splash terpilih, dan cara salin seluruh home sudah mati.

Catatan: reproduksi di VM bersih oleh anggota lain belum dilakukan.

---

## Project Akhir 4: Rilis ISO

**Tujuan:** menjadikan Vision OS sebuah file ISO yang bisa dipasang di komputer atau VM lain.

### Langkah
1. Memasang **Cubic** pada VM pembuatan.
2. Membuat arsip source dan memilih ISO dasar Kubuntu 24.04.4.
3. Memasang Xfce, aplikasi, tema UKUI, Dart, VS Code, dan Chrome di dalam image.
4. Memeriksa checksum, lalu menyalin file Vision OS ke image.
5. Memindahkan sesi Plasma dan mengarahkan sesi live ke Xfce.
6. Mengatur `casper.conf`, mengaktifkan SDDM, memilih splash, dan memperbarui initramfs.
7. Menambahkan Menu Belajar yang sempat tertinggal.
8. Menghapus file sementara, lalu **Generate** ISO.

### Kendala saat build

| Kendala | Penyelesaian |
|---|---|
| Skrip tim menolak mode image di Cubic | Overlay dipasang lewat skrip kecil yang tetap memeriksa checksum; deteksi chroot dilewati, `recipe.py` tidak diubah |
| Tema UKUI belum ada | Memasang paket `ukui-themes` |
| `vision-learning` tidak ikut | Disalin dari VM desain |
| Beberapa aplikasi belum ada | Daftar paket dibandingkan lalu dipasang |
| Dart tidak ditemukan | Menyalin alamat repo dan kunci Google |

---

## Uji di VM Baru dan Error yang Muncul

Pengujian dilakukan pada VM VirtualBox baru dengan EFI dan disk 25 GB. Instalasi akhirnya **berhasil**, tetapi ada beberapa masalah.

### 1. Muncul menu UEFI, tidak bisa boot
- **Penyebab:** tipe VM masih *Other* 32-bit.
- **Solusi:** ganti ke Ubuntu 64-bit, RAM 4096 MB, 2 CPU, EFI aktif.

### 2. `Failed to open the disk image file`
- **Penyebab:** salinan ISO tidak lengkap (6.304.710.864 byte, seharusnya 6.304.714.752).
- **Solusi:** salin ulang dan cocokkan MD5.

```powershell
certutil -hashfile "vision-os-1.0.0-rc1-amd64.iso" MD5
```

### 3. Layar hitam pada boot live biasa
- **Dugaan:** driver grafis.
- **Solusi:** pilih **Kubuntu (safe graphics)** di menu boot.

### 4. Kernel panic
- **Kejadian:** muncul saat boot dengan `quiet splash` dihapus.
- **Status:** penyebab belum dipastikan.

### 5. Masuk menu UEFI setelah reboot sesi live
- **Penyebab:** ISO dikeluarkan dari drive virtual saat reboot.
- **Solusi:** pasang lagi ISO lewat *Devices → Optical Drives*.

### 6. Layar hitam setelah login (sistem terpasang)
- **Gejala:** menu login normal, desktop hitam, padahal proses Xfce berjalan.
- **Penyebab:** setelan monitor VM lama (`displays.xml`) ikut tersalin ke `/etc/skel`.
- **Solusi:** tekan Ctrl+Alt+F3, login, lalu jalankan:

```bash
cd ~/.config/xfce4/xfconf/xfce-perchannel-xml
mv displays.xml displays.bak && sudo reboot
```

### 7. Jam tidak di tengah
- **Penyebab:** posisi jam diatur untuk resolusi VM lama.
- **Solusi yang dicoba:** menyamakan resolusi ke 1280x800, posisi masih perlu diperbaiki.

---

## Cara Memasang

1. Buat VM: **Ubuntu 64-bit**, **EFI aktif**, RAM 4 GB, 2 CPU, disk minimal 25 GB (disarankan 40 GB).
2. Pasang ISO, nyalakan, lalu pilih **Try or Install** atau **safe graphics**.
3. Di desktop live, buka terminal dan jalankan `sudo -E calamares`.
4. Pilih **Erase disk** (hanya untuk disk virtual kosong), buat akun, lalu **Install**.
5. Matikan VM, lepas ISO, nyalakan lagi, dan login.
6. Jika desktop hitam, ikuti solusi nomor 6.

---

## Kekurangan yang Diketahui

- [ ] `displays.xml` masih ada di ISO rc1, sehingga desktop hitam setelah instalasi
- [ ] Posisi jam belum menyesuaikan resolusi
- [ ] Satu ikon pada panel tidak tampil
- [ ] Boot mode grafis biasa perlu diuji ulang
- [ ] Perbaikan di atas direncanakan untuk rc2

---

## Catatan

Vision OS adalah proyek belajar, bukan distribusi resmi Ubuntu atau Kubuntu. Kit kustomisasi berasal dari dosen pengampu. Semua nama dan merek dagang milik pemiliknya masing-masing.
