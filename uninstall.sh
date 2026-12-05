#!/bin/sh
# Удаление luci-app-cloudpub. Флаг --clo удаляет и клиент CloudPub с токеном.

set -e

[ "$(id -u)" -eq 0 ] || { echo "запусти от root" >&2; exit 1; }

/etc/init.d/cloudpub stop >/dev/null 2>&1 || true
/etc/init.d/cloudpub disable >/dev/null 2>&1 || true
rm -f /etc/init.d/cloudpub
rm -f /usr/bin/cloudpub
rm -rf /usr/lib/lua/luci/view/cloudpub
rm -f /usr/lib/lua/luci/controller/cloudpub.lua
rm -f /etc/config/cloudpub

if [ "$1" = "--clo" ]; then
	rm -f /usr/bin/clo
	rm -rf /root/.config/cloudpub
fi

rm -f /tmp/luci-indexcache* 2>/dev/null || true
rm -rf /tmp/luci-modulecache 2>/dev/null || true

echo "luci-app-cloudpub удалён"
