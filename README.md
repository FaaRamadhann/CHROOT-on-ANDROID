<p align="right">
  <strong>ID</strong> |
  <a href="README_EN.md">EN</a>
</p>

# Native Linux CHROOT on Android

Panduan instalasi dan penggunaan Linux userspace di Android menggunakan **CHROOT** dan kernel Android yang sedang berjalan.

CHROOT menjalankan program Linux dari direktori root filesystem (rootfs) terpisah. CHROOT **bukan** virtual machine dan tidak menjalankan kernel Linux baru.

Repository ini menyediakan dua metode launcher:

| Metode | Start launcher | Stop launcher | Environment |
|---|---|---|---|
| Native `su` | `root_start_distro.sh` | `root_stop_distro.sh` | Android shell atau Termux, native `su`, dan BusyBox |
| Termux + `tsu` | `tsu_start_distro.sh` | `tsu_stop_distro.sh` | Termux Bash, `tsu`, dan Termux BusyBox |

Pilih satu metode berdasarkan environment yang digunakan. Kedua metode memiliki konfigurasi path dan interpreter yang berbeda. **Jangan mencampur launcher atau konfigurasi dari kedua metode.**

## Persyaratan

- Perangkat Android dengan akses root.
- Rootfs Linux yang sesuai dengan arsitektur dan ABI perangkat.
- BusyBox dengan applet `mount`, `umount`, `chroot`, dan `grep`.
- Rootfs menyediakan Bash di `/bin/bash`.
- Ruang penyimpanan yang cukup untuk rootfs dan paket Linux.
- Untuk metode Native `su`: executable native `su` Android.
- Untuk metode Termux + `tsu`: Termux, `tsu`, dan BusyBox Termux.

Periksa arsitektur perangkat:

```sh
uname -m
```

Pastikan arsitektur rootfs sesuai dengan hasil pemeriksaan perangkat.

## 1. Menyiapkan Direktori Rootfs

Buat direktori untuk rootfs. Contoh berikut menggunakan Debian:

```sh
mkdir -p /data/local/chroot-distro/debian
```

Gunakan lokasi yang dapat diakses oleh launcher yang dipilih. Untuk metode Termux + `tsu`, rootfs juga dapat ditempatkan di direktori home Termux.

## 2. Mengunduh dan Mengekstrak Rootfs

Unduh rootfs dari sumber distribusi atau penyedia rootfs tepercaya. Pilih image yang sesuai dengan arsitektur perangkat.

Contoh:

```sh
wget -c "ROOTFS_DOWNLOAD_URL" -O debian-rootfs.tar.xz
```

Ganti `ROOTFS_DOWNLOAD_URL` dengan URL arsip rootfs yang benar.

Ekstrak ke direktori rootfs:

```sh
tar xpvf debian-rootfs.tar.xz \
    --numeric-owner \
    -C /data/local/chroot-distro/debian
```

Pastikan struktur rootfs tersedia:

```sh
ls /data/local/chroot-distro/debian
ls -l /data/local/chroot-distro/debian/bin/bash
```

Direktori seperti `bin`, `etc`, `usr`, dan `var` seharusnya tersedia. Jangan mengekstrak arsip ke dalam direktori yang sama dengan file arsip.

## 3. Memilih Metode Launcher

### Metode A — Native `su`

Gunakan metode ini jika ingin menjalankan CHROOT melalui native Android `su`. Launcher menggunakan `/system/bin/sh` dan BusyBox yang dikonfigurasi. Metode ini dapat dijalankan dari Android shell atau Termux, selama path native `su`, BusyBox, dan rootfs dapat diakses dari shell tersebut.

#### Unduh launcher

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

#### Konfigurasi launcher

Edit bagian konfigurasi pada **kedua file** (`root_start_distro.sh` dan `root_stop_distro.sh`):

```sh
ROOTFSNAME="debian"
ROOTFSPATH="/data/local/chroot-distro/debian"
SU="/path/to/native/su"
BB="/path/to/busybox"
```

Sesuaikan nilainya:

- `ROOTFSNAME`: nama distribusi untuk pesan status.
- `ROOTFSPATH`: path absolut direktori rootfs.
- `SU`: path executable native `su` Android.
- `BB`: path executable BusyBox yang menyediakan applet yang dibutuhkan.

Pastikan path `SU` dan `BB` benar serta dapat dieksekusi. Jangan menggunakan path BusyBox Termux jika launcher dijalankan dari environment yang tidak dapat mengaksesnya.


## Mengubah Placeholder

Sebelum menjalankan script, ubah placeholder pada file `*_start_distro.sh` dan `*_stop_distro.sh` sesuai dengan konfigurasi perangkat dan lokasi file yang digunakan.

### 1. Mengubah `rootfs-name`

Ubah `rootfs-name` menjadi nama rootfs yang digunakan.

Contoh: `debian`

```bash
sed -i 's/rootfs-name/debian/g' *_start_distro.sh *_stop_distro.sh
```

### 2. Mengubah `rootfs-path`

Ubah `rootfs-path` menjadi lokasi direktori rootfs.

Contoh: `/data/local/chroot/debian`

```bash
sed -i 's|rootfs-path|/data/local/chroot/debian|g' *_start_distro.sh *_stop_distro.sh
```

### 3. Mengubah `busybox-path`

Ubah `busybox-path` menjadi lokasi binary BusyBox.

Cek PATH `busybox`.
```bash
command -v busybox
```

Contoh: `/data/local/bin/busybox`.

```bash
sed -i 's|busybox-path|/data/local/bin/busybox|g' *_start_distro.sh *_stop_distro.sh
```

### 4. Mengubah `su` / `superuser`

Ubah `superuser-path` menjadi lokasi binary `su` (Superuser) yang tersedia pada perangkat.

Cek PATH `su ` (Superuser).
```bash
command -v su
```

Contoh: `/system/xbin/su`.

```bash
sed -i 's|superuser-path|/system/xbin/su|g' *_start_distro.sh *_stop_distro.sh
```

### Catatan

- Sesuaikan seluruh nama dan lokasi file dengan konfigurasi perangkat masing-masing.
- Jalankan command dari direktori tempat file script berada.
- Command menggunakan `sed -i`, sehingga perubahan diterapkan langsung pada file script.
- Pastikan placeholder sudah diganti sebelum menjalankan script.


#### Jalankan CHROOT

Masuk sebagai `root`:

```sh
./root_start_distro.sh
```

Masuk menggunakan akun Linux yang sudah dibuat di dalam rootfs:

```sh
./root_start_distro.sh custom-user
```

Jika launcher dijalankan dari shell non-root, launcher akan meminta akses root melalui executable `SU` yang dikonfigurasi.

#### Hentikan CHROOT

Keluar dari shell Linux:

```sh
exit
```

Setelah kembali ke Android shell atau Termux, jalankan:

```sh
./root_stop_distro.sh
```

### Metode B — Termux + `tsu`

Gunakan metode ini jika ingin mengelola CHROOT sepenuhnya dari Termux. Launcher menggunakan Bash Termux dan BusyBox Termux.

#### Instal dependensi

Di Termux:

```sh
pkg update
pkg install tsu busybox wget
```

#### Unduh launcher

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

#### Konfigurasi launcher

Edit bagian konfigurasi pada **kedua file** (`tsu_start_distro.sh` dan `tsu_stop_distro.sh`):

```sh
ROOTFSNAME="debian"
ROOTFSPATH="/data/data/com.termux/files/home/debian"
BB="/data/data/com.termux/files/usr/bin/busybox"
```

Sesuaikan:

- `ROOTFSNAME`: nama distribusi.
- `ROOTFSPATH`: path absolut rootfs.
- `BB`: path BusyBox Termux.

Periksa path BusyBox Termux:

```sh
ls -l "$PREFIX/bin/busybox"
```

#### Jalankan CHROOT

Masuk ke root shell Termux:

```sh
tsu
```

Kemudian jalankan sebagai root:

```sh
./tsu_start_distro.sh
```

Untuk masuk menggunakan akun Linux yang sudah dibuat:

```sh
./tsu_start_distro.sh custom-user
```

Launcher start Termux memerlukan UID 0. Jika belum berada di root shell, jalankan `tsu` terlebih dahulu.

#### Hentikan CHROOT

Keluar dari shell Linux:

```sh
exit
```

Setelah kembali ke Termux, jalankan:

```sh
./tsu_stop_distro.sh
```

Launcher stop akan meminta akses root melalui `su` jika belum berjalan sebagai root.

## 4. Menggunakan Akun Linux

Kedua launcher start mendukung argumen username:

```sh
./root_start_distro.sh custom-user
```

atau:

```sh
./tsu_start_distro.sh custom-user
```

Tanpa argumen, launcher masuk sebagai `root`.

Untuk login menggunakan user non-root, akun harus sudah tersedia di `/etc/passwd` rootfs. Launcher akan memeriksa akun, login shell, dan keberadaan `su` di `/bin/su` atau `/usr/bin/su` dalam rootfs.

Contoh membuat user di Debian:

```sh
useradd -m -s /bin/bash custom-user
passwd custom-user
```

Periksa akun:

```sh
getent passwd custom-user
```

Pastikan login shell user tersedia dan executable. Launcher tidak membuat akun secara otomatis.

## 5. Konfigurasi Network dan Hosts

CHROOT menggunakan network stack dan kernel Android host. Jika DNS belum berfungsi, periksa `/etc/resolv.conf` di dalam rootfs.

Contoh konfigurasi DNS:

```sh
printf 'nameserver 1.1.1.1\n' > /etc/resolv.conf
```

Pastikan `/etc/hosts` memiliki entri localhost:

```text
127.0.0.1 localhost
```

Uji koneksi jika utilitas tersedia:

```sh
ping -c 3 1.1.1.1
ping -c 3 deb.debian.org
```

Kegagalan `ping` tidak selalu berarti seluruh koneksi jaringan gagal. Permission dan kemampuan jaringan Android dapat memengaruhi utilitas tersebut.

## 6. Android Groups

Beberapa aplikasi dan operasi jaringan di userspace Linux dapat memerlukan Android-related groups. Kebutuhan dan GID dapat berbeda berdasarkan perangkat serta distribusi.

Periksa grup yang tersedia sebelum menambahkan grup:

```sh
getent group
```

Contoh grup yang umum ditemukan pada Android:

```sh
groupadd -g 3003 aid_inet
groupadd -g 3004 aid_net_raw
```

Jangan membuat grup duplikat atau menggunakan GID yang sudah dipakai. Tambahkan grup ke akun hanya jika memang diperlukan oleh konfigurasi aplikasi.

## 7. Memperbarui dan Menginstal Package

Untuk distribusi berbasis Debian:

```sh
apt update
apt upgrade
```

Contoh instalasi utilitas:

```sh
apt install nano vim git sudo net-tools
```

Ketersediaan paket bergantung pada distribusi dan repository yang digunakan.

## 8. Membuat User dan Mengatur Sudo

Buat user jika belum tersedia:

```sh
useradd -m -s /bin/bash custom-user
passwd custom-user
```

Jika ingin memberikan akses sudo, buka konfigurasi dengan:

```sh
visudo
```

Tambahkan aturan sesuai kebijakan sistem:

```sudoers
custom-user ALL=(ALL:ALL) ALL
```

Alternatif menggunakan file terpisah:

```sh
visudo -f /etc/sudoers.d/custom-user
```

Pastikan file sudoers memiliki permission yang sesuai. Jangan mengedit sudoers tanpa validasi `visudo`.

## 9. Menghentikan CHROOT

Urutan penggunaan yang disarankan:

1. Hentikan proses Linux yang masih berjalan di dalam CHROOT.
2. Keluar dari shell CHROOT dengan `exit`.
3. Jalankan launcher stop sesuai metode yang digunakan.

| Metode | Perintah stop |
|---|---|
| Native `su` | `./root_stop_distro.sh` |
| Termux + `tsu` | `./tsu_stop_distro.sh` |

Launcher stop melepas mount yang dibuat oleh launcher, dengan child mount dilepas lebih dahulu:

1. `dev/shm`
2. `dev/pts`
3. `sdcard` jika ter-mount
4. `proc`
5. `sys`
6. `dev`

Periksa output launcher stop untuk memastikan tidak ada mount yang tertinggal di bawah direktori rootfs.

## Troubleshooting

### `Permission denied`

Pastikan launcher executable:

```sh
chmod +x ./*_start_distro.sh ./*_stop_distro.sh
```

Pastikan juga launcher dijalankan dengan akses root sesuai metode yang dipilih.

### `Native su not found`

Periksa variabel `SU` pada launcher Native `su`. Pastikan path menunjuk ke executable native `su` yang valid.

### `BusyBox not found`

Periksa variabel `BB` dan pastikan file BusyBox tersedia serta executable:

```sh
ls -l /path/to/busybox
```

### `rootfs not found`

Periksa `ROOTFSPATH`. Nilainya harus menunjuk ke direktori rootfs hasil ekstraksi, bukan file arsip.

### `Bash not found`

Launcher memerlukan Bash di:

```text
ROOTFSPATH/bin/bash
```

Pastikan Bash tersedia di dalam rootfs.

### `User does not exist`

Periksa akun:

```sh
getent passwd custom-user
```

Buat akun terlebih dahulu jika belum tersedia.

### `'su' not found inside rootfs`

Login sebagai user non-root memerlukan `su` di `/bin/su` atau `/usr/bin/su` dalam rootfs. Pastikan paket penyedia utilitas `su` terpasang.

### `Mount failed`

Periksa akses root, applet `mount` pada BusyBox, dan status mount point. Jangan menjalankan beberapa launcher start secara bersamaan untuk rootfs yang sama.

### `set: unknown option`

Jalankan launcher dengan interpreter yang sesuai:

- Native `su`: `/system/bin/sh`.
- Termux + `tsu`: Bash Termux.

Jangan menjalankan script Bash menggunakan `/system/bin/sh`.

### Mount masih tersisa setelah stop

Pastikan tidak ada proses yang masih menggunakan direktori rootfs. Periksa daftar mount yang ditampilkan launcher stop sebelum melakukan tindakan lanjutan.

## Catatan

- CHROOT menggunakan kernel Android host; tidak menjalankan kernel Linux independen.
- Rootfs harus sesuai dengan arsitektur dan ABI perangkat.
- CHROOT bukan virtual machine dan bukan batas keamanan yang kuat terhadap proses dengan hak root.
- Mount yang dibuat launcher bersifat runtime dan perlu disiapkan kembali setelah reboot.
- Launcher hanya mengelola mount point yang didefinisikan di dalam script.
- Selalu keluar dari CHROOT sebelum menjalankan launcher stop.

## CONTOH BASHRC

```bash
wget -c https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/refs/heads/main/launcher/.bashrc -O ~/.bashrc
```
Edit `~/.bashrc` memakai vi atau nano.

## BUAT PROMPT

WEB: [`BUAT PROMPT CUSTOM`](https://faaramadhann.github.io/CHROOT-on-ANDROID/index.html)

Buat file `~/.profile` memakai vi atau nano
```profile
# ~/.profile: executed by Bourne-compatible login shells.

if [ "$BASH" ]; then
  if [ -f ~/.bashrc ]; then
    . ~/.bashrc
  fi
fi
```
atau
```wget
wget -c https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/refs/heads/main/launcher/.profile -O ~/.profile
```

## DISTROLIST

Lihat File [`DISTROLIST`](DISTROLIST).

## Lisensi

Proyek ini menggunakan **MIT License**. Lihat file [`LICENSE`](LICENSE).
