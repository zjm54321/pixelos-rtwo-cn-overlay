# PixelOS 17 QPR2 for Motorola Edge 40 Pro / Moto X40 (`rtwo`)

This repository provides two **completely decoupled** build tracks for `rtwo`:

## 1. Pure Official-Track Build (for XDA Unofficial & PixelOS Official Maintainership)

Uses **100% clean, upstream-aligned repositories** with **zero root solutions**, **zero extra OEM bloat**, **SELinux Enforcing**, **PixelOS Recovery**, and **upstream LineageOS GPLv2 kernel**:

| Path | Repository | Branch |
| :--- | :--- | :--- |
| `device/motorola/rtwo` | [`zjm54321/android_device_motorola_rtwo`](https://github.com/zjm54321/android_device_motorola_rtwo) | `seventeen-qpr2` |
| `device/motorola/sm8550-common` | [`zjm54321/android_device_motorola_sm8550-common`](https://github.com/zjm54321/android_device_motorola_sm8550-common) | `seventeen-qpr2` |
| `hardware/motorola` | [`zjm54321/android_hardware_motorola`](https://github.com/zjm54321/android_hardware_motorola) | `seventeen-qpr2` |
| `vendor/motorola/sm8550-common` | [`zjm54321/proprietary_vendor_motorola_sm8550-common`](https://github.com/zjm54321/proprietary_vendor_motorola_sm8550-common) | `seventeen-qpr2` |
| `vendor/motorola/rtwo` | `TheMuppets/proprietary_vendor_motorola_rtwo` | `lineage-24.0` |
| `kernel/motorola/sm8550*` | `LineageOS/android_kernel_motorola_sm8550*` | `lineage-24.0` |

### Key Android 17 QPR2 (`cp4a`) Fixes Included in the Clean Trees
1. `device/motorola/sm8550-common`: Added missing `#include <mutex>` in `fingerprint/BiometricsFingerprint.h` for Clang/libc++23.
2. `hardware/motorola`: Added missing `#include <atomic>` in `sensors/Sensor.h` for Clang/libc++23.
3. `vendor/motorola/sm8550-common`: Updated `libwfdservice` (`Android.bp` + ELF `DT_NEEDED`) from `libaudiofoundation` / `V5-cpp` to `libaudiofoundation_system` / `V6-cpp` for QPR2 audio common types V6.
4. `vendor/motorola/sm8550-common`: Added `execveat: 1` to `qcrilnr@2.0.policy` to fix `qcrilNrd` `SIGSYS` crash under QPR2 minijail (restoring SIM/5G RIL).

### How to Build the Pure Official-Track ROM
```bash
repo init -u https://github.com/PixelOS-AOSP/android_manifest.git -b seventeen-qpr2 --git-lfs
mkdir -p .repo/local_manifests
cp manifests/rtwo-official.xml .repo/local_manifests/rtwo.xml
repo sync -c --no-clone-bundle --no-tags -j$(nproc)
source build/envsetup.sh
lunch custom_rtwo-cp4a-user
mka bacon
```

---

## 2. Optional CN-Optimized Edition (`CN 优化版`)

Kept strictly separate from the Official-track device/kernel/vendor trees to comply with PixelOS Maintainer Requirements (RFC 2119 §1.13 & Device Requirements §1/§5).

Optional CN enhancements layered via `overlay/apply-cn.sh` (using blobs extracted from your own stock Moto X40 RETCN firmware):
- **Full-EROFS** (`lz4hc,12`) across all 6 dynamic read-only partitions (`system`, `system_ext`, `product`, `system_dlkm`, `vendor`, `vendor_dlkm`) with `ext4` fstab fallback
- **Moto CN NFC Wallet + SN220 eSE** (`MotoWallet`, `NfcAgent`, `LSF-User-Phone`, NXP eSE jars — intentionally excluding `LSF-Device-Phone` which crashes in background on Android 17)
- **Native Hardware IFAA** (`vendor.zui.hardware.ifaa@1.0` + QSEE `ifaa64` TA for Alipay/Taobao hardware fingerprint payment)
- **CatShare v1.6** (Mutual Transfer Alliance / 互传联盟)

*(OEM proprietary APKs are not redistributed in this repository.)*
