# Table of contents

- [n8n — установка и настройка](#n8n--установка-и-настройка)
  - [1. Скачивание Infrastructure](#1-скачивание-infrastructure)
    - [1.1. Вариант A — Git](#11-вариант-a--git)
    - [1.2. Вариант B — ZIP](#12-вариант-b--zip)
  - [2. Подготовка Docker](#2-подготовка-docker)
  - [3. Установка и запуск n8n](#3-установка-и-запуск-n8n)
    - [3.1. Вариант A — Установка и запуск n8n через Docker Desktop UI](#31-вариант-a--установка-и-запуск-n8n-через-docker-desktop-ui)
    - [3.2. Вариант B — Файл установки и запуска n8n](#32-вариант-b--файл-установки-и-запуска-n8n)
      - [3.2.1. macOS](#321-macos)
      - [3.2.2. Windows 11](#322-windows-11)
      - [3.2.3. Первый запуск](#323-первый-запуск)
    - [3.3. Вариант C — Команды для ручной установки и запуска n8n через Docker Compose](#33-вариант-c--команды-для-ручной-установки-и-запуска-n8n-через-docker-compose)
  - [4. Проверка и остановка](#4-проверка-и-остановка)
  - [5. Настройки и хранение данных](#5-настройки-и-хранение-данных)
  - [6. Дополнительные компоненты](#6-дополнительные-компоненты)
    - [6.1. Подключение Qdrant к n8n](#61-подключение-qdrant-к-n8n)
    - [6.2. Туннели и Proxy](#62-туннели-и-proxy)
  - [7. Troubleshooting — если запуск не удался](#7-troubleshooting--если-запуск-не-удался)

# n8n — установка и настройка

n8n — платформа автоматизации workflow и создания AI-агентов. Для AI Agents Lab можно использовать локальный n8n либо уже доступный облачный экземпляр. Если вы работаете с облачным n8n, локальная установка не обязательна.

Локальные скрипты Infrastructure запускают n8n и отдельный task runner через Docker Compose, сохраняют workflows, учётные данные и SQLite на диске. Сервер, домен, Kubernetes и отдельный PostgreSQL не нужны.

## 1. Скачивание Infrastructure

Если Infrastructure уже скачан, используйте существующую копию и при необходимости обновите её способом, которым она была получена. Выберите **только один** способ: [A — Git](#11-вариант-a--git) или [B — ZIP](#12-вариант-b--zip).

### 1.1. Вариант A — Git

**Если репозиторий уже скачан через Git:** откройте Terminal (macOS) или PowerShell (Windows) в корневой папке существующего репозитория `Infrastructure` и выполните:

```bash
git pull --ff-only
```

Если Git сообщает о конфликте или локальных изменениях, сохраните свои изменения и разберитесь с причиной ошибки перед продолжением.

**Если репозитория ещё нет:** откройте Terminal или PowerShell в папке, куда хотите скачать проект, и выполните:

```bash
git clone https://github.com/gkorobkov/Infrastructure.git
cd Infrastructure
```

### 1.2. Вариант B — ZIP

Откройте [Infrastructure](https://github.com/gkorobkov/Infrastructure), выберите Code → Download ZIP или [скачайте архив](https://github.com/gkorobkov/Infrastructure/archive/refs/heads/main.zip). Распакуйте архив и откройте папку Infrastructure-main в Finder или Проводнике. Терминал не нужен.

Если репозиторий ранее скачан как ZIP и требуется обновление, скачайте свежий архив и распакуйте его в отдельную папку. Не перезаписывайте локальные настройки и данные. Для ZIP-копии команда `git pull` не применяется.

Скачайте весь репозиторий. Для остальных компонентов повторное скачивание не требуется.

## 2. Подготовка Docker

Если Docker Desktop ещё не установлен, выполните [инструкцию по установке и настройке Docker](../Docker/README_Docker_Setup_ru.md), включая настройку локального доступа (раздел 3 инструкции Docker).

Если Docker уже установлен и настроен, запустите Docker Desktop и дождитесь готовности Engine. Повторная установка и настройка не нужны.

## 3. Установка и запуск n8n

Доступны три альтернативных способа. **Выберите только один вариант (A, B или C). Не выполняйте их последовательно.**

- [Вариант A — через Docker Desktop UI (один контейнер)](#31-вариант-a--установка-и-запуск-n8n-через-docker-desktop-ui).
- [Вариант B — через файл установки и запуска (n8n и task runner)](#32-вариант-b--файл-установки-и-запуска-n8n).
- [Вариант C — вручную через Docker Compose (n8n и task runner)](#33-вариант-c--команды-для-ручной-установки-и-запуска-n8n-через-docker-compose).

После успешного запуска перейдите к проверке работы приложения.

### 3.1. Вариант A — Установка и запуск n8n через Docker Desktop UI

**Если n8n ещё не установлен**

1. Запустите Docker Desktop. Для первой установки через UI достаточно одного контейнера n8n; внешний task runner используется в Compose-варианте ниже.
2. В левой панели Docker Desktop выберите **Docker Hub**. Если отдельного раздела нет, воспользуйтесь поиском в верхней панели Docker Desktop.
3. Найдите образ n8nio/n8n (официальный образ также доступен как docker.n8n.io/n8nio/n8n). Выберите тег из N8N_VERSION в [.env.example](.env.example) — сейчас 2.47.7. Нажмите Pull, затем Images → Local → Run.
4. Раскройте Optional settings и заполните:

| Поле | Значение |
|---|---|
| Container name | n8n-ui |
| Ports — Host port для 5678/tcp | 5678 |
| Volumes — Host path | абсолютный путь к папке данных |
| Volumes — Container path | /home/node/.n8n |
| Environment variables | GENERIC_TIMEZONE=Europe/Moscow; TZ=Europe/Moscow |
| Environment variables | N8N_ENFORCE_SETTINGS_FILE_PERMISSIONS=true |

Каждую переменную добавьте отдельной строкой (Name и Value). Для данных выберите существующую пустую папку n8n/.vlm_data, если репозиторий уже скачан. Иначе создайте отдельную папку вне Git-репозитория, например Documents/n8n/data, в Finder или Проводнике и укажите её. Не используйте каталог уже работающего n8n. Не задавайте N8N_ENCRYPTION_KEY случайным новым значением для существующей базы: при первом запуске n8n сам сохраняет ключ в каталоге данных.

Если Docker не настроен на локальную публикацию портов, выберите [вариант B](#32-вариант-b--файл-установки-и-запуска-n8n) или [вариант C](#33-вариант-c--команды-для-ручной-установки-и-запуска-n8n-через-docker-compose), где адрес привязки указан явно.

5. Нажмите Run. В Containers → n8n-ui проверьте статус, Logs и Inspect → NetworkSettings.Ports: HostIp должен быть 127.0.0.1 или ::1, не 0.0.0.0/::. При небезопасной привязке остановите контейнер.
6. Откройте [http://localhost:5678/](http://localhost:5678/) и создайте учётную запись владельца. После входа откроется редактор workflows. Проверьте [readiness](http://localhost:5678/healthz/readiness).

**Если n8n уже установлен**

В Docker Desktop → Containers найдите n8n-ui или проект n8n-cmpsprj (либо своё имя проекта). Нажмите Start, дождитесь готовности и откройте локальный URL. Для остановки нажмите Stop, не Delete.

Вариант A через Docker Desktop подходит для знакомства с редактором и базовых workflows; он не создаёт внешний task runner и не воспроизводит все настройки Compose. Для полного окружения курса выберите файл запуска или команды ниже вместо UI-варианта. Не запускайте два экземпляра на одном порту или с одной базой. При переходе сохраните каталог данных и оригинальный ключ шифрования, остановите старый контейнер и сделайте резервную копию, перенесите каталог в n8n/.vlm_data и укажите оригинальный ключ в .env; автоматического переноса нет.

[Docker Desktop — Images](https://docs.docker.com/desktop/use-desktop/images/) · [n8n — установка через Docker](https://docs.n8n.io/hosting/installation/docker/).

### 3.2. Вариант B — Файл установки и запуска n8n

Выберите только свою ОС: [macOS](#321-macos) или [Windows 11](#322-windows-11). Все команды этого раздела выполняются из корня Infrastructure. Сохраните все файлы папки n8n вместе.

#### 3.2.1. macOS

**Для macOS:** в Finder откройте папку n8n и дважды нажмите [n8n-docker-compose-deploy-mac.command](n8n-docker-compose-deploy-mac.command). Ожидается Local n8n is ready и открытие браузера.

Если нужно выполнить тот же файл из Terminal:

```bash
bash n8n/n8n-docker-compose-deploy-mac.sh
```

Если Finder не разрешает исполнение, проверьте источник и выдайте право на исполнение:

```bash
chmod +x n8n/n8n-docker-compose-deploy-mac.command
```

Скрипт запускает Docker Desktop, проверяет настройки, скачивает образы, запускает n8n и task runner, проверяет готовность и открывает браузер. Если Docker отсутствует, он предложит открыть официальную страницу установки; завершите установку вручную и запустите скрипт снова.

#### 3.2.2. Windows 11

**Для Windows:** в Проводнике откройте папку n8n и дважды нажмите [n8n-docker-compose-deploy-win.cmd](n8n-docker-compose-deploy-win.cmd). Ожидается Local n8n is ready и открытие браузера.

Если нужно выполнить тот же файл из PowerShell:

```powershell
.\n8n\n8n-docker-compose-deploy-win.cmd
```

Можно также открыть этот CMD двойным щелчком. Скрипт проверяет WSL и Docker Desktop, при необходимости подготавливает компоненты Windows, затем запускает n8n. Подтверждайте системные запросы только после ознакомления с ними. Если требуется перезагрузка, сохраните работу и перезагрузите компьютер самостоятельно; предусмотрено продолжение запуска после входа в Windows.

#### 3.2.3. Первый запуск

Откройте [http://localhost:5678/](http://localhost:5678/) (или URL, указанный скриптом). Создайте локальную учётную запись владельца n8n. Используйте эти данные для следующих входов.

При повторном запуске используйте тот же скрипт: настройки, workflows и credentials сохраняются.

### 3.3. Вариант C — Команды для ручной установки и запуска n8n через Docker Compose

Выполните общие шаги 1–2. Если n8n уже запущен, не разворачивайте второй экземпляр. Для самостоятельной установки Compose подготовьте конфигурацию из корня Infrastructure. При наличии .env.local или существующей базы сначала сохраните прежние настройки и ключ; не генерируйте новые секреты для существующей базы.

**macOS — Terminal (только новая установка без существующей базы):**

```bash
cd n8n
[ -f .env ] || cp .env.example .env
openssl rand -hex 32
openssl rand -hex 32
```

**Windows — PowerShell (только новая установка без существующей базы):**

```powershell
cd n8n
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
$rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
try {
    1..2 | ForEach-Object {
        $bytes = New-Object byte[] 32
        $rng.GetBytes($bytes)
        [BitConverter]::ToString($bytes).Replace('-', '').ToLowerInvariant()
    }
} finally { $rng.Dispose() }
```

Ожидаются два разных случайных значения по 64 шестнадцатеричных символа. Откройте .env в локальном текстовом редакторе и подставьте их вместо GENERATE_ON_FIRST_RUN в N8N_ENCRYPTION_KEY и N8N_RUNNERS_AUTH_TOKEN соответственно. Если значения уже настроены, сохраните их и пропустите генерацию. Не публикуйте секреты и не копируйте их в чат. При наличии старого .env.local используйте его настройки вместо шаблона, включая прежний путь. Для существующей базы восстановите первоначальный ключ.

Далее вы уже находитесь в папке n8n.

После подготовки конфигурации и запуска Docker Desktop выполняйте одинаковые команды в Terminal или PowerShell:

```bash
docker --context desktop-linux compose --env-file .env -f n8n-compose-local.yaml -p n8n-cmpsprj pull
docker --context desktop-linux compose --env-file .env -f n8n-compose-local.yaml -p n8n-cmpsprj up -d
docker --context desktop-linux compose --env-file .env -f n8n-compose-local.yaml -p n8n-cmpsprj ps
```

Если меняли `N8N_PROJECT_NAME`, подставьте его вместо `n8n-cmpsprj`. Ожидается работающий n8n_dcsvc (healthy) и runners_dcsvc (running). Дождитесь готовности n8n, затем откройте URL. Ручной вариант не повторяет автоматическую подготовку ОС, установку Docker и ожидание готовности из основного скрипта.

## 4. Проверка и остановка

Откройте [http://localhost:5678/healthz/readiness](http://localhost:5678/healthz/readiness). При успешной готовности ожидается HTTP 200.

Для варианта A остановите n8n через Docker Desktop → Containers → n8n-ui → Stop. Для вариантов B и C остановите Compose-стек без удаления данных (из корня Infrastructure):

```bash
cd n8n
docker --context desktop-linux compose --env-file .env -f n8n-compose-local.yaml -p n8n-cmpsprj down
```

Подставьте свой project name, если меняли его. Ctrl+C в окне скрипта не заменяет остановку уже запущенных контейнеров.

## 5. Настройки и хранение данных

| Параметр | Назначение |
|---|---|
| `N8N_PORT` | 5678 по умолчанию |
| `N8N_PROJECT_NAME` | n8n-cmpsprj по умолчанию |
| `N8N_VERSION` | Версия образов из .env |
| `N8N_DATA_PATH` | ./.vlm_data |
| `N8N_OPEN_BROWSER` | Автоматическое открытие браузера |
| `N8N_ENCRYPTION_KEY` | Ключ шифрования credentials |
| `N8N_RUNNERS_AUTH_TOKEN` | Токен task runner |

Настройки изменяются в `n8n/.env`. При первом запуске создаётся `.env` из `.env.example`, если файла ещё нет. Существующий `.env` не перезаписывается. Для n8n при наличии старого `.env.local` сначала копируются его настройки и ключи в `.env`. Новый путь для новых установок — `./.vlm_data` внутри папки компонента. Для смены пути остановите приложение, сохраните резервную копию, перенесите данные самостоятельно и измените параметр в `.env`; повторный запуск с пустой папкой не переносит данные. Не публикуйте этот файл и не заменяйте существующий ключ шифрования. Для резервной копии остановите n8n и сохраните вместе `.env` и `.vlm_data`.

## 6. Дополнительные компоненты

### 6.1. Подключение Qdrant к n8n

Если вы используете локальный n8n в Docker Desktop (macOS или Windows) и Qdrant на этом же компьютере, сначала проверьте подключение по адресу `http://host.docker.internal:6333`. При успешном тесте дополнительных сетевых настроек не требуется.

Если Qdrant ещё не установлен, воспользуйтесь [инструкцией по установке Qdrant](../Qdrant/README_Qdrant_Setup_ru.md).

| Условие | Qdrant URL |
|---|---|
| n8n в Docker Desktop, Qdrant локально на том же компьютере | `http://host.docker.internal:6333` |
| n8n и Qdrant в общей Docker-сети | `http://qdrant_cntr:6333` |
| n8n запущен непосредственно в ОС, без Docker, Qdrant на том же компьютере | `http://localhost:6333` |
| Qdrant Cloud (n8n локальный или облачный) | Cluster Endpoint |

**Проверка локального подключения через n8n UI**

1. Убедитесь, что оба приложения запущены. Откройте [Qdrant Dashboard](http://localhost:6333/dashboard).
2. В [локальном n8n](http://localhost:5678/) добавьте ноду **Qdrant Vector Store** и создайте или откройте Qdrant API credentials.
3. В поле **Qdrant URL** укажите `http://host.docker.internal:6333`, в поле **API Key** ничего не вводите, если локальная аутентификация не настроена.
4. Нажмите **Save**. Ожидается сообщение **Connection tested successfully**. Для повторного теста нажмите **Retry**, если кнопка отображается.

Если подключение успешно, используйте эти credentials в workflow. Если нет — см. [подключение через общую Docker-сеть](../Qdrant/README_Qdrant_Setup_ru.md#312-вариант-2--подключение-через-общую-docker-сеть). Не меняйте привязку порта Qdrant на все сетевые интерфейсы.

Если вы используете облачный n8n, рекомендуемый вариант — [Qdrant Cloud](../Qdrant/README_Qdrant_Setup_ru.md#313-вариант-3--подключение-к-qdrant-cloud). В этом случае укажите Cluster Endpoint и Database API Key. Адрес host.docker.internal не указывает на ваш ноутбук из облачного n8n.

[Подробная инструкция по подключению Qdrant к n8n](../Qdrant/README_Qdrant_Setup_ru.md#3-необязательный-шаг--подключение-к-n8n).

### 6.2. Туннели и Proxy

- Для внешних webhook-запросов к localhost см. [инструкции по туннелям](../tunnels/README_tunnels_Setup_ru.md). Обычный localhost не доступен из интернета.
- Universal HTTP Proxy нужен для браузерных запросов к публичным API при CORS, а не для вызова локальных webhook или для серверных запросов n8n.

## 7. Troubleshooting — если запуск не удался

Проверьте, работает ли Docker Desktop. Если порт 5678 занят, измените `N8N_PORT` в .env и повторите запуск. Если n8n не готов, проверьте логи контейнеров в Docker Desktop.

Диагностика macOS из корня: `bash n8n/n8n-docker-compose-deploy-mac.sh status`. В Windows: `.\n8n\n8n-docker-compose-deploy-win.cmd status`. Не удаляйте данные и ключ шифрования для исправления ошибки.

[Техническая документация n8n (EN)](README_n8n.md) · [К оглавлению Infrastructure](../README_ru.md)
