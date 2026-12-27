# OrangeFox Recovery (`OFox-12.1`) — Lava Play Ultra 5G (`lxx521`)

Unofficial OrangeFox Recovery device tree for the **Lava Play Ultra 5G** (`lxx521` / MediaTek Dimensity 7300 / `mt6878`, TrustKernel TEE).

- **Branch:** `OFox-12.1`
- **Image:** `vendor_boot.img` (Boot Header v4)
- **Target OS:** Android 15 Stock & Custom ROM / GSI (Android 15, 16)

## Working Status

- ✅ Booting (`vendor_boot`)
- ✅ Display & touch
- ✅ ADB
- ✅ Fastbootd
- ✅ TrustKernel TEE (`VERIFY_STATE: 1`)
- ✅ `/data` FBE decryption (PIN / password / pattern)
- ✅ Multi-user detection (User `0` / User `10`)
- ✅ MTP / USB file transfer
- ✅ USB OTG / SD card support
- ✅ Backup & restore
- ✅ ZIP / OTA flashing

## Flashing & Restore Guide

- **Flashing & Restore Guide:** [lava-lxx521-guides](https://github.com/kotler-m1/lava-lxx521-guides)

> Keep your bootloader **unlocked** and always back up your stock `vendor_boot.img` before flashing.

## Download

- **Latest Release:** [GitHub Releases](https://github.com/kotler-m1/android_device_lava_LXX521-recovery/releases)

## 💬 Bug Reports & Support

Found a bug? Have a question? Join the Telegram support channel and let us know:

[![Telegram](https://img.shields.io/badge/Telegram-Support%20Channel-blue?style=for-the-badge&logo=telegram)](https://t.me/play_ultra)

> Please include your device details, what you were doing, and a screenshot or log when reporting a bug. It helps a lot!


## Credits

- **OrangeFox Recovery Team**
- **TWRP Team**
- **Initial Device Tree:** [fahimfrk — Dimensity-7300-Orangefox-Recovery-LavaPlayUltra-](https://github.com/fahimfrk/Dimensity-7300-Orangefox-Recovery-LavaPlayUltra-)
