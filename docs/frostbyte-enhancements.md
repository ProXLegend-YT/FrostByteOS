# FrostByteOS Enhancements (`frostbyte/`)

All FrostByteOS customizations are isolated in `frostbyte/` and applied idempotently at build time via `frostbyte/apply_frostbyte.sh`.

## What Changes & Why

| Component | File | Change | Evidence / Goal |
|---|---|---|---|
| **ZRAM Swap** | `apply_frostbyte.sh` (`fstab.exynos7885` + `init.exynos7885.rc`) | Adds 1.5 GB ZRAM swap (`zramsize=1610612736,max_comp_streams=8`) + `swapon_all` + `vm.swappiness=100`, `page-cluster=0` | Baseline device had `/proc/swaps` empty (`0 B` swap), causing memory thrashing & stutter |
| **PowerHAL Fix** | `frostbyte/configs/powerhint.json` | Fixes BIG cluster node from `cpu4` (wrong) to `cpu6`, adds bounded `INTERACTION` (250 ms) & `LAUNCH` (1500 ms) boosts, Mali `gpu_min_clock`, `devfreq_mif`, and `/dev/cpu_dma_latency` | Upstream `old_*` tree pointed to nonexistent `cpu4/cpufreq/interactive` |
| **Compositor & Media** | `frostbyte/configs/vendor.prop.append` | Enables `debug.sf.latch_unsignaled=1`, `ro.surface_flinger.max_frame_buffer_acquired_buffers=3`, `ro.surface_flinger.running_without_sync_framework=false`; removes `debug.stagefright.ccodec=0` | Addresses video playback, Discord GIF, and UI frame-pacing stalls |
| **NFC Crash-Loop Fix** | `frostbyte/configs/init.frostbyte.rc` | Stops `nfc_hal_service` / `vendor.nfc_hal_service` when `ro.boot.product.model=SM-A750F` | Baseline `SM-A750F` showed `nfc_hal_service` restarting 938s after boot |
| **Reversible Gaming Mode** | `frostbyte/configs/init.frostbyte.rc` & `frostbyte/bin/frostbyte-mode` | `persist.frostbyte.game_mode=1` raises CPU/GPU/MIF minimum floors and sets Mali `power_policy=always_on`; `0` restores Balanced defaults (resets to `0` on reboot) | Reduces frame-time spikes in games without disabling thermal throttling or SELinux |
| **Visual Identity** | `frostbyte/overlay/.../colors.xml` | Sets icy-blue device accent (`#0096C7` light / `#48CAE4` dark) | FrostByteOS visual theme using standard AOSP resources |
| **TWRP Guard** | `apply_frostbyte.sh` & `.github/workflows/build.yml` | Verifies non-dynamic partition config and checks output ZIP `updater-script` has no `ro.twrp.boot` abort | Prevents flashing an incompatible dynamic-partition ZIP in TWRP |

## Using `frostbyte-mode` on Device (Once Built & Flashed)

```sh
frostbyte-mode status    # Show mode, CPU/GPU clocks, ZRAM, thermals
frostbyte-mode gaming    # Enable Gaming Mode (reversible)
frostbyte-mode balanced  # Restore Balanced defaults
```
