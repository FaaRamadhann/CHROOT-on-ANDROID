<p align="right">
  <a href="README_TSU.md">ID</a> |
  <strong>EN</strong>
</p>

# Native Linux CHROOT on Android --- Termux `tsu`

Guide for running Linux CHROOT on Android using **`tsu` from Termux** to
obtain root access.

This method uses Termux Bash and Termux BusyBox. All launcher management
is performed from the Termux environment.

> Use this guide only for `tsu_start_distro.sh` and
> `tsu_stop_distro.sh`. For the Native Android `su` method, see
> [README_ROOT_EN.md](README_ROOT_EN.md).

## Navigation

-   [Main documentation](README_EN.md)
-   [Versi Indonesia](README_TSU.md)
-   [Native `su` method](README_ROOT_EN.md)

## Requirements

-   Android device with root access.
-   Termux application.
-   `tsu` from the Termux package repository.
-   Termux BusyBox.
-   A Linux rootfs compatible with the device architecture and ABI.
-   Bash available at `/bin/bash` inside the rootfs.
-   Enough storage space.

## 1. Installing Dependencies

Run in Termux:

``` sh
pkg update
pkg install tsu busybox wget
```

Check the BusyBox location:

``` sh
command -v busybox
```

Or:

``` sh
ls -l "$PREFIX/bin/busybox"
```

## 2. Preparing the Rootfs

Create a rootfs directory. This example uses the Termux home directory:

``` sh
mkdir -p "$HOME/debian"
```

Download a rootfs from a trusted source and choose the correct
architecture:

``` sh
wget -c "ROOTFS_DOWNLOAD_URL" -O debian-rootfs.tar.xz
```

Extract the rootfs:

``` sh
tar xpvf debian-rootfs.tar.xz \
    --numeric-owner \
    -C "$HOME/debian"
```

Check the extracted files:

``` sh
ls "$HOME/debian"
ls -l "$HOME/debian/bin/bash"
```

The rootfs can also be placed in another location accessible to the
launcher with suitable permissions.

## 3. Downloading the Launchers

``` sh
wget -O tsu_start_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/tsu_start_distro.sh"

wget -O tsu_stop_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/tsu_stop_distro.sh"
```

Make the launchers executable:

``` sh
chmod +x tsu_start_distro.sh tsu_stop_distro.sh
```

## 4. Configuring the Launchers

Edit the configuration section in **both files**:

-   `tsu_start_distro.sh`
-   `tsu_stop_distro.sh`

Example:

``` sh
ROOTFSNAME="debian"
ROOTFSPATH="/data/data/com.termux/files/home/debian"
BB="/data/data/com.termux/files/usr/bin/busybox"
```

  Variable       Description
  -------------- -----------------------------------------------------
  `ROOTFSNAME`   Distribution name used in launcher messages/status.
  `ROOTFSPATH`   Absolute path to the rootfs directory.
  `BB`           Path to the Termux BusyBox executable.

Adjust the paths to match the Termux installation on your device. Do not
assume the Termux prefix is identical on every device.

Check the prefix and BusyBox:

``` sh
printf '%s\n' "$PREFIX"
command -v busybox
ls -l "$PREFIX/bin/busybox"
```

## 5. Replacing Placeholders

If the launcher files use placeholders, replace them in both files. Run
the commands from the directory containing the launchers.

### `rootfs-name`

``` sh
sed -i 's/rootfs-name/debian/g' \
  tsu_start_distro.sh tsu_stop_distro.sh
```

### `rootfs-path`

Example for a rootfs in the Termux home directory:

``` sh
sed -i 's|rootfs-path|/data/data/com.termux/files/home/debian|g' \
  tsu_start_distro.sh tsu_stop_distro.sh
```

### `busybox-path`

``` sh
sed -i 's|busybox-path|/data/data/com.termux/files/usr/bin/busybox|g' \
  tsu_start_distro.sh tsu_stop_distro.sh
```

### Replacement Notes

-   Adjust paths to match your Termux installation and rootfs location.
-   `sed -i` modifies the files directly.
-   Run the commands from the launcher directory.
-   Make sure the placeholders match the actual launcher contents.
-   Verify the replacements before running the scripts.
-   This method does not require a `superuser-path` placeholder; root
    access is obtained through `tsu` from Termux.

## 6. Starting CHROOT

Enter a root shell using `tsu`:

``` sh
tsu
```

After obtaining UID 0, run:

``` sh
./tsu_start_distro.sh
```

To enter using an existing Linux account:

``` sh
./tsu_start_distro.sh custom-user
```

The start launcher for this method requires UID 0. Run `tsu` first if
you are not already in a root shell.

## 7. Stopping CHROOT

Exit the Linux shell:

``` sh
exit
```

After returning to Termux, run:

``` sh
./tsu_stop_distro.sh
```

The stop launcher will request root access through `su` if it is not
already running as root, according to the launcher implementation.

Check the launcher output to confirm that the mounts have been removed.

## Troubleshooting

### `tsu: command not found`

Make sure `tsu` is installed:

``` sh
pkg install tsu
command -v tsu
```

### Launcher requires UID 0

Enter a root shell first:

``` sh
tsu
```

Then run the start launcher.

### `BusyBox not found`

Check the BusyBox location:

``` sh
command -v busybox
ls -l "$PREFIX/bin/busybox"
```

Make sure the `BB` value in both launchers matches the Termux BusyBox
binary location.

### `rootfs not found`

Check `ROOTFSPATH` and make sure the rootfs directory exists:

``` sh
ls -ld "$HOME/debian"
```

### `Bash not found`

Make sure Bash is available inside the rootfs:

``` sh
ls -l "$HOME/debian/bin/bash"
```

### `Permission denied`

Make the launchers executable:

``` sh
chmod +x tsu_start_distro.sh tsu_stop_distro.sh
```

Make sure root access has been granted.

### `Mount failed`

Check root access, BusyBox, mount points, and previous mount status. Do
not run multiple start launchers simultaneously for the same rootfs.

### `set: unknown option`

The Termux method uses Termux Bash. Do not run a Bash script using
`/system/bin/sh`.

### Mounts remain after stopping

Make sure no process is still using the rootfs. Review the mount list
and stop launcher output before taking further action.

## Notes

-   This method uses `tsu` from Termux to obtain root access.
-   `tsu` is not the native `su` binary; it is a Termux utility.
-   The launcher uses Termux Bash and Termux BusyBox.
-   CHROOT continues to use the Android host kernel.
-   The rootfs must match the device architecture and ABI.
-   Always exit CHROOT before running the stop launcher.
-   Runtime mounts must be prepared again after a reboot.

## License

This project is licensed under the **MIT License**. See
[LICENSE](LICENSE).
