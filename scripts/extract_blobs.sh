#!/data/data/com.termux/files/usr/bin/bash
# FrostByteOS — Vendor Blob Extraction from Device
# Run on target device (SM-A750F / a7y18lte) via Termux
# Requires: root access (magisk su), adb access to /vendor partition
# Outputs: proprietary-files.txt compatible list + extracted blobs to vendor/

set -euo pipefail

OUTDIR="${HOME}/frostbyteos-vendor/$(date +%Y%m%d-%H%M%S)"
mkdir -p "${OUTDIR}/vendor"

log() { echo "[$(date '+%H:%M:%S')] $*" | tee -a "${OUTDIR}/extract.log"; }
run() { log "+ $*"; eval "$*" 2>&1 | tee -a "${OUTDIR}/extract.log"; }

# Check root
if ! command -v su &>/dev/null; then
  log "ERROR: 'su' not found. Root access required (Magisk)."
  exit 1
fi

log "=== FrostByteOS Vendor Blob Extraction ==="
log "Output: ${OUTDIR}"

# 1. Verify device
log "--- Verifying Device ---"
run "getprop ro.product.device"
run "getprop ro.build.fingerprint"

# 2. Mount vendor if needed
log "--- Mounting /vendor ---"
if ! mountpoint -q /vendor; then
  run "su -c 'mount -o ro /dev/block/by-name/vendor /vendor 2>/dev/null || mount -o ro /dev/block/by-name/vendor_a /vendor 2>/dev/null || true'"
fi
run "mount | grep vendor"

# 3. Generate proprietary-files.txt from device tree (reference)
log "--- Generating Reference Proprietary Files List ---"
cat > "${OUTDIR}/proprietary-files.txt" << 'EOF'
# FrostByteOS a7y18lte proprietary files list
# Generated from device + exynos7885-common trees
# Format: src:dst[:permission]
#
# NOTE: This is a BEST-EFFORT reference list. Many filenames are inferred from
# Exynos platform conventions and may not exist on a real SM-A750F device.
# The scan step (step 5) will discover additional files present on the device.
# Entries marked "# VERIFY" should be confirmed against actual device contents.

# Graphics / GPU (Mali-G71)
vendor/lib64/hw/gralloc.exynos5.so
vendor/lib64/hw/gpu.exynos5.so
vendor/lib64/libGLES_mali.so
vendor/lib64/libmali.so
vendor/lib64/libOpenCL.so
vendor/lib64/libvulkan.so
vendor/lib64/egl/libGLESv1_CM_mali.so
vendor/lib64/egl/libGLESv2_mali.so
vendor/lib64/egl/libEGL_mali.so
vendor/lib/hw/gralloc.exynos5.so
vendor/lib/hw/gpu.exynos5.so
vendor/lib/libGLES_mali.so
vendor/lib/libmali.so
vendor/lib/libOpenCL.so
vendor/lib/libvulkan.so
vendor/lib/egl/libGLESv1_CM_mali.so
vendor/lib/egl/libGLESv2_mali.so
vendor/lib/egl/libEGL_mali.so

# Display / HDMI / HWC
vendor/lib64/hw/hwcomposer.exynos5.so
vendor/lib64/libhwc2on1adapter.so
vendor/lib64/libhwc2onfbadapter.so
vendor/lib/hw/hwcomposer.exynos5.so
vendor/lib/libhwc2on1adapter.so
vendor/lib/libhwc2onfbadapter.so

# Camera
vendor/lib64/hw/camera.exynos5.so
vendor/lib64/libcamera2ndk.so
vendor/lib64/libcamera_client.so
vendor/lib64/libcamera_metadata.so
vendor/lib64/libcameraservice.so
vendor/lib/hw/camera.exynos5.so
vendor/lib/libcamera2ndk.so
vendor/lib/libcamera_client.so
vendor/lib/libcamera_metadata.so
vendor/lib/libcameraservice.so

# Audio
vendor/lib64/hw/audio.primary.universal7885.so
vendor/lib64/hw/audio_policy.universal7885.so
vendor/lib64/libaudiohal.so
vendor/lib64/libaudiopolicymanager.so
vendor/lib64/libaudiopolicymanagerdefault.so
vendor/lib64/libaudioutils.so
vendor/lib/hw/audio.primary.universal7885.so
vendor/lib/hw/audio_policy.universal7885.so
vendor/lib/libaudiohal.so
vendor/lib/libaudiopolicymanager.so
vendor/lib/libaudiopolicymanagerdefault.so
vendor/lib/libaudioutils.so

# Sensors
vendor/lib64/hw/sensors.exynos5.so
vendor/lib64/libsensorhub.so
vendor/lib64/libsensorndkbridge.so
vendor/lib/hw/sensors.exynos5.so
vendor/lib/libsensorhub.so
vendor/lib/libsensorndkbridge.so

# NFC (addresses reported crash)
vendor/lib64/hw/nfc_nci.universal7885.so
vendor/lib64/libnfc_nci.so
vendor/lib64/libnfc_nci_jni.so
vendor/lib/hw/nfc_nci.universal7885.so
vendor/lib/libnfc_nci.so
vendor/lib/libnfc_nci_jni.so
vendor/etc/libnfc-nci.conf
vendor/etc/libnfc-nxp.conf

# Touchscreen (IST40XX kernel driver — no userspace HAL .so needed)
# VERIFY: firmware path may be /vendor/firmware/tsp_imagis/ist40xx.fw instead
vendor/firmware/tsp_imagis/ist40xx.fw
# VERIFY: alternate path
vendor/firmware/sec_touchscreen.fw
# VERIFY: alternate name
vendor/firmware/ist40xx_fw.bin

# Thermal / Power
vendor/lib64/hw/thermal.exynos5.so
vendor/lib64/hw/power.exynos5.so
vendor/lib64/libthermal.so
vendor/lib/hw/thermal.exynos5.so
vendor/lib/hw/power.exynos5.so
vendor/lib/libthermal.so

# GPS / GNSS
vendor/lib64/hw/gps.exynos5.so
vendor/lib64/libgps.so
vendor/lib/hw/gps.exynos5.so
vendor/lib/libgps.so

# Radio / Modem (Samsung Shannon)
vendor/lib64/libsec-ril.so
vendor/lib64/libsec-ril-dsds.so
vendor/lib64/libril.so
vendor/lib64/librilutils.so
vendor/lib/libsec-ril.so
vendor/lib/libsec-ril-dsds.so
vendor/lib/libril.so
vendor/lib/librilutils.so
vendor/bin/rild
vendor/etc/rild.conf

# Keymaster / Gatekeeper / Fingerprint
vendor/lib64/hw/keymaster.exynos5.so
vendor/lib64/hw/gatekeeper.exynos5.so
vendor/lib64/hw/fingerprint.exynos5.so
vendor/lib64/libkeymaster4.so
vendor/lib64/libkeymaster41.so
vendor/lib64/libgatekeeper.so
vendor/lib64/libfingerprint.so
vendor/lib/hw/keymaster.exynos5.so
vendor/lib/hw/gatekeeper.exynos5.so
vendor/lib/hw/fingerprint.exynos5.so
vendor/lib/libkeymaster4.so
vendor/lib/libkeymaster41.so
vendor/lib/libgatekeeper.so
vendor/lib/libfingerprint.so

# DRM / Widevine
vendor/lib64/mediadrm/libwvdrmengine.so
vendor/lib64/libwvhidl.so
vendor/lib64/libwvdrm_L3.so
vendor/lib/mediadrm/libwvdrmengine.so
vendor/lib/libwvhidl.so
vendor/lib/libwvdrm_L3.so
vendor/bin/hw/android.hardware.drm@1.0-service.widevine

# Media / Codec (Exynos MFC)
vendor/lib64/hw/media.exynos5.so
vendor/lib64/libOMX.Exynos.AVC.Decoder.so
vendor/lib64/libOMX.Exynos.AVC.Encoder.so
vendor/lib64/libOMX.Exynos.HEVC.Decoder.so
vendor/lib64/libOMX.Exynos.HEVC.Encoder.so
vendor/lib64/libOMX.Exynos.VP9.Decoder.so
vendor/lib64/libOMX.Exynos.MPEG4.Decoder.so
vendor/lib64/libOMX.Exynos.MPEG4.Encoder.so
vendor/lib64/libMcTunnel.so
vendor/lib/hw/media.exynos5.so
vendor/lib/libOMX.Exynos.AVC.Decoder.so
vendor/lib/libOMX.Exynos.AVC.Encoder.so
vendor/lib/libOMX.Exynos.HEVC.Decoder.so
vendor/lib/libOMX.Exynos.HEVC.Encoder.so
vendor/lib/libOMX.Exynos.VP9.Decoder.so
vendor/lib/libOMX.Exynos.MPEG4.Decoder.so
vendor/lib/libOMX.Exynos.MPEG4.Encoder.so
vendor/lib/libMcTunnel.so

# Bluetooth
# VERIFY: bluetooth.exynos5.so may not exist on Exynos 7885
vendor/lib64/hw/bluetooth.exynos5.so
vendor/lib64/libbt-vendor.so
vendor/lib64/libbt-utils.so
# VERIFY: bluetooth.exynos5.so may not exist on Exynos 7885
vendor/lib/hw/bluetooth.exynos5.so
vendor/lib/libbt-vendor.so
vendor/lib/libbt-utils.so

# WiFi
# VERIFY: wifi.exynos5.so may not exist on Exynos 7885
vendor/lib64/hw/wifi.exynos5.so
vendor/lib64/libwifi-hal.so
vendor/lib64/libwpa_client.so
# VERIFY: wifi.exynos5.so may not exist on Exynos 7885
vendor/lib/hw/wifi.exynos5.so
vendor/lib/libwifi-hal.so
vendor/lib/libwpa_client.so
vendor/firmware/wlan/cfg80211.bin

# Lights / Vibrator
vendor/lib64/hw/lights.exynos5.so
vendor/lib64/hw/vibrator.exynos5.so
vendor/lib/hw/lights.exynos5.so
vendor/lib/hw/vibrator.exynos5.so

# Health / Battery
# VERIFY: health.exynos5.so may not exist on Exynos 7885
vendor/lib64/hw/health.exynos5.so
vendor/lib64/libhealthhal.so
# VERIFY: health.exynos5.so may not exist on Exynos 7885
vendor/lib/hw/health.exynos5.so
vendor/lib/libhealthhal.so

# Configs / Permissions
vendor/etc/permissions/privapp-permissions-com.samsung.android.app.camera.xml
vendor/etc/permissions/privapp-permissions-com.samsung.android.app.spage.xml
vendor/etc/permissions/com.samsung.android.feature.cover.xml
vendor/etc/permissions/com.samsung.android.feature.fingerprint.xml
vendor/etc/permissions/com.samsung.android.feature.nfc.xml
vendor/etc/permissions/com.samsung.android.feature.wallet.xml
vendor/etc/permissions/privapp-permissions-hotwordenrollment.xml
vendor/etc/permissions/privapp-permissions-hotwordenrollmentokgoogle.xml
vendor/etc/permissions/privapp-permissions-sec-ril.xml
vendor/etc/permissions/privapp-permissions-com.samsung.android.looks.xml

# Seccomp / SELinux
vendor/etc/seccomp_policy/mediacodec.policy
vendor/etc/seccomp_policy/mediaextractor.policy
vendor/etc/seccomp_policy/audio.policy
vendor/etc/seccomp_policy/camera.policy
vendor/etc/seccomp_policy/gps.policy

# Firmware (kept in vendor/firmware)
vendor/firmware/mfc_fw.bin
vendor/firmware/mfc_fw_l.bin
vendor/firmware/vpu_fw.bin
vendor/firmware/cpp_fw.bin
vendor/firmware/isp_fw.bin
vendor/firmware/pmic_fw.bin
EOF

log "Reference list written to ${OUTDIR}/proprietary-files.txt"

# 4. Extract files that exist on device
log "--- Extracting Blobs from Device ---"
EXTRACTED=0
MISSING=0

while IFS= read -r line; do
  # Skip comments and empty lines
  [[ -z "${line}" || "${line}" =~ ^# ]] && continue

  src="/${line}"
  dst="${OUTDIR}/${line}"
  mkdir -p "$(dirname "${dst}")"

  if su -c "test -f ${src}"; then
    run "su -c 'cp ${src} ${dst}'"
    EXTRACTED=$((EXTRACTED + 1))
  else
    log "MISSING: ${src}"
    MISSING=$((MISSING + 1))
  fi
done < "${OUTDIR}/proprietary-files.txt"

log "Extracted: ${EXTRACTED}, Missing: ${MISSING}"

# 5. Also extract any additional files found in /vendor that might be needed
log "--- Scanning for Additional Vendor Files ---"
su -c "find /vendor -type f \( -name '*.so' -o -name '*.fw' -o -name '*.bin' -o -name '*.conf' -o -name '*.xml' \) 2>/dev/null" | \
while IFS= read -r f; do
  rel="${f#/vendor/}"
  if ! grep -q "^vendor/${rel}$" "${OUTDIR}/proprietary-files.txt" 2>/dev/null; then
    dst="${OUTDIR}/vendor/${rel}"
    mkdir -p "$(dirname "${dst}")"
    run "su -c 'cp ${f} ${dst}'"
    echo "vendor/${rel}" >> "${OUTDIR}/proprietary-files-additional.txt"
  fi
done

# 6. Generate setup-makefiles.sh compatible extract script
log "--- Generating extract-vendor.sh for Build ---"
cat > "${OUTDIR}/extract-vendor.sh" << 'EOF'
#!/bin/bash
# Auto-generated vendor blob extractor for build-time use
# Run in build tree: ./extract-vendor.sh

set -euo pipefail

DEVICE=a7y18lte
VENDOR=samsung
MY_DIR="${BASH_SOURCE%/*}"
if [[ ! -d "${MY_DIR}" ]]; then MY_DIR="${PWD}"; fi

ANDROID_ROOT="${MY_DIR}/../../.."
HELPER="${ANDROID_ROOT}/tools/extract-utils/extract_utils.sh"

if [[ ! -f "${HELPER}" ]]; then
  echo "ERROR: extract_utils.sh not found. Run from device tree."
  exit 1
fi

source "${HELPER}"

# Initialize
setup_vendor "${DEVICE}" "${VENDOR}" "${ANDROID_ROOT}"

# Extract from proprietary-files.txt
extract "${MY_DIR}/proprietary-files.txt" "${SRC}"

# Additional files
if [[ -f "${MY_DIR}/proprietary-files-additional.txt" ]]; then
  extract "${MY_DIR}/proprietary-files-additional.txt" "${SRC}"
fi

write_makefiles "${MY_DIR}/proprietary-files.txt"
EOF
chmod +x "${OUTDIR}/extract-vendor.sh"

# 7. Create vendor BoardConfig.mk fragment
log "--- Generating BoardConfigVendor.mk ---"
cat > "${OUTDIR}/BoardConfigVendor.mk" << 'EOF'
# FrostByteOS a7y18lte vendor BoardConfig fragment
# Include from device/samsung/a7y18lte/BoardConfig.mk

# Vendor blobs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_VENDOR := vendor

# Proprietary files
VENDOR_PATH := vendor/samsung/exynos7885-common

# SELinux
BOARD_SEPOLICY_DIRS += $(VENDOR_PATH)/sepolicy
BOARD_SEPOLICY_DIRS += device/samsung/exynos7885-common/sepolicy/vendor

# VNDK
BOARD_VNDK_VERSION := current

# Treble
PRODUCT_FULL_TREBLE_OVERRIDE := true
BOARD_VNDK_RUNTIME_DISABLE := false

# Vendor security patch
VENDOR_SECURITY_PATCH := 2023-11-01

# Properties
TARGET_VENDOR_PROP += $(VENDOR_PATH)/vendor.prop
EOF

# 8. Package for transfer
log "--- Packaging ---"
run "tar -czf ${OUTDIR}.tar.gz -C $(dirname ${OUTDIR}) $(basename ${OUTDIR})"
log "Archive: ${OUTDIR}.tar.gz"
log "Size: $(du -h ${OUTDIR}.tar.gz | cut -f1)"

log "=== Extraction Complete ==="
log "Transfer to build machine: adb pull ${OUTDIR}.tar.gz ."
log "Then: tar -xzf $(basename ${OUTDIR}.tar.gz) && cp -r $(basename ${OUTDIR})/vendor/* vendor/samsung/exynos7885-common/"