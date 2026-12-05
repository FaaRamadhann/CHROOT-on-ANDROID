#!/system/bin/sh

set -e

# ============================================================
# CONFIGURATION
# ============================================================

ROOTFSNAME="rootfs-name"
ROOTFSPATH="rootfs-path"

SU="superuser-path"
BB="busybox-path"

# ============================================================
# VALIDATION
# ============================================================

[ -x "$SU" ] || {
    echo "[ERROR] Native su not found: $SU"
    exit 1
}

[ -x "$BB" ] || {
    echo "[ERROR] Native BusyBox not found: $BB"
    exit 1
}

[ -d "$ROOTFSPATH" ] || {
    echo "[ERROR] $ROOTFSNAME rootfs not found: $ROOTFSPATH"
    exit 1
}

[ -x "$ROOTFSPATH/bin/bash" ] || {
    echo "[ERROR] Bash not found in rootfs: $ROOTFSPATH/bin/bash"
    exit 1
}

if [ "$#" -gt 1 ]; then
    echo "[ERROR] Usage: $0 [username]"
    exit 1
fi

TARGET_USER="${1:-root}"

if [ "$TARGET_USER" != "root" ]; then
    case "$TARGET_USER" in
        ""|-*|*[!a-zA-Z0-9_.-]*)
            echo "[ERROR] Invalid username: $TARGET_USER"
            exit 1
            ;;
    esac
fi

# Safely quote an argument for the command string passed to native su.
quote_arg() {
    printf "'"
    printf '%s' "$1" | sed "s/'/'\\\\''/g"
    printf "'"
}

# ============================================================
# ROOT CHECK
# ============================================================

if [ "$(id -u)" -ne 0 ]; then
    echo "[INFO] Requesting root..."

    ROOT_COMMAND="exec /system/bin/sh $(quote_arg "$0")"
    for ARGUMENT in "$@"; do
        ROOT_COMMAND="$ROOT_COMMAND $(quote_arg "$ARGUMENT")"
    done

    exec "$SU" -c "$ROOT_COMMAND"
fi

# ============================================================
# USER VALIDATION
# ============================================================

ROOTFS_SHELL="/bin/bash"
ROOTFS_SU=""

if [ "$TARGET_USER" != "root" ]; then
    PASSWD_FILE="$ROOTFSPATH/etc/passwd"

    [ -r "$PASSWD_FILE" ] || {
        echo "[ERROR] Cannot read account database: $PASSWD_FILE"
        exit 1
    }

    ACCOUNT_LINE=$(awk -F: -v user="$TARGET_USER" '$1 == user { print; exit }' "$PASSWD_FILE")

    [ -n "$ACCOUNT_LINE" ] || {
        echo "[ERROR] User does not exist in $ROOTFSNAME: $TARGET_USER"
        exit 1
    }

    ROOTFS_SHELL=$(printf '%s\n' "$ACCOUNT_LINE" | awk -F: '{ print $7 }')

    [ -n "$ROOTFS_SHELL" ] || {
        echo "[ERROR] No login shell configured for user: $TARGET_USER"
        exit 1
    }

    [ -x "$ROOTFSPATH$ROOTFS_SHELL" ] || {
        echo "[ERROR] User login shell is missing or not executable: $ROOTFS_SHELL"
        exit 1
    }

    if [ -x "$ROOTFSPATH/bin/su" ]; then
        ROOTFS_SU="/bin/su"
    elif [ -x "$ROOTFSPATH/usr/bin/su" ]; then
        ROOTFS_SU="/usr/bin/su"
    else
        echo "[ERROR] 'su' not found inside $ROOTFSNAME."
        exit 1
    fi
fi

# ============================================================
# MOUNT HELPERS
# ============================================================

is_mounted() {
    awk -v path="$1" '
        $2 == path { found=1 }
        END { exit !found }
    ' /proc/mounts
}

mount_checked() {
    target="$1"
    shift

    if is_mounted "$target"; then
        echo "[SKIP] Already mounted: $target"
        return 0
    fi

    "$BB" mount "$@"

    if ! is_mounted "$target"; then
        echo "[ERROR] Mount failed: $target"
        exit 1
    fi

    echo "[OK] Mounted: $target"
}

# ============================================================
# MOUNT SETUP
# ============================================================

echo "[INFO] Preparing $ROOTFSNAME..."

mkdir -p \
    "$ROOTFSPATH/dev" \
    "$ROOTFSPATH/sys" \
    "$ROOTFSPATH/proc" \
    "$ROOTFSPATH/sdcard" \
    "$ROOTFSPATH/storage"

# Bind Android /dev first
mount_checked "$ROOTFSPATH/dev" \
    --bind /dev "$ROOTFSPATH/dev"

# Create mountpoints after /dev bind
mkdir -p \
    "$ROOTFSPATH/dev/pts" \
    "$ROOTFSPATH/dev/shm"

# System mounts
mount_checked "$ROOTFSPATH/sys" \
    -t sysfs sysfs "$ROOTFSPATH/sys"

mount_checked "$ROOTFSPATH/proc" \
    -t proc proc "$ROOTFSPATH/proc"

mount_checked "$ROOTFSPATH/dev/pts" \
    -t devpts devpts "$ROOTFSPATH/dev/pts"

mount_checked "$ROOTFSPATH/dev/shm" \
    -t tmpfs tmpfs "$ROOTFSPATH/dev/shm"

# Shared storage
if [ -d /sdcard ]; then
    mount_checked "$ROOTFSPATH/sdcard" \
        --bind /sdcard "$ROOTFSPATH/sdcard"
fi

# ============================================================
# EXTERNAL STORAGE
# ============================================================

echo "[INFO] Mounting external storage..."

for STORAGE in /storage/*; do
    [ -d "$STORAGE" ] || continue

    ID="${STORAGE##*/}"

    case "$ID" in
        emulated|self)
            continue
            ;;
    esac

    TARGET="$ROOTFSPATH/storage/$ID"

    mkdir -p "$TARGET"

    mount_checked "$TARGET" \
        --bind "$STORAGE" "$TARGET"
done

# ============================================================
# ENVIRONMENT
# ============================================================

unset LD_PRELOAD
unset LD_LIBRARY_PATH

export HOME="/root"
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

# ============================================================
# START CHROOT
# ============================================================

echo
echo "[OK] $ROOTFSNAME mounts ready"

if [ "$TARGET_USER" = "root" ]; then
    echo "[INFO] Entering $ROOTFSNAME as root..."
    echo
    exec "$BB" chroot "$ROOTFSPATH" /bin/bash -l
else
    echo "[INFO] Entering $ROOTFSNAME as $TARGET_USER..."
    echo "[INFO] Login shell: $ROOTFS_SHELL"
    echo
    exec "$BB" chroot "$ROOTFSPATH" "$ROOTFS_SU" -l "$TARGET_USER"
fi

# ============================================================
# END SCRIPT
# ============================================================