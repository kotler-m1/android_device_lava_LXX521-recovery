# LXX521 Device Technical Reference — OrangeFox Recovery

> **Status:** Updated engineering reference for the **Lava Play Ultra 5G (`lxx521` / MediaTek MT6878)** OrangeFox recovery port.
>
> * **`OFox-12.1`:** **Working & verified on device** — `vendor_boot.img` boots, TrustKernel TEE initializes (`VERIFY_STATE: 1 TRIAL_STATE: 1`), FBE `/data` decryption works (PIN / password / pattern, multi-user `0` & `10`), plus MTP, OTG/SD, backup/restore, ZIP/OTA flashing, and fastbootd.
>

## Table of Contents

* [Device information](#device-information)

* [Boot, kernel, DTB and DTBO](#boot-kernel-dtb-and-dtbo)

* [Vendor boot architecture & build patches](#vendor-boot-architecture--build-patches)

* [Partition layout and dynamic partitions](#partition-layout-and-dynamic-partitions)

* [Recovery fstab and encryption](#recovery-fstab-and-encryption)

* [Thermal zones (recovery)](#thermal-zones-recovery)

* [MicroSD and USB OTG](#microsd-and-usb-otg)

* [Kernel modules](#kernel-modules)

* [TrustKernel hardware and stock implementation](#trustkernel-hardware-and-stock-implementation)

* [Recovery TrustKernel integration (working)](#recovery-trustkernel-integration-working)

* [Gatekeeper AIDL (`OFox-12.1`)](#gatekeeper-aidl-ofox-121)

* [SELinux labels & Android 15 lockscreen issue](#selinux-labels--android-15-lockscreen-issue)

* [Confirmed benign log warnings](#confirmed-benign-log-warnings)

* [Prebuilt files and redistribution notes](#prebuilt-files-and-redistribution-notes)

## Device information

| Property | Value / Verified Finding | 
| ----- | ----- | 
| Manufacturer | `LAVA` (stock props) | 
| Model / Brand | `LAVA LXX521` / `LAVA` (Lava Play Ultra 5G) | 
| Device codename | `lxx521` (`ro.product.device=LXX521`, `ro.product.name=LXX521`, `ro.product.board=k6878v1_64`) | 
| Device-tree path | `device/lava/lxx521` | 
| SoC / Platform | MediaTek Dimensity 7300 (`mt6878`) | 
| Architecture | 64-bit ARM (`arm64`) | 
| Tested stock firmware | Android 15 (`LAVA/LXX521/LXX521:15/AP3A.240905.015.A2/260810:user/release-keys`, SDK 35) | 
| Security patches (stock) | System: `2026-08-05` / Vendor: `2025-04-05` | 
| Product shipping API level | `32` (`OFox-12.1` tree) | 
| Product target VNDK version | `34` | 
| Boot header version | `4` | 
| Storage | UFS (`/dev/block/sdc`) | 
| Partition scheme | A/B with dynamic partitions and compressed Virtual A/B (`lz4`) | 
| Vendor boot | Header v4; `67,108,864` bytes (64 MiB) | 

### KeyMint 3.0 Root-of-Trust & product properties

`vendor.keymint-3-0-trustkernel` reads 12 properties. Verified comparison between working Android 15 and recovery defaults:

| Property | Android 15 (working) | Recovery default | Notes | 
| ----- | ----- | ----- | ----- | 
| `ro.boot.vbmeta.device_state` | `locked` | *(empty)* | Bootloader does not pass it; spoofed by TrickyStore on rooted stock | 
| `ro.boot.vbmeta.digest` | *(empty)* | *(empty)* | — | 
| `ro.boot.verifiedbootstate` | `green` | `orange` | From `/proc/bootconfig` (`androidboot.verifiedbootstate`) | 
| `ro.build.version.release` | `15` | `12` (`fox_12.1`) | `PLATFORM_VERSION := 15.0.0` | 
| `ro.build.version.security_patch` | `2026-08-05` | `2026-08-05` | Matches stock | 
| `ro.vendor.build.security_patch` | `2025-04-05` | `2025-04-05` | Matches `/vendor/build.prop` | 
| `ro.product.board` | `k6878v1_64` | `lxx521` | Aligned for TrustKernel | 
| `ro.product.brand` | `LAVA` | `LAVA` | Must match for `VERIFY_STATE: 1` | 
| `ro.product.device` | `LXX521` | `lxx521` | Aligned for TrustKernel | 
| `ro.product.manufacturer` | `LAVA` | `Lava` | Must match `LAVA` for `VERIFY_STATE: 1` | 
| `ro.product.model` | `LAVA LXX521` | `LAVA LXX521` | Must match for `VERIFY_STATE: 1` | 
| `ro.product.name` | `LXX521` | `twrp_lxx521` | Aligned for TrustKernel | 

Setting `PRODUCT_BRAND := LAVA`, `PRODUCT_MODEL := LAVA LXX521`, and `PRODUCT_MANUFACTURER := LAVA` in `twrp_lxx521.mk` fixed TrustKernel license verification from `VERIFY_STATE: 2` → **`VERIFY_STATE: 1 TRIAL_STATE: 1`**.

> Note: `resetprop` spoofing of `ro.boot.vbmeta.device_state=locked` and `ro.boot.verifiedbootstate=green` in `trustkernel.twrp.sh` is only needed on setups where Android itself spoofs those values (e.g., TrickyStore). Unspoofed custom ROMs may not need it.

## Boot, kernel, DTB and DTBO

Active `BoardConfig.mk` values:

| Parameter | Active value | 
| ----- | ----- | 
| `BOARD_BOOT_HEADER_VERSION` | `4` | 
| `BOARD_INIT_BOOT_HEADER_VERSION` | `4` | 
| `BOARD_PAGE_SIZE` | `4096` bytes | 
| `BOARD_KERNEL_BASE` | `0x3FFF8000` | 
| `BOARD_KERNEL_OFFSET` | `0x00008000` | 
| `BOARD_RAMDISK_OFFSET` | `0x26F08000` | 
| `BOARD_TAGS_OFFSET` | `0x07C88000` | 
| `BOARD_DTB_OFFSET` | `0x07C88000` | 
| `BOARD_DTB_SIZE` | `310889` | 
| `BOARD_BOOTIMAGE_PARTITION_SIZE` | `67108864` (64 MiB) | 
| `BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE` | `67108864` (64 MiB) | 
| `BOARD_VENDOR_CMDLINE` | `bootopt=64S3,32N2,64N2` | 
| `BOARD_RAMDISK_USE_LZ4` | `true` | 
| `BOARD_INCLUDE_DTB_IN_BOOTIMG` | `true` | 
| `BOARD_KERNEL_SEPARATED_DTBO` | `true` | 
| `BOARD_USES_GENERIC_KERNEL_IMAGE` | `true` | 
| `BOARD_USES_RECOVERY_AS_BOOT` | `false` | 
| `BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT` | `true` | 
| `BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT` | `true` | 
| `BOARD_AVB_ENABLE` | `true` (`--flags 3`) | 

### DTB & DTBO

* Stock DTB uses Android DT-table format (`0xd7b7ab1e`), extracted at offset `0x40` (`prebuilt/dtb/mt6878.dtb`).

* `prebuilt/dtbo.img` is referenced by `BOARD_PREBUILT_DTBOIMAGE`.

* `prebuilt/kernel` is referenced by `TARGET_PREBUILT_KERNEL`.

## Vendor boot architecture & build patches

The device uses a header v4 `vendor_boot` partition containing the stock **PLATFORM** ramdisk (`BOARD_PREBUILT_VENDOR_RAMDISK := $(DEVICE_PATH)/prebuilt/stock_ramdisk.cpio.lz4`) alongside the standalone **RECOVERY** ramdisk fragment.

* Do **not** add `stock` to `BOARD_VENDOR_RAMDISK_FRAGMENTS` (creates an unnecessary separate named fragment).

* Leave `BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD`, `BOARD_VENDOR_RAMDISK_KERNEL_MODULES`, and `BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD` empty so stock `modules.load.recovery` inside `stock_ramdisk.cpio.lz4` is preserved.

### `build/make/core/Makefile`


* **`OFox-12.1`**: uses a custom `build/make/core/Makefile` via `CUSTOM_MAKEFILE_URL`.


## Partition layout and dynamic partitions

### Physical storage

* Main block device: **UFS** (`/dev/block/sdc`).

* Verified key partitions:

  * `/persist` → `/dev/block/sdc9` (`ext4`, mounted as `/mnt/vendor/persist` in Android)

  * `/metadata` → `/dev/block/sdc16` (`f2fs`)

  * `/protect_f` → `/dev/block/sdc17` (`ext4`, mounted as `/mnt/vendor/protect_f` in Android)

* Correct A/B slot partition names: `lk_a`/`lk_b`, `tee_a`/`tee_b`, `scp_a`/`scp_b`, `sspm_a`/`sspm_b`, `dpm_a`/`dpm_b`, `mcupm_a`/`mcupm_b`, `gz_a`/`gz_b`, `apusys_a`/`apusys_b`, `vendor_boot_a`/`vendor_boot_b`.

### Dynamic partitions

```
BOARD_SUPER_PARTITION_SIZE = 11274289152
BOARD_SUPER_PARTITION_GROUPS = main
BOARD_MAIN_SIZE = 9661579264
BOARD_MAIN_PARTITION_LIST = \
    odm_dlkm product system system_dlkm system_ext vendor vendor_dlkm
BOARD_SYSTEMIMAGE_PARTITION_TYPE := erofs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs

```

## Recovery fstab and encryption

Verified live on `OFox-12.1`:

* Filesystem: **F2FS** with **FBE + metadata encryption** (`aes-256-xts:aes-256-cts:v2+inlinecrypt_optimized`, **no** `wrappedkey_v0`).

* Decrypted `/data` block device: `/dev/block/dm-8` (109,261 MB).

* Multi-user detection: both **User `0`** and **User `10`** detected and decryptable.

* **`install_keyring`** in `on init` (`init.recovery.trustkernel.rc`) is **mandatory** — without it, recovery hits `Unable to find device keyring: Required key not available` and falls back to the broken `Trying with wrappedkey` path.

## Thermal zones (recovery)

Observed live in OrangeFox recovery:

| Zone | Type | Reading | 
| ----- | ----- | ----- | 
| `thermal_zone0` | `mtk-master-charger` | `29000` (29°C) | 
| `thermal_zone1`–`5` | `mtk-slave/mst-div/slv-div/mst-hvdiv/slv-hvdiv-chg` | `0` | 
| `thermal_zone6` | `battery` | `26000` (26°C) | 

MT6878's CPU/SoC thermal driver is not loaded in recovery, so keep **`TW_NO_CPU_TEMP := true`** in `BoardConfig.mk` (removing it would display charger temperature instead of CPU temperature).

## MicroSD and USB OTG

DTB-derived controllers (both working in `OFox-12.1`):

* **MicroSD**: `mmc@11240000` (`mediatek,mt6878-mmc`, host index `1`)

* **USB OTG**: `usb0@11201000` (`mediatek,mtu3`) / `xhci0@11200000` (`mediatek,mtk-xhci`)

## Kernel modules

* Touch driver `focaltech_tp.ko` is bundled under `prebuilt/modules/vendor_dlkm/focaltech_tp.ko`.

* `vendor_dlkm` modules are listed from `prebuilt/modules/modules.load` and `BOARD_VENDOR_KERNEL_MODULES`.

* Stock `modules.load.recovery` inside `prebuilt/stock_ramdisk.cpio.lz4` handles recovery-time module loading.

## TrustKernel hardware and stock implementation

LXX521 uses **TrustKernel TEE** (not Trustonic/Kinibi):

* **Binaries (from mounted stock `/vendor`)**:

  * `/vendor/bin/teed`

  * `/vendor/bin/hw/android.hardware.security.keymint@3.0-service.trustkernel`

  * `/vendor/bin/hw/android.hardware.gatekeeper-service.trustkernel`

* **Device nodes**: `/dev/tkcore_admin` (`system:system 0600`), `/dev/tkcore_client` (`root:system 0660`), `/dev/rpmb0` (`root:system 0660`), `/dev/tkcore_fp`.

* **Verified persistent storage paths**:

  * `/persist/t6` (Android: `/mnt/vendor/persist/t6`): contains `5D214D6F085800A0CE96008C8378DD84`, `8E2E660226E1E511B86D9A79F06E9478` (Gatekeeper throttle/RTC/sign-key store), `A08BD84D114C6956DDC32624BF84A4E0`, `E62563B4905C52822EADA8E32E5180D6`.

  * `/protect_f/tee` (Android: `/mnt/vendor/protect_f/tee`).

## Recovery TrustKernel integration (working)

The active working implementation uses `recovery/root/init.recovery.trustkernel.rc`, `recovery/root/sbin/trustkernel.twrp.sh`, `recovery/root/vintf/framework_manifest.xml`, and `bootable/recovery` patch `0001` (triggered by `TW_LXX521_TRUSTKERNEL := true`):

1. **`on init`**:

   * Calls `install_keyring`.

   * Mounts `tmpfs` over `/system/etc/vintf/manifest` (hiding the stray `android.hardware.health-service.example.xml`) and copies `/vintf/framework_manifest.xml` to `/system/etc/vintf/manifest.xml` (`0644`).

2. **`framework_manifest.xml`**:

   * Declares `android.hidl.manager@1.2::IServiceManager/default` and `android.system.keystore2.IKeystoreService/default` (version `4`).

3. **`bootable/recovery` early-decrypt patch (`0001`)**:

   * Disables early `keystore2` start in `etc/init/keystore2.rc`.

   * Adds `Wait_For_LXX521_TrustKernel()` in `partitionmanager.cpp`: mounts `/system_root`, `/vendor`, `/persist`, `/protect_f`, sets `twrp.mount_to_decrypt=1`, and waits up to 60 s for `vendor.trustkernel.ready=true` + AIDL KeyMint + Keystore2.

   * Keeps `/vendor` mounted in `UnMount_Main_Partitions()`.

   * Branch differences:

     * `OFox-12.1`: `0001-lxx521-trustkernel-early-decrypt.patch` (`Android.mk:369`, 6-arg `fscrypt_mount_metadata_encrypted`).


4. **`on property:twrp.mount_to_decrypt=1`**:

   * Copies only the **4 stock TrustKernel VINTF XMLs** (`gatekeeper`, `keymint@3.0`, `secureclock`, `sharedsecret`) to `/tmp/`, mounts `tmpfs` over `/vendor/etc/vintf/manifest`, copies them back (`0644`) — dropping the broken `mapper.mediatek.xml` — and bind-mounts `/vintf/vendor_manifest.xml`.

   * Runs `/sbin/trustkernel.twrp.sh` (`100755`), which runs `resetprop` alignment and sets `vendor.trustkernel.prepare.result success`.

5. **Service launch chain**:

   * `vendor.trustkernel.prepare.result=success` → `vendor.trustkernel.fs.mode=3` → `teed` (using stock `--prot /persist/t6 --prot /protect_f/tee` and `/mnt/twrp_t6/*` working dirs) → `vendor.trustkernel.ready=true` → starts `vendor.keymint-3-0-trustkernel`, `vendor.gatekeeper`, and `keystore2`.

## Gatekeeper AIDL (`OFox-12.1`)

Stock vendor only exposes **AIDL** `android.hardware.gatekeeper.IGatekeeper/default` (no HIDL `@1.0`).

| Branch | `hardware/interfaces/gatekeeper/aidl` | `system/vold/Decrypt.cpp` | Patch required | 
| ----- | ----- | ----- | ----- | 
| **`OFox-12.1`** | Missing | HIDL `@1.0` only (`Decrypt.cpp:768`) | **`0002-lxx521-vold-aidl-gatekeeper.patch`** (raw `libbinder_ndk` fallback calling `verify()`, txn `FIRST_CALL_TRANSACTION + 3`, forwarding `HardwareAuthToken` to `IKeystoreAuthorization::addAuthToken()`) | 

PIN, password, and pattern unlock all share this same `IGatekeeper::verify()` path.

## SELinux labels & Android 15 lockscreen issue

### Root cause (verified live)

When OrangeFox runs `teed` under `u:r:recovery:s0` against the real `/persist/t6`, newly rewritten Gatekeeper files lose their vendor SELinux label and are saved as **`u:object_r:unlabeled:s0`**:

```
/mnt/vendor/persist/t6/8E2E660226E1E511B86D9A79F06E9478/5448524F54544C45000186A0/meta.1
/mnt/vendor/persist/t6/8E2E660226E1E511B86D9A79F06E9478/5448524F54544C45000186AA/meta.0
/mnt/vendor/persist/t6/8E2E660226E1E511B86D9A79F06E9478/676174656B65657065725F7274635F626173656C696E6500/*

```

When booting back into enforcing Android 15, `teed` hits:

```
avc: denied { read write } for comm="teed" name="meta.1" dev="sdc9" scontext=u:r:tee:s0 tcontext=u:object_r:unlabeled:s0 tclass=file permissive=0
tkcore: ERR GATEKEEPER:GetFailureRecord:493: Open failure record failed with 0xf0100001
E gatekeeperd: verify transaction failed

```

Android 15 rejects the correct PIN even though OrangeFox still decrypts `/data` with that exact same PIN.

### Fix (no vendor sepolicy needed in the recovery tree)

`/system/bin/chcon` (symlinked to `toybox`) succeeds with `rc=0` in recovery. Define `trustkernel_relabel` in `recovery/root/init.recovery.trustkernel.rc`:

```
service trustkernel_relabel /system/bin/chcon -R u:object_r:tkcore_protect_data_file:s0 /persist/t6 /protect_f/tee
    user root
    group root
    disabled
    oneshot
    seclabel u:r:recovery:s0

on property:twrp.user.0.decrypt=1
    start trustkernel_relabel

on property:twrp.user.10.decrypt=1
    start trustkernel_relabel

on property:sys.powerctl=*
    exec_start trustkernel_relabel

on shutdown
    exec_start trustkernel_relabel

```

> Important: Do **not** trigger only on `twrp.all.users.decrypted=true` — OrangeFox never sets that property on this device (it sets `twrp.user.0.decrypt` and `twrp.user.10.decrypt`).

Immediate manual recovery command (if rooted in Android 15):

```
adb shell "su -c 'chcon -R u:object_r:tkcore_protect_data_file:s0 /mnt/vendor/persist/t6 /mnt/vendor/protect_f/tee'"

```

## Confirmed benign log warnings

These messages are harmless and do **not** indicate decryption failure:

* `tkcore: ERR KEYMINT3:root_of_trust_verify:142: WARNING: Unexpected os version from REE` — printed identically on working stock Android 15.

* `hwservicemanager: getTransport: Cannot find entry android.hardware.keymaster@4.0` / `@3.0` — fallback probes.

* `hwservicemanager: Cannot read /vendor/manifest.xml` — logged once early before `/vendor` mounts.

* `E TEED: log_teeos:376: Read tkcore_log: Interrupted system call(4)` — normal `EINTR` on the TEE log reader.

## Prebuilt files and redistribution notes

Snapshot sizes of `prebuilt/` in the tree:

| Directory/item | Approximate size | 
| ----- | ----- | 
| `prebuilt/dtb` | 308 KiB | 
| `prebuilt/dtbo.img` | 8 MiB | 
| `prebuilt/kernel` | 34 MiB | 
| `prebuilt/modules` | 71 MiB | 
| `prebuilt/recovery` | 18 MiB | 
| `prebuilt/stock_ramdisk.cpio.lz4` | 28 MiB | 

* TrustKernel executables, shared libraries, and TA payloads are proprietary; verify redistribution terms before publishing.