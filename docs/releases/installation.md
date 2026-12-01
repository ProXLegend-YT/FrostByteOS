# FrostByteOS — TWRP Installation & Rollback Guide

> **WARNING:** Do **not** flash any image until you verify SHA-256 checksums, confirm exact model (`SM-A750F`), and back up your current ROM + EFS in TWRP.

## Why FrostByteOS Targets the Non-Dynamic Partition Base

Newer 2025–2026 `exynos7885-dev` device trees switched to **Retrofit Dynamic Partitions**, which reject TWRP (`ro.twrp.boot` abort) and require Lineage Recovery plus super-partition conversion. FrostByteOS stays on the **standard non-dynamic partition layout** (`SYSTEM`, `VENDOR`, `ODM`, `BOOT`, `RECOVERY`, `USERDATA`) while backporting the 2026 performance, media, ZRAM, and NFC fixes so it flashes directly in TWRP.

## Pre-Flash Checklist

1. **Verify model:** `getprop ro.product.model` → `SM-A750F`
2. **Verify bootloader:** Unlocked (`A750FXXU5CVG1` or matching Pie/Q Samsung bootloader)
3. **Recovery:** TWRP 3.7+ for `a7y18lte` (non-dynamic)
4. **Verify ZIP checksum:** `sha256sum -c lineage-18.1-*-a7y18lte.zip.sha256`
5. **Backup in TWRP:** Back up **Boot**, **System**, **Vendor**, **Data**, and **EFS** to microSD or OTG before flashing.

## Flashing Steps (TWRP)

1. Boot to TWRP (`Power + Vol Up` while connected/rebooting).
2. If coming from stock Samsung ROM or a different ROM base: **Wipe → Format Data** (type `yes`) and wipe Cache / Dalvik. If upgrading from `lineage-18.1-20231126-UNOFFICIAL-a7y18lte`, wipe **Cache & Dalvik** first (keep a full TWRP backup in case a clean wipe is needed).
3. **Install** → select the FrostByteOS ZIP → Swipe to confirm flash.
4. Reboot → System (first boot can take 2–5 minutes).

## Rollback / Bootloop Recovery

1. Force reboot to TWRP (`Power + Vol Down` for ~7s until screen goes black, then immediately hold `Power + Vol Up`).
2. Restore your TWRP backup (`Boot` + `System` + `Vendor` + `Data`), **or** re-flash your known-working `lineage-18.1-20231126-UNOFFICIAL-a7y18lte.zip`.
3. For full stock recovery, flash official `SM-A750F` firmware (matching binary `U5` / `A750FXXU5CVG1`) via Odin/Heimdall on a PC.
