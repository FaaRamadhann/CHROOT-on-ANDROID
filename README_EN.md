<p align="right">
  <a href="README.md">ID</a> |
  <strong>EN</strong>
</p>

# Native Linux CHROOT on Android

A guide to preparing and running a Linux userspace on Android using **CHROOT** and the currently running Android kernel.

CHROOT runs Linux programs inside a separate root filesystem (rootfs) directory. It does not run a new Linux kernel, a virtual machine, or a fully isolated operating system.

This repository provides two launcher methods:

| Method | Start launcher | Stop launcher | Environment |
|---|---|---|---|
| Native `su` | `root_start_distro.sh` | `root_stop_distro.sh` | Android shell or Termux, native `su`, and BusyBox |
| Termux + `tsu` | `tsu_start_distro.sh` | `tsu_stop_distro.sh` | Termux Bash, `tsu`, and Termux BusyBox |

Choose the method that matches your environment. Do not mix configuration paths between the two methods.

## Requirements

- An Android device with root access.
- A Linux rootfs compatible with the device architecture.
- A working native `su` for the Native `su` method.
- BusyBox with the `mount`, `umount`, and `chroot` applets.
- For Termux + `tsu`: Termux, `tsu`, and Termux BusyBox.
- Enough storage for the rootfs and Linux packages.
- The rootfs must provide Bash at `/bin/bash`.

Check the device architecture:

```sh
uname -m
```

Make sure the rootfs is compatible with the device architecture and ABI.

## Preparing the Rootfs

Create a directory for the rootfs. The following example uses Debian in the Termux home directory:

```sh
mkdir -p "$HOME/debian"
```

Download a rootfs from an official distribution source or a trusted rootfs provider. Replace the example URL with the actual rootfs archive URL:

```sh
wget -c "ROOTFS_DOWNLOAD_URL" -O debian-rootfs.tar.xz
```

Extract the archive while preserving numeric ownership:

```sh
tar -xpf debian-rootfs.tar.xz \
    --numeric-owner \
    -C "$HOME/debian"
```

Check the rootfs structure and make sure directories such as `bin`, `etc`, `usr`, and `var` are present:

```sh
ls "$HOME/debian"
ls -l "$HOME/debian/bin/bash"
```

Do not extract the rootfs into the same directory as the downloaded archive.

## Method A — Native `su`

Use this method when you want to run the launcher through native Android `su`. The script uses `/system/bin/sh`, so it does not depend on Termux Bash. `SU` and `BB` must point to executable files accessible from the shell being used.

### Download the launchers

```sh
wget -O root_start_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/root_start_distro.sh"

wget -O root_stop_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/root_stop_distro.sh"
```

Make them executable:

```sh
chmod +x root_start_distro.sh root_stop_distro.sh
```

### Configure the launchers

Edit the configuration section in **both files** (`root_start_distro.sh` and `root_stop_distro.sh`):

```sh
ROOTFSNAME="debian"
ROOTFSPATH="/path/to/debian"
SU="/path/to/native/su"
BB="/path/to/busybox"
```

Set the following values:

- `ROOTFSNAME`: distribution name used in status messages.
- `ROOTFSPATH`: rootfs directory path.
- `SU`: path to the native Android `su` executable.
- `BB`: path to the BusyBox executable.

Make sure `SU` and `BB` point to valid executable files. The launcher validates these paths before proceeding.

### Start CHROOT

Enter as `root`:

```sh
./root_start_distro.sh
```

Enter using an existing Linux account inside the rootfs:

```sh
./root_start_distro.sh custom-user
```

When launched from a non-root shell, the script requests root access through the configured `SU` executable.

### Stop CHROOT

Exit the Linux environment:

```sh
exit
```

After returning to the Android or Termux shell, run:

```sh
./root_stop_distro.sh
```

## Method B — Termux + `tsu`

Use this method when managing the rootfs and launchers from Termux. `tsu_start_distro.sh` uses Termux Bash and requires the process to have UID 0 before it is executed.

### Install dependencies

In Termux:

```sh
pkg update
pkg install tsu busybox wget
```

### Download the launchers

```sh
wget -O tsu_start_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/tsu_start_distro.sh"

wget -O tsu_stop_distro.sh \
  "https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/main/launcher/tsu_stop_distro.sh"
```

Make them executable:

```sh
chmod +x tsu_start_distro.sh tsu_stop_distro.sh
```

### Configure the launchers

Edit the configuration section in **both files** (`tsu_start_distro.sh` and `tsu_stop_distro.sh`):

```sh
ROOTFSNAME="debian"
ROOTFSPATH="/data/data/com.termux/files/home/debian"
BB="/data/data/com.termux/files/usr/bin/busybox"
```

Set the following values:

- `ROOTFSNAME`: distribution name.
- `ROOTFSPATH`: actual rootfs directory path.
- `BB`: path to Termux BusyBox.

Check the BusyBox location:

```sh
ls -l "$PREFIX/bin/busybox"
```

### Start CHROOT

Enter the Termux root shell:

```sh
tsu
```

Enter as `root`:

```sh
./tsu_start_distro.sh
```

Enter using an existing Linux account:

```sh
./tsu_start_distro.sh custom-user
```

If the launcher is run without UID 0, it displays instructions to run `tsu`. Run `tsu`, then execute the start command again.

### Stop CHROOT

Exit the Linux environment:

```sh
exit
```

After returning to Termux, run:

```sh
./tsu_stop_distro.sh
```

The stop launcher requests root access through `su` if it is not already running as root.

## Using a Linux Account

Both `start` launchers accept one username argument:

```sh
./root_start_distro.sh custom-user
```

or:

```sh
./tsu_start_distro.sh custom-user
```

Without an argument, the launcher enters as `root`.

When a username is provided, the launcher:

1. Validates the username format.
2. Checks the account in `/etc/passwd` inside the rootfs.
3. Reads the account's configured login shell.
4. Checks that the login shell exists and is executable.
5. Checks for `su` at `/bin/su` or `/usr/bin/su` inside the rootfs.
6. Runs `su -l USER` from inside the rootfs.

The account must already exist. Example for Debian:

```sh
useradd -m -s /bin/bash custom-user
passwd custom-user
```

Check the account:

```sh
getent passwd custom-user
```

Make sure the account's login shell points to an executable file available inside the rootfs. The launcher does not create accounts or modify `/etc/passwd`.

## Network Configuration

CHROOT uses the network stack and kernel of the running Android system. If DNS resolution is not working, check `/etc/resolv.conf` inside the rootfs.

Example DNS configuration:

```sh
printf 'nameserver 1.1.1.1\n' > /etc/resolv.conf
```

Use the DNS resolver of your choice. Also check `/etc/hosts` and make sure it contains a localhost entry:

```text
127.0.0.1 localhost
```

Test connectivity if the required utilities are available:

```sh
ping -c 3 1.1.1.1
ping -c 3 deb.debian.org
```

A failed `ping` test does not necessarily mean that all network connectivity is unavailable. Android permissions or network capabilities may affect the utility.

## Stopping CHROOT

Make sure processes running inside CHROOT have been stopped and that you have exited the CHROOT shell before running the stop launcher.

The stop launchers unmount the mount points created by the launcher, unmounting child mounts first:

1. `dev/shm`
2. `dev/pts`
3. `sdcard`, if available and mounted
4. `proc`
5. `sys`
6. `dev`

The current launchers **do not create a dedicated bind mount for `/home`**, so there is no `/home` unmount target.

Check the stop launcher's output for remaining mounts. If mounts remain under the rootfs directory, inspect processes still using those mounts before attempting to unmount them again.

## Troubleshooting

### `Permission denied`

Make sure the launcher files are executable:

```sh
chmod +x ./*_start_distro.sh ./*_stop_distro.sh
```

Also make sure the command is run with root access according to the selected method.

### `Native su not found`

Check the `SU` value in the Native `su` launcher. It must point to a native `su` executable that can obtain root access.

### `BusyBox not found`

Check the `BB` value and make sure the BusyBox file exists and is executable:

```sh
ls -l /path/to/busybox
```

### `rootfs not found`

Check `ROOTFSPATH`. It must point to the extracted rootfs directory, not the archive file.

### `Bash not found`

The launcher requires an executable Bash at:

```text
ROOTFSPATH/bin/bash
```

Make sure Bash is installed in the extracted rootfs.

### `User does not exist`

Check the account inside the rootfs:

```sh
getent passwd custom-user
```

Create the account first if it does not exist.

### `'su' not found inside rootfs`

To enter as a non-root account, the rootfs must provide `su` at `/bin/su` or `/usr/bin/su`. Install the package that provides the `su` utility for your distribution.

### `Login shell is missing or not executable`

Check the login shell field in `/etc/passwd`. Make sure the file exists and is executable inside the rootfs.

### `Mount failed`

Check root access, BusyBox `mount` applet support, and the mount-point state. Do not run multiple start launchers simultaneously for the same rootfs.

### `set: unknown option`

Use the launcher with its intended interpreter:

- Native `su`: `/system/bin/sh`.
- Termux + `tsu`: Termux Bash.

Do not run a Bash script with `/system/bin/sh`.

## Limitations

- CHROOT uses the Android host kernel; it does not provide an independent Linux kernel.
- CHROOT is not a replacement for a virtual machine and is not a strong security boundary against root processes.
- The rootfs must be compatible with the device architecture and ABI.
- Some Linux features depend on the Android kernel configuration and available permissions.
- Launcher mounts are runtime mounts and must be set up again after a reboot.
- The launchers only prepare the mount points listed in the scripts. Additional mounts must be managed separately.
- Do not run the stop launcher while processes are still using the rootfs mounts.

## License

This project is distributed under the **MIT License**. See [`LICENSE`](LICENSE) for the full license text.
