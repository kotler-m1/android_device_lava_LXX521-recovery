#!/sbin/sh
# Prepare private T6 working stores without modifying stock protected stores.
# Fixed paths: /persist and /protect_f (matches recovery.fstab and live mounts).
set -eu
PATH=/sbin:/system/bin:/system/xbin
export PATH

PERSIST_SOURCE="/persist/t6"
PERSIST_WORK="/persist/t6_twrp"
PROTECT_SOURCE="/protect_f/tee"
PROTECT_WORK="/protect_f/tee_twrp"

fail() {
    echo "trustkernel.twrp.sh: $*" >&2
    setprop vendor.trustkernel.prepare.result failure || true
    exit 1
}

[ -d "$PERSIST_SOURCE" ] || fail "missing source directory: $PERSIST_SOURCE"
[ -d "$PROTECT_SOURCE" ] || fail "missing source directory: $PROTECT_SOURCE"

# Only remove the recovery-specific working copies. Never remove or alter the
# stock /persist/t6 or /protect_f/tee directories.
rm -rf "$PERSIST_WORK" "$PROTECT_WORK"
mkdir -p "$PERSIST_WORK" "$PROTECT_WORK"

cp -rfp "$PERSIST_SOURCE/." "$PERSIST_WORK/"
cp -rfp "$PROTECT_SOURCE/." "$PROTECT_WORK/"

chown -R system:system "$PERSIST_WORK" "$PROTECT_WORK"
chmod 0770 "$PERSIST_WORK" "$PROTECT_WORK"

if [ -x /system/bin/resetprop ]; then
    /system/bin/resetprop ro.boot.vbmeta.device_state locked
    /system/bin/resetprop ro.boot.verifiedbootstate green
    /system/bin/resetprop ro.build.version.release 15
    /system/bin/resetprop ro.product.board k6878v1_64
    /system/bin/resetprop ro.product.device LXX521
    /system/bin/resetprop ro.product.manufacturer LAVA
    /system/bin/resetprop ro.product.name LXX521
fi

setprop vendor.trustkernel.prepare.result success
exit 0
