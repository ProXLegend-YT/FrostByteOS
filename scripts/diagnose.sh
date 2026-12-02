#!/data/data/com.termux/files/usr/bin/bash
# FrostByteOS — On-Device Baseline Diagnostics
# Run on target device (SM-A750F / a7y18lte) via Termux
# Collects: device identity, kernel, touchscreen, GPU, thermal, logs
# Safe: read-only, no flashing, no root required (except where noted)

set -euo pipefail

OUTDIR="${HOME}/frostbyteos-diagnostics/$(date +%Y%m%d-%H%M%S)"
mkdir -p "${OUTDIR}"

log() { echo "[$(date '+%H:%M:%S')] $*" | tee -a "${OUTDIR}/diagnose.log"; }
run() { log "+ $*"; eval "$*" 2>&1 | tee -a "${OUTDIR}/diagnose.log"; }

log "=== FrostByteOS Baseline Diagnostics ==="
log "Output directory: ${OUTDIR}"

# 1. Device Identity
log "--- Device Identity ---"
run "getprop ro.product.model"
run "getprop ro.product.device"
run "getprop ro.product.name"
run "getprop ro.build.fingerprint"
run "getprop ro.build.version.release"
run "getprop ro.build.version.sdk"
run "getprop ro.build.version.security_patch"
run "getprop ro.bootloader"
run "getprop ro.bootmode"
run "getprop ro.hardware"
run "getprop ro.chipname"
run "getprop ro.arch"
run "getprop ro.product.cpu.abi"
run "getprop ro.product.cpu.abilist"

# 2. Kernel & Boot
log "--- Kernel & Boot ---"
run "uname -a"
run "cat /proc/version"
run "cat /proc/cmdline"
# dmesg -T may not work on all kernels; fallback to plain dmesg
run "dmesg -T 2>/dev/null | head -100 || dmesg | head -100"

# 3. Partition Layout
log "--- Partition Layout ---"
run "ls -la /dev/block/by-name/"
run "cat /proc/partitions"
run "df -h"

# 4. CPU / SoC Info
log "--- CPU / SoC ---"
run "cat /proc/cpuinfo"
run "lscpu"
run "cat /sys/devices/system/cpu/present"
run "cat /sys/devices/system/cpu/online"
run "cat /sys/devices/system/cpu/offline"
for cpu in /sys/devices/system/cpu/cpu*/cpufreq/scaling_available_governors; do
  run "cat ${cpu}"
done
for cpu in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
  run "cat ${cpu}"
done

# 5. GPU (Mali-G71)
log "--- GPU (Mali-G71) ---"
run "ls -la /dev/mali* /dev/gpu* /dev/dri/ 2>/dev/null || true"
run "cat /sys/kernel/debug/mali*/gpuprop 2>/dev/null || true"
run "dmesg -T 2>/dev/null | grep -i mali | head -20 || dmesg | grep -i mali | head -20"

# 6. Touchscreen (IST40XX / sec_touchscreen)
log "--- Touchscreen ---"
run "getevent -il 2>/dev/null | head -30 || true"
run "cat /proc/bus/input/devices"
run "ls -la /sys/class/input/"
for dev in /sys/class/input/input*; do
  name=$(cat "${dev}/name" 2>/dev/null || true)
  if [[ "${name}" =~ [Tt]ouch|[Ss]creen|[Ii]magis|[Ii]st40 ]]; then
    run "echo '=== ${dev} (${name}) ==='"
    run "cat ${dev}/name 2>/dev/null || true"
    run "cat ${dev}/phys 2>/dev/null || true"
    run "ls -la ${dev}/ 2>/dev/null || true"
    # Check for driver-specific sysfs
    if [ -d "/sys/class/sec/tsp" ]; then
      run "ls -la /sys/class/sec/tsp/"
    fi
  fi
done
run "dmesg -T 2>/dev/null | grep -i -e touch -e ist40 -e sec_touch | head -30 || dmesg | grep -i -e touch -e ist40 -e sec_touch | head -30"

# 7. Input Latency Test (tap + swipe)
log "--- Input Latency Quick Test (5 taps, 5 swipes) ---"
log "Please tap the screen 5 times, then swipe 5 times..."
# Capture more events with timestamps for latency analysis
timeout 20 getevent -lt /dev/input/event* 2>&1 | grep -E 'ABS_MT_POSITION|BTN_TOUCH|SYN_REPORT|ABS_MT_TRACKING_ID' | head -100 > "${OUTDIR}/touch_events.log" || true
log "Touch events saved to ${OUTDIR}/touch_events.log"
# Also save raw getevent output for deeper analysis
timeout 5 getevent /dev/input/event* 2>&1 | head -20 > "${OUTDIR}/touch_raw.log" || true

# 8. Display / Compositor
log "--- Display / Compositor ---"
run "dumpsys display 2>/dev/null | head -80"
run "dumpsys SurfaceFlinger 2>/dev/null | head -80"
run "dumpsys gfxinfo 2>/dev/null | head -80"

# 9. Memory / RAM Pressure
log "--- Memory ---"
run "cat /proc/meminfo"
run "free -h"
run "dumpsys meminfo 2>/dev/null | head -60"
# ZRAM / Swap status
log "--- ZRAM / Swap ---"
run "cat /proc/swaps"
run "swapon -s 2>/dev/null || true"
for z in /sys/block/zram*; do
  if [ -d "$z" ]; then
    run "echo '=== ${z} ==='"
    run "cat ${z}/disksize 2>/dev/null || true"
    run "cat ${z}/comp_algorithm 2>/dev/null || true"
    run "cat ${z}/max_comp_streams 2>/dev/null || true"
    run "cat ${z}/mem_used_total 2>/dev/null || true"
    run "cat ${z}/mem_limit 2>/dev/null || true"
  fi
done

# 10. Thermal
log "--- Thermal ---"
run "ls -la /sys/class/thermal/"
for zone in /sys/class/thermal/thermal_zone*; do
  type=$(cat "${zone}/type" 2>/dev/null || true)
  temp=$(cat "${zone}/temp" 2>/dev/null || true)
  run "echo '${zone}: type=${type} temp=${temp}'"
done
run "dumpsys thermalservice 2>/dev/null | head -40"

# 11. Battery / Power
log "--- Battery / Power ---"
run "dumpsys battery 2>/dev/null"
run "dumpsys batterystats 2>/dev/null | head -60"

# 12. Logcat (recent, filtered)
log "--- Logcat (last 200 lines, errors/warnings) ---"
run "logcat -d -v brief *:E *:W 2>/dev/null | tail -200 > ${OUTDIR}/logcat_errors.log || true"

# 13. NFC (reported crash)
log "--- NFC ---"
run "dumpsys nfc 2>/dev/null | head -40"
run "logcat -d -v brief | grep -i nfc | tail -20 > ${OUTDIR}/nfc_logs.log || true"

# 14. Installed Packages (check for problematic apps)
log "--- Key Packages ---"
run "pm list packages -e | grep -E 'youtube|nfc|launcher|systemui' | head -20"

# 15. SELinux
log "--- SELinux ---"
run "getenforce"
run "cat /sys/fs/selinux/enforce"
run "cat /sys/fs/selinux/policyvers"

# 16. Vendor Props (blob versions)
log "--- Vendor Properties ---"
run "getprop | grep -i vendor | sort"

# 17. Kernel Config (if available)
log "--- Kernel Config (key options) ---"
run "zcat /proc/config.gz 2>/dev/null | grep -E 'CONFIG_TOUCHSCREEN|CONFIG_INPUT|CONFIG_MALI|CONFIG_EXYNOS|CONFIG_THERMAL|CONFIG_CPU_FREQ|CONFIG_ZRAM' | head -50 || true"

# 18. PowerHAL / FrostByteOS Status
log "--- PowerHAL / FrostByteOS Status ---"
run "getprop vendor.powerhal.state 2>/dev/null || echo 'vendor.powerhal.state: not set'"
run "getprop vendor.powerhal.audio 2>/dev/null || echo 'vendor.powerhal.audio: not set'"
run "getprop vendor.powerhal.rendering 2>/dev/null || echo 'vendor.powerhal.rendering: not set'"
run "getprop persist.frostbyte.game_mode 2>/dev/null || echo 'persist.frostbyte.game_mode: not set'"
run "ls -la /vendor/etc/init/init.frostbyte.rc 2>/dev/null || echo 'init.frostbyte.rc: not installed'"
run "which frostbyte-mode 2>/dev/null && frostbyte-mode status 2>/dev/null || echo 'frostbyte-mode: not available'"

# 19. SurfaceFlinger Props
log "--- SurfaceFlinger Vendor Props ---"
run "getprop debug.sf.latch_unsignaled 2>/dev/null || echo 'debug.sf.latch_unsignaled: not set'"
run "getprop ro.surface_flinger.max_frame_buffer_acquired_buffers 2>/dev/null || echo 'ro.surface_flinger.max_frame_buffer_acquired_buffers: not set'"
run "getprop ro.surface_flinger.running_without_sync_framework 2>/dev/null || echo 'ro.surface_flinger.running_without_sync_framework: not set'"
run "getprop debug.stagefright.ccodec 2>/dev/null || echo 'debug.stagefright.ccodec: not set'"

log "=== Diagnostics Complete ==="
log "Results in: ${OUTDIR}"
log "Compress for transfer: tar -czf ${OUTDIR}.tar.gz ${OUTDIR}"