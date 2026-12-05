<p align="right">
  <strong>ID</strong> |
  <a href="README_ROOT_EN.md">EN</a>
</p>

# Native Linux CHROOT on Android --- Native `su`

Panduan menjalankan Linux CHROOT di Android menggunakan **native Android
`su`** untuk memperoleh akses root.

Metode ini menggunakan `/system/bin/sh` sebagai interpreter launcher dan
BusyBox yang dikonfigurasi. Launcher dapat dijalankan dari Android Shell
maupun Termux, selama native `su`, BusyBox, dan rootfs dapat diakses
dari environment tersebut.

> Gunakan dokumentasi ini hanya untuk launcher `root_start_distro.sh`
> dan `root_stop_distro.sh`. Untuk metode Termux `tsu`, lihat
> [README_TSU.md](README_TSU.md).

## Navigasi

-   [Dokumentasi utama](README.md)
-   [English version](README_ROOT_EN.md)
-   [Metode Termux `tsu`](README_TSU.md)

## Persyaratan

-   Android dengan akses root.
-   Executable native `su` Android yang berfungsi.
-   BusyBox dengan applet `mount`, `umount`, `chroot`, dan `grep`.
-   Rootfs Linux yang sesuai dengan arsitektur dan ABI perangkat.
-   Bash tersedia di `/bin/bash` dalam rootfs.
-   Ruang penyimpanan yang cukup.

Periksa arsitektur:

``` sh
uname -m
```

Periksa lokasi executable:

``` sh
command -v su
command -v busybox
```

Jika `command -v` tidak menampilkan path yang dapat digunakan oleh
launcher, tentukan path executable secara manual.

## 1. Menyiapkan Rootfs

Jika rootfs belum disiapkan, buat direktori:

``` sh
mkdir -p /data/local/chroot-distro/debian
```

Unduh rootfs dari sumber tepercaya:

``` sh
wget -c "ROOTFS_DOWNLOAD_URL" -O debian-rootfs.tar.xz
```

Ekstrak:

``` sh
tar xpvf debian-rootfs.tar.xz \
    --numeric-owner \
    -C /data/local/chroot-distro/debian
```

Periksa rootfs:

``` sh
ls /data/local/chroot-distro/debian
ls -l /data/local/chroot-distro/debian/bin/bash
```

Jika rootfs sudah tersedia, lanjutkan ke konfigurasi launcher.

## 2. Mengunduh Launcher

``` sh
wget -O root_start_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/root_start_distro.sh"

wget -O root_stop_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/root_stop_distro.sh"
```

Berikan izin eksekusi:

``` sh
chmod +x root_start_distro.sh root_stop_distro.sh
```

## 3. Konfigurasi Launcher

Edit bagian konfigurasi pada **kedua file**:

-   `root_start_distro.sh`
-   `root_stop_distro.sh`

Contoh:

``` sh
ROOTFSNAME="debian"
ROOTFSPATH="/data/local/chroot-distro/debian"
SU="/system/xbin/su"
BB="/data/local/bin/busybox"
```

  -----------------------------------------------------------------------
  Variable                            Keterangan
  ----------------------------------- -----------------------------------
  `ROOTFSNAME`                        Nama distribusi untuk pesan/status
                                      launcher.

  `ROOTFSPATH`                        Path absolut direktori rootfs.

  `SU`                                Path executable native `su`
                                      Android.

  `BB`                                Path executable BusyBox yang
                                      menyediakan applet yang dibutuhkan.
  -----------------------------------------------------------------------

Sesuaikan semua nilai dengan perangkat. Jangan mengasumsikan lokasi `su`
selalu `/system/xbin/su`; lokasi dapat berbeda menurut root manager dan
versi Android.

Periksa file:

``` sh
ls -l /system/xbin/su
ls -l /data/local/bin/busybox
```

Pastikan keduanya tersedia dan executable. Jangan menggunakan BusyBox
Termux jika launcher dijalankan dari environment yang tidak dapat
mengakses path tersebut.

## 4. Mengubah Placeholder

Jika file launcher menggunakan placeholder, ganti placeholder pada kedua
file. Jalankan command dari direktori tempat kedua file launcher berada.

### `rootfs-name`

Ganti dengan nama distribusi, misalnya `debian`:

``` sh
sed -i 's/rootfs-name/debian/g' \
  root_start_distro.sh root_stop_distro.sh
```

### `rootfs-path`

Ganti dengan lokasi absolut rootfs:

``` sh
sed -i 's|rootfs-path|/data/local/chroot-distro/debian|g' \
  root_start_distro.sh root_stop_distro.sh
```

### `busybox-path`

Ganti dengan lokasi binary BusyBox:

``` sh
sed -i 's|busybox-path|/data/local/bin/busybox|g' \
  root_start_distro.sh root_stop_distro.sh
```

Periksa lokasi BusyBox jika belum diketahui:

``` sh
command -v busybox
```

### `superuser-path`

Ganti dengan lokasi executable native `su`:

``` sh
sed -i 's|superuser-path|/system/xbin/su|g' \
  root_start_distro.sh root_stop_distro.sh
```

Periksa lokasi `su`:

``` sh
command -v su
```

### Catatan Penggantian

-   Sesuaikan contoh path dengan lokasi sebenarnya.
-   Command menggunakan `sed -i`, sehingga file langsung diubah.
-   Jalankan command dari direktori launcher.
-   Pastikan placeholder yang digunakan memang cocok dengan isi file
    launcher.
-   Periksa hasil penggantian sebelum menjalankan script.
-   Jika path berisi karakter `|`, karakter tersebut perlu di-escape
    atau gunakan delimiter `sed` lain.

## 5. Menjalankan CHROOT

Masuk sebagai `root`:

``` sh
./root_start_distro.sh
```

Masuk menggunakan akun Linux yang sudah dibuat:

``` sh
./root_start_distro.sh custom-user
```

Jika launcher dijalankan dari shell non-root, launcher akan meminta
akses root melalui executable `SU` yang telah dikonfigurasi.

Pastikan tidak ada sesi start lain yang sedang menggunakan rootfs yang
sama.

## 6. Menghentikan CHROOT

Keluar dari shell Linux:

``` sh
exit
```

Setelah kembali ke Android Shell atau Termux, jalankan:

``` sh
./root_stop_distro.sh
```

Periksa output launcher untuk memastikan mount telah dilepas.

## Troubleshooting

### `Native su not found`

-   Periksa nilai `SU`.
-   Pastikan path mengarah ke executable native `su`, bukan script atau
    binary yang tidak kompatibel.
-   Pastikan file dapat diakses dari environment tempat launcher
    dijalankan.

### `BusyBox not found`

Periksa nilai `BB`:

``` sh
ls -l /path/to/busybox
```

Pastikan BusyBox executable dan menyediakan applet yang dibutuhkan.

### `rootfs not found`

Periksa nilai `ROOTFSPATH`:

``` sh
ls -ld /data/local/chroot-distro/debian
```

Path harus menunjuk ke direktori rootfs hasil ekstraksi.

### `Bash not found`

Pastikan file berikut tersedia:

``` sh
ls -l /data/local/chroot-distro/debian/bin/bash
```

### `Permission denied`

Pastikan launcher executable:

``` sh
chmod +x root_start_distro.sh root_stop_distro.sh
```

Pastikan akses root telah diberikan oleh root manager.

### `Mount failed`

Periksa akses root, BusyBox, mount point, dan apakah mount lama masih
aktif. Jangan menjalankan beberapa launcher start secara bersamaan pada
rootfs yang sama.

### `set: unknown option`

Launcher Native `su` menggunakan `/system/bin/sh`. Jangan menjalankannya
menggunakan interpreter yang tidak sesuai dengan shebang atau
implementasinya.

### Mount masih tersisa setelah stop

Pastikan tidak ada proses yang masih menggunakan rootfs. Periksa daftar
mount dan output launcher stop sebelum melakukan tindakan lanjutan.

## Catatan

-   Metode ini menggunakan native Android `su`, bukan `tsu`.
-   Launcher menggunakan `/system/bin/sh` sesuai implementasinya.
-   CHROOT menggunakan kernel Android host.
-   Rootfs harus sesuai dengan arsitektur dan ABI perangkat.
-   Selalu keluar dari CHROOT sebelum menjalankan launcher stop.
-   Mount runtime perlu disiapkan kembali setelah reboot.

## Lisensi

Proyek ini menggunakan **MIT License**. Lihat file [LICENSE](LICENSE).
