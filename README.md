# FrostByteOS

**A device-focused Android customization and gaming-performance research project for the Samsung Galaxy A7 (2018).**

> **Project status: planning and compatibility audit.**
>
> The downloadable LineageOS 18.1 package linked below is an **unofficial upstream/community build**, not a FrostByteOS build. It has not been certified by this project for installation. Do not treat the release as a supported or recommended installation image.

## Target device

| Item | Target |
|---|---|
| Device | Samsung Galaxy A7 (2018) |
| Model family | SM-A750F |
| Device codename | `a7y18lte` |
| SoC | Samsung Exynos 7885 |
| GPU family | ARM Mali-G71 |
| Project target | Device-specific Android customization and diagnostics |

Exact model, bootloader, vendor firmware, partition layout, and device variant must be checked before any build or installation guidance is considered valid. Do not assume that all A750 variants are interchangeable.

## Project goals

- Investigate and improve touch responsiveness, input latency, scrolling smoothness, and frame pacing.
- Audit display, graphics, GPU, kernel, power, and thermal behaviour using repeatable measurements.
- Identify causes of stutter without relying on placebo tweaks or unsafe "RAM booster" claims.
- Develop a clean, responsive, icy-blue FrostByteOS interface and useful gaming/performance tools.
- Establish a reproducible build process with documented sources, licenses, dependencies, and test results.
- Keep changes modular, reviewable, reversible, and specific to the supported device.

## Current download

The repository's Releases page may contain an archived community build:

- [Browse FrostByteOS releases](https://github.com/ProXLegend-YT/FrostByteOS/releases)

If a release contains `lineage-18.1-20231126-UNOFFICIAL-a7y18lte.zip`, it should be understood as an **unofficial LineageOS 18.1 Android 11 build dated 2023-11-26**. It is provided for archival/reference purposes only unless its original maintainer's redistribution terms and this project's compatibility review explicitly say otherwise.

Before using any downloaded package:
1. Read the release notes and the original maintainer's terms.
2. Verify its SHA-256 checksum against a value published by a trusted maintainer.
3. Confirm exact device variant, bootloader, vendor firmware, recovery, and installation requirements.
4. Keep a complete backup of important data.
5. Do not flash an image merely because its filename contains `a7y18lte`.

## Development roadmap

### Phase 0 — Establish a safe baseline
- [x] Record exact model number (`SM-A750F`), device codename (`a7y18lte`), bootloader revision (`A750FXXU5CVG1`), Android version (11), kernel version (`4.4.177-g084789075b22`), and non-dynamic partition layout ([baseline-sm-a750f.md](docs/diagnostics/baseline-sm-a750f.md)).
- [x] Inventory available source repositories and their branches/tags ([target.md](docs/device/target.md)).
- [x] Identify licenses and redistribution requirements ([licenses.md](docs/compatibility/licenses.md)).
- [x] Save baseline device observations before changing anything.

### Phase 1 — Diagnose device issues
- [ ] Reproduce touch delay with a documented test procedure.
- [ ] Separate input-event latency from UI rendering, compositor, and frame-pacing delays.
- [ ] Inspect touchscreen driver, firmware, input configuration, interrupts, and kernel logs.
- [ ] Measure CPU/GPU load, memory pressure, thermal state, refresh mode, and frame timing during controlled tests.
- [ ] Compare results in a clean boot and safe mode where possible.
- [ ] Record each hypothesis, test, result, and confidence level.

### Phase 2 — Source and compatibility audit
- [ ] Locate the exact device tree, kernel source, vendor blobs, and ROM manifest used by the target build.
- [ ] Confirm that each source actually supports `a7y18lte` and the exact SM-A750F variant.
- [ ] Check branch compatibility across Android version, kernel, vendor interface, device tree, and proprietary blobs.
- [ ] Document required firmware and bootloader versions from authoritative maintainer documentation.
- [ ] Do not mix files from different A750 variants or unrelated Android releases.
- [ ] Do not publish a build until provenance and licensing are clear.

### Phase 3 — Build reproducibility
- [ ] Create a documented build environment and pinned toolchain/dependency versions.
- [ ] Add scripts only after manually documenting the build steps.
- [ ] Build in a clean environment and capture full logs.
- [ ] Record source commit IDs, manifest revision, build date, build fingerprint, and artifact checksums.
- [ ] Verify package integrity and inspect its contents before any device testing.

### Phase 4 — FrostByteOS features
- [ ] Define the visual design system (colors, typography, spacing, icons, motion, accessibility).
- [ ] Prototype the launcher/settings experience without modifying low-level device components.
- [ ] Add transparent, opt-in performance monitoring with clear explanations.
- [ ] Avoid fake "boost" features, hidden background task killing, and claims that cannot be measured.
- [ ] Make every performance change reversible and explain its trade-offs.

### Phase 5 — Testing and release
- [ ] Test boot, calls, SMS, mobile data, Wi-Fi, Bluetooth, GPS, cameras, audio, sensors, charging, sleep/wake, encryption, and recovery.
- [ ] Test touchscreen behaviour, scrolling, frame pacing, and sustained gaming under controlled conditions.
- [ ] Test thermal and battery behaviour over time.
- [ ] Publish known issues, exact supported variants, firmware requirements, checksums, and rollback guidance.
- [ ] Mark a release stable only after documented testing by maintainers.

## Quality and safety rules

- **No flashing by default.** Research, inspect, and explain first. Never flash, wipe, unlock, repartition, or alter boot/recovery/vendor firmware without explicit user approval and verified device-specific instructions.
- Never recommend a firmware, kernel, recovery, boot image, or vendor blob based only on a similar device name.
- Never claim that a build is safe, compatible, stable, or certified without evidence.
- Do not remove security controls, weaken SELinux, or disable verified boot as a generic performance tweak.
- Do not change CPU governors, voltage, thermal limits, or GPU settings without explaining risks and providing a reversible, tested method.
- Preserve user data. Warn clearly before any action that could erase data.
- Do not commit proprietary binaries, firmware, vendor blobs, or third-party ROM packages unless their licenses and redistribution permissions allow it.
- Do not store API keys, passwords, signing keys, or personal data in the repository.
- Keep experimental work on a separate branch and document how to revert it.

## Repository map

This layout is a suggested target; create directories only when they are needed.

```text
.
├── README.md
├── AGENTS.md
├── docs/
│   ├── device/
│   │   └── target.md
│   ├── diagnostics/
│   ├── compatibility/
│   ├── build/
│   └── releases/
├── scripts/
└── .github/
    └── workflows/
```

## How to contribute

1. Read [`AGENTS.md`](AGENTS.md) before making changes.
2. Read the device notes in [`docs/device/target.md`](docs/device/target.md).
3. Open an issue describing the problem, evidence, affected build, and proposed test.
4. Make one focused change per branch or pull request.
5. Include test steps, before/after results, logs (with private information removed), and rollback instructions.
6. Update documentation whenever compatibility, build, or release behaviour changes.

## Disclaimer

FrostByteOS is an independent community project and is not affiliated with Samsung or the LineageOS project. Android, LineageOS, Samsung, and other names are trademarks of their respective owners. Device modification can cause data loss or make a device unusable. You are responsible for understanding the risks and following verified instructions for your exact device.
