#
# Copyright (C) 2024 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/lava/lxx521
KERNEL_PATH := device/lava/lxx521/prebuilt

# For building with minimal manifest
ALLOW_MISSING_DEPENDENCIES := true

# Android 15 LXX521 uses A/B slots for boot, init_boot, dtbo,
# vendor_boot, and all vbmeta partitions.
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS += \
    boot \
    dtbo \
    init_boot \
    product \
    system \
    system_ext \
    vendor \
    vendor_boot \
    vendor_dlkm \
    system_dlkm \
    odm_dlkm \
    vbmeta \
    vbmeta_system \
    vbmeta_vendor

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a55

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv7-a-neon
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a55

# APEX
OVERRIDE_TARGET_FLATTEN_APEX := true

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := lxx521
TARGET_NO_BOOTLOADER := true

# Resolution & Screen Density
TARGET_SCREEN_HEIGHT := 2400
TARGET_SCREEN_WIDTH := 1080
TARGET_SCREEN_DENSITY := 480
TW_Y_OFFSET := 48
TW_H_OFFSET := -48

# Kernel
TARGET_KERNEL_ARCH := arm64
TARGET_KERNEL_HEADER_ARCH := arm64
BOARD_RAMDISK_USE_LZ4 := true
BOARD_BOOT_HEADER_VERSION := 4
BOARD_INIT_BOOT_HEADER_VERSION := 4
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_KERNEL_SEPARATED_DTBO := true
BOARD_KERNEL_IMAGE_NAME := Image
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_KERNEL_BASE := 0x3FFF8000
BOARD_PAGE_SIZE := 4096
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x26F08000
BOARD_TAGS_OFFSET := 0x07C88000
BOARD_DTB_SIZE := 310889
BOARD_DTB_OFFSET := 0x07C88000
BOARD_VENDOR_CMDLINE := bootopt=64S3,32N2,64N2

BOARD_MKBOOTIMG_ARGS += --vendor_cmdline $(BOARD_VENDOR_CMDLINE)
BOARD_MKBOOTIMG_ARGS += --pagesize $(BOARD_PAGE_SIZE) --board ""
BOARD_MKBOOTIMG_ARGS += --kernel_offset $(BOARD_KERNEL_OFFSET)
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_TAGS_OFFSET)
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS += --dtb_offset $(BOARD_DTB_OFFSET)

TARGET_NO_KERNEL_OVERRIDE := false
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/kernel
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/dtbo.img
BOARD_PREBUILT_DTBIMAGE_DIR := $(DEVICE_PATH)/prebuilt/dtb

# ==========================================================
# Android 15 stock vendor PLATFORM ramdisk from vendor_boot.img
#
# Keep this active. AOSP uses this file as the default unnamed
# PLATFORM ramdisk (--vendor_ramdisk), not as a named fragment.
# Do NOT add "stock" to BOARD_VENDOR_RAMDISK_FRAGMENTS; doing so
# creates a separate named stock.cpio fragment.
#
# This prebuilt REPLACES the generated default vendor ramdisk.
# It does not merge the generated small ramdisk with this file.
# ==========================================================
BOARD_PREBUILT_VENDOR_RAMDISK := \
    $(DEVICE_PATH)/prebuilt/stock_ramdisk.cpio.lz4

# Vendor_dlkm modules
BOARD_VENDOR_KERNEL_MODULES_LOAD := \
    $(strip $(shell cat $(KERNEL_PATH)/modules/vendor_dlkm/modules.load))

BOARD_VENDOR_KERNEL_MODULES := \
    $(sort $(addprefix $(KERNEL_PATH)/modules/vendor_dlkm/, \
    $(notdir $(BOARD_VENDOR_KERNEL_MODULES_LOAD))))

# Vendor / Recovery RAMDISK MODULES
# Stock modules already exist in the prebuilt PLATFORM ramdisk above.

# Stock vendor ramdisk modules
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD :=
BOARD_VENDOR_RAMDISK_KERNEL_MODULES :=

# Preserve the stock modules.load.recovery already present in the prebuilt.
# Leave empty to prevent AOSP from generating a competing modules.load.recovery.
BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD :=

# This variable is not used by the supplied AOSP build/make/core/Makefile
# path for generating modules.load.recovery. Preserve as a commented reference.
# BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES :=

# Partitions
BOARD_FLASH_BLOCK_SIZE := 262144
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_HAS_LARGE_FILESYSTEM := true

# Android 15 stock system and vendor logical partitions use EROFS.
BOARD_SYSTEMIMAGE_PARTITION_TYPE := erofs
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := $(BOARD_SYSTEMIMAGE_PARTITION_TYPE)

BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
TARGET_COPY_OUT_VENDOR := vendor
BOARD_SUPER_PARTITION_SIZE := 11274289152
BOARD_SUPER_PARTITION_GROUPS := main
# Reserve 4 MiB in super for logical-partition metadata and alignment overhead.
BOARD_MAIN_SIZE = 9661579264
BOARD_MAIN_PARTITION_LIST = \
    odm_dlkm product system system_ext vendor vendor_dlkm

# PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

# Duplicate kernel definitions (originally present).
# The active kernel definitions are above.
# TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/kernel
# BOARD_KERNEL_IMAGE_NAME := kernel

# Properties
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/system.prop

# Hardware
BOARD_USES_MTK_HARDWARE := true

# Platform
TARGET_BOARD_PLATFORM := mt6878

# Recovery
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery/root/recovery.fstab

# Verified Boot
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3

# Android 15 system and Android 14 vendor base (SDK 35 / VNDK 34)
PLATFORM_SECURITY_PATCH := 2026-08-05
VENDOR_SECURITY_PATCH := 2025-04-05
PLATFORM_VERSION := 15.0.0

# Encryption / FBE
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
TW_USE_FSCRYPT_POLICY := 2
TW_SKIP_KEYMASTER_VERSION_DETECT := true

BOARD_USES_METADATA_PARTITION := true
BOARD_ROOT_EXTRA_FOLDERS += metadata
TW_PREPARE_DATA_MEDIA_EARLY := true

# device recovery fstab
TW_SKIP_ADDITIONAL_FSTAB := true


# TWRP Configuration
TW_THEME := portrait_hdpi
TW_SCREEN_BLANK_ON_BOOT := true
TW_NO_CPU_TEMP := true
TW_USE_LEGACY_BATTERY_SERVICES := true
TW_INPUT_BLACKLIST := "hbtp_vm"
TW_USE_TOOLBOX := true
TW_INCLUDE_REPACKTOOLS := true
TW_BRIGHTNESS_PATH := "/sys/class/leds/lcd-backlight/brightness"
TW_DEFAULT_BRIGHTNESS := 1023
TW_MAX_BRIGHTNESS := 2047
TW_NO_SCREEN_BLANK := true
TW_CUSTOM_BATTERY_PATH := "/sys/class/power_supply/battery"

# Include python, for ABX conversion
TW_INCLUDE_PYTHON := true

# Optional vendor module configuration

# TW_LOAD_VENDOR_MODULES_EXCLUDE_GKI := true
# TW_LOAD_VENDOR_MODULES := ...
# TW_LOAD_VENDOR_BOOT_MODULES := true


# Vendor_boot recovery ramdisk
BOARD_USES_RECOVERY_AS_BOOT := false
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
# Empty assignments have no useful effect; retain as comments.
# BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE :=
# BOARD_MOVE_GSI_AVB_KEYS_TO_VENDOR_BOOT :=
BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := true

# Maintainer
OF_MAINTAINER := Kotler

# ADB
TW_INCLUDE_ADB := true
TW_INCLUDE_FASTBOOTD := true
TWRP_INCLUDE_LOGCAT := true
TARGET_USES_LOGD := true
TW_LXX521_TRUSTKERNEL := true

# Reduce vendor_boot.img size (English only)
TW_EXTRA_LANGUAGES :=
TW_DEFAULT_LANGUAGE := en
TW_INCLUDE_NTFS_3G :=
TW_EXCLUDE_TZDATA := true
TW_EXCLUDE_LPDUMP := true
