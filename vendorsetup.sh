#
#       This file is part of the OrangeFox Recovery Project
#       Copyright (C) 2024 The OrangeFox Recovery Project
#       OrangeFox is free software: you can redistribute it and/or modify
#       it under the terms of the GNU General Public License as published by
#       the Free Software Foundation, either version 3 of the License, or
#       any later version.
#
#       This software is released under GPL version 3 or any later version.
#       See <http://www.gnu.org/licenses/>.
#
#       Please maintain this if you use this script or any part of it
#

FDEVICE="lxx521"

#set -o xtrace

fox_get_target_device() {
    local chkdev=$(echo "$BASH_SOURCE" | grep -w "$FDEVICE")

    if [ -n "$chkdev" ]; then
        FOX_BUILD_DEVICE="$FDEVICE"
    else
        chkdev=$(set | grep BASH_ARGV | grep -w "$FDEVICE")
        [ -n "$chkdev" ] && FOX_BUILD_DEVICE="$FDEVICE"
    fi
}

if [ -z "$1" -a -z "$FOX_BUILD_DEVICE" ]; then
    fox_get_target_device
    export FOX_DRASTIC_SIZE_REDUCTION=1
fi

if [ "$1" = "$FDEVICE" -o "$FOX_BUILD_DEVICE" = "$FDEVICE" ]; then

    # Ensure device selection is exported to the build environment
    export FOX_BUILD_DEVICE="$FDEVICE"
    export FOX_REMOVE_BASH=1

    # Locale
    export TW_DEFAULT_LANGUAGE="en"

    # Apparently Recommended exports?
    export FOX_USE_DATA_RECOVERY_FOR_SETTINGS=1

    # Current OrangeFox vanilla build setting
    # Recommended for non-Xiaomi A/B devices
    export FOX_VANILLA_BUILD=1

    # Device Specifics
    export TARGET_DEVICE_ALT="lxx521"
    export FOX_VIRTUAL_AB_DEVICE=1

    # Vendor boot as recovery - Android boot header v4
    # Experimental OrangeFox feature
    export FOX_VENDOR_BOOT_RECOVERY=1

    # Lights
    export OF_FLASHLIGHT_ENABLE=0
    export OF_USE_GREEN_LED=0

    # Display
    export OF_SCREEN_H=2400
    export OF_STATUS_H=48
    export OF_STATUS_INDENT_LEFT=48
    export OF_STATUS_INDENT_RIGHT=48
    export OF_CLOCK_POS=1
    export OF_HIDE_NOTCH=0
    export OF_ALLOW_DISABLE_NAVBAR=0

    # LXX521 recovery UI defaults
    # Use Android source-root-relative paths.
    FOX_UI_THEME_DIR="bootable/recovery/gui/theme/portrait_hdpi/themes"

    if [ ! -f "$FOX_UI_THEME_DIR/styles/Gray.xml" ]; then
        echo "ERROR: Gray theme not found: $FOX_UI_THEME_DIR/styles/Gray.xml"
        find "$FOX_UI_THEME_DIR/styles" -maxdepth 1 -type f -name '*.xml' -print 2>/dev/null
        exit 1
    fi

    # Set Gray as the default theme.
    cp -v "$FOX_UI_THEME_DIR/styles/Gray.xml" "$FOX_UI_THEME_DIR/style.xml"

    # Enable three-button navigation.
    cat > "$FOX_UI_THEME_DIR/navbar.xml" <<'LXX521_NAVBAR_EOF'
<?xml version="1.0"?>
<recovery>
    <variables>
        <variable name="navbar_disable" value="0"/>
        <variable name="navbar_disable_add" value="0"/>
        <variable name="screen_h" value="2400"/>
        <variable name="real_gestures_enable" value="0"/>
    </variables>
</recovery>
LXX521_NAVBAR_EOF

    # Tools
    export FOX_EXCLUDE_NANO_EDITOR=1
    # export FOX_ENABLE_APP_MANAGER=1
    # export FOX_ENABLE_APP_MANAGER=1
    export FOX_ALLOW_EARLY_SETTINGS_LOAD=1
    export FOX_AB_DEVICE=1

    # Reduce vendor_boot.img size
    export FOX_DELETE_MAGISK_ADDON=1
    export FOX_DELETE_AROMAFM=1

    # Obsolete variable
    # export OF_IGNORE_LOGICAL_MOUNT_ERRORS=1

    # Keep metadata mount errors visible during decryption debugging
    # export OF_FBE_METADATA_MOUNT_IGNORE=1

    # OTA
    # Always enabled in current OrangeFox
    # export OF_KEEP_DM_VERITY=1

    # Legacy incremental OTA workaround; enable only if required
    # export OF_FIX_OTA_UPDATE_MANUAL_FLASH_ERROR=1

    # Build VARs
    if [ -n "$FOX_BUILD_LOG_FILE" ] && [ -f "$FOX_BUILD_LOG_FILE" ]; then
        export | grep "FOX" >> "$FOX_BUILD_LOG_FILE"
        export | grep "OF_" >> "$FOX_BUILD_LOG_FILE"
        export | grep "TARGET_" >> "$FOX_BUILD_LOG_FILE"
        export | grep "TW_" >> "$FOX_BUILD_LOG_FILE"
    fi

    export FOX_DRASTIC_SIZE_REDUCTION=1
fi
#
