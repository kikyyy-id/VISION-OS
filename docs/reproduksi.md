# Panduan Reproduksi Vision OS (PA3)

## Syarat
Ubuntu 24.04 pada VM bersih, snapshot `pa3-clean`, dan salinan folder
proyek ini lengkap dengan `configs/` dan `build/`.

## Langkah
1. `sudo bash scripts/install.sh --confirm-snapshot pa3-clean`
2. `sudo bash scripts/configure.sh --dry-run --confirm-snapshot pa3-clean`
3. `sudo bash scripts/configure.sh --confirm-snapshot pa3-clean`
4. `sudo reboot`
5. `sudo adduser ujibaru`, lalu login dan cek desktop
6. `bash tests/custom-test.sh`

## Langkah manual
- VS Code: `sudo snap install code --classic`
- Isi folder `~/Materi` dan `~/Praktikum`

## Pemulihan
File lama dicadangkan di `/var/backups/vision-os/`.
Jika login atau boot gagal, pulihkan snapshot VirtualBox.

## Catatan repository
Folder `configs/`, `build/`, dan kit dosen tidak disertakan, jadi langkah di atas
tidak bisa dijalankan hanya dari repository ini.

`semua.sh` menyalin isi home ke image (kecuali kunci, data browser, riwayat,
dan cache), sehingga hasil kumpulannya tidak boleh dipublikasikan.
