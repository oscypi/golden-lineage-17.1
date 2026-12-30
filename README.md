# LineageOS 17.1 (Android 10 Go) for Samsung Galaxy S3 mini (GT-I8190, `golden`)

Unofficial, ultra-lightweight **LineageOS 17.1 (Android 10)** build and source patches for the **Samsung Galaxy S3 mini (GT-I8190, non-NFC)**.

> **Disclaimer:** Flash at your own risk. Always make a full TWRP backup before flashing.

## Highlights
- **Android 10 Go profile** (`go_defaults.mk`, `ro.config.low_ram=true`) + LineageOS `common_mini_phone.mk`
- **No GApps** (clean, lightweight system)
- **Fits stock `/system` partition** with ~325 MB free (~857 MB used out of 1.2 GB — no repartitioning needed)
- **384 MB LZ4 zRAM** + tuned LMK & `interactive` CPU governor for 1 GB RAM
- **Flattened APEX** (`TARGET_FLATTEN_APEX := true`) for Linux 3.0.101 kernel compatibility
- **AOT `speed` compilation** for installed apps (`dalvik.vm.usejit=false` due to missing `memfd_create` on Linux 3.0)
- **Slim locales:** English (`en_US`) & Polish (`pl_PL`) to save ~100 MB+ on `/system`
- **Smooth display tuning:** `persist.golden.fb_sync=0` & `persist.golden.fb_wait=8` (cuts frame time nearly in half on Mali-400)

## Status

| Feature | Status | Notes |
|---|---|---|
| Boot & UI | Working | Boots cleanly in ~65s, Android Go low-RAM mode |
| Display & Touch | Working | 480×800 @ 60 Hz (`hwcomposer.golden`), no green stripes or tearing |
| Power button Sleep / Wake | Working | Fixed `SystemSuspend` earlysuspend race so screen stays awake on wake |
| Brightness slider | Working | Hardware backlight control via `/sys/class/backlight/panel/brightness` |
| Wi-Fi & Internet | Working | 2.4 GHz (WPA2 / WPA2-WPA3 mixed); fixed `ClientModeImpl` zero-MAC overwrite |
| Bluetooth | Working | Turns on with valid MAC address |
| Audio | Working | `U8500-card`, `audioserver`, `admsrv`, `audio.primary.wrapper` |
| Cameras (Rear & Front) | Working | Both rear & front cameras detected via legacy HAL1 |
| Sensors | Working | Accelerometer, gyroscope, compass, proximity, gravity, rotation vector |
| Vibrator & Battery/Charging | Working | |
| USB & ADB | Working | Legacy `f_adb` gadget support |
| GPS / GNSS | Untested | Only `fused` provider active by default |
| SIM / Mobile Network (RIL) | Disabled | Wi-Fi-only build (`ro.radio.noril=yes`) |
| SELinux | Permissive | Required for legacy Android 4.1.2 blobs on Linux 3.0 kernel |

## Download

Grab the flashable ZIP from the **[Releases](../../releases)** page and verify it against `SHA256SUMS.txt`.

## Installation (TWRP)

1. Make sure you have **TWRP** installed for `golden` (GT-I8190).
2. Make a full backup in TWRP.
3. **Wipe → Advanced Wipe:** `Dalvik / ART Cache`, `Cache`, `System`, `Data`.
4. **Install** `lineage-17.1-20261229-UNOFFICIAL-golden.zip`.
5. **Reboot System** (first boot takes ~1–2 minutes).

> **Tip:** For the smoothest experience on 1 GB RAM / Mali-400, consider using a lightweight launcher (e.g. Fossify Launcher) and setting video playback resolution to 480p in apps like NewPipe.

## Building from Source

Requires Linux (tested on Arch/CachyOS), ~250 GB free disk space, and 16+ GB RAM.

```bash
mkdir -p ~/android/lineage-17.1 && cd ~/android/lineage-17.1
repo init -u https://github.com/LineageOS/android.git -b lineage-17.1 --depth=1 --git-lfs

mkdir -p .repo/local_manifests
cp /path/to/golden-lineage-17.1/local_manifests/golden.xml .repo/local_manifests/golden.xml

repo sync -c -j3 --no-tags --no-clone-bundle --force-sync --retry-fetches=5

# Apply all 14 golden LineageOS 17.1 patches & updated hardware/u8500
bash /path/to/golden-lineage-17.1/apply_patches.sh

# Build
export LC_ALL=C ALLOW_MISSING_DEPENDENCIES=true
export MKE2FS_CONFIG="$PWD/external/e2fsprogs/misc/mke2fs.conf.in"
source build/envsetup.sh
lunch lineage_golden-userdebug
mka bacon
```

## Key Fixes Included in `patches/`
- `system/core`: `first_stage_mount.cpp` matches kernel block names (`mmcblk0pNN`), legacy `f_adb` USB transport, `VectorImpl` shims for Samsung audio blobs, STE pixel formats, `crash_dump` `SIGSTOP` handling
- `system/hardware/interfaces`: `SystemSuspend.cpp` always tracks `mSuspendCounter` so `autosuspendThread` doesn't race and turn off the display on `earlysuspend` kernels
- `frameworks/opt/net/wifi`: `ClientModeImpl.java` ignores invalid `00:00:00:00:00:00` factory MAC from legacy `bcmdhd` so `wlan0` keeps its real hardware MAC
- `frameworks/base`: `PowerManagerService` writes `"on"` to `/sys/power/state` after `disableAutoSuspend()`, disables ColorFade, handles missing `trace_marker`
- `frameworks/native` & `frameworks/av`: Mali-400 ES2 context fallback, BGRA framebuffer format, in-process HWC composer, OMX/CameraSource `IMemory::pointer()` compatibility
- `device/samsung/golden`: Android 10 Go configuration (`common_mini_phone.mk` + `go_defaults.mk`), VINTF `manifest.xml` (audio 2.0, wifi 1.3, supplicant 1.2, hostapd 1.1), flattened APEX, `TARGET_SYSTEM_PROP` fix, bloatware debloat in `golden_tune.sh`

## Credits
- **LineageOS** team
- **[dpdlol11-design](https://github.com/dpdlol11-design)** — `golden` kernel (`r-golden`), device tree (`lineage-18.1-golden` / `lineage-16.0-golden`), and U8500 patches that this Android 10 port is based on
- **[oguzbakir](https://github.com/oguzbakir)** — `vendor/samsung/golden` blobs & `hardware/u8500`
- **[3liteking148](https://github.com/3liteking148)** & the NovaThor / Galaxy S3 mini community
