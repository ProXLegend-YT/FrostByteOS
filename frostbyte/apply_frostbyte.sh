#!/usr/bin/env bash
# FrostByteOS — Apply device, performance, media, and visual enhancements
# Run inside the synced LineageOS 18.1 source tree root (e.g. ~/android/lineage)
# Usage: bash /path/to/FrostByteOS/frostbyte/apply_frostbyte.sh [LINEAGE_ROOT]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LINEAGE_ROOT="${1:-$(pwd)}"

DEVICE_DIR="${LINEAGE_ROOT}/device/samsung/a7y18lte"
COMMON_DIR="${LINEAGE_ROOT}/device/samsung/exynos7885-common"

echo "=== FrostByteOS Enhancement Patcher ==="
echo "Patch source : ${SCRIPT_DIR}"
echo "Lineage root : ${LINEAGE_ROOT}"

for req in "${DEVICE_DIR}/device.mk" "${DEVICE_DIR}/BoardConfig.mk" "${COMMON_DIR}/exynos7885.mk" "${COMMON_DIR}/BoardConfigCommon.mk"; do
  if [[ ! -f "${req}" ]]; then
    echo "ERROR: Missing required tree file: ${req}"
    exit 1
  fi
done

# ---------------------------------------------------------------------------
# 1. TWRP Non-Dynamic Partition Safety Guard
# ---------------------------------------------------------------------------
echo "--- Verifying TWRP non-dynamic partition compatibility ---"
if grep -qE 'PRODUCT_USE_DYNAMIC_PARTITIONS\s*:=\s*true' "${COMMON_DIR}/exynos7885.mk" "${DEVICE_DIR}/device.mk"; then
  echo "ERROR: PRODUCT_USE_DYNAMIC_PARTITIONS is enabled! Aborting to prevent TWRP bootloop."
  exit 1
fi

if [[ -f "${COMMON_DIR}/releasetools/releasetools.py" ]] && grep -q 'ro.twrp.boot' "${COMMON_DIR}/releasetools/releasetools.py"; then
  echo "ERROR: releasetools.py contains TWRP abort check! Aborting."
  exit 1
fi
echo "OK: Standard non-dynamic partition layout confirmed (TWRP compatible)"

# ---------------------------------------------------------------------------
# 2. Fix PowerHAL configuration (cpu6 BIG cluster + GPU/MIF/DMA latency)
# ---------------------------------------------------------------------------
echo "--- Updating Exynos 7885 PowerHAL config (powerhint.json) ---"
cp "${SCRIPT_DIR}/configs/powerhint.json" "${COMMON_DIR}/configs/power/powerhint.json"

# ---------------------------------------------------------------------------
# 3. Enable 1.5 GB ZRAM swap in fstab + init (fixes 0 swap / RAM thrashing)
# ---------------------------------------------------------------------------
echo "--- Enabling 1.5 GB ZRAM swap ---"
FSTAB="${COMMON_DIR}/configs/init/fstab.exynos7885"
if ! grep -q '/dev/block/zram0' "${FSTAB}"; then
  cat >> "${FSTAB}" << 'EOF'

# FrostByteOS ZRAM (1.5 GB compressed swap for 4 GB RAM)
/dev/block/zram0                                        none        swap    defaults                                                                                        zramsize=1610612736,max_comp_streams=8
EOF
fi

INIT_RC="${COMMON_DIR}/configs/init/init.exynos7885.rc"
if ! grep -q 'swapon_all' "${INIT_RC}"; then
  python3 - "${INIT_RC}" << 'PYEOF'
import sys
path = sys.argv[1]
with open(path, 'r') as f:
    text = f.read()

mount_line = "    mount_all /vendor/etc/fstab.${ro.hardware}\n"
swapon_line = "    swapon_all /vendor/etc/fstab.${ro.hardware}\n"

if mount_line in text:
    text = text.replace(mount_line, mount_line + swapon_line, 1)
elif "on fs\n" in text:
    text = text.replace("on fs\n", "on fs\n" + swapon_line, 1)
else:
    text += "\non fs\n" + swapon_line

with open(path, 'w') as f:
    f.write(text)
PYEOF
fi

# ---------------------------------------------------------------------------
# 4. Vendor properties: SurfaceFlinger frame pacing + Codec2/media fix
# ---------------------------------------------------------------------------
echo "--- Updating vendor.prop (SurfaceFlinger + Media) ---"
VENDOR_PROP="${COMMON_DIR}/vendor.prop"
# Remove debug.stagefright.ccodec=0 (disables Codec2 on Android 11; removed upstream in newer trees)
sed -i '/^debug\.stagefright\.ccodec=0$/d' "${VENDOR_PROP}"

if ! grep -q 'debug.sf.latch_unsignaled' "${VENDOR_PROP}"; then
  echo "" >> "${VENDOR_PROP}"
  cat "${SCRIPT_DIR}/configs/vendor.prop.append" >> "${VENDOR_PROP}"
fi

# ---------------------------------------------------------------------------
# 5. Install init.frostbyte.rc, frostbyte-mode helper, and icy-blue overlay
# ---------------------------------------------------------------------------
echo "--- Installing FrostByteOS init rc, helper, and icy-blue overlay ---"
mkdir -p "${DEVICE_DIR}/frostbyte"
cp "${SCRIPT_DIR}/configs/init.frostbyte.rc" "${DEVICE_DIR}/frostbyte/init.frostbyte.rc"
cp "${SCRIPT_DIR}/bin/frostbyte-mode" "${DEVICE_DIR}/frostbyte/frostbyte-mode"
chmod 0755 "${DEVICE_DIR}/frostbyte/frostbyte-mode"

rm -rf "${DEVICE_DIR}/overlay-frostbyte"
cp -r "${SCRIPT_DIR}/overlay" "${DEVICE_DIR}/overlay-frostbyte"

DEVICE_MK="${DEVICE_DIR}/device.mk"
if ! grep -q 'FrostByteOS' "${DEVICE_MK}"; then
  cat >> "${DEVICE_MK}" << 'EOF'

# FrostByteOS enhancements (init rc, reversible mode CLI, icy-blue overlay)
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/frostbyte/init.frostbyte.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.frostbyte.rc \
    $(DEVICE_PATH)/frostbyte/frostbyte-mode:$(TARGET_COPY_OUT_VENDOR)/bin/frostbyte-mode

DEVICE_PACKAGE_OVERLAYS := $(DEVICE_PATH)/overlay-frostbyte $(DEVICE_PACKAGE_OVERLAYS)
EOF
fi

# ---------------------------------------------------------------------------
# 6. Mark build branding cleanly without altering partition/signing assumptions
# ---------------------------------------------------------------------------
echo "=== FrostByteOS Enhancements Applied Successfully ==="
