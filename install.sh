#!/bin/sh
# luci-app-cloudpub — установка одной командой.
#
# Из GitHub (после публикации репозитория):
#   wget -O /tmp/install.sh https://raw.githubusercontent.com/griggsdevel/luci-app-cloudpub/main/install.sh
#   sh /tmp/install.sh
#
# Из локальной папки:
#   sh install.sh

set -e

REPO_USER="${REPO_USER:-griggsdevel}"
REPO_NAME="${REPO_NAME:-luci-app-cloudpub}"
BRANCH="${BRANCH:-main}"
RAW="https://raw.githubusercontent.com/${REPO_USER}/${REPO_NAME}/${BRANCH}"

log()  { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] || die "запусти от root"

TMP=""
cleanup() { [ -n "$TMP" ] && rm -rf "$TMP"; }
trap cleanup EXIT

here="$(cd "$(dirname "$0")" 2>/dev/null && pwd || echo /tmp)"
if [ -d "$here/files" ]; then
	SRC="$here"
	log "использую локальные файлы: $SRC"
else
	TMP="$(mktemp -d)"
	log "скачиваю файлы из $RAW"
	for f in \
		files/etc/config/cloudpub \
		files/etc/init.d/cloudpub \
		files/usr/bin/cloudpub \
		files/usr/lib/lua/luci/controller/cloudpub.lua \
		files/usr/lib/lua/luci/view/cloudpub/main.htm
	do
		mkdir -p "$TMP/$(dirname "$f")"
		wget -q -O "$TMP/$f" "$RAW/$f" || die "не удалось скачать $f"
	done
	SRC="$TMP"
fi

# ---------- luci-compat (Lua-мост для LuCI 24.10+) ----------
if command -v apk >/dev/null 2>&1; then
	log "ставлю luci-compat (apk)"
	apk update >/dev/null 2>&1 || true
	apk add luci-compat >/dev/null 2>&1 || warn "luci-compat не установился — поставь вручную: apk add luci-compat"
else
	log "ставлю luci-compat (opkg)"
	opkg update >/dev/null 2>&1 || true
	opkg install luci-compat >/dev/null 2>&1 || warn "luci-compat не установился — поставь вручную: opkg install luci-compat"
fi

# ---------- файлы приложения ----------
log "устанавливаю файлы"
mkdir -p /usr/bin /usr/lib/lua/luci/controller /usr/lib/lua/luci/view/cloudpub /etc/init.d /etc/config
cp -rf "$SRC/files/usr/." /usr/ 2>/dev/null || true
cp -f "$SRC/files/etc/init.d/cloudpub" /etc/init.d/cloudpub
if [ ! -f /etc/config/cloudpub ]; then
	cp -f "$SRC/files/etc/config/cloudpub" /etc/config/cloudpub
fi
chmod 755 /usr/bin/cloudpub /etc/init.d/cloudpub

# ---------- клиент CloudPub ----------
if [ ! -x /usr/bin/clo ]; then
	log "ставлю клиент CloudPub"
	/usr/bin/cloudpub install-clo || warn "клиент CloudPub не установился — поставь вручную на странице CloudPub"
else
	log "клиент CloudPub уже установлен"
fi

# ---------- запуск ----------
/etc/init.d/cloudpub enable >/dev/null 2>&1 || true
/etc/init.d/cloudpub start >/dev/null 2>&1 || true

# ---------- кеш LuCI ----------
rm -f /tmp/luci-indexcache* 2>/dev/null || true
rm -rf /tmp/luci-modulecache 2>/dev/null || true

lan="$(uci -q get network.lan.ipaddr || echo 192.168.10.1)"
lan="${lan%%/*}"

cat <<EOF

OpenCloudPub установлен.

Открой LuCI:
  http://$lan/cgi-bin/luci/admin/services/cloudpub

Дальше:
  1. «Токен CloudPub» → вставь токен → «Сохранить токен».
  2. Укажи локальные адреса публикаций (HTTP 192.168.10.1:80, TCP 192.168.10.1:1443).
  3. «Сохранить и опубликовать».

Если пункта меню нет — установи luci-compat и обнови страницу (Ctrl+F5).
EOF
