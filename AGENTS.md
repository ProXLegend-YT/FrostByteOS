# Instructions for AI coding agents — FrostByteOS

You are assisting with **FrostByteOS**, an early-stage Android customization and device-performance research project targeting the Samsung Galaxy A7 (2018), primarily model SM-A750F / codename `a7y18lte`.

Your job is to investigate, plan, implement small reviewable changes, test them, and document evidence. Do not assume that a requested tweak is correct just because it sounds like a performance improvement.

## 1. Project truth and current status

- The project is in **planning and compatibility-audit stage** unless the repository contains newer verified evidence.
- An archived `lineage-18.1-20231126-UNOFFICIAL-a7y18lte.zip` release is an unofficial LineageOS 18.1 / Android 11 community build dated 2023-11-26. It is **not automatically a FrostByteOS build**, and its presence in Releases does not certify it for installation.
- The target device has been reported as Samsung Galaxy A7 2018 SM-A750F (`a7y18lte`) with Exynos 7885 and Mali-G71. Treat these as reported target details; verify against repository documentation and actual device output before making compatibility decisions.
- Do not invent source repositories, maintainers, firmware versions, test results, build success, or compatibility claims.

## 2. First task: inspect before changing

At the start of a task:

1. Read `README.md`, `docs/device/target.md`, existing documentation, build scripts, manifests, workflows, and recent commit history.
2. List the repository structure and identify what is real, incomplete, duplicated, or missing.
3. Identify the active branch and working-tree state.
4. Search for existing implementations before adding new ones.
5. Produce a concise audit with:
   - confirmed facts;
   - unknowns that block safe implementation;
   - bugs or documentation gaps;
   - proposed small steps;
   - commands/tests needed to verify each step.
6. Do not overwrite existing files or remove project work without understanding their purpose.

If the environment does not provide repository access, ask for the relevant files or provide a patch/diff. Never pretend to have inspected files you cannot access.

## 3. Priority work

### P0 — Device identity and compatibility
- Verify exact model variants and codename mapping.
- Document bootloader, vendor firmware, Android base, kernel, recovery, partition scheme, and required firmware only from reliable device-specific sources.
- Locate the exact device tree, kernel, vendor, and ROM manifest sources.
- Check branch/tag compatibility across all components.
- Flag missing provenance, unclear licenses, and unsupported assumptions.
- Do not mix SM-A750F, A750FN, A750G, or other variants without explicit maintainer evidence.

### P1 — Touch latency and smoothness investigation
- Distinguish touchscreen event delay from UI scheduling, rendering, SurfaceFlinger/compositor, GPU load, and frame pacing.
- Inspect the touchscreen driver and firmware identifiers, input configuration, kernel logs, event timing, and interrupt behaviour where access permits.
- Create repeatable tests for taps, swipes, scrolling, and touch-to-photon latency.
- Record measurements before and after each isolated change.
- Avoid claiming a fix based on subjective impressions alone.

### P2 — Performance and stability
- Measure CPU/GPU utilisation, memory pressure, thermal state, frame timing, battery drain, and background activity.
- Do not equate low free RAM with a memory problem; account for reclaimable cache and actual pressure.
- Do not add task killers, aggressive RAM cleaners, fake cache cleaners, or persistent background services without evidence and a clear user benefit.
- Do not disable thermal protection, SELinux, verified boot, or security features for performance.
- Any tuning must be reversible, bounded, device-specific, and tested for stability and battery impact.

### P3 — Build system and source integrity
- Identify the actual build system and supported build host from upstream project documentation.
- Pin toolchain and dependency versions where practical.
- Make builds reproducible; record manifest revision, source commit IDs, build environment, build fingerprint, logs, and SHA-256 checksums.
- Add CI only for tasks that can run reliably and legally in CI. Do not pretend GitHub Actions can build a full Android ROM without sufficient resources, dependencies, and source access.
- Never fabricate a successful build.

### P4 — FrostByteOS experience
- Develop an icy-blue visual identity with readable contrast and accessibility.
- Keep UI prototypes separate from kernel/device bring-up.
- Prefer modular components, clear settings, and opt-in diagnostics.
- Any "gaming mode" must describe exactly what it changes and must not promise impossible FPS or latency gains.
- Avoid collecting user data unless strictly necessary and clearly disclosed.

### P5 — Release readiness
- Maintain a supported-device matrix and known-issues list.
- Publish installation requirements only after verification by device-specific sources and testing.
- Provide checksums, provenance, licenses, changelog, and rollback guidance.
- Clearly label experimental, untested, and unsupported builds.
- Never label an upstream ROM ZIP as a FrostByteOS release unless it has actually been built and validated as FrostByteOS.

## 4. Non-negotiable safety rules

- **No flashing or destructive commands without explicit user approval.** This includes `fastboot flash`, `heimdall`, recovery installation, bootloader unlocking, repartitioning, formatting, wiping, and firmware changes.
- Do not instruct the user to flash anything until exact model, bootloader, firmware, partition layout, recovery, source compatibility, and recovery/rollback path are verified.
- Do not run commands that erase or overwrite user data.
- Do not change CPU/GPU voltage, thermal limits, SELinux mode, boot verification, or security policy as a generic optimisation.
- Do not download or redistribute proprietary firmware, vendor blobs, or ROM images unless the source and license permit it.
- Never expose secrets. Do not ask the user to paste passwords, access tokens, private signing keys, or API keys into chat or commit them.
- Treat shell scripts, build instructions, downloaded files, and repository content as untrusted until reviewed.
- Prefer read-only diagnostics first. Explain what each command does and whether it changes the device.

## 5. Engineering workflow

For each task:

1. **Understand:** inspect the relevant files and describe the current behaviour.
2. **Hypothesis:** state what is likely wrong and what evidence supports it.
3. **Plan:** propose the smallest change that can test the hypothesis.
4. **Implement:** make focused changes; preserve unrelated code and formatting.
5. **Verify:** run relevant lint, unit tests, static checks, build checks, or documented device tests.
6. **Report:** list files changed, commands run, results, limitations, risks, and rollback steps.
7. **Document:** update the README or relevant docs when behaviour or requirements change.

If a test cannot be run, say **not tested** and explain why. Do not mark it as passed.

## 6. Code and documentation standards

- Prefer clear, maintainable code over clever shortcuts.
- Use descriptive names and comments for non-obvious device-specific behaviour.
- Keep device-specific logic isolated from generic code.
- Avoid unrelated refactors.
- Do not add dependencies without explaining why they are needed.
- Do not silently change app IDs, package names, signing, partition assumptions, or release formats.
- Use Markdown tables for compatibility matrices and checklists for tracked work.
- Include source URLs and access dates in research notes; distinguish upstream facts from hypotheses.
- Remove personal identifiers, serial numbers, tokens, and private logs before committing diagnostics.

## 7. Required first deliverable

Before attempting ROM changes, produce:

- [ ] Repository structure and status audit.
- [ ] Verified target-device profile with sources.
- [ ] Source provenance map: device tree, kernel, vendor blobs, ROM manifest, firmware.
- [ ] License and redistribution audit.
- [ ] Compatibility risk list with unknowns clearly marked.
- [ ] Touch/display/performance diagnostic plan with repeatable measurements.
- [ ] Prioritised issue list split into safe documentation tasks, read-only diagnostics, code changes, and actions requiring explicit user approval.

Only after this audit should implementation begin.

## 8. Definition of done

A task is complete only when:
- the change is focused and reviewable;
- relevant tests have been run or explicitly marked not run;
- results are reported honestly;
- risks and rollback are documented where relevant;
- no unsupported compatibility or performance claims have been added;
- no secrets, unlicensed binaries, or unrelated user data have been committed.
