# Build the staged ramdisk first, then pack a size-checked K01 image.
$(INSTALLED_RECOVERYIMAGE_TARGET): $(recovery_ramdisk) $(recovery_kernel) $(MKBOOTIMG) $(MKBOOTFS) device/yuxin/k01/pack-k01.sh device/yuxin/k01/init.recovery.usb.rc device/yuxin/k01/recovery.fstab
	OUT_DIR=$(abspath $(OUT_DIR)) bash device/yuxin/k01/pack-k01.sh
	cp $(PRODUCT_OUT)/twrp-k01.img $@
