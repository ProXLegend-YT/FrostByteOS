# FrostByteOS — Target Device Profile

**Status:** Verified sources found, compatibility audit in progress  
**Last updated:** 2026-10-30

## Device Identity

| Property | Value | Source |
|----------|-------|--------|
| Marketing name | Samsung Galaxy A7 (2018) | Samsung specs |
| Model | SM-A750F (primary), SM-A750FN/G/GN variants exist | [LineageOS device page](https://lineage.razuuu.de/devices/a7y18lte.html) |
| Codename | `a7y18lte` | [exynos7885-dev](https://github.com/exynos7885-dev/old_device_samsung_a7y18lte) |
| SoC | Samsung Exynos 7885 (14nm) | Samsung specs |
| CPU | 2× Cortex-A73 @ 2.2 GHz + 6× Cortex-A53 @ 1.6 GHz | Samsung specs |
| GPU | ARM Mali-G71 MP2 | Samsung specs |
| RAM | 4 GB (SM-A750F), 6 GB (some variants) | Samsung specs |
| Storage | 64/128 GB eMMC 5.1 | Samsung specs |
| Display | 6.0" 1080×2220 (18.5:9) Super AMOLED | Samsung specs |
| Android shipped | 8.0 (Samsung Experience 9.0) | Samsung specs |
| Partition type | A (non-A/B), updated to A/B after One UI 2.0 | [Treble experimentation wiki](https://github.com/TadiT7/treble_experimentations_wiki/blob/master/Samsung.md) |

## Verified Source Repositories (LineageOS 18.1 / Android 11)

FrostByteOS targets the **non-dynamic TWRP-compatible `old_*` 2023 base** while backporting verified 2025–2026 fixes (`powerhint` `cpu6` + GPU/MIF/DMA, ZRAM, SurfaceFlinger latch/triple-buffer, NFC SKU gating) via `frostbyte/apply_frostbyte.sh`. Newer 2025–2026 upstream trees (`device_samsung_a7y18lte`) switched to Retrofit Dynamic Partitions and explicitly abort in TWRP (`ro.twrp.boot`).

| Component | Repository | Branch | License | Notes |
|-----------|------------|--------|---------|-------|
| **Device tree (a7y18lte)** | [exynos7885-dev/old_device_samsung_a7y18lte](https://github.com/exynos7885-dev/old_device_samsung_a7y18lte) | `lineage-18.1` | Apache-2.0 | Non-dynamic TWRP-compatible base |
| **Common device tree (exynos7885)** | [exynos7885-dev/old_device_samsung_exynos7885-common](https://github.com/exynos7885-dev/old_device_samsung_exynos7885-common) | `lineage-18.1` | Apache-2.0 | Shared across Exynos 7885 devices |
| **Kernel (exynos7885)** | [exynos7885-dev/old_kernel_samsung_exynos7885](https://github.com/exynos7885-dev/old_kernel_samsung_exynos7885) | `lineage-18.1` | GPL-2.0 | Synced to `kernel/samsung/exynos7885` |
| **Vendor blobs (common)** | [exynos7885-dev/old_vendor_samsung_exynos7885-common](https://github.com/exynos7885-dev/old_vendor_samsung_exynos7885-common) | `lineage-18.1` | Proprietary | Prebuilt vendor blobs matching 2023 base |
| **Hardware / SELinux / WiFi** | `LineageOS/android_hardware_samsung`, `android_device_samsung_slsi_sepolicy`, `android_hardware_samsung_slsi_scsc_wifibt_*` | `lineage-18.1` | Apache-2.0 | Verified 200 OK |
| **LineageOS manifest** | [LineageOS/android](https://github.com/lineageos/android/tree/lineage-18.1) | `lineage-18.1` | Apache-2.0 | Base ROM manifest |

## Alternative / Historical Sources

| Component | Repository | Status |
|-----------|------------|--------|
| Device tree (TWRP) | [itamar567/android_device_samsung_a7y18lte](https://github.com/itamar567/android_device_samsung_a7y18lte) | `android-8.1` branch, TWRP only |
| Kernel (hiratazx) | [hiratazx/android_kernel_samsung_a7y18lte](https://github.com/hiratazx/android_kernel_samsung_a7y18lte) | Has `exynos7885-overclock` branch |
| Kernel (ViP3R) | [ViP3R-KERNELs/kernel_samsung_a7y18lte](https://github.com/ViP3R-KERNELs/kernel_samsung_a7y18lte) | GSI branch, custom kernel |
| Kernel (prashantpaddune) | [prashantpaddune/android_kernel_samsung_a7y18lte](https://github.com/prashantpaddune/android_kernel_samsung_a7y18lte/releases) | Quantum Quack custom kernel releases |
| Vendor (Eureka) | [eurekadevelopment/android_vendor_samsung_exynos7885](https://github.com/eurekadevelopment/android_vendor_samsung_exynos7885) | `android-15` branch, newer Android |
| Resources | [Hari-Pi/a7y18lte-Resources](https://github.com/Hari-Pi/a7y18lte-Resources) | Kernels, recoveries, GSI guides |

## Key Maintainer / Community References

- **Razuuu** — Primary LineageOS 18.1 maintainer for a7y18lte ([device page](https://lineage.razuuu.de/devices/a7y18lte.html), [changelog](https://lineage.razuuu.de/changes/a7y18lte.html))
- **exynos7885-dev** org — Public repos for 2023 builds; newer trees private until release ([GitHub](https://github.com/exynos7885-dev), [Telegram](https://t.me/exynos7885oss))
- **A2L5E0X1** — Current active maintainer (2026 builds) per XDA ([thread](https://xdaforums.com/t/rom-unofficial-ota-lineageos-r-asb-18-1-for-galaxy-a7-2018-a750f-a750fn-a750g-a750gn.4799185/))
- **LineageOS for microG** — Build infrastructure reference ([docker-lineage-cicd](https://github.com/lineageos4microg/docker-lineage-cicd))

## Firmware & Bootloader Requirements

| Requirement | Detail | Verification Needed |
|-------------|--------|---------------------|
| Bootloader | Must be unlocked | User confirmation |
| Vendor firmware | Matching bootloader version | Extract from device |
| Recovery | TWRP 3.7+ for a7y18lte | [Hari-Pi resources](https://github.com/Hari-Pi/a7y18lte-Resources) |
| Partitions | Standard Samsung non-A/B layout (system, vendor, boot, dtbo, recovery) | Verify via `ls -l /dev/block/by-name` |

## Compatibility Risks & Unknowns

| Risk | Severity | Mitigation |
|------|----------|------------|
| Variant mismatch (SM-A750F vs FN/G/GN) | HIGH | Confirm exact model via `getprop ro.product.model` |
| Vendor blob licensing | HIGH | Use only extracted blobs from user's device |
| Kernel/device tree sync drift | MEDIUM | Pin to specific commit hashes |
| SELinux policy compatibility | MEDIUM | Test in permissive first, then enforce |
| Proprietary graphics blobs (Mali-G71) | MEDIUM | Verify vendor blobs include gralloc/gpu |
| NFC firmware (reported crash) | HIGH | Check vendor blob includes nfc_nci |
| Touchscreen driver (IST40XX/sec_touchscreen) | HIGH | Verify kernel config includes driver |

## Next Steps

1. ✅ Source repositories and TWRP non-dynamic partition layout verified
2. ✅ `scripts/local_manifest.xml` fixed and verified against GitHub
3. ✅ Baseline diagnostics captured on `SM-A750F` ([baseline-sm-a750f.md](../diagnostics/baseline-sm-a750f.md))
4. ✅ Modular FrostByteOS enhancements created (`frostbyte/`)
5. ☐ Trigger `Validate FrostByteOS` and `Test Build Environment` in GitHub Actions
6. ☐ Run full ROM build (`Build FrostByteOS (a7y18lte)`) and verify runner limits / SHA-256 checksums
7. ☐ Test built ZIP in TWRP after full backup and compare post-flash measurements against baseline