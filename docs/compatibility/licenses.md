# FrostByteOS — License & Redistribution Audit

**Last updated:** 2026-12-01

## Source Components

| Component | Repository | License | Redistribution Notes |
|---|---|---|---|
| FrostByteOS scripts, docs, configs, overlays | `ProXLegend-YT/FrostByteOS` | Apache-2.0 (inherits LineageOS device overlay conventions) | Open source; no proprietary binaries committed |
| LineageOS 18.1 base | `LineageOS/android` (`lineage-18.1`) | Apache-2.0 / GPL-2.0 / BSD | Open source |
| Device tree (`a7y18lte`) | `exynos7885-dev/old_device_samsung_a7y18lte` | Apache-2.0 | Open source |
| Common device tree (`exynos7885-common`) | `exynos7885-dev/old_device_samsung_exynos7885-common` | Apache-2.0 | Open source |
| Kernel (`exynos7885`) | `exynos7885-dev/old_kernel_samsung_exynos7885` | GPL-2.0 | Must retain GPL-2.0 source availability |
| Samsung hardware & SELinux | `LineageOS/android_hardware_samsung*`, `android_device_samsung_slsi_sepolicy` | Apache-2.0 | Open source |
| Vendor blobs (`exynos7885-common`) | `exynos7885-dev/old_vendor_samsung_exynos7885-common` | Proprietary (Samsung / ARM / NXP) | Extracted from stock Samsung firmware; do not commit directly to FrostByteOS repo |

## Rules Followed
1. No proprietary Samsung binaries or ROM ZIPs are committed to this repository.
2. Kernel modifications (if any) must remain GPL-2.0 compliant with full source/patches published.
3. Unofficial builds must be clearly labeled as experimental and not affiliated with Samsung or LineageOS.
