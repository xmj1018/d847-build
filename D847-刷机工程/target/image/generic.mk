# SK-D847 设备定义 —— 追加到 czghzh/openwrt 的 target/linux/zx279131/image/generic.mk
#
# 方案A UBI 持久版（2026-12-20）：
#   D847 的 U-Boot 2016.01 是原厂私有 bootcmd（bootm 0x880001e0 从 kernel1 读 FIT），
#   不认 UBI。所以 kernel 与 rootfs 分开：
#     - kernel FIT（kernel+dtb，无 rootfs）写 kernel1，U-Boot 照常 bootm
#     - rootfs UBI（squashfs rootfs + rootfs_data overlay）写独立 rootfs 分区
#     - U-Boot bootargs 传 root=ubi0:rootfs rw rootfstype=squashfs ubi.mtd=N
#   密码、uci（含灯 trigger）写进 rootfs_data，重启不再丢失。
#   kernel0 原厂只读作回退底牌，保持不动。

define Device/skyworth_sk_d847
  $(call Device/FitImage)
  DEVICE_VENDOR := Skyworth
  DEVICE_MODEL := SK-D847
  SOC := zx279131
  BLOCKSIZE := 128k
  PAGESIZE := 2048
  # 默认推导会得到 zx279131-sk_d847(下划线)，显式指向真实 DTS 文件名
  DEVICE_DTS := zx279131-sk-d847
  # 不设 KERNEL_IN_UBI：kernel FIT 独立写 kernel1，不放进 UBI（U-Boot 不认 UBI）
  # KERNEL_INSTALL=1：把 Device/FitImage 的 KERNEL 链产物 *-uImage.itb 复制到 bin/targets/，
  # 否则 IMAGES 只出 factory-ubi.bin，kernel FIT 留在 KDIR 里不会被 artifact/release 收集。
  # IMAGES 只出 factory-ubi.bin（纯 rootfs UBI，rootfs_data autoresize 填满分区）。
  KERNEL_INSTALL := 1
  IMAGES := factory-ubi.bin
  IMAGE/factory-ubi.bin := append-ubi
  DEVICE_PACKAGES += \
	kmod-gpio-button-hotplug \
	kmod-zx279131-xpon airoha-ponctl airoha-pond luci-app-pon \
	kmod-mt76-core kmod-mt7915e mt7916-firmware wpad-openssl \
	kmod-nft-bridge kmod-nf-conntrack-bridge \
	htop
endef
TARGET_DEVICES += skyworth_sk_d847
