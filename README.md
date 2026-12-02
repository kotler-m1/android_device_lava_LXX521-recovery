# 🛠️ Custom Recovery — Lava Play Ultra 5G (LXX521)

<div align="center">

![Device](https://img.shields.io/badge/Device-Lava%20Play%20Ultra%205G-red?style=for-the-badge&logo=android)
![Recovery](https://img.shields.io/badge/Recovery-TWRP-blue?style=for-the-badge)
![Android](https://img.shields.io/badge/Android-16-green?style=for-the-badge&logo=android)
![Chipset](https://img.shields.io/badge/Chipset-MT6878-orange?style=for-the-badge)

</div>

---

## 📥 Downloads

Get the latest active build from [OFox-Action_builder_release-page](https://github.com/kotler-m1/OFox-Recovery-Builder/releases)
or from 'fahimfrk'  [Releases](https://github.com/fahimfrk/Dimensity7300-Device-Tree-Lava-Play-Ultra/releases) page.

---

## 🚀 Flash Instructions & stock Firmware restore guide.

Refer to the full flashing guide here:
👉 [FLASH_GUIDE.md](./FLASH_GUIDE.md)

👉 Have problem or bootloop:
[RESTORE_GUIDE.md](./RESTORE_GUIDE.md)

---

# LXX521 Device Technical Reference — OrangeFox Recovery

> **Status:** Engineering reference for the Lava LXX521 (MediaTek MT6878) OrangeFox recovery port. This document records device and stock-firmware findings, prepared recovery integration, and outstanding validation. It does **not** certify that a recovery image has been built, booted, or tested on the device.
>
> **Scope:** Device information, boot and kernel configuration, DTB/DTBO, vendor_boot, partitions, fstab and encryption, removable storage, kernel modules, TrustKernel, SELinux, and prebuilt/redistribution considerations. Project workflow, Git management, GitHub Actions, roadmap, and general development instructions are intentionally documented separately.

## Table of contents

- [Device information](#device-information)
- [Boot, kernel, DTB and DTBO](#boot-kernel-dtb-and-dtbo)
- [Vendor boot architecture](#vendor-boot-architecture)
- [Partition layout and dynamic partitions](#partition-layout-and-dynamic-partitions)
- [Recovery fstab and encryption](#recovery-fstab-and-encryption)
- [MicroSD and USB OTG](#microsd-and-usb-otg)
- [Kernel modules](#kernel-modules)
- [TrustKernel hardware and stock implementation](#trustkernel-hardware-and-stock-implementation)
- [Recovery TrustKernel integration](#recovery-trustkernel-integration)
- [SELinux policy investigation](#selinux-policy-investigation)
- [Prebuilt files and redistribution notes](#prebuilt-files-and-redistribution-notes)

---

## Device information

| Property | Value / finding |
|---|---|
| Manufacturer | Lava |
| Product/model labels in tree | `Lava`, `Play_ultra`, `Lava Play Ultra 5g` |
| Device codename | `lxx521` |
| Device-tree path | `device/lava/lxx521` |
| SoC | MediaTek MT6878 |
| Architecture | 64-bit ARM (`arm64`) |
| Android stock firmware | Android 16 |
| First API level | 35 |
| Vendor build SDK | 34 |
| Runtime SDK | 36 |
| Product shipping API level | 34 |
| Product target VNDK version | 34 |
| Boot header version | 4 |
| Storage | UFS |
| Partition scheme | A/B with dynamic partitions and virtual A/B |
| Vendor boot | Header v4; 64 MiB partition |

The stock vendor compatibility values are intentionally retained: `PRODUCT_SHIPPING_API_LEVEL` and `PRODUCT_TARGET_VNDK_VERSION` are 34. They must not be raised merely because the device runs Android 16; any change needs evidence from the stock vendor compatibility requirements and the selected build source.

---

## Boot, kernel, DTB and DTBO

The current device-tree configuration records the following key boot parameters:

| Parameter | Recorded value |
|---|---:|
| Boot header version | `4` |
| Kernel page size | `4096` bytes |
| Kernel offset | `0x40000000` |
| Ramdisk offset | `0x66f00000` |
| Tags offset | `0x47c80000` |
| DTB offset | `0x47c80000` |
| Boot partition size | `67,108,864` bytes (64 MiB) |
| Vendor-boot partition size | `67,108,864` bytes (64 MiB) |
| Vendor command line | `bootopt=64S3,32N2,64N2` |

Recorded BoardConfig settings include:

```makefile
BOARD_BOOT_HEADER_VERSION := 4
BOARD_KERNEL_PAGESIZE := 4096
BOARD_RAMDISK_USE_LZ4 := true
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_KERNEL_SEPARATED_DTBO := true
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := true
TARGET_NO_RECOVERY := true
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
```

The current BoardConfig comments state that the stock Android 16 kernel remains in `boot.img` and that a separate kernel should not be packaged into the recovery image. The presence of `prebuilt/kernel` in the tree does not prove that it is used; its purpose and any obsolete reference must be resolved during the BoardConfig audit.

### DTB investigation

- The stock DTB uses Android DT-table format.
- DT-table magic recorded during inspection: `0xd7b7ab1e`.
- An FDT was extracted beginning at offset `0x40`.
- Extracted FDT size recorded: `310,911` bytes.
- The resulting device tree source was inspected to identify hardware nodes, including MicroSD and USB controllers.
- The prepared tree contains `prebuilt/dtb/mt6878.dtb`.

### DTBO

The prepared tree contains `prebuilt/dtbo.img`. BoardConfig currently records:

```makefile
BOARD_KERNEL_SEPARATED_DTBO := true
BOARD_DTBOIMG_PARTITION_SIZE := 8388608
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/dtbo.img
```

The final DTB/DTBO relationship, packaging and compatibility with the selected OrangeFox source still require verification.

---

## Vendor boot architecture

The device uses a GKI-style vendor boot image with header version 4. The selected design is:

**Build the OrangeFox RECOVERY ramdisk fragment separately, then replace only the RECOVERY fragment in the original Android 16 stock `vendor_boot` image.**

Preserve from stock `vendor_boot`:

- Original vendor_boot header and metadata.
- Original PLATFORM ramdisk fragment.
- Original DTB.
- Original bootconfig.
- All other stock components not explicitly targeted for replacement.

Replace only:

- The RECOVERY ramdisk fragment, using the OrangeFox recovery fragment.

A previous proposed use of `BOARD_VENDOR_RAMDISK_FRAGMENTS += stock` could create an unnecessary separate or empty stock CPIO fragment. The current design is to retain stock ramdisk content through the prebuilt/reconstruction workflow rather than generating an unnecessary stock fragment.

Outstanding vendor_boot work:

1. Integrate extraction of the standalone recovery fragment into `Ofox-Builder.yml`.
2. Verify the fragment's LZ4 compression and ramdisk format.
3. Reconstruct vendor_boot while preserving all required stock components.
4. Confirm the reconstructed image is no larger than the 64 MiB vendor_boot partition.
5. Inspect the reconstructed image and fragment table.
6. Test the reconstructed image on the actual device only after the image and safety checks are approved.

`prebuilt/stock_ramdisk.cpio.lz4` exists in the current tree, but the final workflow reference and exact role must be verified.

---

## Partition layout and dynamic partitions

### Physical storage

The device uses **UFS**, not a conventional `mmcblk0` user-data layout. The main block device was identified as `/dev/block/sdc`, with approximately 78 partitions and A/B slot structure.

Do not copy generic eMMC paths or assume `mmcblk0` is the main user-data device.

Correct A/B partition names identified from the stock firmware include:

```text
lk_a / lk_b
tee_a / tee_b
scp_a / scp_b
sspm_a / sspm_b
dpm_a / dpm_b
mcupm_a / mcupm_b
gz_a / gz_b
apusys_a / apusys_b
vendor_boot_a / vendor_boot_b
```

Older names such as `lk1`/`lk2` and `tee1`/`tee2` were identified as incorrect/obsolete and must not be used.

### Dynamic partitions

The device uses dynamic partitions and virtual A/B. The currently recorded values are:

```makefile
BOARD_SUPER_PARTITION_SIZE = 11274289152
BOARD_SUPER_PARTITION_GROUPS = main
BOARD_MAIN_SIZE = 9661579264
BOARD_MAIN_PARTITION_LIST = \
    odm_dlkm product system system_dlkm system_ext vendor vendor_dlkm
```

The final group membership, sizes and compatibility with the selected OrangeFox build system still require audit.

### OTA / slot awareness

The OTA partition set examined includes `boot`, `init_boot`, `vendor_boot`, `dtbo`, `vbmeta` and relevant logical partitions. The device is A/B; recovery scripts that mount vendor must use the active slot suffix where appropriate.

---

## Recovery fstab and encryption

### Stock fstab sources examined

```text
PLATFORM/root/first_stage_ramdisk/fstab.mt6878
RECOVERY/root/first_stage_ramdisk/fstab.emmc
RECOVERY/root/system/etc/recovery.fstab
PLATFORM/root/system/etc/recovery.fstab
```

The stock `RECOVERY/root/system/etc/recovery.fstab` is the main recovery reference. The PLATFORM recovery fstab is legacy and must not automatically be substituted for the new recovery fstab.

### Current device-tree fstab files

```text
recovery/root/recovery.fstab
recovery/root/recovery.fstab.audit-candidate
recovery/root/recovery.fstab.audit-candidate.before-usb-correction
```

`recovery.fstab.audit-candidate` is a candidate only. It is **not** the finalized `recovery/root/recovery.fstab` configuration. Validate all mount flags, slots, logical partitions, encryption, metadata, wipe behavior and external storage before finalizing it.

### Stock `/data` encryption findings

- Filesystem: F2FS.
- File-based encryption (FBE): enabled.
- Metadata encryption: enabled.
- Inline encryption: supported.
- Stock later-stage recovery encryption string:

```text
aes-256-xts:aes-256-cts:v2+inlinecrypt_optimized
```

- Metadata key directory:

```text
/metadata/vold/metadata_encryption
```

The stock recovery first-stage fstab uses `v2`, while the later recovery fstab uses `v2+inlinecrypt_optimized`. Keep the stage-specific distinction; do not combine options without establishing which stage consumes them.

Actual FBE decryption, metadata key handling, `/data` mounting and internal-storage access have not yet been tested in OrangeFox.

---

## MicroSD and USB OTG

### MicroSD controller

The DTB inspection identified:

```text
Node:       mmc@11240000
Compatible: mediatek,mt6878-mmc
Host index: 1
```

Candidate recovery fstab entry:

```text
/devices/platform/soc/11240000.mmc* /sdcard1 auto defaults
    flags=fsflags=utf8;display="MicroSD";storage;wipeingui;removable
```

### USB OTG controller

The DTB inspection identified:

```text
USB node:       usb0@11201000
Host node:      xhci0@11200000
USB compatible: mediatek,mtu3
Host compatible: mediatek,mtk-xhci
```

Candidate recovery fstab entry:

```text
/devices/platform/soc/11201000.usb0/11200000.xhci* /usb_otg auto defaults
    flags=fsflags=utf8;display="USB-Storage";storage;wipeingui;removable
```

These uevent paths were inferred from the DTB and remain candidates. Runtime uevent paths and behavior must be confirmed in recovery. Test detection, mount/unmount, OrangeFox storage display, safe removal and remounting.

---

## Kernel modules

The LXX521 recovery work includes an updated `focaltech_tp.ko`, sourced from the Android 16 vendor_dlkm module set.

The current inventory showed copies at:

```text
prebuilt/modules/vendor_dlkm/focaltech_tp.ko
prebuilt/modules/vendor_boot/focaltech_tp.ko
recovery/root/vendor/lib/modules/focaltech_tp.ko
```

The inventory also contains module metadata and lists:

```text
prebuilt/modules/modules.load
prebuilt/modules/modules.load.recovery
prebuilt/modules/vendor_boot/
prebuilt/modules/vendor_dlkm/
```

Avoid loading a module twice if the stock `modules.load.recovery` configuration already handles it. The module set must match the stock kernel. Validate module version/compatibility, actual load result and touchscreen operation in recovery. The current presence of a module file is not proof that it is loaded or compatible.

The roles and actual build integration of the full vendor_boot and vendor_dlkm module collections remain part of the device configuration audit.

---

## TrustKernel hardware and stock implementation

**LXX521 uses TrustKernel. It is not the Trustonic/Kinibi implementation used by some other MT6878 devices.**

### Stock binaries

The Android 16 firmware contains:

```text
/vendor/bin/teed
/vendor/bin/hw/android.hardware.security.keymint@3.0-service.trustkernel
/vendor/bin/hw/android.hardware.gatekeeper-service.trustkernel
```

Roles identified during investigation:

- `teed`: TrustKernel TEE daemon.
- KeyMint 3.0 service: hardware-backed key operations.
- Gatekeeper service: credential verification.

### Device nodes

Observed/identified TrustKernel nodes include:

```text
/dev/tkcore_admin
/dev/tkcore_client
/dev/tkcore_fp
/dev/rpmb0
```

The stock daemon command also refers to `/dev/mmcblk0rpmb`. Its existence and availability in recovery must be verified; do not assume it exists just because it appears in the stock command.

### Stock runtime state observed on Android

```text
SELinux:                      Enforcing
ro.crypto.state:              encrypted
ro.crypto.type:               file
vendor.trustkernel.fs.mode:   3
vendor.trustkernel.fs.state:  ready
vendor.trustkernel.ready:     true
init.svc.teed:                running
```

Observed stock process domains:

```text
teed:       u:r:tee:s0
KeyMint:    u:r:hal_keymint_default:s0
Gatekeeper: u:r:hal_gatekeeper_default:s0
```

These are stock Android observations. They do not prove that recovery init can enter the same domains or that the services work in recovery.

### TrustKernel storage paths

The stock `teed` configuration references:

```text
/vendor/app/t6
/data/vendor/t6
/data/vendor/t6/app
/data/vendor/t6/fs
/data/vendor/t6/tkcore.log
/mnt/vendor/persist/t6
/mnt/vendor/protect_f/tee
```

The command arguments observed in stock init include:

```text
--tzdev /dev/tkcore_admin
--datapath /data/vendor/t6/fs
--sptapath /data/vendor/t6/app
--systapath /vendor/app/t6
--rpmbdev /dev/mmcblk0rpmb
--rpmbdev /dev/rpmb0
--prot /mnt/vendor/persist/t6
--prot /mnt/vendor/protect_f/tee
--prebuilt /vendor/app/t6/data
--logpath /data/vendor/t6/tkcore.log
--proprefix vendor.trustkernel
```

The `/t6` structure is part of LXX521's stock TrustKernel implementation. Do not remove it merely because the Titan-2 reference does not use the same directory names. Each path and payload must be checked against LXX521 stock behavior before removal.

### TEE readiness investigation

The `teed` binary contains strings indicating separate readiness stages, including:

```text
wait_sepolicy_ready
wait_fs_ready
ree_fs_init
wait_tee_prop
Wait_fs_ready failed
error ree_fs_init. Delay it.
```

This indicates that TEE/sepolicy readiness and REE filesystem readiness are separate concerns. Do not create `/data/vendor/t6` prematurely or force `vendor.trustkernel.fs.state=ready` before `/data` is decrypted and the expected TrustKernel filesystem is actually available. The exact order still requires runtime validation.

---

## Recovery TrustKernel integration

### `init.recovery.trustkernel.rc`

Location:

```text
recovery/root/init.recovery.trustkernel.rc
```

The current prepared file defines three recovery service wrappers:

| Init service | Executed command | Class | User/group | Current SELinux label |
|---|---|---|---|---|
| `lxx521.teed` | `/system/bin/vendor-service.sh teed` | `core` | `system:system` | `u:r:recovery:s0` |
| `lxx521.keymint` | `/system/bin/vendor-service.sh vendor.keymint-3-0-trustkernel` | `early_hal` | `system:system` | `u:r:recovery:s0` |
| `lxx521.gatekeeper` | `/system/bin/vendor-service.sh vendor.gatekeeper` | `hal` | `system:system` | `u:r:recovery:s0` |

The TEE service also requests `SYS_RAWIO` capability.

The explicit `recovery` seclabel is provisional. The project has not established whether the services should run in the generic recovery domain or transition into stock-style `tee`, `hal_keymint_default` and `hal_gatekeeper_default` domains. Do not remove the seclabels or change service domains until recovery policy composition and executable transitions have been inspected.

### `prepdecrypt.sh`

Location:

```text
recovery/root/system/bin/prepdecrypt.sh
```

The prepared script currently performs these operations:

1. Reads and validates `ro.boot.slot_suffix` (`_a` or `_b`).
2. Mounts the matching logical vendor partition from `/dev/block/mapper/vendor${slot}` if `/vendor` is not already mounted.
3. Checks that stock `teed`, KeyMint and Gatekeeper executables exist.
4. Mounts `persist` at `/mnt/vendor/persist`.
5. Mounts `protect1` at `/mnt/vendor/protect_f`.
6. Creates `/mnt/vendor/persist/t6` and `/mnt/vendor/protect_f/tee`.
7. Sets ownership to `system:system` and permissions to `0770` on those directories.
8. Attempts `restorecon` on those paths if the command is available.
9. Waits for `/dev/tkcore_admin` and `/dev/rpmb0`.
10. Applies the currently prepared ownership and mode settings to the TEE nodes; adjusts client/fingerprint node permissions if present.
11. Sets `vendor.trustkernel.fs.mode` to `3`.
12. Starts `lxx521.teed` and waits for `vendor.trustkernel.ready=true`.
13. Starts KeyMint and Gatekeeper and checks their init service state.
14. Logs the resulting service states.

Important intentional behavior:

- It does **not** create `/data/vendor/t6` before `/data` is decrypted.
- It does **not** force `vendor.trustkernel.fs.state=ready`.
- The script's successful shell execution would not, by itself, prove that encrypted `/data` can be decrypted.

The script was syntax/permission checked during earlier work, but runtime behavior is unverified. In particular, property-setting authorization, service startup, readiness ordering, mount behavior and device-node labels remain open.

### `vendor-service.sh`

Location:

```text
recovery/root/system/bin/vendor-service.sh
```

The wrapper:

- Accepts only `teed`, `vendor.keymint-3-0-trustkernel` and `vendor.gatekeeper` as service names.
- Searches `/vendor/etc/init/*.rc` for the matching stock service definition.
- Extracts the service command, including continuation lines.
- Sets `LD_LIBRARY_PATH=/vendor/lib64:/system/lib64`.
- Executes the extracted vendor command.

This is intended to reuse LXX521's stock service arguments and avoid hardcoding a second, divergent command line. It must be tested with the actual recovery shell, init and linker behavior. It does not replace SELinux permissions or executable labels.

---

## SELinux policy investigation

**This is the current highest-priority engineering task.** The question is whether OrangeFox recovery actually compiles and loads the required TrustKernel types, file labels, property contexts and process-transition rules.

### Current local device policy

Current local files:

```text
sepolicy/tee_storage.te
sepolicy/file_contexts
```

Current `tee_storage.te`:

```te
type protect_f_data_file, file_type;
type protect_s_data_file, file_type;
type tkcore_protect_data_file, file_type;
```

Current local `file_contexts`:

```text
/mnt/vendor/persist(/.*)?       u:object_r:persist_data_file:s0
/mnt/vendor/persist/t6(/.*)?    u:object_r:tkcore_protect_data_file:s0

/mnt/vendor/protect_f(/.*)?     u:object_r:protect_f_data_file:s0
/mnt/vendor/protect_f/tee(/.*)? u:object_r:tkcore_protect_data_file:s0

/mnt/vendor/protect_s(/.*)?     u:object_r:protect_s_data_file:s0
```

There is currently no local `sepolicy/property_contexts` file in the inspected device tree.

Current BoardConfig setting:

```makefile
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy
```

This identifies a vendor policy source directory. It does not, by itself, prove the exact final recovery policy composition for the selected OrangeFox source branch.

### Stock vendor policy evidence

The Android 16 firmware dump contains:

```text
vendor/etc/selinux/vendor_sepolicy.cil
vendor/etc/selinux/vendor_file_contexts
vendor/etc/selinux/vendor_property_contexts
vendor/etc/selinux/vendor_service_contexts
vendor/etc/selinux/vendor_hwservice_contexts
vendor/etc/selinux/vndservice_contexts
```

The inspected `vendor_sepolicy.cil` contains the stock TrustKernel-related declarations, including:

```text
tee_exec
teei_rpmb_device
tkcore_admin_device
tkcore_client_device
tkcore_systa_file
tkcore_data_file
tkcore_spta_file
tkcore_protect_data_file
tkcore_log_file
vendor_mtk_trustkernel_tee_prop
hal_keymint_default_exec
hal_gatekeeper_default_exec
```

It also contains stock transitions from the versioned stock init domain:

```text
init_34_0 + tee_exec
    -> process transition to tee

init_34_0 + hal_keymint_default_exec
    -> process transition to hal_keymint_default

init_34_0 + hal_gatekeeper_default_exec
    -> process transition to hal_gatekeeper_default
```

These are stock policy transitions. They do not prove that recovery init has the same source domain or can use those transitions.

### Stock TrustKernel file labels

The stock `vendor_file_contexts` includes entries for:

```text
/vendor/bin/teed
/vendor/bin/hw/android.hardware.gatekeeper-service.trustkernel
/vendor/bin/hw/android.hardware.security.keymint@3.0-service.trustkernel
/dev/tkcore_admin
/dev/tkcore_client
/dev/tkcore_fp
/dev/rpmb0
/vendor/app/t6
/data/vendor/t6
/data/vendor/t6/app
/data/vendor/t6/tkcore.log
/mnt/vendor/persist/t6
/mnt/vendor/protect_f/tee
```

The stock labels include `tee_exec`, `hal_keymint_default_exec`, `hal_gatekeeper_default_exec`, `tkcore_admin_device`, `tkcore_client_device`, `teei_rpmb_device`, `tkcore_systa_file`, `tkcore_data_file`, `tkcore_spta_file`, `tkcore_log_file` and `tkcore_protect_data_file` as appropriate.

The recovery policy must be checked to determine which of these labels already exist and which are actually attached to the files and device nodes inside recovery. Do not assume stock vendor file contexts are imported automatically.

### Stock TrustKernel property contexts

The stock `vendor_property_contexts` includes:

```text
ro.vendor.mtk_trustkernel_tee_support u:object_r:vendor_mtk_trustkernel_tee_prop:s0
ro.vendor.trustkernel.              u:object_r:vendor_mtk_trustkernel_tee_prop:s0
vendor.trustkernel.                 u:object_r:vendor_mtk_trustkernel_tee_prop:s0
```

Stock policy permits the TEE and vendor-init domains to set the TrustKernel property type and contains a `neverallow` restriction affecting other domains. Do not add broad recovery property-set permissions to bypass this restriction. Establish the recovery property-service domain and required property access first.

### Duplicate-type question

Stock vendor CIL already declares `tkcore_protect_data_file`, while the local device `tee_storage.te` also declares it. This is a **potential duplicate**, not yet a proven build failure. The correct action depends on the exact policy source inputs and merge/compilation behavior of the selected OrangeFox recovery build. Do not remove or rename the type until that is established.

### Recovery policy questions still open

1. Which policy directories does the selected OrangeFox 14.1 recovery build compile?
2. Does it include `BOARD_VENDOR_SEPOLICY_DIRS` in the recovery policy target?
3. Is stock vendor CIL imported into recovery, or is only selected source policy compiled?
4. How are `file_contexts`, `property_contexts`, `service_contexts` and hardware-service contexts combined?
5. Are the stock TrustKernel types already declared in the recovery policy namespace?
6. Which source domain does recovery init use for the service definitions?
7. Can recovery init transition `teed`, KeyMint and Gatekeeper into the required domains?
8. Which permissions are needed for `/dev/tkcore_*`, RPMB and TrustKernel storage?
9. Can the recovery property service authorize the required TrustKernel property operations without violating `neverallow` rules?
10. Does the final compiled recovery policy satisfy all neverallow constraints?

No final TrustKernel SELinux design has been approved yet. Do not add broad `allow recovery *` rules, disable SELinux as a shortcut, or copy Titan-2's `permissive init;` rule without device-specific evidence.

---

## Prebuilt files and redistribution notes

The current tree has a substantial `prebuilt/` directory. The inventory taken during development reported approximately:

| Directory/item | Approximate size at inventory |
|---|---:|
| `prebuilt/dtb` | 308 KiB |
| `prebuilt/dtbo.img` | 8 MiB |
| `prebuilt/kernel` | 34 MiB |
| `prebuilt/modules` | 71 MiB |
| `prebuilt/recovery` | 18 MiB |
| `prebuilt/stock_ramdisk.cpio.lz4` | 28 MiB |

These sizes are a snapshot, not guaranteed final values.

### TrustKernel recovery prebuilts

`prebuilt/recovery/Android.mk` defines prebuilt modules for:

- `teed`.
- TrustKernel KeyMint 3.0 service.
- TrustKernel Gatekeeper service.
- TrustKernel and security-related shared libraries, including `libteec`, `libTEECommon`, KeyMint/Gatekeeper libraries and Android security NDK interface libraries.
- T6 trusted-application payload files and configuration.
- T6 data entries.

The existence of module definitions does not prove that this `Android.mk` is included by the selected build, nor that every defined module is necessary. The inclusion path and resulting recovery filesystem must be verified.

### Proprietary and sensitive material

- TrustKernel executables, shared libraries and TA payloads may be proprietary; redistribution permission has not been established.
- Keybox/credential-related data must be treated as sensitive and excluded from Git history and public artifacts.
- Do not assume that a local firmware extraction is redistributable.
- Keep a record of source, checksum, purpose, requiredness and redistribution status for each prebuilt.
- The prebuilt audit is a required phase before publishing the repository or releasing an image.

---

## 🙏 Thanks

| Contributor | Contribution |
|---|---|
| [fahimfrk](https://github.com/fahimfrk/lxx521_Dimensity7300) | Initial Device Tree |
| [TWRP Team](https://github.com/TeamWin) | TWRP Recovery |
| [OrangeFox Team](https://gitlab.com/OrangeFox-Recovery) | OrangeFox Recovery |

---

## 💬 Bug Reports & Support

Found a bug? Have a question? Join the Telegram support channel and let us know:

[![Telegram](https://img.shields.io/badge/Telegram-Support%20Channel-blue?style=for-the-badge&logo=telegram)](https://t.me/play_ultra)

> Please include your device details, what you were doing, and a screenshot or log when reporting a bug. It helps a lot!

---

## ⚠️ Disclaimer

Flashing custom recovery carries risk. I am not responsible for any damage, data loss, or bricks caused to your device. Proceed at your own risk.

---

<div align="center">

Made with ❤️ by kotler-m2, for the community.

</div>
