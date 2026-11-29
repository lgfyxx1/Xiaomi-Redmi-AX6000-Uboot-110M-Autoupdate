include $(TOPDIR)/rules.mk

PKG_NAME:=openclash-mihomo
PKG_VERSION:=$(MIHOMO_VERSION)
PKG_RELEASE:=1
PKG_SOURCE:=mihomo-linux-arm64-v$(PKG_VERSION).gz
PKG_SOURCE_URL:=$(MIHOMO_RELEASE_URL)/v$(PKG_VERSION)
PKG_HASH:=$(MIHOMO_SHA256)
PKG_LICENSE:=GPL-3.0-only

include $(INCLUDE_DIR)/package.mk

define Package/openclash-mihomo
  SECTION:=net
  CATEGORY:=Network
  TITLE:=Mihomo stable core for OpenClash
  URL:=https://github.com/MetaCubeX/mihomo
  DEPENDS:=@aarch64 +luci-app-openclash
endef

define Build/Prepare
	gzip -dc $(DL_DIR)/$(PKG_SOURCE) > $(PKG_BUILD_DIR)/clash_meta
endef

define Build/Compile
endef

define Package/openclash-mihomo/install
	$(INSTALL_DIR) $(1)/etc/openclash/core
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/clash_meta $(1)/etc/openclash/core/clash_meta
endef

$(eval $(call BuildPackage,openclash-mihomo))
