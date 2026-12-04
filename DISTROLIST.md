<p align="left">
  <a href="DISTROLIST.md">ID</a> |
  <a href="DISTROLIST_EN.md">EN</a>
</p>

# Daftar Linux Distribution RootFS

Daftar sumber **Linux RootFS** yang dapat digunakan untuk menyiapkan environment Linux di Android melalui CHROOT.

Daftar ini memprioritaskan image dengan arsitektur ARM64 (`arm64` / `aarch64`). Ketersediaan distro, release, variant, dan arsitektur dapat berubah mengikuti penyedia image.

> **Catatan:** RootFS yang tersedia bukan berarti dijamin langsung kompatibel dengan Android CHROOT. Periksa arsitektur, ABI, init system, dan kebutuhan konfigurasi setiap image.

## Sumber RootFS

| Sumber | Deskripsi |
|---|---|
| [Linux Containers Image Server](https://images.linuxcontainers.org/) | Image rootfs komunitas untuk berbagai distribusi, release, dan arsitektur. |
| [Alpine Linux Downloads](https://www.alpinelinux.org/downloads/) | Situs resmi Alpine Linux, termasuk Mini Root Filesystem. |
| [Void Linux Downloads](https://voidlinux.org/download/) | Sumber resmi image dan rootfs Void Linux. |
| [Debian Official](https://www.debian.org/distrib/) | Informasi dan unduhan resmi Debian. |
| [Ubuntu Cloud Images](https://cloud-images.ubuntu.com/) | Image Ubuntu untuk berbagai platform; periksa format image sebelum digunakan sebagai rootfs. |
| [Termux PRoot Distro](https://github.com/termux/proot-distro) | Referensi daftar distro dan konfigurasi rootfs untuk PRoot. Arsipnya tidak otomatis cocok untuk CHROOT native. |

## Distribusi dengan Image ARM64

Tabel berikut menunjukkan distribusi yang memiliki image ARM64 pada katalog Linux Containers atau menyediakan sumber rootfs tersendiri. Ketersediaan aktual harus diperiksa langsung pada sumbernya.

| Distribusi | ARM64 | Sumber RootFS |
|---|:---:|---|
| [AlmaLinux](https://almalinux.org/) | Tersedia di katalog LXC | [Linux Containers](https://images.linuxcontainers.org/) |
| [Alpine Linux](https://alpinelinux.org/) | Ya | [Official Downloads](https://www.alpinelinux.org/downloads/) / [Linux Containers](https://images.linuxcontainers.org/) |
| [Arch Linux](https://archlinux.org/) | Tersedia di katalog LXC | [Linux Containers](https://images.linuxcontainers.org/) |
| [CentOS Stream](https://www.centos.org/) | Tersedia di katalog LXC | [Linux Containers](https://images.linuxcontainers.org/) |
| [Debian](https://www.debian.org/) | Ya | [Linux Containers](https://images.linuxcontainers.org/) |
| [Devuan](https://www.devuan.org/) | Tersedia di katalog LXC | [Linux Containers](https://images.linuxcontainers.org/) |
| [Fedora](https://fedoraproject.org/) | Tersedia di katalog LXC | [Linux Containers](https://images.linuxcontainers.org/) |
| [Gentoo](https://www.gentoo.org/) | Tersedia di katalog LXC | [Linux Containers](https://images.linuxcontainers.org/) |
| [Kali Linux](https://www.kali.org/) | Tersedia di katalog LXC | [Linux Containers](https://images.linuxcontainers.org/) |
| [NixOS](https://nixos.org/) | Tersedia di katalog LXC | [Linux Containers](https://images.linuxcontainers.org/) |
| [openEuler](https://www.openeuler.org/) | Tersedia di katalog LXC | [Linux Containers](https://images.linuxcontainers.org/) |
| [openSUSE](https://www.opensuse.org/) | Tersedia di katalog LXC | [Linux Containers](https://images.linuxcontainers.org/) |
| [OpenWrt](https://openwrt.org/) | Tersedia di katalog LXC | [Linux Containers](https://images.linuxcontainers.org/) |
| [Oracle Linux](https://www.oracle.com/linux/) | Tersedia di katalog LXC | [Linux Containers](https://images.linuxcontainers.org/) |
| [Rocky Linux](https://rockylinux.org/) | Tersedia di katalog LXC | [Linux Containers](https://images.linuxcontainers.org/) |
| [Ubuntu](https://ubuntu.com/) | Ya | [Linux Containers](https://images.linuxcontainers.org/) |
| [Void Linux](https://voidlinux.org/) | Ya | [Official Downloads](https://voidlinux.org/download/) / [Linux Containers](https://images.linuxcontainers.org/) |

## Image RootFS Lainnya

Beberapa image lain dapat ditemukan pada katalog penyedia rootfs. Tidak semuanya cocok untuk perangkat Android atau arsitektur ARM64.

| Image / Distribusi | Arsitektur yang perlu diperiksa | Sumber |
|---|---|---|
| BusyBox | Bergantung pada build | [BusyBox](https://busybox.net/) |
| Linux Mint | Umumnya AMD64 pada image yang tercantum | [Linux Mint](https://linuxmint.com/) |
| Slackware | Bergantung pada image yang tersedia | [Slackware](https://www.slackware.com/) |

## Mengunduh RootFS dari Linux Containers

Linux Containers menyusun image berdasarkan distribusi, release, arsitektur, variant, dan tanggal build.

Format direktori:

```text
https://images.linuxcontainers.org/images/<distribution>/<release>/<architecture>/<variant>/<build-date>/
```

Contoh direktori Debian Trixie ARM64:

```text
https://images.linuxcontainers.org/images/debian/trixie/arm64/default/
```

File yang umum tersedia:

| File | Kegunaan |
|---|---|
| `rootfs.tar.xz` | Arsip root filesystem. |
| `rootfs.tar.xz.sha256` | Checksum SHA256 jika disediakan. |
| `metadata.yaml` | Metadata image jika disediakan. |

Tanggal build pada direktori dapat berubah. Buka image server untuk memilih build terbaru yang tersedia dan periksa file yang benar-benar dipublikasikan.

### Contoh Download dan Ekstraksi

Contoh berikut hanya untuk ilustrasi. Ganti URL dengan direktori build yang benar-benar tersedia.

```sh
ROOTFS_DIR="/data/local/chroot-distro/debian"
ROOTFS_URL="https://images.linuxcontainers.org/images/debian/trixie/arm64/default/"

mkdir -p "$ROOTFS_DIR"

wget -c "${ROOTFS_URL}rootfs.tar.xz" -O rootfs.tar.xz

tar xpvf rootfs.tar.xz \
    --numeric-owner \
    -C "$ROOTFS_DIR"
```

Jalankan proses ekstraksi dari shell dengan hak akses yang sesuai agar ownership dan permission rootfs dapat dipertahankan.

Jika checksum tersedia, unduh dan verifikasi checksum sebelum ekstraksi.

## Referensi Arsitektur

| Identifier | Arsitektur |
|---|---|
| `arm64` / `aarch64` | ARM 64-bit |
| `armhf` | ARM 32-bit hard-float |
| `armv7l` | ARMv7 32-bit |
| `amd64` / `x86_64` | x86 64-bit |
| `i386` / `i686` | x86 32-bit |

Untuk perangkat Android ARM64, umumnya gunakan rootfs `arm64` / `aarch64`.

Periksa arsitektur perangkat:

```sh
uname -m
```

Jangan memilih image hanya berdasarkan kata `arm` pada nama file. Pastikan arsitektur aktual image sesuai dengan userspace dan ABI perangkat.

## Kompatibilitas Android CHROOT

Sebelum menggunakan rootfs, perhatikan hal berikut:

- Image LXC merupakan image container userspace dan bukan image Android khusus.
- Tidak semua image LXC dapat langsung dijalankan pada Android CHROOT.
- Rootfs harus menyediakan executable dan dynamic linker yang sesuai dengan arsitektur perangkat.
- Distribusi tertentu mungkin memerlukan konfigurasi tambahan setelah ekstraksi.
- Image yang bergantung pada `systemd` sebagai PID 1 dapat memerlukan penyesuaian karena Android tidak menyediakan lingkungan init Linux konvensional.
- Beberapa layanan, fitur kernel, device node, dan operasi jaringan dapat dibatasi oleh kernel atau permission Android.
- Periksa kapasitas penyimpanan sebelum mengekstrak rootfs berukuran besar.
- Verifikasi checksum atau signature jika disediakan oleh sumber image.

## Referensi

- [Linux Containers Image Server](https://images.linuxcontainers.org/)
- [Alpine Linux Downloads](https://www.alpinelinux.org/downloads/)
- [Void Linux Downloads](https://voidlinux.org/download/)
- [Debian Downloads](https://www.debian.org/distrib/)
- [Ubuntu Cloud Images](https://cloud-images.ubuntu.com/)
- [Termux PRoot Distro](https://github.com/termux/proot-distro)

---

*Daftar sumber dan ketersediaan image dapat berubah sewaktu-waktu. Selalu periksa katalog resmi penyedia sebelum mengunduh.*
