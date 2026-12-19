# SK-D847 设备定义 —— 追加到 czghzh/openwrt 的 target/linux/zx279131/image/generic.mk
#
# 关键：D847 无 UBI，kernel0/kernel1 是两套独立 FIT。
# 这里只产出 initramfs.itb（kernel+gzip+dtb 的 FIT，rootfs 在 initramfs 内），
# 通过 FIT 套壳脚本 + Telnet 写 kernel1，不动 UBI，保 kernel0 回退。

define Device/skyworth_sk_d847
  $(call Device/FitImage)
  DEVICE_VENDOR := Skyworth
  DEVICE_MODEL := SK-D847
  SOC := zx279131
  BLOCKSIZE := 128k
  PAGESIZE := 2048
  # 不设 KERNEL_IN_UBI -> 不进 UBI，走独立 FIT
  IMAGES := initramfs.itb
  IMAGE/initramfs.itb := $(call Build/fit-zx,gzip)
  DEVICE_PACKAGES += \
	kmod-gpio-button-hotplug \
	kmod-zx279131-xpon airoha-ponctl airoha-pond luci-app-pon \
	kmod-mt76-core kmod-mt7915e mt7916-firmware wpad-openssl \
	kmod-nft-bridge kmod-nf-conntrack-bridge \
	htop
endef
TARGET_DEVICES += skyworth_sk_d847
