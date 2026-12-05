#!/bin/sh
# Удаление OpenCloudPub. Флаг --clo дополнительно удаляет клиент CloudPub и токен,
# а также снимает все публикации из аккаунта.

set -e

[ "$(id -u)" -eq 0 ] || { echo "запусти от root" >&2; exit 1; }

CLO=/usr/bin/clo
CLO_CONF=/root/.config/cloudpub/client.toml

/etc/init.d/cloudpub stop >/dev/null 2>&1 || true
/etc/init.d/cloudpub disable >/dev/null 2>&1 || true

# гасим агент и залипшие служебные процессы
for p in $(pidof clo 2>/dev/null); do kill -9 "$p" 2>/dev/null || true; done
for p in $(ps w | grep '[c]loudpub status' | awk '{print $1}'); do
	[ "$p" = "$$" ] && continue
	kill -9 "$p" 2>/dev/null || true
done

# при --clo снимаем публикации из аккаунта
if [ "$1" = "--clo" ] && [ -x "$CLO" ] && [ -f "$CLO_CONF" ]; then
	for g in $("$CLO" -c "$CLO_CONF" ls 2>/dev/null | awk '{print $2}'); do
		"$CLO" -c "$CLO_CONF" unpublish "$g" >/dev/null 2>&1 || true
	done
fi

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
( sleep 2; /etc/init.d/uhttpd restart >/dev/null 2>&1 ) &

echo "OpenCloudPub удалён"
