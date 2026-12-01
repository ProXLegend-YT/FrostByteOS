# FrostByteOS — SM-A750F Baseline Diagnostics

**Date:** 2026-12-01  
**Device:** Samsung Galaxy A7 (2018) `SM-A750F` (`a7y18lte` / `a7y18ltexx`)  
**Running Build:** `lineage-18.1-20231126-UNOFFICIAL-a7y18lte` (Android 11, patch `2023-11-05`)  
**Kernel:** `4.4.177-g084789075b22-dirty` (`#1 SMP PREEMPT Sun Nov 26 20:51:24 UTC 2023 aarch64`)  
**Bootloader:** `A750FXXU5CVG1`

## Confirmed Hardware & Partition Layout

- **Partitions:** Standard non-dynamic layout (`/dev/block/platform/13500000.dwmmc0/by-name/{BOOT,RECOVERY,DTBO,SYSTEM,VENDOR,ODM,CACHE,USERDATA,EFS,MISC,OMR}`). `ro.boot.dynamic_partitions` is empty.
- **CPU:** 6× Cortex-A53 (`cpu0`–`cpu5`, `449000`–`1586000` kHz, `interactive`) + 2× Cortex-A73 (`cpu6`–`cpu7`, `936000`–`2184000` kHz, `interactive`).
- **GPU:** ARM Mali-G71 (`343000`–`1100000` kHz, `Interactive`, power policy `coarse_demand`).
- **Touchscreen:** `IMAGIS` (`IM0121000000` / `IST40XX`) at `/sys/class/sec/tsp/` (`sec_touchscreen`, `event1`).
- **Memory:** `MemTotal: 3811828 kB` (~3.64 GiB usable).

## Root Causes Identified from Live Device Output

| # | Observed Evidence | Impact | FrostByteOS Fix |
|---|---|---|---|
| 1 | `/proc/swaps` is completely empty (0 B swap / 0 ZRAM) | High RAM pressure & app eviction, Discord/video/game stutter | Enable 1.5 GB `zram0` swap (`zramsize=1610612736,max_comp_streams=8`) in `fstab.exynos7885` + `swapon_all` + `vm.swappiness=100` |
| 2 | `ro.boottime.nfc_hal_service=938510458480` on `SM-A750F` | NFC HAL crash-loops continuously on non-NFC `SM-A750F` | Stop `nfc_hal_service` / `vendor.nfc_hal_service` when `ro.boot.product.model=SM-A750F` |
| 3 | Upstream `powerhint.json` targets `cpu4` (does not exist as BIG cluster) and omits GPU/MIF/DMA nodes | Touch/scroll `INTERACTION` boost misses BIG cluster (`cpu6`) and GPU/MIF floors | Fix BIG cluster target to `cpu6` and add verified Mali, `devfreq_mif`, and `/dev/cpu_dma_latency` nodes |
| 4 | `debug.sf.latch_unsignaled` and `ro.surface_flinger.max_frame_buffer_acquired_buffers` unset; `debug.stagefright.ccodec=0` set | Video playback, Discord GIFs, and UI frame pacing stalls | Enable `debug.sf.latch_unsignaled=1`, `max_frame_buffer_acquired_buffers=3`, sync framework, and remove `ccodec=0` |
| 5 | `CONFIG_ZRAM=y` and `CONFIG_TOUCHSCREEN_IST40XX=y` confirmed in `lineage_a7y18lte_defconfig`, SELinux running permissive (`permissive=1`) in 2023-11-26 build | No kernel recompile needed for ZRAM; keep security posture unchanged rather than weakening SELinux | Retain standard non-dynamic kernel + TWRP layout |
