#!/system/bin/sh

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

# ============================================================
# ROOT CHECK
# ============================================================

if [ "$(id -u)" -ne 0 ]; then
    echo "[INFO] Requesting root..."
    exec "$SU" -c "exec /system/bin/sh '$0'"
fi

if [ ! -d "$ROOTFSPATH" ]; then
    echo "[ERROR] $ROOTFSNAME rootfs not found: $ROOTFSPATH"
    exit 1
fi

# ============================================================
# UNMOUNTING
# ============================================================

is_mounted() {
    awk -v path="$1" '
        $2 == path {
            found=1
        }
        END {
            exit !found
        }
    ' /proc/mounts
}

unmount_path() {
    TARGET="$1"

    if is_mounted "$TARGET"; then
        echo "[UNMOUNT] $TARGET"

        if "$BB" umount "$TARGET"; then
            echo "[OK] $TARGET"
        else
            echo "[ERROR] Failed: $TARGET"
        fi
    else
        echo "[SKIP] Not mounted: $TARGET"
    fi
}

# ============================================================
# START UNMOUNTING
# ============================================================

# UNMOUNT CHILD MOUNTS FIRTS
echo "[INFO] Unmounting $ROOTFSNAME..."
unmount_path "$ROOTFSPATH/dev/shm"
unmount_path "$ROOTFSPATH/dev/pts"

# UNMOUNT EXTERNAL STORAGE
echo
echo "[INFO] Unmounting external storage..."

"$BB" awk -v prefix="$ROOTFSPATH/storage/" '
    index($2, prefix) == 1 {
        print $2
    }
' /proc/mounts | while IFS= read -r TARGET; do
    unmount_path "$TARGET"
done

# UNMOUNT SDCARD
echo
echo "[INFO] Unmounting sdcard..."
unmount_path "$ROOTFSPATH/sdcard"

# UNMOUNT MAIN BIND MOUNTS
echo
echo "[INFO] Unmounting system mounts..."
unmount_path "$ROOTFSPATH/proc"
unmount_path "$ROOTFSPATH/sys"
unmount_path "$ROOTFSPATH/dev"

# ============================================================
# VERIFICATION
# ============================================================

echo
echo "=== Remaining $ROOTFSNAME mounts ==="

"$BB" grep -F "$ROOTFSPATH/" /proc/mounts || {
    echo "[OK] No remaining mounts"
}

# ============================================================
# END SCRIPT
# ============================================================