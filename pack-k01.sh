#!/usr/bin/env bash
# Run after Android 9 has staged the recovery files. Never modify the source ramdisk.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
top=$(cd "$here/../../.." && pwd)
out=$(realpath "${OUT_DIR:-$top/out}")
python3 "$here/install-kernel.py" "$here/prebuilt/Image.gz-dtb"
product=$out/target/product/k01
bin=$out/host/linux-x86/bin
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -a "$product/recovery/root" "$tmp/root"
cp "$here/init.recovery.usb.rc" "$tmp/root/"
sed -i '/^service adbd /a\    seclabel u:r:adbd:s0' "$tmp/root/init.rc"
cp "$here/recovery.fstab" "$tmp/root/etc/recovery.fstab"
cd "$tmp/root"
# Incremental theme switches may leave placeholders and stale resources.
version=$(awk '$2 == "TW_THEME_VERSION" {print $3}' "$top/bootable/recovery/variables.h")
[[ $version =~ ^[0-9]+$ ]]
grep -q 'name="watch.xml"' twres/ui.xml
test -s twres/watch.xml
# The upstream watch Change TWRP Folder cancel button refers to a portrait-only style.
sed -i 's/style="main_button_half_width_low"/style="main_button_half_height"/g' twres/watch.xml
sed -i "s/{themeversion}/$version/g" twres/{ui,splash}.xml
rm -f twres/{portrait,landscape}.xml sbin/libtwrpmtp-ffs.so
readelf -d sbin/recovery | grep 'libtwrpmtp-legacy.so' >/dev/null
rm -rf sbin/etc/terminfo sbin/bash sbin/nano sbin/charger sbin/me.twrp.twrpapp.apk sbin/privapp-permissions-twrpapp.xml
rm -f init.recovery.nano.rc
# Remove DWARF and embedded debug symbols without touching the runtime symbol table.
strip="$top/prebuilts/gcc/linux-x86/aarch64/aarch64-linux-android-4.9/bin/aarch64-linux-android-strip"
for file in init sbin/*; do
    if [[ -f "$file" && ! -L "$file" ]] && LC_ALL=C file "$file" | grep -q 'ELF 64-bit.*aarch64'; then
        "$strip" --strip-debug --remove-section=.gnu_debugdata "$file"
    fi
done
for file in init sbin/recovery sbin/adbd sbin/sh sbin/linker64; do test -x "$file"; done
if [[ ${K01_BOOTLOG:-0} == 1 ]]; then
    mv init init.real
    "${strip%strip}gcc" -nostdlib -static -fno-stack-protector -Os -s -Wl,-e,_start "$here/bootlog.c" -std=gnu99 -o init
    chmod 0750 init
fi
"$bin/mkbootfs" "$tmp/root" | gzip -n -9 > "$tmp/ramdisk.gz"
"$bin/mkbootimg" --kernel "$here/prebuilt/Image.gz-dtb" --ramdisk "$tmp/ramdisk.gz" \
    --cmdline 'bootopt=64S3,32N2,64N2 androidboot.hardware=mt6735 buildvariant=eng' \
    --base 0x40000000 --pagesize 2048 --kernel_offset 0x00080000 \
    --ramdisk_offset 0x04000000 --second_offset 0x00f00000 --tags_offset 0x0e000000 \
    --board 1526524902 --output "$tmp/recovery.img"
size=$(stat -c %s "$tmp/recovery.img")
echo "$size / 16777216 bytes"
test "$size" -le 16777216
cp "$tmp/recovery.img" "$product/twrp-k01.img"
sha256sum "$product/twrp-k01.img"
