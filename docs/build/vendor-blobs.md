# FrostByteOS — Vendor Blob Extraction & Build Documentation

**Status:** Draft — requires device verification  
**Last updated:** 2026-10-30

## Overview

Vendor blobs (proprietary binaries, firmware, libraries) are required to build a functional Android ROM. They cannot be distributed in this repository due to licensing. You must extract them from your own device.

**Target:** Samsung Galaxy A7 (2018) SM-A750F / `a7y18lte`  
**Base:** LineageOS 18.1 (Android 11)  
**SoC:** Exynos 7885 (universal7885)  
**GPU:** Mali-G71 MP2

---

## Prerequisites

| Requirement | Details |
|-------------|---------|
| Device | SM-A750F (verify with `getprop ro.product.model`) |
| Root | Magisk (su binary in PATH) |
| Termux | Latest from F-Droid/GitHub (not Play Store) |
| Storage | ~2 GB free for extracted blobs |
| USB Debugging | Enabled in Developer Options |

---

## Method 1: Automated Extraction (Recommended)

Run the extraction script on your device via Termux:

```bash
# In Termux on device
cd ~/frostbyteos-work
chmod +x scripts/extract_blobs.sh
./scripts/extract_blobs.sh
```

**What it does:**
1. Verifies device identity (a7y18lte)
2. Mounts `/vendor` partition read-only
3. Extracts ~200+ proprietary files per `proprietary-files.txt`
4. Scans for additional vendor files not in reference list
5. Generates `extract-vendor.sh` for build-time use
6. Creates `BoardConfigVendor.mk` fragment
7. Packages as `frostbyteos-vendor-YYYYMMDD-HHMMSS.tar.gz`

**Output location:** `~/frostbyteos-vendor/YYYYMMDD-HHMMSS/`

---

## Method 2: Manual Extraction (If Script Fails)

```bash
# In Termux with root
su
mount -o ro /dev/block/by-name/vendor /vendor 2>/dev/null || mount -o ro /dev/block/by-name/vendor_a /vendor

# Create extract directory
mkdir -p ~/vendor-extract/vendor

# Copy critical blob directories
cp -r /vendor/lib64/hw ~/vendor-extract/vendor/lib64/
cp -r /vendor/lib64/egl ~/vendor-extract/vendor/lib64/
cp -r /vendor/lib/hw ~/vendor-extract/vendor/lib/
cp -r /vendor/lib/egl ~/vendor-extract/vendor/lib/
cp -r /vendor/firmware ~/vendor-extract/vendor/
cp -r /vendor/etc ~/vendor-extract/vendor/

# Verify key files exist
ls ~/vendor-extract/vendor/lib64/hw/gralloc.exynos5.so
ls ~/vendor-extract/vendor/lib64/libGLES_mali.so
ls ~/vendor-extract/vendor/firmware/sec_touchscreen.fw
```

---

## Transfer to Build Environment

### Option A: GitHub Actions (Cloud Build)

1. Push vendor blobs to a **private** repository or use GitHub Actions secrets for small files
2. **Recommended:** Use `actions/upload-artifact` from a manual workflow dispatch, then download in build workflow
3. **Or:** Host on personal server/cloud storage and download via `curl` in workflow

```yaml
# In build workflow, before build step:
- name: Download Vendor Blobs
  run: |
    curl -L -o vendor-blobs.tar.gz "YOUR_DOWNLOAD_URL"
    tar -xzf vendor-blobs.tar.gz
    cp -r frostbyteos-vendor-*/vendor/* vendor/samsung/exynos7885-common/
```

### Option B: Local Build (If You Get Access to a Linux Machine)

```bash
# On build machine
adb pull /sdcard/frostbyteos-vendor-*.tar.gz .
tar -xzf frostbyteos-vendor-*.tar.gz
cp -r frostbyteos-vendor-*/vendor/* vendor/samsung/exynos7885-common/
```

---

## Required Blob Categories (Minimum for Boot)

| Category | Critical Files | Purpose |
|----------|----------------|---------|
| **GPU (Mali-G71)** | `libGLES_mali.so`, `libmali.so`, `gralloc.exynos5.so`, `gpu.exynos5.so`, `libvulkan.so`, `libOpenCL.so` | Graphics, gaming, UI rendering |
| **Display/HWC** | `hwcomposer.exynos5.so`, `libhwc2on1adapter.so` | Composition, vsync, display |
| **Camera** | `camera.exynos5.so`, `libcamera*.so` | Camera HAL |
| **Audio** | `audio.primary.universal7885.so`, `audio_policy.universal7885.so` | Sound, microphone |
| **Sensors** | `sensors.exynos5.so`, `libsensorhub.so` | Accelerometer, gyro, etc. |
| **NFC** | `nfc_nci.universal7885.so`, `libnfc_nci.so`, `libnfc-nci.conf` | **Fixes reported NFC crash** |
| **Touchscreen** | `touchscreen.exynos5.so`, `libsec_touchscreen.so`, `sec_touchscreen.fw` | **Fixes reported touch latency** |
| **Thermal/Power** | `thermal.exynos5.so`, `power.exynos5.so`, `libthermal.so` | Thermal throttling, CPU governors |
| **Radio/RIL** | `libsec-ril.so`, `rild`, `libril.so` | Mobile data, calls, SMS |
| **Keymaster/Gatekeeper** | `keymaster.exynos5.so`, `gatekeeper.exynos5.so`, `fingerprint.exynos5.so` | Encryption, biometrics |
| **DRM/Widevine** | `libwvdrmengine.so`, `libwvhidl.so` | Netflix, DRM content |
| **Media/Codec** | `libOMX.Exynos.*.so`, `libMcTunnel.so` | Video encode/decode |
| **Bluetooth** | `bluetooth.exynos5.so`, `libbt-vendor.so` | Bluetooth |
| **WiFi** | `wifi.exynos5.so`, `libwifi-hal.so`, firmware | WiFi |
| **GPS** | `gps.exynos5.so`, `libgps.so` | Location |

---

## Verify Extraction Completeness

```bash
# On device after extraction
cd ~/frostbyteos-vendor/YYYYMMDD-HHMMSS

# Count extracted files
find vendor -type f | wc -l

# Check critical files
for f in \
  vendor/lib64/hw/gralloc.exynos5.so \
  vendor/lib64/libGLES_mali.so \
  vendor/lib64/hw/nfc_nci.universal7885.so \
  vendor/lib64/hw/touchscreen.exynos5.so \
  vendor/firmware/sec_touchscreen.fw \
  vendor/lib64/hw/audio.primary.universal7885.so \
  vendor/lib64/hw/camera.exynos5.so; do
  if [[ -f "$f" ]]; then echo "✅ $f"; else echo "❌ MISSING: $f"; fi
done
```

---

## Build-Time Integration

The extraction script generates `extract-vendor.sh` compatible with LineageOS `extract-utils`:

```bash
# In build tree (after repo sync)
cp ~/frostbyteos-vendor/YYYYMMDD-HHMMSS/extract-vendor.sh device/samsung/a7y18lte/
cp ~/frostbyteos-vendor/YYYYMMDD-HHMMSS/proprietary-files.txt device/samsung/a7y18lte/
cp ~/frostbyteos-vendor/YYYYMMDD-HHMMSS/BoardConfigVendor.mk device/samsung/a7y18lte/

# Run extraction
cd device/samsung/a7y18lte
./extract-vendor.sh
```

This populates `vendor/samsung/exynos7885-common/proprietary/` and generates `vendor/samsung/exynos7885-common/*.mk` makefiles.

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| `su: not found` | Install Magisk, enable root in Magisk app |
| `/vendor not mounted` | `su -c 'mount -o ro /dev/block/by-name/vendor /vendor'` |
| `Permission denied` | Run script with `su -c './scripts/extract_blobs.sh'` |
| Missing `sec_touchscreen.fw` | Check `/vendor/firmware/` and `/vendor/etc/firmware/` |
| Build fails on `libGLES_mali.so` | Ensure both 32-bit (`vendor/lib/`) and 64-bit (`vendor/lib64/`) extracted |
| NFC still crashes | Verify `libnfc-nci.conf` and `libnfc-nxp.conf` extracted |

---

## Legal Notice

- **Do not commit vendor blobs to this repository**
- Blobs are proprietary Samsung firmware — redistribution may violate license
- Extract only from **your own device** for personal use
- This project distributes only **open-source device trees and build scripts**
- See `docs/compatibility/licenses.md` for license audit

---

## Next Steps After Extraction

1. ✅ Vendor blobs extracted and verified
2. ☐ Transfer to build environment (GitHub Actions / local)
3. ☐ Run build workflow (`.github/workflows/build.yml`)
4. ☐ Verify build artifacts (SHA-256 checksums)
5. ☐ Test on device (see `docs/releases/installation.md`)
6. ☐ Document known issues