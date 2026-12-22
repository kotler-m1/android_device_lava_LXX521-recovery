#!/sbin/sh
# Prepare private T6 working stores without modifying stock protected stores.
set -eu
PATH=/sbin:/system/bin:/system/xbin
export PATH

PERSIST_SOURCE="/mnt/vendor/persist/t6"
PERSIST_WORK="/mnt/vendor/persist/t6_twrp"
PROTECT_SOURCE="/mnt/vendor/protect_f/tee"
PROTECT_WORK="/mnt/vendor/protect_f/tee_twrp"

fail() {
    echo "trustkernel.twrp.sh: $*" >&2
    setprop vendor.trustkernel.prepare.result failure || true
    exit 1
}

[ -d "$PERSIST_SOURCE" ] || fail "missing source directory: $PERSIST_SOURCE"
[ -d "$PROTECT_SOURCE" ] || fail "missing source directory: $PROTECT_SOURCE"

# Only remove the recovery-specific working copies. Never remove or alter the
# stock /mnt/vendor/persist/t6 or /mnt/vendor/protect_f/tee directories.
rm -rf "$PERSIST_WORK" "$PROTECT_WORK"
mkdir -p "$PERSIST_WORK" "$PROTECT_WORK"

cp -rfp "$PERSIST_SOURCE/." "$PERSIST_WORK/"
cp -rfp "$PROTECT_SOURCE/." "$PROTECT_WORK/"

chown -R system:system "$PERSIST_WORK" "$PROTECT_WORK"
chmod 0770 "$PERSIST_WORK" "$PROTECT_WORK"

setprop vendor.trustkernel.prepare.result success
exit 0
