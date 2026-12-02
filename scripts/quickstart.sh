#!/data/data/com.termux/files/usr/bin/bash
# FrostByteOS — Quick Start for Phone-Only Development
# Run in Termux on Samsung Galaxy A7 2018 (SM-A750F)

set -euo pipefail

REPO_DIR="${HOME}/frostbyteos-work"

cat << 'EOF'
╔════════════════════════════════════════════════════════════════════╗
║                    FrostByteOS Quick Start                         ║
║         Samsung Galaxy A7 2018 (SM-A750F / a7y18lte)              ║
║         Phone-only: Termux + GitHub Actions (free)                ║
╚════════════════════════════════════════════════════════════════════╝

This script guides you through the complete phone-only workflow.

EOF

# Check environment
echo "=== Environment Check ==="
echo "Termux: $(pkg list-installed termux-api 2>/dev/null | grep termux-api || echo 'NOT INSTALLED')"
echo "Git: $(git --version)"
echo "Root: $(su -c whoami 2>/dev/null || echo 'NOT ROOT')"
MODEL=$(getprop ro.product.model 2>/dev/null || echo 'unknown')
CODENAME=$(getprop ro.product.device 2>/dev/null || echo 'unknown')
echo "Device: ${MODEL}"
echo "Codename: ${CODENAME}"
echo "Repo dir: ${REPO_DIR}"

# Verify model
if [[ "${MODEL}" != "SM-A750F" ]]; then
  echo "⚠️  WARNING: Device model is ${MODEL}, expected SM-A750F"
  echo "   FrostByteOS targets SM-A750F specifically. Other variants may not work."
fi

if [[ ! -d "${REPO_DIR}" ]]; then
  echo ""
  echo "Repository not found. Cloning..."
  git clone https://github.com/ProXLegend-YT/FrostByteOS.git "${REPO_DIR}"
fi

cd "${REPO_DIR}"

echo ""
echo "=== Available Commands ==="
echo "1. Diagnostics (baseline) - READ ONLY, SAFE:"
echo "   ./scripts/diagnose.sh"
echo ""
echo "2. Extract Vendor Blobs (requires root/Magisk) - READ ONLY from /vendor:"
echo "   ./scripts/extract_blobs.sh"
echo ""
echo "3. Upload Vendor Blobs to GitHub Release:"
echo "   - Go to GitHub repo → Releases → Create new release"
echo "   - Tag: vendor-blobs-YYYYMMDD"
echo "   - Attach the generated frostbyteos-vendor-*.tar.gz"
echo ""
echo "4. Trigger GitHub Actions Build (after blobs uploaded):"
echo "   gh workflow run \"Build FrostByteOS (a7y18lte)\" -f build_type=userdebug"
echo "   OR run 'Vendor Blob Management' workflow with 'download' action first"
echo ""
echo "5. Monitor Build:"
echo "   gh run watch"
echo ""
echo "6. Download Successful Build:"
echo "   gh run download <RUN_ID> -D ~/frostbyteos-builds/"
echo ""
echo "7. Verify & Flash (ONLY after backup & rollback ready):"
echo "   sha256sum -c *.sha256"
echo "   Flash via TWRP (see docs/releases/installation.md)"
echo ""
echo "8. Post-Flash Testing:"
echo "   ./scripts/diagnose.sh (compare with baseline)"
echo "   frostbyte-mode status/gaming/balanced"
echo ""

# Show current git status
echo "=== Git Status ==="
git status --short

# Show latest workflow run
echo ""
echo "=== Latest GitHub Actions Runs ==="
gh run list --workflow="Build FrostByteOS (a7y18lte)" --limit 3 2>/dev/null || echo "GitHub CLI not authenticated. Run: gh auth login"

echo ""
echo "=== Next Steps (in order) ==="
echo "1. Run diagnostics:     ./scripts/diagnose.sh"
echo "2. Extract blobs:       ./scripts/extract_blobs.sh (needs root)"
echo "3. Upload blobs:        GitHub Release with tag 'vendor-blobs-YYYYMMDD'"
echo "4. Download blobs:      Run 'Vendor Blob Management' workflow → 'download'"
echo "5. Trigger build:       gh workflow run \"Build FrostByteOS (a7y18lte)\""
echo "6. Monitor:             gh run watch"
echo "7. Download & verify:   gh run download <RUN_ID> && sha256sum -c *.sha256"
echo "8. Flash (with backup): See docs/releases/installation.md"