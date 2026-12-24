#!/usr/bin/env bash
set -euo pipefail

RAMDISK="${1:-}"
PHASE="${2:-}"

# Run only when preparing the recovery image.
[[ "$PHASE" == "--first-call" ]] || exit 0

if [[ -z "$RAMDISK" || ! -d "$RAMDISK" ]]; then
    echo "ERROR: Invalid recovery ramdisk: $RAMDISK" >&2
    exit 1
fi

THEMES="$RAMDISK/twres/themes"
STYLE="$THEMES/style.xml"
GRAY="$THEMES/styles/Gray.xml"
NAVBAR="$THEMES/navbar.xml"

for FILE in "$STYLE" "$GRAY" "$NAVBAR"; do
    if [[ ! -f "$FILE" ]]; then
        echo "ERROR: Required UI file missing: $FILE" >&2
        exit 1
    fi
done

# Set Gray as the packaged default theme.
cp -f "$GRAY" "$STYLE"

# Enable three-button navigation and disable gestures.
sed -i 's/\r$//' "$NAVBAR"

sed -i -E \
    -e '/name="navbar_disable"/s/value="[^"]*"/value="0"/' \
    -e '/name="navbar_disable_add"/s/value="[^"]*"/value="0"/' \
    -e '/name="screen_h"/s/value="[^"]*"/value="%screen_original_h%+0"/' \
    -e '/name="real_gestures_enable"/s/value="[^"]*"/value="0"/' \
    "$NAVBAR"

# Verify the packaged defaults.
grep -q 'name="theme_style" value="Gray"' "$STYLE"
grep -q 'name="navbar_disable" value="0"' "$NAVBAR"
grep -q 'name="real_gestures_enable" value="0"' "$NAVBAR"

echo "LXX521: Gray theme and three-button navigation defaults applied."
