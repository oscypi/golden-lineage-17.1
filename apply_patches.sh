#!/bin/bash
# Apply all LineageOS 17.1 (Android 10 Go) patches for Samsung Galaxy S3 mini (GT-I8190, golden).
# Usage: run from the root of a freshly synced LineageOS 17.1 source tree (with golden.xml in .repo/local_manifests/):
#   bash /home/oscypi/android/golden-los17.1-patches/apply_patches.sh
set -e

T="$(pwd)"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
P="$SCRIPT_DIR/patches"

echo "== Replacing hardware/u8500 with updated tarball =="
rm -rf "$T/hardware/u8500"
tar -xzf "$SCRIPT_DIR/hardware-u8500-full.tar.gz" -C "$T/hardware/"

echo "== Removing Android 11 composer-impl shim =="
rm -rf "$T/device/samsung/golden/composer-impl"

for f in $(cd "$P" && find . -name 'golden-17.1.patch' | sort | sed 's|^\./||'); do
    d="$(dirname "$f")"
    echo "== Patching $d =="
    git -C "$T/$d" apply --whitespace=nowarn "$P/$f"
done

echo "== Done! Build with: =="
echo "export LC_ALL=C ALLOW_MISSING_DEPENDENCIES=true MKE2FS_CONFIG=\$PWD/external/e2fsprogs/misc/mke2fs.conf.in"
echo "source build/envsetup.sh && lunch lineage_golden-userdebug && mka bacon"
