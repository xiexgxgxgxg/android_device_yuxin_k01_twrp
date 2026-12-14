$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base.mk)
$(call inherit-product, vendor/omni/config/common.mk)
PRODUCT_DEVICE := k01
PRODUCT_NAME := omni_k01
PRODUCT_BRAND := YUXIN
PRODUCT_MODEL := YUXIN K01
PRODUCT_MANUFACTURER := alps
PRODUCT_COPY_FILES += device/yuxin/k01/init.recovery.usb.rc:recovery/root/init.recovery.usb.rc
