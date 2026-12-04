<p align="right">
  <strong>ID</strong> |
  <a href="README_EN.md">EN</a>
</p>

# Native Linux CHROOT on Android

Panduan untuk menyiapkan dan menjalankan userspace Linux di Android menggunakan **CHROOT** dan kernel Android yang sedang berjalan.

CHROOT menjalankan program Linux di dalam direktori rootfs terpisah. CHROOT tidak menjalankan kernel Linux baru, virtual machine, atau sistem operasi yang sepenuhnya terisolasi.

Repository ini menyediakan dua metode launcher:

| Metode | Launcher start | Launcher stop | Lingkungan |
|---|---|---|---|
| Native `su` | `root_start_distro.sh` | `root_stop_distro.sh` | Shell Android atau Termux, native `su`, dan BusyBox |
| Termux + `tsu` | `tsu_start_distro.sh` | `tsu_stop_distro.sh` | Bash Termux, `tsu`, dan BusyBox Termux |

Pilih metode sesuai lingkungan yang digunakan. Jangan mencampur konfigurasi path dari kedua metode.

## Persyaratan

- Perangkat Android dengan akses root.
- Rootfs Linux yang kompatibel dengan arsitektur perangkat.
- Native `su` yang berfungsi untuk metode Native `su`.
- BusyBox dengan applet `mount`, `umount`, dan `chroot`.
- Untuk metode Termux + `tsu`: Termux, `tsu`, dan BusyBox Termux.
- Ruang penyimpanan yang cukup untuk rootfs dan paket Linux.
- Rootfs menyediakan Bash di `/bin/bash`.

Periksa arsitektur perangkat:

```sh
uname -m
```

Pastikan rootfs yang digunakan kompatibel dengan arsitektur dan ABI perangkat.

## Menyiapkan Rootfs

Buat direktori untuk menyimpan rootfs. Contoh berikut menggunakan Debian di direktori home Termux:

```sh
mkdir -p "$HOME/debian"
```

Unduh rootfs dari sumber resmi distribusi atau penyedia rootfs tepercaya. Ganti URL contoh berikut dengan URL arsip rootfs yang benar:

```sh
wget -c "ROOTFS_DOWNLOAD_URL" -O debian-rootfs.tar.xz
```

Ekstrak arsip dengan mempertahankan numeric ownership:

```sh
tar -xpf debian-rootfs.tar.xz \
    --numeric-owner \
    -C "$HOME/debian"
```

Periksa struktur rootfs dan pastikan direktori seperti `bin`, `etc`, `usr`, dan `var` tersedia:

```sh
ls "$HOME/debian"
ls -l "$HOME/debian/bin/bash"
```

Jangan mengekstrak rootfs ke direktori yang sama dengan file arsip.

## Metode A — Native `su`

Gunakan metode ini jika ingin menjalankan launcher melalui native Android `su`. Script menggunakan interpreter `/system/bin/sh`, sehingga tidak bergantung pada Bash Termux. Path `SU` dan `BB` harus menunjuk ke executable yang dapat diakses dari shell yang digunakan.

### Unduh launcher

```sh
wget -O root_start_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/root_start_distro.sh"

wget -O root_stop_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/root_stop_distro.sh"
```

Berikan izin eksekusi:

```sh
chmod +x root_start_distro.sh root_stop_distro.sh
```

### Konfigurasi launcher

Edit bagian konfigurasi pada **kedua file** (`root_start_distro.sh` dan `root_stop_distro.sh`):

```sh
ROOTFSNAME="debian"
ROOTFSPATH="/path/to/debian"
SU="/path/to/native/su"
BB="/path/to/busybox"
```

Sesuaikan nilai berikut:

- `ROOTFSNAME`: nama distribusi untuk pesan status.
- `ROOTFSPATH`: lokasi direktori rootfs.
- `SU`: path executable native `su` Android.
- `BB`: path executable BusyBox.

Pastikan `SU` dan `BB` menunjuk ke file executable yang benar. Launcher memvalidasi path tersebut sebelum melanjutkan.

### Jalankan CHROOT

Masuk sebagai `root`:

```sh
./root_start_distro.sh
```

Masuk menggunakan akun Linux yang sudah dibuat di rootfs:

```sh
./root_start_distro.sh custom-user
```

Jika dijalankan dari shell non-root, launcher meminta akses root melalui executable `SU` yang dikonfigurasi.

### Hentikan CHROOT

Keluar dari lingkungan Linux:

```sh
exit
```

Setelah kembali ke shell Android atau Termux, jalankan:

```sh
./root_stop_distro.sh
```

## Metode B — Termux + `tsu`

Gunakan metode ini jika rootfs dan launcher dikelola dari Termux. Launcher `tsu_start_distro.sh` menggunakan Bash Termux dan mengharuskan proses sudah memiliki UID 0 sebelum dijalankan.

### Pasang dependensi

Di Termux:

```sh
pkg update
pkg install tsu busybox wget
```

### Unduh launcher

```sh
wget -O tsu_start_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/tsu_start_distro.sh"

wget -O tsu_stop_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/tsu_stop_distro.sh"
```

Berikan izin eksekusi:

```sh
chmod +x tsu_start_distro.sh tsu_stop_distro.sh
```

### Konfigurasi launcher

Edit bagian konfigurasi pada **kedua file** (`tsu_start_distro.sh` dan `tsu_stop_distro.sh`):

```sh
ROOTFSNAME="debian"
ROOTFSPATH="/data/data/com.termux/files/home/debian"
BB="/data/data/com.termux/files/usr/bin/busybox"
```

Sesuaikan:

- `ROOTFSNAME`: nama distribusi.
- `ROOTFSPATH`: lokasi rootfs yang sebenarnya.
- `BB`: path BusyBox Termux.

Periksa lokasi BusyBox:

```sh
ls -l "$PREFIX/bin/busybox"
```

### Jalankan CHROOT

Masuk ke root shell Termux:

```sh
tsu
```

Masuk sebagai `root`:

```sh
./tsu_start_distro.sh
```

Masuk menggunakan akun Linux yang sudah dibuat:

```sh
./tsu_start_distro.sh custom-user
```

Jika launcher dijalankan tanpa UID 0, launcher akan menampilkan instruksi untuk menjalankan `tsu`. Jalankan `tsu`, kemudian ulangi perintah start.

### Hentikan CHROOT

Keluar dari lingkungan Linux:

```sh
exit
```

Setelah kembali ke Termux, jalankan:

```sh
./tsu_stop_distro.sh
```

Launcher stop akan meminta akses root melalui `su` jika belum dijalankan sebagai root.

## Menggunakan Akun Linux

Kedua launcher `start` menerima satu argumen username:

```sh
./root_start_distro.sh custom-user
```

atau:

```sh
./tsu_start_distro.sh custom-user
```

Tanpa argumen, launcher masuk sebagai `root`.

Dengan argumen username, launcher:

1. Memvalidasi format username.
2. Memeriksa akun pada `/etc/passwd` di rootfs.
3. Membaca login shell yang terdaftar untuk akun tersebut.
4. Memastikan login shell tersedia dan executable.
5. Memastikan `su` tersedia di `/bin/su` atau `/usr/bin/su` di dalam rootfs.
6. Menjalankan `su -l USER` dari dalam rootfs.

Akun harus sudah dibuat sebelum digunakan. Contoh pada Debian:

```sh
useradd -m -s /bin/bash custom-user
passwd custom-user
```

Periksa akun:

```sh
getent passwd custom-user
```

Pastikan login shell akun menunjuk ke file executable yang tersedia di rootfs. Launcher tidak membuat akun secara otomatis dan tidak mengubah `/etc/passwd`.

## Konfigurasi Jaringan

CHROOT menggunakan jaringan dan kernel Android yang sedang berjalan. Jika resolusi DNS belum berfungsi, periksa `/etc/resolv.conf` di dalam rootfs.

Contoh konfigurasi DNS:

```sh
printf 'nameserver 1.1.1.1\n' > /etc/resolv.conf
```

Sesuaikan alamat DNS dengan resolver yang ingin digunakan. Periksa juga `/etc/hosts` dan pastikan terdapat entri localhost:

```text
127.0.0.1 localhost
```

Uji koneksi jika utilitas yang diperlukan tersedia:

```sh
ping -c 3 1.1.1.1
ping -c 3 deb.debian.org
```

Kegagalan `ping` tidak selalu berarti seluruh koneksi jaringan gagal. Pembatasan permission atau kemampuan jaringan Android dapat memengaruhi utilitas tersebut.

## Menghentikan CHROOT

Pastikan proses yang berjalan di dalam CHROOT sudah dihentikan dan keluar dari shell CHROOT sebelum menjalankan launcher stop.

Launcher stop melepas mount yang dibuat oleh launcher, dengan urutan child mount lebih dahulu:

1. `dev/shm`
2. `dev/pts`
3. `sdcard` jika tersedia dan ter-mount
4. `proc`
5. `sys`
6. `dev`

Launcher saat ini **tidak membuat bind mount khusus untuk `/home`**, sehingga tidak ada target unmount `/home`.

Periksa keluaran launcher stop untuk melihat sisa mount. Jika masih ada mount di bawah direktori rootfs, periksa proses yang masih menggunakan mount tersebut sebelum mencoba melepasnya kembali.

## Troubleshooting

### `Permission denied`

Pastikan file launcher memiliki izin eksekusi:

```sh
chmod +x ./*_start_distro.sh ./*_stop_distro.sh
```

Pastikan juga perintah dijalankan dengan akses root sesuai metode yang dipilih.

### `Native su not found`

Periksa nilai `SU` pada launcher Native `su`. Path harus menunjuk ke executable native `su` yang dapat digunakan untuk memperoleh akses root.

### `BusyBox not found`

Periksa nilai `BB` dan pastikan file BusyBox tersedia serta executable:

```sh
ls -l /path/to/busybox
```

### `rootfs not found`

Periksa `ROOTFSPATH`. Nilainya harus menunjuk ke direktori rootfs hasil ekstraksi, bukan ke file arsip.

### `Bash not found`

Launcher memerlukan executable Bash di:

```text
ROOTFSPATH/bin/bash
```

Pastikan rootfs yang diekstrak memiliki Bash.

### `User does not exist`

Periksa akun di dalam rootfs:

```sh
getent passwd custom-user
```

Jika belum ada, buat akun terlebih dahulu.

### `'su' not found inside rootfs`

Untuk masuk menggunakan akun non-root, rootfs harus menyediakan `su` di `/bin/su` atau `/usr/bin/su`. Instal paket yang menyediakan utilitas `su` sesuai distribusi yang digunakan.

### `Login shell is missing or not executable`

Periksa field login shell pada `/etc/passwd`. Pastikan file tersebut tersedia dan executable di dalam rootfs.

### `Mount failed`

Periksa akses root, dukungan applet `mount` pada BusyBox, dan kondisi mount point. Jangan menjalankan beberapa launcher start secara bersamaan untuk rootfs yang sama.

### `set: unknown option`

Gunakan launcher sesuai interpreter-nya:

- Native `su`: `/system/bin/sh`.
- Termux + `tsu`: Bash Termux.

Jangan menjalankan script Bash menggunakan `/system/bin/sh`.

## Batasan

- CHROOT menggunakan kernel Android host; CHROOT tidak menyediakan kernel Linux independen.
- CHROOT bukan pengganti virtual machine dan bukan batas keamanan yang kuat terhadap proses root.
- Rootfs harus kompatibel dengan arsitektur dan ABI perangkat.
- Fitur Linux tertentu bergantung pada konfigurasi kernel Android dan permission yang tersedia.
- Mount yang dibuat launcher bersifat runtime dan perlu disiapkan kembali setelah reboot.
- Launcher hanya menyiapkan mount yang tercantum di dalam script. Mount tambahan harus dikelola secara terpisah.
- Jangan menjalankan launcher stop ketika masih ada proses yang aktif menggunakan mount rootfs.

## Lisensi

Proyek ini didistribusikan di bawah **MIT License**. Lihat file [`LICENSE`](LICENSE) untuk teks lisensi lengkap.
