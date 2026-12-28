DEVICE_PATH := device/lava/lxx521

# Android 15 system is API 35; stock vendor reports VNDK 34.
PRODUCT_SHIPPING_API_LEVEL := 32
PRODUCT_TARGET_VNDK_VERSION := 34

# A/B
# The complete AB_OTA_UPDATER / AB_OTA_PARTITIONS list is maintained
# in BoardConfig.mk for this tree. Keep this older duplicate block commented
# so it does not append a second, incomplete partition list.
# AB_OTA_UPDATER := true
# AB_OTA_PARTITIONS += \
#     boot \
#     product \
#     system \
#     system_ext \
#     vendor

PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier \
    otapreopt_script \
    checkpoint_gc

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=$(BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE) \
    POSTINSTALL_OPTIONAL_system=true

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_vendor=true \
    POSTINSTALL_PATH_vendor=bin/checkpoint_gc \
    FILESYSTEM_TYPE_vendor=$(BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE) \
    POSTINSTALL_OPTIONAL_vendor=true

# Additional Target Libraries
TARGET_RECOVERY_DEVICE_MODULES += \
    android.hardware.graphics.common@1.0 \
    libion \
    libxml2

TW_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES += \
    $(TARGET_OUT_SHARED_LIBRARIES)/android.hardware.graphics.common@1.0.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libion.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libxml2.so

# Bootctrl
PRODUCT_PACKAGES += \
    android.hardware.boot@1.2-service \
    android.hardware.boot@1.2-mtkimpl \
    android.hardware.boot@1.2-mtkimpl.recovery

PRODUCT_PACKAGES_DEBUG += \
    bootctrl

# Dynamic partitions and compressed Virtual A/B, matching Android 15 stock.
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_VENDOR_BOOT_IMAGE := true
PRODUCT_VIRTUAL_AB_OTA := true
PRODUCT_VIRTUAL_AB_COMPRESSION := true
PRODUCT_VIRTUAL_AB_COMPRESSION_METHOD := lz4
PRODUCT_VIRTUAL_AB_COMPRESSION_FACTOR := 65536

# DRM
PRODUCT_PACKAGES += \
    android.hardware.drm@1.4

# Health
PRODUCT_PACKAGES += \
    android.hardware.health@2.1-impl \
    android.hardware.health@2.1-service

# MTK plpath utils
PRODUCT_PACKAGES += \
    mtk_plpath_utils \
    mtk_plpath_utils.recovery

# VINTF
PRODUCT_ENFORCE_VINTF_MANIFEST := true

# Recovery Init
PRODUCT_PACKAGES += \
    init.recovery.mt6878.rc

# Recovery Filesystem Table
PRODUCT_PACKAGES += \
    recovery.fstab

# Fastbootd
PRODUCT_PACKAGES += \
    fastbootd


# ============================================================
# LXX521 TrustKernel Recovery Integration
# MT6878 / TrustKernel TEE / KeyMint 3.0 AIDL
# ============================================================

LXX521_RECOVERY_ROOT := $(TARGET_COPY_OUT_RECOVERY)/root
LXX521_TK_VENDOR := $(DEVICE_PATH)/prebuilt/recovery/vendor

# Recovery init files imported by init.recovery.mt6878.rc
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/recovery/root/init.recovery.project.rc:$(LXX521_RECOVERY_ROOT)/init.recovery.project.rc \
    $(DEVICE_PATH)/recovery/root/init.recovery.trustkernel.rc:$(LXX521_RECOVERY_ROOT)/init.recovery.trustkernel.rc \
    $(DEVICE_PATH)/recovery/root/sbin/trustkernel.twrp.sh:$(LXX521_RECOVERY_ROOT)/sbin/trustkernel.twrp.sh

# Recovery-only VINTF compatibility manifests.
# Stock vendor and framework manifests remain untouched.
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/recovery/root/vintf/vendor_manifest.xml:$(LXX521_RECOVERY_ROOT)/vintf/vendor_manifest.xml \
    $(DEVICE_PATH)/recovery/root/vintf/framework_manifest.xml:$(LXX521_RECOVERY_ROOT)/vintf/framework_manifest.xml \
    $(DEVICE_PATH)/recovery/root/vintf/framework_manifest.xml:$(LXX521_RECOVERY_ROOT)/system/etc/vintf/manifest.xml

# The stock vendor partition supplies the VINTF manifest and TrustKernel
# binaries when it is mounted; do not duplicate those files in the ramdisk.
# These VINTF copies are intentionally commented out:
# the actual stock vendor partition contains both manifests, and the recovery
# init file mounts that stock vendor partition at /vendor. Files copied under
# the recovery ramdisk's /vendor would be hidden by that mount.
# $(LXX521_TK_VENDOR)/etc/vintf/manifest/android.hardware.security.keymint@3.0-service.trustkernel.xml:$(LXX521_RECOVERY_ROOT)/vendor/etc/vintf/manifest/android.hardware.security.keymint@3.0-service.trustkernel.xml
# $(LXX521_TK_VENDOR)/etc/vintf/manifest/android.hardware.gatekeeper-service.trustkernel.xml:$(LXX521_RECOVERY_ROOT)/vendor/etc/vintf/manifest/android.hardware.gatekeeper-service.trustkernel.xml

# TrustKernel executables, libraries and T6 applications
#
# The stock vendor partition mounted at /vendor already supplies these files.
# Keep these prebuilt module declarations commented while using the real vendor
# mount; modules installed below the recovery ramdisk's /vendor are shadowed by
# the mounted stock vendor. Preserve the complete original list here in case
# the tree later switches to a self-contained recovery vendor overlay.
# PRODUCT_PACKAGES += \
#     lxx521_teed \
#     lxx521_keymint_service \
#     lxx521_gatekeeper_service \
#     lxx521_libteec \
#     lxx521_libteecommon \
#     lxx521_libkeymint \
#     lxx521_libkeymint_tool \
#     lxx521_lib_android_keymaster_keymint_utils \
#     lxx521_libcppbor_external \
#     lxx521_libgatekeeper \
#     lxx521_keymint_v3_ndk \
#     lxx521_rkp_v3_ndk \
#     lxx521_sharedsecret_v1_ndk \
#     lxx521_secureclock_v1_ndk \
#     lxx521_gatekeeper_v1_ndk \
#     lxx521_ta_2707 \
#     lxx521_ta_9ef77781 \
#     lxx521_ta_6f4d215d \
#     lxx521_ta_e97c270e \
#     lxx521_ta_1002 \
#     lxx521_ta_02662e8e \
#     lxx521_ta_b46325e6 \
#     lxx521_ta_1005 \
#     lxx521_ta_cfg \
#     lxx521_ta_data_77766b625f6372797074 \
#     lxx521_ta_data_6b6579626f785f6372797074

# ============================================================
# Recovery Libraries for TrustKernel AIDL HALs
# ============================================================
# Keep these recovery library entries. They supply system-side linker
# dependencies to the recovery environment; the stock vendor mount supplies
# vendor-side libraries such as libteec.so and libTEECommon.so.

TARGET_RECOVERY_DEVICE_MODULES += \
    libbinder_ndk \
    libbinder \
    libutils \
    libvndksupport \
    libhidlbase \
    libhardware \
    libkeymaster_messages \
    libkeymaster_portable \
    libpuresoftkeymasterdevice \
    libcppcose_rkp \
    libsoft_attestation_cert

RECOVERY_LIBRARY_SOURCE_FILES += \
    $(TARGET_OUT_SHARED_LIBRARIES)/libbinder_ndk.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libbinder.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libutils.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libvndksupport.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libhidlbase.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libhardware.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libkeymaster_messages.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libkeymaster_portable.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libpuresoftkeymasterdevice.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libcppcose_rkp.so \
    $(TARGET_OUT_SHARED_LIBRARIES)/libsoft_attestation_cert.so

# Do not package generic HIDL Gatekeeper or legacy Keymaster 4.x
# services. LXX521 uses TrustKernel KeyMint 3.0 and AIDL Gatekeeper.


# Rootdir
PRODUCT_PACKAGES += \
    servicemanager.recovery.rc \
    snapuserd.rc
