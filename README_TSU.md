<p align="right">
  <strong>ID</strong> |
  <a href="README_TSU_EN.md">EN</a>
</p>

# Native Linux CHROOT on Android --- Termux `tsu`

Panduan menjalankan Linux CHROOT di Android menggunakan **`tsu` dari
Termux** untuk memperoleh akses root.

Metode ini menggunakan Bash Termux dan BusyBox Termux. Seluruh proses
pengelolaan launcher dilakukan melalui environment Termux.

> Gunakan dokumentasi ini hanya untuk `tsu_start_distro.sh` dan
> `tsu_stop_distro.sh`. Untuk metode Native Android `su`, lihat
> [README_ROOT.md](README_ROOT.md).

## Navigasi

-   [Dokumentasi utama](README.md)
-   [English version](README_TSU_EN.md)
-   [Metode Native `su`](README_ROOT.md)

## Persyaratan

-   Android dengan akses root.
-   Aplikasi Termux.
-   `tsu` dari repository paket Termux.
-   BusyBox Termux.
-   Rootfs Linux yang sesuai dengan arsitektur dan ABI perangkat.
-   Bash tersedia di `/bin/bash` dalam rootfs.
-   Ruang penyimpanan yang cukup.

## 1. Instal Dependensi

Jalankan di Termux:

``` sh
pkg update
pkg install tsu busybox wget
```

Periksa lokasi BusyBox:

``` sh
command -v busybox
```

Atau:

``` sh
ls -l "$PREFIX/bin/busybox"
```

## 2. Menyiapkan Rootfs

Buat direktori rootfs. Contoh berikut menggunakan direktori home Termux:

``` sh
mkdir -p "$HOME/debian"
```

Unduh rootfs dari sumber tepercaya dan pilih arsitektur yang sesuai:

``` sh
wget -c "ROOTFS_DOWNLOAD_URL" -O debian-rootfs.tar.xz
```

Ekstrak rootfs:

``` sh
tar xpvf debian-rootfs.tar.xz \
    --numeric-owner \
    -C "$HOME/debian"
```

Periksa hasil ekstraksi:

``` sh
ls "$HOME/debian"
ls -l "$HOME/debian/bin/bash"
```

Rootfs juga dapat ditempatkan di lokasi lain yang dapat diakses oleh
launcher dan memiliki permission yang sesuai.

## 3. Mengunduh Launcher

``` sh
wget -O tsu_start_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/tsu_start_distro.sh"

wget -O tsu_stop_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/tsu_stop_distro.sh"
```

Berikan izin eksekusi:

``` sh
chmod +x tsu_start_distro.sh tsu_stop_distro.sh
```

## 4. Konfigurasi Launcher

Edit bagian konfigurasi pada **kedua file**:

-   `tsu_start_distro.sh`
-   `tsu_stop_distro.sh`

Contoh:

``` sh
ROOTFSNAME="debian"
ROOTFSPATH="/data/data/com.termux/files/home/debian"
BB="/data/data/com.termux/files/usr/bin/busybox"
```

  Variable       Keterangan
  -------------- ----------------------------------------------
  `ROOTFSNAME`   Nama distribusi untuk pesan/status launcher.
  `ROOTFSPATH`   Path absolut direktori rootfs.
  `BB`           Path executable BusyBox Termux.

Sesuaikan path dengan instalasi Termux pada perangkat. Jangan
mengasumsikan prefix Termux selalu sama pada seluruh perangkat.

Periksa prefix dan BusyBox:

``` sh
printf '%s\n' "$PREFIX"
command -v busybox
ls -l "$PREFIX/bin/busybox"
```

## 5. Mengubah Placeholder

Jika launcher menggunakan placeholder, ganti placeholder pada kedua
file. Jalankan command dari direktori tempat launcher berada.

### `rootfs-name`

``` sh
sed -i 's/rootfs-name/debian/g' \
  tsu_start_distro.sh tsu_stop_distro.sh
```

### `rootfs-path`

Contoh untuk rootfs di home Termux:

``` sh
sed -i 's|rootfs-path|/data/data/com.termux/files/home/debian|g' \
  tsu_start_distro.sh tsu_stop_distro.sh
```

### `busybox-path`

``` sh
sed -i 's|busybox-path|/data/data/com.termux/files/usr/bin/busybox|g' \
  tsu_start_distro.sh tsu_stop_distro.sh
```

### Catatan Penggantian

-   Sesuaikan path dengan instalasi Termux dan lokasi rootfs.
-   Command menggunakan `sed -i`, sehingga file langsung diubah.
-   Jalankan command dari direktori launcher.
-   Pastikan placeholder cocok dengan isi file launcher.
-   Periksa hasil penggantian sebelum menjalankan script.
-   Metode ini tidak memerlukan placeholder `superuser-path`; akses root
    diperoleh melalui `tsu` dari Termux.

## 6. Menjalankan CHROOT

Masuk ke root shell menggunakan `tsu`:

``` sh
tsu
```

Setelah memperoleh UID 0, jalankan:

``` sh
./tsu_start_distro.sh
```

Untuk masuk menggunakan akun Linux yang sudah dibuat:

``` sh
./tsu_start_distro.sh custom-user
```

Launcher start metode ini memerlukan UID 0. Jalankan `tsu` terlebih
dahulu jika belum berada di root shell.

## 7. Menghentikan CHROOT

Keluar dari shell Linux:

``` sh
exit
```

Setelah kembali ke Termux, jalankan:

``` sh
./tsu_stop_distro.sh
```

Launcher stop akan meminta akses root melalui `su` jika belum berjalan
sebagai root, sesuai implementasi launcher.

Periksa output launcher untuk memastikan mount telah dilepas.

## Troubleshooting

### `tsu: command not found`

Pastikan `tsu` telah terpasang:

``` sh
pkg install tsu
command -v tsu
```

### Launcher meminta UID 0

Masuk ke root shell terlebih dahulu:

``` sh
tsu
```

Kemudian jalankan launcher start.

### `BusyBox not found`

Periksa lokasi BusyBox:

``` sh
command -v busybox
ls -l "$PREFIX/bin/busybox"
```

Pastikan nilai `BB` pada kedua launcher sesuai dengan lokasi binary
BusyBox Termux.

### `rootfs not found`

Periksa `ROOTFSPATH` dan pastikan direktori rootfs benar-benar tersedia:

``` sh
ls -ld "$HOME/debian"
```

### `Bash not found`

Pastikan Bash tersedia di dalam rootfs:

``` sh
ls -l "$HOME/debian/bin/bash"
```

### `Permission denied`

Pastikan launcher executable:

``` sh
chmod +x tsu_start_distro.sh tsu_stop_distro.sh
```

Pastikan akses root telah diberikan.

### `Mount failed`

Periksa akses root, BusyBox, mount point, dan status mount sebelumnya.
Jangan menjalankan beberapa launcher start secara bersamaan untuk rootfs
yang sama.

### `set: unknown option`

Launcher metode Termux menggunakan Bash Termux. Jangan menjalankan
script Bash menggunakan `/system/bin/sh`.

### Mount masih tersisa setelah stop

Pastikan tidak ada proses yang masih menggunakan rootfs. Periksa daftar
mount dan output launcher stop sebelum melakukan tindakan lanjutan.

## Catatan

-   Metode ini menggunakan `tsu` dari Termux untuk memperoleh akses
    root.
-   `tsu` bukan binary native `su`; `tsu` merupakan utilitas Termux.
-   Launcher menggunakan Bash Termux dan BusyBox Termux.
-   CHROOT tetap menggunakan kernel Android host.
-   Rootfs harus sesuai dengan arsitektur dan ABI perangkat.
-   Selalu keluar dari CHROOT sebelum menjalankan launcher stop.
-   Mount runtime perlu disiapkan kembali setelah reboot.

## Lisensi

Proyek ini menggunakan **MIT License**. Lihat file [LICENSE](LICENSE).
