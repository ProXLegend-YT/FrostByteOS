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
echo "Device: $(getprop ro.product.model 2>/dev/null || echo 'unknown')"
echo "Codename: $(getprop ro.product.device 2>/dev/null || echo 'unknown')"
echo "Repo dir: ${REPO_DIR}"

if [[ ! -d "${REPO_DIR}" ]]; then
  echo ""
  echo "Repository not found. Cloning..."
  git clone https://github.com/ProXLegend-YT/FrostByteOS.git "${REPO_DIR}"
fi

cd "${REPO_DIR}"

echo ""
echo "=== Available Commands ==="
echo "1. Diagnostics (baseline):"
echo "   ./scripts/diagnose.sh"
echo ""
echo "2. Extract Vendor Blobs (requires root):"
echo "   ./scripts/extract_blobs.sh"
echo ""
echo "3. Trigger GitHub Actions Build:"
echo "   gh workflow run \"Build FrostByteOS (a7y18lte)\" -f build_type=userdebug"
echo ""
echo "4. Monitor Build:"
echo "   gh run watch"
echo ""
echo "5. Download Successful Build:"
echo "   gh run download <RUN_ID> -D ~/frostbyteos-builds/"
echo ""
echo "6. View Documentation:"
echo "   less docs/phone-only-workflow.md"
echo "   less docs/device/target.md"
echo "   less docs/build/vendor-blobs.md"
echo ""

# Show current git status
echo "=== Git Status ==="
git status --short

# Show latest workflow run
echo ""
echo "=== Latest GitHub Actions Runs ==="
gh run list --workflow="Build FrostByteOS (a7y18lte)" --limit 3 2>/dev/null || echo "GitHub CLI not authenticated. Run: gh auth login"

echo ""
echo "=== Next Steps ==="
echo "1. Run diagnostics: ./scripts/diagnose.sh"
echo "2. Extract blobs:   ./scripts/extract_blobs.sh (needs root)"
echo "3. Upload blobs to GitHub Release or file host"
echo "4. Trigger build via GitHub Actions web UI or: gh workflow run ..."
echo "5. Monitor: gh run watch"
EOF
chmod +x "${REPO_DIR}/scripts/quickstart.sh"