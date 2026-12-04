<p align="left">
  <a href="DISTROLIST.md">ID</a> |
  <strong>EN</strong>
</p>

# Linux Distribution RootFS List

A list of **Linux RootFS** sources that can be used to set up a Linux environment on Android through CHROOT.

This list prioritizes images with the ARM64 architecture (`arm64` / `aarch64`). Distribution, release, variant, and architecture availability may change depending on the image provider.

> **Note:** The availability of a RootFS image does not guarantee that it will be directly compatible with Android CHROOT. Check the architecture, ABI, init system, and configuration requirements of each image.

## RootFS Sources

| Source | Description |
|---|---|
| [Linux Containers Image Server](https://images.linuxcontainers.org/) | Community rootfs images for various distributions, releases, and architectures. |
| [Alpine Linux Downloads](https://www.alpinelinux.org/downloads/) | The official Alpine Linux website, including the Mini Root Filesystem. |
| [Void Linux Downloads](https://voidlinux.org/download/) | Official source for Void Linux images and rootfs. |
| [Debian Official](https://www.debian.org/distrib/) | Official Debian information and downloads. |
| [Ubuntu Cloud Images](https://cloud-images.ubuntu.com/) | Ubuntu images for various platforms; check the image format before using one as a rootfs. |
| [Termux PRoot Distro](https://github.com/termux/proot-distro) | Reference for the list of distributions and rootfs configurations for PRoot. Its archives are not automatically suitable for native CHROOT. |

## Distributions with ARM64 Images

The following table lists distributions that have ARM64 images in the Linux Containers catalog or provide their own rootfs sources. Actual availability must be checked directly with the source.

| Distribution | ARM64 | RootFS Source |
|---|:---:|---|
| [AlmaLinux](https://almalinux.org/) | Available in the LXC catalog | [Linux Containers](https://images.linuxcontainers.org/) |
| [Alpine Linux](https://alpinelinux.org/) | Yes | [Official Downloads](https://www.alpinelinux.org/downloads/) / [Linux Containers](https://images.linuxcontainers.org/) |
| [Arch Linux](https://archlinux.org/) | Available in the LXC catalog | [Linux Containers](https://images.linuxcontainers.org/) |
| [CentOS Stream](https://www.centos.org/) | Available in the LXC catalog | [Linux Containers](https://images.linuxcontainers.org/) |
| [Debian](https://www.debian.org/) | Yes | [Linux Containers](https://images.linuxcontainers.org/) |
| [Devuan](https://www.devuan.org/) | Available in the LXC catalog | [Linux Containers](https://images.linuxcontainers.org/) |
| [Fedora](https://fedoraproject.org/) | Available in the LXC catalog | [Linux Containers](https://images.linuxcontainers.org/) |
| [Gentoo](https://www.gentoo.org/) | Available in the LXC catalog | [Linux Containers](https://images.linuxcontainers.org/) |
| [Kali Linux](https://www.kali.org/) | Available in the LXC catalog | [Linux Containers](https://images.linuxcontainers.org/) |
| [NixOS](https://nixos.org/) | Available in the LXC catalog | [Linux Containers](https://images.linuxcontainers.org/) |
| [openEuler](https://www.openeuler.org/) | Available in the LXC catalog | [Linux Containers](https://images.linuxcontainers.org/) |
| [openSUSE](https://www.opensuse.org/) | Available in the LXC catalog | [Linux Containers](https://images.linuxcontainers.org/) |
| [OpenWrt](https://openwrt.org/) | Available in the LXC catalog | [Linux Containers](https://images.linuxcontainers.org/) |
| [Oracle Linux](https://www.oracle.com/linux/) | Available in the LXC catalog | [Linux Containers](https://images.linuxcontainers.org/) |
| [Rocky Linux](https://rockylinux.org/) | Available in the LXC catalog | [Linux Containers](https://images.linuxcontainers.org/) |
| [Ubuntu](https://ubuntu.com/) | Yes | [Linux Containers](https://images.linuxcontainers.org/) |
| [Void Linux](https://voidlinux.org/) | Yes | [Official Downloads](https://voidlinux.org/download/) / [Linux Containers](https://images.linuxcontainers.org/) |

## Other RootFS Images

Some other images can be found in rootfs provider catalogs. Not all of them are suitable for Android devices or the ARM64 architecture.

| Image / Distribution | Architecture to Check | Source |
|---|---|---|
| BusyBox | Depends on the build | [BusyBox](https://busybox.net/) |
| Linux Mint | Generally AMD64 for the listed images | [Linux Mint](https://linuxmint.com/) |
| Slackware | Depends on the available image | [Slackware](https://www.slackware.com/) |

## Downloading RootFS from Linux Containers

Linux Containers organizes images by distribution, release, architecture, variant, and build date.

Directory format:

```text
https://images.linuxcontainers.org/images/<distribution>/<release>/<architecture>/<variant>/<build-date>/
```

Example: Debian Trixie ARM64 directory:

```text
https://images.linuxcontainers.org/images/debian/trixie/arm64/default/
```

Commonly available files:

| File | Purpose |
|---|---|
| `rootfs.tar.xz` | Root filesystem archive. |
| `rootfs.tar.xz.sha256` | SHA256 checksum, if provided. |
| `metadata.yaml` | Image metadata, if provided. |

The build date in the directory may change. Open the image server to select the latest available build and check which files are actually published.

### Download and Extraction Example

The following example is for illustration only. Replace the URL with a build directory that is actually available.

```sh
ROOTFS_DIR="/data/local/chroot-distro/debian"
ROOTFS_URL="https://images.linuxcontainers.org/images/debian/trixie/arm64/default/"

mkdir -p "$ROOTFS_DIR"

wget -c "${ROOTFS_URL}rootfs.tar.xz" -O rootfs.tar.xz

tar xpvf rootfs.tar.xz \
    --numeric-owner \
    -C "$ROOTFS_DIR"
```

Run the extraction process from a shell with appropriate privileges so that rootfs ownership and permissions can be preserved.

If a checksum is available, download and verify it before extraction.

## Architecture Reference

| Identifier | Architecture |
|---|---|
| `arm64` / `aarch64` | 64-bit ARM |
| `armhf` | 32-bit ARM hard-float |
| `armv7l` | 32-bit ARMv7 |
| `amd64` / `x86_64` | 64-bit x86 |
| `i386` / `i686` | 32-bit x86 |

For ARM64 Android devices, use an `arm64` / `aarch64` rootfs in most cases.

Check the device architecture:

```sh
uname -m
```

Do not select an image solely because its filename contains the word `arm`. Make sure the image's actual architecture matches the device's userspace and ABI.

## Android CHROOT Compatibility

Before using a rootfs, keep the following points in mind:

- LXC images are container userspace images, not Android-specific images.
- Not all LXC images can run directly in Android CHROOT.
- The rootfs must provide executables and a dynamic linker compatible with the device architecture.
- Certain distributions may require additional configuration after extraction.
- Images that depend on `systemd` as PID 1 may require adjustments because Android does not provide a conventional Linux init environment.
- Some services, kernel features, device nodes, and network operations may be restricted by the Android kernel or permissions.
- Check available storage before extracting large rootfs images.
- Verify the checksum or signature if provided by the image source.

## References

- [Linux Containers Image Server](https://images.linuxcontainers.org/)
- [Alpine Linux Downloads](https://www.alpinelinux.org/downloads/)
- [Void Linux Downloads](https://voidlinux.org/download/)
- [Debian Downloads](https://www.debian.org/distrib/)
- [Ubuntu Cloud Images](https://cloud-images.ubuntu.com/)
- [Termux PRoot Distro](https://github.com/termux/proot-distro)

---

*The list of sources and image availability may change at any time. Always check the providers' official catalogs before downloading.*
