<p align="right">
  <strong>ID</strong> |
  <a href="README_EN.md">EN</a>
</p>

# Native Linux CHROOT on Android

Dokumentasi untuk menjalankan Linux userspace di Android menggunakan
**CHROOT** dan kernel Android yang sedang berjalan.

CHROOT menjalankan program Linux dari direktori root filesystem (rootfs)
terpisah. CHROOT bukan virtual machine dan tidak menjalankan kernel
Linux baru. Seluruh proses tetap menggunakan kernel Android host.

## Launcher Methods

Repository ini menyediakan dua metode launcher untuk menjalankan CHROOT:

  ----------------------------------------------------------------------------------------
  Method            Root access       Environment       Dokumentasi
  ----------------- ----------------- ----------------- ----------------------------------
  Native `su`       Native Android    Android Shell     [README_ROOT.md](README_ROOT.md)
                    `su`              atau Termux       

  Termux `tsu`      `tsu` dari Termux Termux            [README_TSU.md](README_TSU.md)
  ----------------------------------------------------------------------------------------

Pilih salah satu metode sesuai environment dan kebutuhan. Kedua metode
menjalankan CHROOT dan rootfs yang sama; perbedaannya terletak pada
launcher, interpreter, BusyBox, dan mekanisme memperoleh akses root.

**Jangan mencampur launcher atau konfigurasi dari kedua metode.**

## Persyaratan Umum

-   Perangkat Android dengan akses root.
-   Rootfs Linux yang sesuai dengan arsitektur dan ABI perangkat.
-   BusyBox dengan applet `mount`, `umount`, `chroot`, dan `grep`.
-   Rootfs menyediakan Bash di `/bin/bash`.
-   Ruang penyimpanan yang cukup untuk rootfs dan paket Linux.
-   Salah satu metode akses root: Native `su` atau Termux `tsu`.

Periksa arsitektur perangkat:

``` sh
uname -m
```

Pastikan arsitektur rootfs sesuai dengan perangkat.

## Menyiapkan Rootfs

Buat direktori untuk rootfs. Contoh menggunakan Debian:

``` sh
mkdir -p /data/local/chroot-distro/debian
```

Gunakan direktori yang dapat diakses oleh launcher yang dipilih. Untuk
metode Termux `tsu`, rootfs juga dapat ditempatkan di direktori home
Termux.

Unduh rootfs dari sumber distribusi atau penyedia rootfs tepercaya.
Pilih image yang sesuai dengan arsitektur perangkat.

``` sh
wget -c "ROOTFS_DOWNLOAD_URL" -O debian-rootfs.tar.xz
```

Ganti `ROOTFS_DOWNLOAD_URL` dengan URL arsip rootfs yang benar.

Ekstrak rootfs:

``` sh
tar xpvf debian-rootfs.tar.xz \
    --numeric-owner \
    -C /data/local/chroot-distro/debian
```

Periksa hasil ekstraksi:

``` sh
ls /data/local/chroot-distro/debian
ls -l /data/local/chroot-distro/debian/bin/bash
```

Direktori seperti `bin`, `etc`, `usr`, dan `var` seharusnya tersedia.
Jangan mengekstrak arsip ke direktori yang sama dengan file arsip.

## Memilih dan Menjalankan Launcher

Pilih salah satu dokumentasi berikut:

-   **Native Android `su`:** [README_ROOT.md](README_ROOT.md)
-   **Termux `tsu`:** [README_TSU.md](README_TSU.md)

Masing-masing dokumentasi berisi dependensi, pengunduhan launcher,
konfigurasi, penggantian placeholder, cara start, cara stop, dan
troubleshooting khusus metode tersebut.

## Menggunakan Akun Linux

Kedua launcher start mendukung argumen username. Tanpa argumen, launcher
masuk sebagai `root`.

Contoh:

``` sh
./root_start_distro.sh custom-user
```

Atau, jika menggunakan metode Termux:

``` sh
./tsu_start_distro.sh custom-user
```

Akun harus sudah tersedia di `/etc/passwd` rootfs. Launcher memeriksa
akun, login shell, dan keberadaan `su` di `/bin/su` atau `/usr/bin/su`
dalam rootfs.

Contoh membuat user pada Debian:

``` sh
useradd -m -s /bin/bash custom-user
passwd custom-user
```

Periksa akun:

``` sh
getent passwd custom-user
```

Pastikan login shell user tersedia dan executable. Launcher tidak
membuat akun secara otomatis.

## Konfigurasi Network dan Hosts

CHROOT menggunakan network stack dan kernel Android host. Jika DNS belum
berfungsi, periksa `/etc/resolv.conf` di dalam rootfs.

Contoh konfigurasi DNS:

``` sh
printf 'nameserver 1.1.1.1\n' > /etc/resolv.conf
```

Pastikan `/etc/hosts` memiliki entri localhost:

``` text
127.0.0.1 localhost
```

Uji koneksi jika utilitas tersedia:

``` sh
ping -c 3 1.1.1.1
ping -c 3 deb.debian.org
```

Kegagalan `ping` tidak selalu berarti seluruh koneksi jaringan gagal.
Permission dan kemampuan jaringan Android dapat memengaruhi utilitas
tersebut.

## Android Groups

Beberapa aplikasi dan operasi jaringan di userspace Linux dapat
memerlukan Android-related groups. Kebutuhan dan GID dapat berbeda
berdasarkan perangkat serta distribusi.

Periksa grup yang tersedia:

``` sh
getent group
```

Contoh grup yang umum ditemukan pada Android:

``` sh
groupadd -g 3003 aid_inet
groupadd -g 3004 aid_net_raw
```

Jangan membuat grup duplikat atau menggunakan GID yang sudah dipakai.
Tambahkan grup ke akun hanya jika memang diperlukan oleh konfigurasi
aplikasi.

## Memperbarui dan Menginstal Package

Untuk distribusi berbasis Debian:

``` sh
apt update
apt upgrade
```

Contoh instalasi utilitas:

``` sh
apt install nano vim git sudo net-tools
```

Ketersediaan paket bergantung pada distribusi dan repository yang
digunakan.

## Membuat User dan Mengatur Sudo

Buat user jika belum tersedia:

``` sh
useradd -m -s /bin/bash custom-user
passwd custom-user
```

Jika ingin memberikan akses sudo, buka konfigurasi dengan:

``` sh
visudo
```

Tambahkan aturan sesuai kebijakan sistem:

``` sudoers
custom-user ALL=(ALL:ALL) ALL
```

Alternatif menggunakan file terpisah:

``` sh
visudo -f /etc/sudoers.d/custom-user
```

Pastikan file sudoers memiliki permission yang sesuai. Jangan mengedit
sudoers tanpa validasi `visudo`.

## Menghentikan CHROOT

Urutan penggunaan yang disarankan:

1.  Hentikan proses Linux yang masih berjalan di dalam CHROOT.
2.  Keluar dari shell CHROOT menggunakan `exit`.
3.  Jalankan launcher stop sesuai metode yang digunakan.

  Method         Perintah stop
  -------------- -------------------------
  Native `su`    `./root_stop_distro.sh`
  Termux `tsu`   `./tsu_stop_distro.sh`

Launcher stop melepas mount yang dibuat oleh launcher, dengan child
mount dilepas lebih dahulu. Urutan aktual mengikuti implementasi
launcher:

1.  `dev/shm`
2.  `dev/pts`
3.  `sdcard` jika ter-mount
4.  `proc`
5.  `sys`
6.  `dev`

Periksa output launcher stop untuk memastikan tidak ada mount yang
tertinggal di bawah direktori rootfs.

## Troubleshooting Umum

### `Permission denied`

Pastikan launcher executable:

``` sh
chmod +x ./*_start_distro.sh ./*_stop_distro.sh
```

Pastikan launcher dijalankan dengan akses root sesuai metode yang
dipilih.

### `rootfs not found`

Periksa `ROOTFSPATH`. Nilainya harus menunjuk ke direktori rootfs hasil
ekstraksi, bukan file arsip.

### `Bash not found`

Launcher memerlukan Bash di:

``` text
ROOTFSPATH/bin/bash
```

Pastikan Bash tersedia di dalam rootfs.

### `User does not exist`

Periksa akun:

``` sh
getent passwd custom-user
```

Buat akun terlebih dahulu jika belum tersedia.

### `Mount failed`

Periksa akses root, applet `mount` pada BusyBox, dan status mount point.
Jangan menjalankan beberapa launcher start secara bersamaan untuk rootfs
yang sama.

### Mount masih tersisa setelah stop

Pastikan tidak ada proses yang masih menggunakan direktori rootfs.
Periksa daftar mount yang ditampilkan launcher stop sebelum melakukan
tindakan lanjutan.

## Catatan

-   CHROOT menggunakan kernel Android host; tidak menjalankan kernel
    Linux independen.
-   Rootfs harus sesuai dengan arsitektur dan ABI perangkat.
-   CHROOT bukan virtual machine dan bukan batas keamanan yang kuat
    terhadap proses dengan hak root.
-   Mount yang dibuat launcher bersifat runtime dan perlu disiapkan
    kembali setelah reboot.
-   Launcher hanya mengelola mount point yang didefinisikan di dalam
    script.
-   Selalu keluar dari CHROOT sebelum menjalankan launcher stop.
-   Gunakan satu metode launcher secara konsisten untuk satu sesi
    CHROOT.

## Contoh Bashrc

Unduh file `.bashrc`:

``` sh
wget -c https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/refs/heads/main/launcher/.bashrc -O ~/.bashrc
```

Edit `~/.bashrc` menggunakan `vi` atau `nano`.

## Buat Prompt

Web: [BUAT PROMPT
CUSTOM](https://faaramadhann.github.io/CHROOT-on-ANDROID/index.html)

Buat file `~/.profile` menggunakan `vi` atau `nano`, lalu isi:

``` sh
# ~/.profile: executed by Bourne-compatible login shells.

if [ "$BASH" ]; then
  if [ -f ~/.bashrc ]; then
    . ~/.bashrc
  fi
fi
```

Atau unduh file `.profile`:

``` sh
wget -c https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/refs/heads/main/launcher/.profile -O ~/.profile
```

## Distro List

Lihat file [DISTROLIST](DISTROLIST).

## Lisensi

Proyek ini menggunakan **MIT License**. Lihat file [LICENSE](LICENSE).
