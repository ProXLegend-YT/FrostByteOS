# FrostByteOS — Phone-Only Development Workflow

**Target:** Samsung Galaxy A7 (2018) SM-A750F / `a7y18lte`  
**Constraints:** No PC, no budget for servers — only Termux on device + GitHub Actions (free)  
**Last updated:** 2026-10-30

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    YOUR PHONE (Termux)                       │
│  ┌─────────────┐  ┌──────────────┐  ┌────────────────────┐  │
│  │ Diagnostics │  │ Extract      │  │ Git (push/pull)    │  │
│  │ (diagnose.sh)│  │ Blobs        │  │ (repo sync not     │  │
│  │             │  │ (extract_    │  │  possible - 7GB    │  │
│  │ - getprop   │  │  blobs.sh)   │  │  RAM limit)        │  │
│  │ - getevent  │  │              │  │                    │  │
│  │ - dumpsys   │  │ - su + mount │  │                    │  │
│  │ - logcat    │  │   /vendor    │  │                    │  │
│  └─────────────┘  └──────────────┘  └────────────────────┘  │
└──────────────────────────┬──────────────────────────────────┘
                           │ adb push / GitHub
                           ▼
┌─────────────────────────────────────────────────────────────┐
│              GITHUB ACTIONS (ubuntu-latest)                  │
│  ┌─────────────┐  ┌──────────────┐  ┌────────────────────┐  │
│  │ Repo Sync   │  │ Build        │  │ Artifacts          │  │
│  │ (shallow,   │  │ (2 jobs,     │  │ (ZIP, recovery,    │  │
│  │  4GB cache) │  │  4GB ccache) │  │  checksums, logs)  │  │
│  │             │  │              │  │                    │  │
│  │ - 7GB RAM   │  │ - 350 min    │  │ - 30 day retention │  │
│  │ - 14GB SSD  │  │   timeout    │  │                    │  │
│  └─────────────┘  └──────────────┘  └────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

---

## Phase 0: One-Time Setup (on Phone)

### 1. Install Termux (F-Droid/GitHub, NOT Play Store)
```bash
# In Termux
pkg update && pkg upgrade -y
pkg install -y git git-lfs openssh termux-api
termux-setup-storage
```

### 2. Clone This Repository
```bash
cd ~
git clone https://github.com/ProXLegend-YT/FrostByteOS.git frostbyteos-work
cd frostbyteos-work
```

### 3. Install Root (Magisk)
- Install Magisk Manager APK
- Patch boot image, flash via Odin/Heimdall (one-time PC needed) OR use TWRP
- Enable "Zygisk" and "Enforce DenyList" for SafetyNet
- Verify: `su -c whoami` → `root`

### 4. Configure Git
```bash
git config --global user.name "YourName"
git config --global user.email "your@email.com"
# Optional: GitHub CLI for PRs
pkg install gh
gh auth login
```

---

## Phase 1: Baseline Diagnostics (Run Once)

```bash
cd ~/frostbyteos-work
chmod +x scripts/diagnose.sh
./scripts/diagnose.sh
```

**Output:** `~/frostbyteos-diagnostics/YYYYMMDD-HHMMSS/`
- `diagnose.log` — Full output
- `touch_events.log` — Touch latency samples
- `logcat_errors.log` — Recent errors/warnings
- `nfc_logs.log` — NFC crash logs

**Review on device:** `less ~/frostbyteos-diagnostics/.../diagnose.log`

**Transfer to GitHub:** Create issue with key findings, or push diagnostic summary.

---

## Phase 2: Extract Vendor Blobs (Run Once Per Firmware)

```bash
cd ~/frostbyteos-work
chmod +x scripts/extract_blobs.sh
./scripts/extract_blobs.sh
```

**Output:** `~/frostbyteos-vendor/YYYYMMDD-HHMMSS.tar.gz`

**Transfer to GitHub Actions:**
```bash
# Option A: Upload to GitHub Release (manual)
# 1. Go to GitHub repo → Releases → Create new release
# 2. Attach the .tar.gz
# 3. Tag: vendor-blobs-YYYYMMDD

# Option B: Use a file host (tmpfiles.org, transfer.sh, etc.)
# curl --upload-file frostbyteos-vendor-*.tar.gz https://transfer.sh/frostbyteos-vendor.tar.gz
```

---

## Phase 3: Trigger Cloud Build (GitHub Actions)

### Via GitHub Web UI:
1. Go to **Actions** tab → **Build FrostByteOS** workflow
2. Click **Run workflow**
3. Select:
   - `build_type`: `userdebug` (recommended) or `eng`
   - `clean_build`: `false` (use ccache)
   - `upload_artifacts`: `true`
4. Click **Run workflow**

### Via GitHub CLI (Termux):
```bash
gh workflow run "Build FrostByteOS (a7y18lte)" \
  -f build_type=userdebug \
  -f clean_build=false \
  -f upload_artifacts=true
```

### Monitor Build:
```bash
gh run watch  # Follow latest run
# Or check specific run:
gh run view <RUN_ID> --log
```

---

## Phase 4: Download & Flash (If Build Succeeds)

### Download Artifacts:
```bash
# List artifacts
gh run list --workflow="Build FrostByteOS (a7y18lte)" --limit 5

# Download latest successful build
gh run download <RUN_ID> -D ~/frostbyteos-builds/
```

### Verify Checksums:
```bash
cd ~/frostbyteos-builds/FrostByteOS-*/
sha256sum -c *.sha256
```

### Flash via TWRP (Requires Unlocked Bootloader):
```bash
# Boot to TWRP (Power + Vol Up + Bixby)
# In TWRP: Wipe → Format Data → type "yes"
# Install → Select ZIP → Swipe to flash
# Reboot → System
```

**⚠️ WARNING:** Flashing can brick your device. Only proceed after:
- ✅ Exact model verified (SM-A750F)
- ✅ Bootloader unlocked
- ✅ TWRP 3.7+ installed for a7y18lte
- ✅ Full backup of data made
- ✅ Rollback plan documented (stock firmware + Odin)

---

## Daily Development Loop

```mermaid
graph LR
    A[Edit code/docs in Termux] --> B[git commit & push]
    B --> C[GitHub Actions builds]
    C --> D{Build passes?}
    D -->|Yes| E[Download & test]
    D -->|No| F[Read logs in Termux]
    F --> A
    E --> G[Run diagnostics]
    G --> A
```

### Quick Commands (Termux Aliases)

Add to `~/.bashrc` or `~/.zshrc`:

```bash
alias fb='cd ~/frostbyteos-work'
alias fbdiag='~/frostbyteos-work/scripts/diagnose.sh'
alias fbblobs='~/frostbyteos-work/scripts/extract_blobs.sh'
alias fblog='gh run view --log'
alias fbd='gh run download'
alias fbwatch='gh run watch'
```

---

## GitHub Actions Resource Budget (ubuntu-latest)

| Resource | Limit | Our Usage | Notes |
|----------|-------|-----------|-------|
| RAM | 7 GB | ~5 GB peak | 2 jobs × 2GB + system |
| Disk | 14 GB | ~10 GB | Sources ~6GB, out ~3GB, ccache ~4GB |
| CPU | 2 vCPU | 2 jobs | `MAKEFLAGS="-j2"` |
| Time | 360 min | 350 min | 10 min buffer |
| Network | Unlimited | ~5 GB | Repo sync + downloads |

**Optimizations applied:**
- `--depth=1` shallow clone
- `MAKEFLAGS="-j2"` (not -j4 or -j8)
- `CCACHE_SIZE=4G` with compression
- Aggressive pre-build disk cleanup
- No emulator, no tests in CI

---

## Troubleshooting Quick Reference

| Problem | Diagnosis | Fix |
|---------|-----------|-----|
| Build OOM | `ccache -s` shows low hit rate | Increase `CCACHE_SIZE`, reduce `-j` |
| Disk full | `df -h /` in workflow log | Add more `rm -rf` in cleanup steps |
| Timeout | Build > 350 min | Reduce scope, use `eng` build |
| Vendor blobs missing | `steps.vendor_check` fails | Upload blobs, fix download URL |
| Sync fails | Network/rate limit | Increase `REPO_SYNC_JOBS`, retry |
| `repo init` fails | LFS not installed | `pkg install git-lfs` in deps step |

---

## Key Files Reference

| File | Purpose |
|------|---------|
| `scripts/diagnose.sh` | On-device baseline diagnostics |
| `scripts/extract_blobs.sh` | Extract vendor blobs from device |
| `scripts/local_manifest.xml` | Repo sync sources for a7y18lte |
| `.github/workflows/build.yml` | GitHub Actions build pipeline |
| `docs/device/target.md` | Verified device profile & sources |
| `docs/build/vendor-blobs.md` | Detailed blob extraction guide |

---

## Support Channels

| Channel | Purpose |
|---------|---------|
| GitHub Issues | Bug reports, feature requests |
| GitHub Discussions | Questions, help |
| Telegram: @exynos7885oss | Upstream maintainer community |
| XDA: A2L5E0X1 thread | Current build discussion |

---

## Safety Checklist (Before Any Flash)

- [ ] Exact model: `getprop ro.product.model` → `SM-A750F`
- [ ] Bootloader unlocked (shows warning screen on boot)
- [ ] TWRP 3.7+ for a7y18lte installed
- [ ] Stock firmware downloaded for rollback (SamFW, Frija)
- [ ] Odin/Heimdall available on backup PC (or friend's)
- [ ] Important data backed up (photos, contacts, 2FA codes)
- [ ] Build SHA-256 matches GitHub Actions artifact
- [ ] Read `docs/releases/installation.md` (when created)

---

*This workflow is designed for zero-cost, phone-only Android ROM development. It leverages GitHub's free CI for the heavy lifting while keeping diagnostics and blob extraction on-device.*