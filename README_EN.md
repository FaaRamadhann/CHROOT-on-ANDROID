<p align="right">
  <a href="README.md">ID</a> |
  <strong>EN</strong>
</p>

# Native Linux CHROOT on Android

A guide to installing and using a Linux userspace on Android with **CHROOT** and the currently running Android kernel.

CHROOT runs Linux programs from a separate root filesystem (rootfs) directory. It is **not** a virtual machine and does not boot a new Linux kernel.

This repository provides two launcher methods:

| Method | Start launcher | Stop launcher | Environment |
|---|---|---|---|
| Native `su` | `root_start_distro.sh` | `root_stop_distro.sh` | Android shell or Termux, native `su`, and BusyBox |
| Termux + `tsu` | `tsu_start_distro.sh` | `tsu_stop_distro.sh` | Termux Bash, `tsu`, and Termux BusyBox |

Choose one method according to your environment. Both methods use different paths and interpreters. **Do not mix launchers or configuration between the two methods.**

## Requirements

- An Android device with root access.
- A Linux rootfs compatible with the device architecture and ABI.
- BusyBox with the `mount`, `umount`, `chroot`, and `grep` applets.
- Bash available at `/bin/bash` inside the rootfs.
- Enough storage for the rootfs and Linux packages.
- For Native `su`: the Android native `su` executable.
- For Termux + `tsu`: Termux, `tsu`, and Termux BusyBox.

Check the device architecture:

```sh
uname -m
```

Make sure the rootfs architecture matches the device.

## 1. Prepare the Rootfs Directory

Create a directory for the rootfs. This example uses Debian:

```sh
mkdir -p /data/local/chroot-distro/debian
```

Use a location accessible to the selected launcher. For Termux + `tsu`, the rootfs can also be stored inside the Termux home directory.

## 2. Download and Extract the Rootfs

Download a rootfs from a distribution source or a trusted rootfs provider. Select an image compatible with your device architecture.

Example:

```sh
wget -c "ROOTFS_DOWNLOAD_URL" -O debian-rootfs.tar.xz
```

Replace `ROOTFS_DOWNLOAD_URL` with the actual rootfs archive URL.

Extract it into the rootfs directory:

```sh
tar xpvf debian-rootfs.tar.xz \
    --numeric-owner \
    -C /data/local/chroot-distro/debian
```

Verify the rootfs structure:

```sh
ls /data/local/chroot-distro/debian
ls -l /data/local/chroot-distro/debian/bin/bash
```

Directories such as `bin`, `etc`, `usr`, and `var` should be present. Do not extract the archive into the same directory where the archive is stored.

## 3. Choose a Launcher Method

### Method A — Native `su`

Use this method to run CHROOT through native Android `su`. The launcher uses `/system/bin/sh` and the configured BusyBox executable. It can be run from an Android shell or Termux, provided the native `su`, BusyBox, and rootfs paths are accessible from that shell.

#### Download the launchers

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

#### Configure the launchers

Edit the configuration section in **both files** (`root_start_distro.sh` and `root_stop_distro.sh`):

```sh
ROOTFSNAME="debian"
ROOTFSPATH="/data/local/chroot-distro/debian"
SU="/path/to/native/su"
BB="/path/to/busybox"
```

Configure the values:

- `ROOTFSNAME`: distribution name used in status messages.
- `ROOTFSPATH`: absolute path to the rootfs directory.
- `SU`: path to the Android native `su` executable.
- `BB`: path to the BusyBox executable providing the required applets.

Make sure `SU` and `BB` are valid executable paths. Do not use a Termux BusyBox path if the selected shell environment cannot access it.

#### Start CHROOT

Enter as `root`:

```sh
./root_start_distro.sh
```

Enter using an existing Linux account inside the rootfs:

```sh
./root_start_distro.sh custom-user
```

When started from a non-root shell, the launcher requests root access through the configured `SU` executable.

#### Stop CHROOT

Exit the Linux shell:

```sh
exit
```

After returning to the Android shell or Termux, run:

```sh
./root_stop_distro.sh
```

### Method B — Termux + `tsu`

Use this method when managing CHROOT entirely from Termux. The launcher uses Termux Bash and Termux BusyBox.

#### Install dependencies

In Termux:

```sh
pkg update
pkg install tsu busybox wget
```

#### Download the launchers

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

#### Configure the launchers

Edit the configuration section in **both files** (`tsu_start_distro.sh` and `tsu_stop_distro.sh`):

```sh
ROOTFSNAME="debian"
ROOTFSPATH="/data/data/com.termux/files/home/debian"
BB="/data/data/com.termux/files/usr/bin/busybox"
```

Configure the values:

- `ROOTFSNAME`: distribution name.
- `ROOTFSPATH`: absolute rootfs path.
- `BB`: path to Termux BusyBox.

Check the Termux BusyBox path:

```sh
ls -l "$PREFIX/bin/busybox"
```


## Rename Placeholder

Before running the distro scripts, make sure to rename the placeholders in `*_start_distro.sh` and `*_stop_distro.sh` according to your environment.

### 1. Edit `rootfs-name`

Replace `rootfs-name` with your desired rootfs name.

```bash
sed -i 's/rootfs-name/debian/g' *_start_distro.sh *_stop_distro.sh
```

### 2. Edit `rootfs-path`

Replace `rootfs-path` with the absolute path to your rootfs directory.

```bash
sed -i 's|rootfs-path|/data/local/chroot/debian|g' *_start_distro.sh *_stop_distro.sh
```

### 3. Edit `busybox-path`

Replace `busybox-path` with the absolute path to your BusyBox binary.

Check `busybox` PATH.
```bash
command -v busybox
```

Example: `/data/local/bin/busybox`.

```bash
sed -i 's|busybox-path|/data/local/bin/busybox|g' *_start_distro.sh *_stop_distro.sh
```

### 4. Edit `su` / `superuser`

Replace `superuser-path` with the absolute path to your `su` binary.

Check `su` (Superuser) PATH.
```bash
command -v su
```

Example: `/system/xbin/su`.

```bash
sed -i 's|superuser-path|/system/xbin/su|g' *_start_distro.sh *_stop_distro.sh
```

**Note:**
- Replace the example paths with the actual paths available on your device.
- Run the commands from the directory containing the `*_start_distro.sh` and `*_stop_distro.sh` scripts.
- These commands modify the scripts directly using `sed -i`.


#### Start CHROOT

Enter the Termux root shell:

```sh
tsu
```

Then run the launcher as root:

```sh
./tsu_start_distro.sh
```

To enter using an existing Linux account:

```sh
./tsu_start_distro.sh custom-user
```

The Termux start launcher requires UID 0. If you are not in the root shell, run `tsu` first.

#### Stop CHROOT

Exit the Linux shell:

```sh
exit
```

After returning to Termux, run:

```sh
./tsu_stop_distro.sh
```

The stop launcher requests root access through `su` if it is not already running as root.

## 4. Using a Linux Account

Both start launchers accept a username argument:

```sh
./root_start_distro.sh custom-user
```

or:

```sh
./tsu_start_distro.sh custom-user
```

Without an argument, the launcher enters as `root`.

To log in as a non-root user, the account must already exist in `/etc/passwd` inside the rootfs. The launcher checks the account, its login shell, and the availability of `su` at `/bin/su` or `/usr/bin/su` inside the rootfs.

Example for Debian:

```sh
useradd -m -s /bin/bash custom-user
passwd custom-user
```

Check the account:

```sh
getent passwd custom-user
```

Make sure the user's login shell exists and is executable. The launcher does not create accounts automatically.

## 5. Network and Hosts Configuration

CHROOT uses the Android host network stack and kernel. If DNS resolution is not working, check `/etc/resolv.conf` inside the rootfs.

Example DNS configuration:

```sh
printf 'nameserver 1.1.1.1\n' > /etc/resolv.conf
```

Make sure `/etc/hosts` contains a localhost entry:

```text
127.0.0.1 localhost
```

Test connectivity if the utilities are available:

```sh
ping -c 3 1.1.1.1
ping -c 3 deb.debian.org
```

A failed `ping` test does not necessarily mean all network connectivity is unavailable. Android permissions and network capabilities may affect the utility.

## 6. Android Groups

Some applications and network operations in the Linux userspace may require Android-related groups. Requirements and GIDs can vary by device and distribution.

Check the existing groups before adding any:

```sh
getent group
```

Examples of Android-related groups commonly encountered:

```sh
groupadd -g 3003 aid_inet
groupadd -g 3004 aid_net_raw
```

Do not create duplicate groups or reuse an occupied GID. Add groups to an account only when required by the application configuration.

## 7. Update and Install Packages

For Debian-based distributions:

```sh
apt update
apt upgrade
```

Example utility installation:

```sh
apt install nano vim git sudo net-tools
```

Package availability depends on the distribution and configured repositories.

## 8. Create a User and Configure Sudo

Create a user if one does not already exist:

```sh
useradd -m -s /bin/bash custom-user
passwd custom-user
```

To grant sudo access, edit the configuration safely with:

```sh
visudo
```

Add a rule according to your system policy:

```sudoers
custom-user ALL=(ALL:ALL) ALL
```

Alternatively, use a separate file:

```sh
visudo -f /etc/sudoers.d/custom-user
```

Make sure the sudoers file has the correct permissions. Do not edit sudoers without validating it with `visudo`.

## 9. Stopping CHROOT

Use the following order:

1. Stop Linux processes still running inside CHROOT.
2. Exit the CHROOT shell with `exit`.
3. Run the stop launcher matching the selected method.

| Method | Stop command |
|---|---|
| Native `su` | `./root_stop_distro.sh` |
| Termux + `tsu` | `./tsu_stop_distro.sh` |

The stop launchers unmount the mount points created by the launcher, unmounting child mounts first:

1. `dev/shm`
2. `dev/pts`
3. `sdcard`, if mounted
4. `proc`
5. `sys`
6. `dev`

Check the stop launcher's output to make sure no mounts remain under the rootfs directory.

## Troubleshooting

### `Permission denied`

Make the launchers executable:

```sh
chmod +x ./*_start_distro.sh ./*_stop_distro.sh
```

Also make sure the launcher is run with root access according to the selected method.

### `Native su not found`

Check the `SU` variable in the Native `su` launcher. It must point to a valid Android native `su` executable.

### `BusyBox not found`

Check the `BB` variable and make sure the BusyBox file exists and is executable:

```sh
ls -l /path/to/busybox
```

### `rootfs not found`

Check `ROOTFSPATH`. It must point to the extracted rootfs directory, not the archive file.

### `Bash not found`

The launcher requires Bash at:

```text
ROOTFSPATH/bin/bash
```

Make sure Bash is available inside the rootfs.

### `User does not exist`

Check the account:

```sh
getent passwd custom-user
```

Create the account first if it does not exist.

### `'su' not found inside rootfs`

Logging in as a non-root user requires `su` at `/bin/su` or `/usr/bin/su` inside the rootfs. Make sure the package providing `su` is installed.

### `Mount failed`

Check root access, the BusyBox `mount` applet, and the mount point state. Do not run multiple start launchers concurrently for the same rootfs.

### `set: unknown option`

Run each launcher with its intended interpreter:

- Native `su`: `/system/bin/sh`.
- Termux + `tsu`: Termux Bash.

Do not run a Bash script with `/system/bin/sh`.

### Mounts remain after stopping

Make sure no process is still using the rootfs directory. Check the remaining mount list printed by the stop launcher before taking further action.

## Notes

- CHROOT shares the Android host kernel; it does not run an independent Linux kernel.
- The rootfs must match the device architecture and ABI.
- CHROOT is not a virtual machine or a strong security boundary against processes with root privileges.
- Mounts created by the launcher are runtime mounts and must be prepared again after reboot.
- The launchers only manage the mount points defined in their scripts.
- Always exit CHROOT before running the stop launcher.

## EXAMPLE BASHRC

```bash
wget -c https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/refs/heads/main/launcher/.bashrc -O ~/.bashrc
```
Edit `~/.bashrc` using vi or nano.

## CREATE PROMPT

WEB: [`CREATE CUSTOM PROMPT`](https://faaramadhann.github.io/CHROOT-on-ANDROID/index.html)

Create file `~/.profile` using vi or nano.
```profile
# ~/.profile: executed by Bourne-compatible login shells.

if [ "$BASH" ]; then
  if [ -f ~/.bashrc ]; then
    . ~/.bashrc
  fi
fi
```
or
```wget
wget -c https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/refs/heads/main/launcher/.profile -O ~/.profile
```

## DISTROLIST

See [`DISTROLIST`](DISTROLIST_EN).

## License

This project is distributed under the **MIT License**. See [`LICENSE`](LICENSE).
