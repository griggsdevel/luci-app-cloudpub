# OpenCloudPub

LuCI-приложение для OpenWrt: ставит клиент **CloudPub**, сохраняет токен и публикует
HTTP/TCP-сервисы роутера наружу — без белого IP и переброса портов.

## Что умеет

- установка клиента CloudPub (`clo`) под архитектуру роутера;
- токен CloudPub (сохранение/проверка);
- публикация **HTTP/HTTPS**-сервиса (например, LuCI `192.168.10.1:80`) → `https://<домен>.cloudpub.ru`;
- публикация **TCP**-сервиса (например, `192.168.10.1:1443`) → `tcp.cloudpub.ru:<порт>`;
- список текущих публикаций с удалением;
- обновление приложения (с GitHub) и клиента CloudPub (`clo upgrade`) из интерфейса;
- автозапуск агента CloudPub через procd.

## Установка

### Вариант 1. Из GitHub (одной командой)

1. Создай на GitHub публичный репозиторий `luci-app-cloudpub` (ветка `main`).
2. Загрузи в корень репозитория содержимое этой папки (`files/`, `install.sh`,
   `uninstall.sh`, `Makefile`, `README.md`).
3. На роутере:

```sh
wget -O /tmp/install.sh https://raw.githubusercontent.com/griggsdevel/luci-app-cloudpub/main/install.sh
sh /tmp/install.sh
```

Если репозиторий называется иначе — поправь `REPO_USER`/`REPO_NAME` в `install.sh`
или задай переменные:

```sh
REPO_USER=myuser REPO_NAME=myrepo sh /tmp/install.sh
```

### Вариант 2. Локально (без GitHub)

Скопируй папку на роутер и запусти:

```sh
sh install.sh
```

Установщик поставит `luci-compat`, скопирует файлы, поставит клиент CloudPub
(если его нет), включит и запустит сервис, очистит кеш LuCI.

## Настройка

LuCI → **Службы → CloudPub**:

1. **Токен CloudPub** — вставь токен из личного кабинета, «Сохранить токен».
2. **Публикации**:
   - HTTP/HTTPS: локальный адрес `192.168.10.1:80` (LuCI) или `192.168.10.1:443`;
   - TCP: локальный адрес `192.168.10.1:1443` (нужен тариф **PRO**).
3. «Сохранить и опубликовать» — приложение зарегистрирует публикации и запустит агент.
4. Публичный адрес появится в карточке (HTTP — `https://<домен>.cloudpub.ru`,
   TCP — `tcp.cloudpub.ru:<порт>`).

## Примечания

- **TCP**-публикации в CloudPub доступны только на **PRO**; HTTP/HTTPS — бесплатно.
- Публичный порт TCP выдаёт CloudPub, выбрать его нельзя.
- Если локальный LuCI отдаёт редирект `http → https` (`redirect_https`), публикуй
  `https 192.168.10.1:443`, иначе внешний HTTP-URL будет редиректить на локальный IP.
- **Безопасность**: не публикуй LuCI без пароля. Поставь `passwd` на роутере и
  используй сильный пароль. При желании ограничь доступ средствами CloudPub
  (`--auth`, `--acl`).
- Временный API-ключ после настройки лучше отозвать.

## Удаление

```sh
sh uninstall.sh          # удалить приложение, оставить клиент CloudPub
sh uninstall.sh --clo    # удалить и клиент CloudPub с токеном
```

Публикации в аккаунте CloudPub при этом не удаляются — их можно снять в личном
кабинете или командой:

```sh
clo -c /root/.config/cloudpub/client.toml unpublish <guid>
```

## Структура

```
files/etc/config/cloudpub          UCI-конфиг
files/etc/init.d/cloudpub          procd-сервис (clo run)
files/usr/bin/cloudpub             CLI
files/usr/lib/lua/luci/controller/cloudpub.lua
files/usr/lib/lua/luci/view/cloudpub/main.htm
install.sh / uninstall.sh / Makefile
```
