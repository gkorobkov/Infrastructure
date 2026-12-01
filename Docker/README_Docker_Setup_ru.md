# Docker — установка и настройка

Docker Desktop позволяет запускать приложения в контейнерах. Для локальных n8n и Qdrant в Infrastructure нужен работающий Docker с Docker Compose v2.

Инструкция для macOS (Apple Silicon и Intel) приведена первой, затем для Windows. Выберите только свою ОС. Docker устанавливается один раз на компьютер и используется всеми локальными приложениями.

Docker не нужен для Qdrant Cloud, облачного n8n и Universal HTTP Proxy.

## 1. macOS

### 1.1. Установка через UI

1. Откройте меню Apple → «Об этом Mac» и проверьте тип процессора: Apple Silicon (M-серия) или Intel.
2. Откройте [официальную страницу установки Docker Desktop для Mac](https://docs.docker.com/desktop/setup/install/mac-install/). Проверьте поддерживаемую версию macOS и скачайте DMG для своего процессора.
3. Откройте скачанный DMG и перетащите Docker.app в Applications («Программы»).
4. Запустите Docker из Applications. Если система запрашивает разрешение, ознакомьтесь с запросом и подтвердите необходимые настройки. Примите условия Docker Desktop, если согласны.
5. Дождитесь готовности Docker Engine. Не закрывайте Docker Desktop, пока используете контейнеры.

Для курса Homebrew не требуется. На Apple Silicon выбирайте нативный Docker Desktop, не Intel-версию.

### 1.2. Проверка через UI

Откройте Docker Desktop из Launchpad или папки «Программы». Дождитесь, пока интерфейс показывает, что Docker Engine запущен. В разделе Images можно найти и скачать публичный образ hello-world, затем запустить его и открыть Logs в Containers: ожидается сообщение Hello from Docker! Тестовый контейнер завершается сам.

### 1.3. Файл установки, запуска и проверки Docker

В Finder откройте папку Docker репозитория и дважды нажмите [docker-setup-mac.command](docker-setup-mac.command). Скрипт предложит официальную установку при отсутствии Docker, дождётся запуска и выполнит проверку hello-world. При запросе системных разрешений завершите установку через UI; скрипт не принимает лицензию за вас. Если Finder не запускает файл, выполните `sh Docker/docker-setup-mac.command` из корня репозитория.

Ожидается сообщение Docker is ready.

### 1.4. Команды для ручной установки и проверки Docker

Если Docker ещё не установлен и вы хотите установить его вручную, скачайте DMG нужной архитектуры с [официальной страницы](https://docs.docker.com/desktop/setup/install/mac-install/), откройте его, перенесите Docker.app в Applications и завершите первоначальную настройку. Для проверки откройте Terminal (Программы → Утилиты → Терминал):

```bash
docker --version
docker compose version
docker info
docker run --rm hello-world
```

Ожидается сообщение `Hello from Docker!`. Если команда docker не найдена, проверьте настройки установки CLI в Docker Desktop и откройте новый Terminal.

## 2. Windows

Используйте поддерживаемый Docker Desktop выпуск Windows, предпочтительно Windows 11. Проверьте актуальные требования на [официальной странице](https://docs.docker.com/desktop/setup/install/windows-install/). Для WSL 2 нужна аппаратная виртуализация; для учебного компьютера с Windows рекомендуется не менее 8 ГБ ОЗУ.

### 2.1. Установка и проверка через UI

1. Скачайте [Docker Desktop для Windows](https://docs.docker.com/desktop/setup/install/windows-install/) для своей архитектуры.
2. Запустите установщик, выберите WSL 2 backend, подтвердите запросы администратора при необходимости. При запросе перезагрузите Windows.
3. Откройте Docker Desktop через меню «Пуск». Прочитайте условия использования и подтвердите их, если согласны. Дождитесь запуска Linux Engine.
4. В Docker Desktop проверьте состояние Engine. В Images можно скачать образ hello-world, запустить его и посмотреть Logs в Containers: ожидается Hello from Docker!.

### 2.2. Файл установки, запуска и проверки Docker

В Проводнике откройте папку Docker и дважды нажмите [docker-setup-win.cmd](docker-setup-win.cmd). Скрипт открывает официальную страницу, если Docker не установлен; после установки и возможной перезагрузки запустите файл повторно. Если Docker уже установлен, скрипт запускает Engine и выполняет проверку. Ожидается Docker is ready.

### 2.3. Команды для ручной установки и проверки Docker

Если WSL отсутствует, откройте PowerShell от имени администратора:

```powershell
wsl --install
```

Перезагрузите Windows, если требуется, затем выполните `wsl --update` и скачайте установщик с [официальной страницы Docker Desktop для Windows](https://docs.docker.com/desktop/setup/install/windows-install/). Запустите его, выберите WSL 2 backend, завершите установку и откройте Docker Desktop. Ожидается доступный WSL 2.

Проверка из PowerShell:

```powershell
wsl --version
docker --version
docker compose version
docker info
docker run --rm hello-world
```

Ожидается Hello from Docker!.

## 3. Настройка локального доступа через UI

Перед первым запуском проверьте, что Docker публикует порты только на localhost. В Docker Desktop откройте Settings → Resources → Network (в некоторых версиях Settings → Network). Если есть настройка ограничения публикации портов, выберите режим localhost-only (local-only port binding). Если такой настройки нет, в Settings → Docker Engine добавьте в существующий JSON свойство `"ip": "127.0.0.1"` на верхнем уровне, не удаляя остальные настройки, и нажмите Apply & restart. Это настройка по умолчанию для сети bridge; она влияет на новые контейнеры, а перезапуск Docker может прервать работающие приложения. Если изменить настройку нельзя или локальная привязка не обеспечена, используйте файл запуска соответствующего приложения: в его Compose-конфигурации адрес задан явно. Не запускайте незащищённую базу или n8n на всех сетевых интерфейсах.

После запуска откройте Containers → контейнер → Inspect и проверьте, что в NetworkSettings.Ports у опубликованных портов HostIp равен 127.0.0.1 (или ::1 для IPv6). Если видите 0.0.0.0 или ::, остановите контейнер и исправьте настройки, прежде чем вводить данные.

[Настройки Docker Desktop](https://docs.docker.com/desktop/settings-and-maintenance/settings/) · [Привязка портов к localhost](https://docs.docker.com/engine/network/port-publishing/).

## 4. Troubleshooting — если Docker не работает

| Проблема | Что делать |
|---|---|
| docker: command not found | Проверьте установку CLI, перезапустите терминал |
| Cannot connect to the Docker daemon | Запустите Docker Desktop, дождитесь готовности |
| docker compose недоступен | Установите или обновите Docker Desktop |
| WSL 2 не запускается | Проверьте WSL, виртуализацию в BIOS/UEFI и перезагрузку |
| Образ не скачивается | Проверьте интернет и доступ к реестру образов |

Для Linux (Ubuntu) используйте [официальную инструкцию Docker Engine](https://docs.docker.com/engine/install/ubuntu/) с Compose plugin.

## 5. Следующие шаги

После успешной проверки Docker можно устанавливать необходимые приложения в любом порядке:

- [n8n — установка и запуск](../n8n/README_n8n_Setup_ru.md).
- [Qdrant — установка и настройка](../Qdrant/README_Qdrant_Setup_ru.md).
- [Universal HTTP Proxy](../proxy/README_proxy_Setup_ru.md) — независимый инструмент, Docker не требуется.

Для учебного использования проверьте [условия лицензирования Docker Desktop](https://docs.docker.com/subscription/desktop-license/). Не удаляйте данные контейнеров при обычном перезапуске.

[К оглавлению Infrastructure](../README_ru.md)
