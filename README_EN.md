<p align="right">
  <a href="README.md">ID</a> |
  <strong>EN</strong>
</p>

# Native Linux CHROOT on Android

Documentation for running a Linux userspace on Android using **CHROOT**
and the currently running Android kernel.

CHROOT runs Linux programs from a separate root filesystem (rootfs)
directory. CHROOT is not a virtual machine and does not run a separate
Linux kernel. All processes continue to use the Android host kernel.

## Launcher Methods

This repository provides two launcher methods for running CHROOT:

  ----------------------------------------------------------------------------------------------
  Method            Root access       Environment       Documentation
  ----------------- ----------------- ----------------- ----------------------------------------
  Native `su`       Native Android    Android Shell or  [README_ROOT_EN.md](README_ROOT_EN.md)
                    `su`              Termux            

  Termux `tsu`      `tsu` from Termux Termux            [README_TSU_EN.md](README_TSU_EN.md)
  ----------------------------------------------------------------------------------------------

Choose one method according to your environment and requirements. Both
methods run the same CHROOT environment and rootfs; they differ in their
launcher, interpreter, BusyBox, and root access mechanism.

**Do not mix launchers or configurations from the two methods.**

## General Requirements

-   An Android device with root access.
-   A Linux rootfs compatible with the device architecture and ABI.
-   BusyBox providing the `mount`, `umount`, `chroot`, and `grep`
    applets.
-   Bash available at `/bin/bash` inside the rootfs.
-   Enough storage for the rootfs and Linux packages.
-   One root access method: Native `su` or Termux `tsu`.

Check the device architecture:

``` sh
uname -m
```

Make sure the rootfs architecture matches the device.

## Preparing the Rootfs

Create a directory for the rootfs. This example uses Debian:

``` sh
mkdir -p /data/local/chroot-distro/debian
```

Use a directory accessible to the selected launcher. With the Termux
`tsu` method, the rootfs can also be placed in the Termux home
directory.

Download a rootfs from a trusted distribution source or rootfs provider.
Choose an image compatible with your device architecture.

``` sh
wget -c "ROOTFS_DOWNLOAD_URL" -O debian-rootfs.tar.xz
```

Replace `ROOTFS_DOWNLOAD_URL` with the actual rootfs archive URL.

Extract the rootfs:

``` sh
tar xpvf debian-rootfs.tar.xz \
    --numeric-owner \
    -C /data/local/chroot-distro/debian
```

Check the extracted files:

``` sh
ls /data/local/chroot-distro/debian
ls -l /data/local/chroot-distro/debian/bin/bash
```

Directories such as `bin`, `etc`, `usr`, and `var` should be present. Do
not extract the archive into the same directory as the archive file.

## Choosing and Running a Launcher

Choose one of the following guides:

-   **Native Android `su`:** [README_ROOT_EN.md](README_ROOT_EN.md)
-   **Termux `tsu`:** [README_TSU_EN.md](README_TSU_EN.md)

Each guide covers dependencies, launcher downloads, configuration,
placeholder replacement, starting, stopping, and method-specific
troubleshooting.

## Using a Linux Account

Both start launchers support a username argument. Without an argument,
the launcher enters as `root`.

Example:

``` sh
./root_start_distro.sh custom-user
```

Or, when using the Termux method:

``` sh
./tsu_start_distro.sh custom-user
```

The account must already exist in `/etc/passwd` inside the rootfs. The
launcher checks the account, login shell, and the availability of `su`
at `/bin/su` or `/usr/bin/su` inside the rootfs.

Example for creating a user on Debian:

``` sh
useradd -m -s /bin/bash custom-user
passwd custom-user
```

Check the account:

``` sh
getent passwd custom-user
```

Make sure the user's login shell exists and is executable. The launcher
does not create accounts automatically.

## Network and Hosts Configuration

CHROOT uses the Android host network stack and kernel. If DNS is not
working, check `/etc/resolv.conf` inside the rootfs.

Example DNS configuration:

``` sh
printf 'nameserver 1.1.1.1\n' > /etc/resolv.conf
```

Make sure `/etc/hosts` contains a localhost entry:

``` text
127.0.0.1 localhost
```

Test connectivity if the utilities are available:

``` sh
ping -c 3 1.1.1.1
ping -c 3 deb.debian.org
```

A failed `ping` does not necessarily mean that all network connectivity
is unavailable. Android permissions and network capabilities may affect
this utility.

## Android Groups

Some Linux userspace applications and network operations may require
Android-related groups. Requirements and GIDs can vary by device and
distribution.

Check the available groups:

``` sh
getent group
```

Examples of commonly encountered Android groups:

``` sh
groupadd -g 3003 aid_inet
groupadd -g 3004 aid_net_raw
```

Do not create duplicate groups or reuse an occupied GID. Add groups to
an account only when required by the application's configuration.

## Updating and Installing Packages

For Debian-based distributions:

``` sh
apt update
apt upgrade
```

Example utility installation:

``` sh
apt install nano vim git sudo net-tools
```

Package availability depends on the distribution and configured
repositories.

## Creating a User and Configuring Sudo

Create a user if it does not already exist:

``` sh
useradd -m -s /bin/bash custom-user
passwd custom-user
```

To grant sudo access, open the configuration using:

``` sh
visudo
```

Add a rule according to your system's access policy:

``` sudoers
custom-user ALL=(ALL:ALL) ALL
```

Alternatively, use a separate file:

``` sh
visudo -f /etc/sudoers.d/custom-user
```

Make sure the sudoers file has the correct permissions. Always validate
changes with `visudo`.

## Stopping CHROOT

Recommended shutdown sequence:

1.  Stop Linux processes that are still running inside CHROOT.
2.  Exit the CHROOT shell using `exit`.
3.  Run the stop launcher for the selected method.

  Method         Stop command
  -------------- -------------------------
  Native `su`    `./root_stop_distro.sh`
  Termux `tsu`   `./tsu_stop_distro.sh`

The stop launcher unmounts mount points created by the launcher, with
child mounts removed first. The actual order follows the launcher
implementation:

1.  `dev/shm`
2.  `dev/pts`
3.  `sdcard`, if mounted
4.  `proc`
5.  `sys`
6.  `dev`

Check the stop launcher's output to make sure no mounts remain under the
rootfs directory.

## General Troubleshooting

### `Permission denied`

Make sure the launchers are executable:

``` sh
chmod +x ./*_start_distro.sh ./*_stop_distro.sh
```

Make sure the launcher is running with root access through the selected
method.

### `rootfs not found`

Check `ROOTFSPATH`. It must point to the extracted rootfs directory, not
the archive file.

### `Bash not found`

The launcher requires Bash at:

``` text
ROOTFSPATH/bin/bash
```

Make sure Bash is installed inside the rootfs.

### `User does not exist`

Check the account:

``` sh
getent passwd custom-user
```

Create the account first if it does not exist.

### `Mount failed`

Check root access, the BusyBox `mount` applet, and the mount point
status. Do not run multiple start launchers simultaneously for the same
rootfs.

### Mounts remain after stopping

Make sure no process is still using the rootfs directory. Review the
mount list printed by the stop launcher before taking further action.

## Notes

-   CHROOT uses the Android host kernel; it does not run an independent
    Linux kernel.
-   The rootfs must match the device architecture and ABI.
-   CHROOT is not a virtual machine and is not a strong security
    boundary against processes with root privileges.
-   Mounts created by the launcher are runtime mounts and must be
    prepared again after a reboot.
-   The launcher only manages mount points defined in its script.
-   Always exit CHROOT before running the stop launcher.
-   Use one launcher method consistently during a CHROOT session.

## Bashrc Example

Download the `.bashrc` file:

``` sh
wget -c https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/refs/heads/main/launcher/.bashrc -O ~/.bashrc
```

Edit `~/.bashrc` using `vi` or `nano`.

## Create a Prompt

Web: [CREATE CUSTOM
PROMPT](https://faaramadhann.github.io/CHROOT-on-ANDROID/index.html)

Create `~/.profile` using `vi` or `nano`, then add:

``` sh
# ~/.profile: executed by Bourne-compatible login shells.

if [ "$BASH" ]; then
  if [ -f ~/.bashrc ]; then
    . ~/.bashrc
  fi
fi
```

Or download the `.profile` file:

``` sh
wget -c https://raw.githubusercontent.com/FaaRamadhann/CHROOT-on-ANDROID/refs/heads/main/launcher/.profile -O ~/.profile
```

## Distro List

See the [DISTROLIST](DISTROLIST) file.

## License

This project is licensed under the **MIT License**. See
[LICENSE](LICENSE).
