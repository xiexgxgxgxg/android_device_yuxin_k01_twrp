# YUXIN K01 TWRP 3.7.0_9

Use the Android 9 TWRP tree with TeamWin recovery 33959d67 and its legacy MTP option. Check out this repository at device/yuxin/k01. Build the ARM64 kernel from xiexgxgxgxg/android_kernel_yuxin_k01, branch lineage-18.1, tested at abf59b24. With GCC 4.9 and Python 2 available, run the kernel repository's build-k01-recovery.sh with an absolute output directory.

From the Android tree run

    device/yuxin/k01/install-kernel.py /absolute/kernel-out/arch/arm64/boot/Image.gz-dtb
    source build/envsetup.sh
    lunch omni_k01-eng
    m recoveryimage

The Android 9 recovery init must provide the set_permissive service used in this build. The packaged boot image is limited to 16 MiB. For optional diagnostic repacking set K01_BOOTLOG=1 and OUT_DIR when invoking pack-k01.sh. This records boot messages to /cache/k01-bootlog and is off by default.

Tested on K01 with 240×320 ST7796S, FT6x36, 3.18.140+, and FAT microSD. Verified touch, legacy MTP read/write on both stores, ZIP install from RAM and adb sideload, adb reboot to Android and back, and raw Boot/Recovery backups against partition hashes. Formatting, restoring and encrypted data were not tested. Never flash to boot or preloader.
