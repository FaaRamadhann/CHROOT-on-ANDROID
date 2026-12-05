<p align="right">
  <a href="README_ROOT.md">ID</a> |
  <strong>EN</strong>
</p>

# Native Linux CHROOT on Android --- Native `su`

Guide for running Linux CHROOT on Android using **native Android `su`**
to obtain root access.

This method uses `/system/bin/sh` as the launcher interpreter and the
configured BusyBox binary. The launcher can be run from Android Shell or
Termux, provided that native `su`, BusyBox, and the rootfs are
accessible from that environment.

> Use this guide only for `root_start_distro.sh` and
> `root_stop_distro.sh`. For the Termux `tsu` method, see
> [README_TSU_EN.md](README_TSU_EN.md).

## Navigation

-   [Main documentation](README_EN.md)
-   [Versi Indonesia](README_ROOT.md)
-   [Termux `tsu` method](README_TSU_EN.md)

## Requirements

-   Android device with root access.
-   A working native Android `su` executable.
-   BusyBox providing the `mount`, `umount`, `chroot`, and `grep`
    applets.
-   A Linux rootfs compatible with the device architecture and ABI.
-   Bash available at `/bin/bash` inside the rootfs.
-   Enough storage space.

Check the architecture:

``` sh
uname -m
```

Check executable locations:

``` sh
command -v su
command -v busybox
```

If `command -v` does not return a path usable by the launcher, specify
the executable path manually.

## 1. Preparing the Rootfs

If the rootfs has not been prepared, create a directory:

``` sh
mkdir -p /data/local/chroot-distro/debian
```

Download a rootfs from a trusted source:

``` sh
wget -c "ROOTFS_DOWNLOAD_URL" -O debian-rootfs.tar.xz
```

Extract it:

``` sh
tar xpvf debian-rootfs.tar.xz \
    --numeric-owner \
    -C /data/local/chroot-distro/debian
```

Check the rootfs:

``` sh
ls /data/local/chroot-distro/debian
ls -l /data/local/chroot-distro/debian/bin/bash
```

If the rootfs is already available, continue with launcher
configuration.

## 2. Downloading the Launchers

``` sh
wget -O root_start_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/root_start_distro.sh"

wget -O root_stop_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/root_stop_distro.sh"
```

Make the launchers executable:

``` sh
chmod +x root_start_distro.sh root_stop_distro.sh
```

## 3. Configuring the Launchers

Edit the configuration section in **both files**:

-   `root_start_distro.sh`
-   `root_stop_distro.sh`

Example:

``` sh
ROOTFSNAME="debian"
ROOTFSPATH="/data/local/chroot-distro/debian"
SU="/system/xbin/su"
BB="/data/local/bin/busybox"
```

  -----------------------------------------------------------------------
  Variable                            Description
  ----------------------------------- -----------------------------------
  `ROOTFSNAME`                        Distribution name used in launcher
                                      messages/status.

  `ROOTFSPATH`                        Absolute path to the rootfs
                                      directory.

  `SU`                                Path to the native Android `su`
                                      executable.

  `BB`                                Path to the BusyBox executable
                                      providing the required applets.
  -----------------------------------------------------------------------

Adjust all values for your device. Do not assume that `su` is always
located at `/system/xbin/su`; its location may vary by root manager and
Android version.

Check the files:

``` sh
ls -l /system/xbin/su
ls -l /data/local/bin/busybox
```

Make sure both files exist and are executable. Do not use Termux BusyBox
if the launcher environment cannot access its path.

## 4. Replacing Placeholders

If the launcher files contain placeholders, replace them in both files.
Run these commands from the directory containing the launcher files.

### `rootfs-name`

Replace it with the distribution name, for example `debian`:

``` sh
sed -i 's/rootfs-name/debian/g' \
  root_start_distro.sh root_stop_distro.sh
```

### `rootfs-path`

Replace it with the absolute rootfs path:

``` sh
sed -i 's|rootfs-path|/data/local/chroot-distro/debian|g' \
  root_start_distro.sh root_stop_distro.sh
```

### `busybox-path`

Replace it with the BusyBox binary path:

``` sh
sed -i 's|busybox-path|/data/local/bin/busybox|g' \
  root_start_distro.sh root_stop_distro.sh
```

Check the BusyBox location if necessary:

``` sh
command -v busybox
```

### `superuser-path`

Replace it with the native `su` executable path:

``` sh
sed -i 's|superuser-path|/system/xbin/su|g' \
  root_start_distro.sh root_stop_distro.sh
```

Check the `su` location:

``` sh
command -v su
```

### Replacement Notes

-   Adjust the example paths to match the actual locations on your
    device.
-   `sed -i` modifies the files directly.
-   Run the commands from the launcher directory.
-   Make sure the placeholders match the actual contents of the launcher
    files.
-   Verify the replacements before running the scripts.
-   If a path contains the `|` character, escape it or use another `sed`
    delimiter.

## 5. Starting CHROOT

Enter as `root`:

``` sh
./root_start_distro.sh
```

Enter using an existing Linux account:

``` sh
./root_start_distro.sh custom-user
```

If the launcher is run from a non-root shell, it will request root
access through the configured `SU` executable.

Make sure another start session is not already using the same rootfs.

## 6. Stopping CHROOT

Exit the Linux shell:

``` sh
exit
```

After returning to Android Shell or Termux, run:

``` sh
./root_stop_distro.sh
```

Check the launcher output to confirm that the mounts have been removed.

## Troubleshooting

### `Native su not found`

-   Check the `SU` value.
-   Make sure the path points to a native `su` executable, not an
    incompatible script or binary.
-   Make sure the file is accessible from the environment where the
    launcher runs.

### `BusyBox not found`

Check the `BB` value:

``` sh
ls -l /path/to/busybox
```

Make sure BusyBox is executable and provides the required applets.

### `rootfs not found`

Check `ROOTFSPATH`:

``` sh
ls -ld /data/local/chroot-distro/debian
```

The path must point to the extracted rootfs directory.

### `Bash not found`

Make sure this file exists:

``` sh
ls -l /data/local/chroot-distro/debian/bin/bash
```

### `Permission denied`

Make the launchers executable:

``` sh
chmod +x root_start_distro.sh root_stop_distro.sh
```

Make sure root access has been granted by the root manager.

### `Mount failed`

Check root access, BusyBox, mount points, and whether old mounts are
still active. Do not run multiple start launchers simultaneously against
the same rootfs.

### `set: unknown option`

The Native `su` launcher uses `/system/bin/sh`. Do not run it with an
interpreter that is incompatible with its shebang or implementation.

### Mounts remain after stopping

Make sure no process is still using the rootfs. Review the mount list
and stop launcher output before taking further action.

## Notes

-   This method uses native Android `su`, not `tsu`.
-   The launcher uses `/system/bin/sh` according to its implementation.
-   CHROOT uses the Android host kernel.
-   The rootfs must match the device architecture and ABI.
-   Always exit CHROOT before running the stop launcher.
-   Runtime mounts must be prepared again after a reboot.

## License

This project is licensed under the **MIT License**. See
[LICENSE](LICENSE).
