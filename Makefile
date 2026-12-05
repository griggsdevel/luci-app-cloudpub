include $(TOPDIR)/rules.mk

LUCI_TITLE:=OpenCloudPub — CloudPub publishing for OpenWrt
LUCI_DESCRIPTION:=OpenCloudPub: клиент CloudPub, токен и публикация HTTP/TCP-сервисов роутера без белого IP
LUCI_DEPENDS:=+luci-compat
LUCI_PKGARCH:=all

PKG_NAME:=luci-app-cloudpub
PKG_VERSION:=1.0.0
PKG_RELEASE:=1

PKG_LICENSE:=MIT
PKG_MAINTAINER:=luci-app-cloudpub contributors

include $(TOPDIR)/feeds/luci/luci.mk

# $(eval $(call BuildPackage,$(PKG_NAME)))
