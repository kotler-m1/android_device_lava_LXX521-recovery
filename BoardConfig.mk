#
# Copyright (C) 2024 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/lava/lxx521
KERNEL_PATH := device/lava/lxx521/prebuilt

# For building with minimal manifest
ALLOW_MISSING_DEPENDENCIES := true

# A/B
AB_OTA_UPDATER := true
# Include the slot-selected partitions from the Android 16 stock fstab.
# vendor_boot, init_boot and plain vbmeta are single-copy; odm is absent.
AB_OTA_PARTITIONS += \
    system_dlkm \
    vendor \
    system \
    boot \
    vbmeta_system \
    odm_dlkm \
    product \
    vbmeta_vendor \
    vendor_dlkm \
    system_ext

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

# Resolution
TARGET_SCREEN_HEIGHT := 2400
TARGET_SCREEN_WIDTH := 1080
TARGET_SCREEN_DENSITY := 480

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
BOARD_DTB_SIZE := 327372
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
# Stock vendor PLATFORM ramdisk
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

# Preserve the existing system filesystem selection.
# BOARD_SYSTEMIMAGE_PARTITION_TYPE is retained for this tree's existing config.
# The standard AOSP variable below is what device.mk uses for OTA postinstall.
# Verify stock system_a before changing ext4 to erofs (or vice versa).
BOARD_SYSTEMIMAGE_PARTITION_TYPE := ext4
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := $(BOARD_SYSTEMIMAGE_PARTITION_TYPE)

BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
TARGET_COPY_OUT_VENDOR := vendor
BOARD_SUPER_PARTITION_SIZE := 4844463520
BOARD_SUPER_PARTITION_GROUPS := lava_dynamic_partitions
BOARD_LAVA_DYNAMIC_PARTITIONS_PARTITION_LIST := system system_ext vendor product vendor_dlkm odm_dlkm system_dlkm
# Reserve 4 MiB in super for logical-partition metadata and alignment overhead.
BOARD_LAVA_DYNAMIC_PARTITIONS_SIZE := 4840269216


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

# Stock security patch levels
PLATFORM_SECURITY_PATCH := 2026-08-05
VENDOR_SECURITY_PATCH := 2025-04-05
PLATFORM_VERSION := 16.1.0

# Encryption / FBE
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
TW_USE_FSCRYPT_POLICY := 2

BOARD_USES_METADATA_PARTITION := true
BOARD_ROOT_EXTRA_FOLDERS += metadata
TW_PREPARE_DATA_MEDIA_EARLY := true

# TWRP Configuration
TW_THEME := portrait_hdpi
TW_SCREEN_BLANK_ON_BOOT := true
TW_NO_CPU_TEMP := true
TW_USE_LEGACY_BATTERY_SERVICES := true
TW_INPUT_BLACKLIST := "hbtp_vm"
TW_USE_TOOLBOX := true
TW_INCLUDE_REPACKTOOLS := true
TW_DEFAULT_BRIGHTNESS := 1300
TW_MAX_BRIGHTNESS := 1800
TW_NO_SCREEN_BLANK := true
TW_CUSTOM_BATTERY_PATH := "/sys/class/power_supply/battery"
TW_Y_OFFSET := 95
TW_H_OFFSET := -95

# Include python, for ABX conversion
TW_INCLUDE_PYTHON := true


# OrangeFox Size Reduction
# FOX_DRASTIC_SIZE_REDUCTION := 1
# FOX_EXTREME_SIZE_REDUCTION := 1

# FOX_REMOVE_AAPT := 1

# FOX_REMOVE_BASH := 1
# FOX_REMOVE_ZIP_BINARY := 1


# Language Setting (English Only)
TW_EXTRA_LANGUAGES := false
TW_DEFAULT_LANGUAGE := en-US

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

# ADB
TW_INCLUDE_ADB := true
TW_INCLUDE_FASTBOOTD := true
TWRP_INCLUDE_LOGCAT := true
TARGET_USES_LOGD := true
