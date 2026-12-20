# Table of contents

- [1. Qdrant — установка и настройка](#1-qdrant--установка-и-настройка)
  - [1.1. Вариант 1 — Qdrant Local через Docker](#11-вариант-1--qdrant-local-через-docker)
    - [1.1.1. Скачивание Infrastructure](#111-скачивание-infrastructure)
      - [1.1.1.1. Вариант A — Git](#1111-вариант-a--git)
      - [1.1.1.2. Вариант B — ZIP](#1112-вариант-b--zip)
    - [1.1.2. Подготовка Docker](#112-подготовка-docker)
    - [1.1.3. Установка и запуск Qdrant](#113-установка-и-запуск-qdrant)
      - [1.1.3.1. Вариант A — Установка и запуск Qdrant через Docker Desktop UI](#1131-вариант-a--установка-и-запуск-qdrant-через-docker-desktop-ui)
      - [1.1.3.2. Вариант B — Файл установки и запуска Qdrant](#1132-вариант-b--файл-установки-и-запуска-qdrant)
        - [1.1.3.2.1. macOS](#11321-macos)
        - [1.1.3.2.2. Windows](#11322-windows)
      - [1.1.3.3. Вариант C — Команды для ручной установки и запуска Qdrant](#1133-вариант-c--команды-для-ручной-установки-и-запуска-qdrant)
        - [1.1.3.3.1. macOS / Linux](#11331-macos--linux)
        - [1.1.3.3.2. Windows](#11332-windows)
    - [1.1.4. Проверка и остановка Qdrant](#114-проверка-и-остановка-qdrant)
  - [1.2. Вариант 2 — Qdrant Cloud](#12-вариант-2--qdrant-cloud)
    - [1.2.1. Создание кластера через Qdrant Cloud Console](#121-создание-кластера-через-qdrant-cloud-console)
    - [1.2.2. Параметры подключения](#122-параметры-подключения)
    - [1.2.3. Проверка через Qdrant Dashboard](#123-проверка-через-qdrant-dashboard)
    - [1.2.4. Команды для проверки REST API](#124-команды-для-проверки-rest-api)
- [2. Проверка Qdrant через AI Agents Lab — RAG](#2-проверка-qdrant-через-ai-agents-lab--rag)
  - [2.1. Настройка подключения к Qdrant](#21-настройка-подключения-к-qdrant)
    - [2.1.1. Вариант 1 — Qdrant Local](#211-вариант-1--qdrant-local)
    - [2.1.2. Вариант 2 — Qdrant Cloud](#212-вариант-2--qdrant-cloud)
  - [2.2. Проверка подключения и получение коллекций](#22-проверка-подключения-и-получение-коллекций)
- [3. Необязательный шаг — Подключение к n8n](#3-необязательный-шаг--подключение-к-n8n)
  - [3.1. Настройка подключения к Qdrant](#31-настройка-подключения-к-qdrant)
    - [3.1.1. Вариант 1 — Локальное подключение к Qdrant](#311-вариант-1--локальное-подключение-к-qdrant)
    - [3.1.2. Вариант 2 — Подключение через общую Docker-сеть](#312-вариант-2--подключение-через-общую-docker-сеть)
    - [3.1.3. Вариант 3 — Подключение к Qdrant Cloud](#313-вариант-3--подключение-к-qdrant-cloud)
  - [3.2. Выбор коллекции в Qdrant Vector Store](#32-выбор-коллекции-в-qdrant-vector-store)
- [4. Troubleshooting — типовые проблемы](#4-troubleshooting--типовые-проблемы)
- [5. Чек-лист готовности](#5-чек-лист-готовности)

<a name="qdrant--установка-и-настройка"></a>

# 1. Qdrant — установка и настройка

**AI Agents Lab — RAG (Retrieval-Augmented Generation)**

Для практики требуется векторная база данных Qdrant для хранения эмбеддингов и семантического поиска. Выберите **только один** из двух вариантов установки:

- [**1.1. Вариант 1 — Qdrant Local через Docker**](#11-вариант-1--qdrant-local-через-docker).
- [**1.2. Вариант 2 — Qdrant Cloud**](#12-вариант-2--qdrant-cloud) — без установки Docker.

| **Параметр** | **Вариант 1 — Qdrant Local** | **Вариант 2 — Qdrant Cloud** |
|---|---|---|
| Размещение | Компьютер пользователя | Облако |
| Стоимость | Бесплатно | Бесплатный тариф при доступности |
| Регистрация | Нет | Да |
| Docker | Нужен | Не нужен |
| API Key | По умолчанию нет | Нужен |
| URL | HTTP | HTTPS |
| Облачный n8n | Требует отдельной настройки | Доступен напрямую |

Для облачного n8n рекомендуется Qdrant Cloud, для локального n8n можно выбрать Qdrant Local.

<a name="1-вариант-1--qdrant-local-через-docker"></a>

## 1.1. Вариант 1 — Qdrant Local через Docker

<a name="11-скачивание-infrastructure"></a>

### 1.1.1. Скачивание Infrastructure

Если Infrastructure уже скачан, используйте существующую копию и при необходимости обновите её способом, которым она была получена. Выберите **только один** способ: [A — Git](#1111-вариант-a--git) или [B — ZIP](#1112-вариант-b--zip).

<a name="111-вариант-a--git"></a>

#### 1.1.1.1. Вариант A — Git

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

<a name="112-вариант-b--zip"></a>

#### 1.1.1.2. Вариант B — ZIP

Откройте [Infrastructure](https://github.com/gkorobkov/Infrastructure), выберите Code → Download ZIP или [скачайте архив](https://github.com/gkorobkov/Infrastructure/archive/refs/heads/main.zip). Распакуйте архив и откройте папку Infrastructure-main в Finder или Проводнике. Терминал не нужен.

Если репозиторий ранее скачан как ZIP и требуется обновление, скачайте свежий архив и распакуйте его в отдельную папку. Не перезаписывайте локальные настройки и данные. Для ZIP-копии команда `git pull` не применяется.

Скачайте весь репозиторий. Для остальных компонентов повторное скачивание не требуется.

<a name="12-подготовка-docker"></a>

### 1.1.2. Подготовка Docker

Если Docker Desktop ещё не установлен, выполните [инструкцию по установке и настройке Docker](../Docker/README_Docker_Setup_ru.md). При необходимости ограничьте публикацию портов локальным интерфейсом по [необязательной настройке Docker](../Docker/README_Docker_Setup_ru.md#4-необязательный-шаг--настройка-локального-доступа-через-docker-desktop-ui).

Если Docker Desktop уже установлен и настроен, просто запустите его и дождитесь готовности Docker Engine. Повторно устанавливать или настраивать Docker не нужно.

<a name="13-установка-и-запуск-qdrant"></a>

### 1.1.3. Установка и запуск Qdrant

Доступны три альтернативных способа. **Выберите только один вариант (A, B или C). Не выполняйте их последовательно.**

- [Вариант A — через Docker Desktop UI, раздел Docker Hub](#1131-вариант-a--установка-и-запуск-qdrant-через-docker-desktop-ui) (отдельный контейнер).
- [Вариант B — через файл установки и запуска](#1132-вариант-b--файл-установки-и-запуска-qdrant) (Docker Compose).
- [Вариант C — команды для ручной установки и запуска](#1133-вариант-c--команды-для-ручной-установки-и-запуска-qdrant) (Docker Compose).

После успешного запуска перейдите к [проверке работы Qdrant](#114-проверка-и-остановка-qdrant), остальные варианты пропустите. Для продолжения лабораторной работы откройте [проверку Qdrant через AI Agents Lab — RAG](#2-проверка-qdrant-через-ai-agents-lab--rag).

<a name="131-вариант-a--установка-и-запуск-qdrant-через-docker-desktop-ui"></a>

#### 1.1.3.1. Вариант A — Установка и запуск Qdrant через Docker Desktop UI

**Если Qdrant ещё не установлен**

1. Откройте Docker Desktop. В левой панели навигации выберите **Docker Hub**.
2. В разделе Docker Hub введите в поле поиска `qdrant/qdrant`. Откройте образ издателя qdrant — [qdrant/qdrant](https://hub.docker.com/r/qdrant/qdrant).
3. Выберите тег `latest` и нажмите **Pull**, чтобы скачать образ на компьютер. Дождитесь окончания загрузки.

   Если в вашей версии Docker Desktop нет отдельного раздела Docker Hub, найдите тот же образ через поиск в верхней панели Docker Desktop и нажмите Pull.
4. В левой панели выберите **Images** → **Local**. Найдите скачанный образ `qdrant/qdrant:latest` и нажмите **Run** (кнопка запуска рядом с образом). Если образ уже скачан, начните с этого шага.
5. В окне **Run a new container** раскройте **Optional settings** и заполните параметры ниже.

   <img src="assets/qdrant-run-new-container.webp" alt="Docker Desktop — Run a new container для qdrant/qdrant:latest, пустые поля Optional settings" width="510">

   *Иллюстрация интерфейса Docker Desktop для Qdrant (сгенерированное изображение, не фактический скриншот). Внешний вид может отличаться в зависимости от версии Docker Desktop.*


| Поле | Значение |
|---|---|
| Container name | qdrant_cntr |
| Ports — Host port для 6333/tcp | 6333 |
| Ports — Host port для 6334/tcp | 6334 |
| Volumes — Host path | Для новой установки в **Host path** выберите пустую папку данных. Если папка `Qdrant/.vlm_data` уже существует и пуста, можно использовать её. Иначе создайте отдельную папку вне Git-репозитория, например `Documents/Qdrant/data`. Укажите её абсолютный путь. Читайте инструкцию ниже для **Для macOS** и **Для Windows** |
| Volumes — Container path | /qdrant/storage |

**Для macOS:** откройте Finder и создайте или выберите папку данных. Скрытые папки отображаются по Cmd+Shift+..

**Для Windows:** откройте Проводник и создайте или выберите папку данных. Скрытые папки отображаются через Вид → Показать → Скрытые элементы. Если возникают ошибки совместимости файловой системы bind mount, используйте [Qdrant Cloud](#12-вариант-2--qdrant-cloud) или совместимую Linux-файловую систему.

Не выбирайте папку с чужими данными. Для учебной работы на доверенном компьютере можно использовать стандартную публикацию портов Docker Desktop. Не открывайте незащищённый Qdrant в Интернет или недоверенную сеть. Если нужен доступ только с этого компьютера, используйте [вариант B](#1132-вариант-b--файл-установки-и-запуска-qdrant) или [вариант C](#1133-вариант-c--команды-для-ручной-установки-и-запуска-qdrant): в них привязка к 127.0.0.1 задана явно.

6. Нажмите **Run**. В разделе **Containers** дождитесь статуса **Running**, при необходимости проверьте **Logs**. В **Inspect → NetworkSettings.Ports** проверьте публикацию портов 6333 и 6334. Значения HostIp `0.0.0.0` и `::` — нормальный результат стандартного запуска через Docker Desktop; `127.0.0.1` и `::1` означают привязку только к loopback. Останавливать контейнер только из-за `0.0.0.0` или `::` не требуется. При публикации на всех интерфейсах ограничьте доступ из недоверенных сетей; для доступа только с этого компьютера предпочтительна явная loopback-привязка.
7. Откройте [Dashboard](http://localhost:6333/dashboard) и [REST API — коллекции](http://localhost:6333/collections). У новой базы список коллекций пустой.

   Откройте раздел **Collections** в Qdrant Dashboard.

   ![Qdrant Dashboard — пример списка коллекций](assets/qdrant-select-collection.png)

   *Пример из [официального курса Qdrant](https://qdrant.tech/course/essentials/day-0/qdrant-cloud/#inside-a-collection). На скриншоте уже есть учебная коллекция star_charts; сразу после новой установки список будет пустым. Создавать эту коллекцию для проверки не требуется. Вид интерфейса зависит от версии Qdrant.*

**Если Qdrant уже установлен**

Откройте Docker Desktop → Containers, найдите qdrant_cntr или проект Qdrant и нажмите Start (если остановлен). Проверьте Dashboard. Для остановки используйте Stop, не Delete.

Вариант A через Docker Desktop создаёт отдельный контейнер, а не Compose-проект с сетью app-network. Для подключения из локального n8n в Docker Desktop сначала проверьте адрес `http://host.docker.internal:6333` по [инструкции подключения](#311-вариант-1--локальное-подключение-к-qdrant). Не запускайте одновременно UI-вариант и Compose: совпадут имя контейнера и порты. При переходе между способами остановите старый контейнер, сохраните данные и удалите только контейнер, если требуется освободить имя; сделайте резервную копию и перенесите данные в Qdrant/.vlm_data либо другой поддерживаемый каталог внутри компонента, явно указанный в .env. Не удаляйте каталог данных. Если вариант A работает, перейдите к [разделу 1.1.4](#114-проверка-и-остановка-qdrant).

[Docker Desktop — Docker Hub и другие разделы](https://docs.docker.com/desktop/use-desktop/) · [Docker Hub Quickstart](https://docs.docker.com/docker-hub/quickstart/) · [Docker Desktop — Images](https://docs.docker.com/desktop/use-desktop/images/) · [Qdrant Local Quickstart](https://qdrant.tech/documentation/quickstart/) · [Требования к хранилищу](https://qdrant.tech/documentation/install/).

<a name="132-вариант-b--файл-установки-и-запуска-qdrant"></a>

#### 1.1.3.2. Вариант B — Файл установки и запуска Qdrant

Выберите только свою ОС: [macOS](#11321-macos) или [Windows](#11322-windows). Docker Desktop должен быть запущен.

<a name="1321-macos"></a>

##### 1.1.3.2.1. macOS

**Для macOS:** в Finder откройте папку Qdrant скачанного Infrastructure и дважды нажмите [qdrant-dck-cmps-up-mac.command](qdrant-dck-cmps-up-mac.command).

Если Finder не запускает файл или удобнее запускать его из Terminal, выполните из корня Infrastructure:

```bash
sh Qdrant/qdrant-dck-cmps-up-mac.command
```

<a name="1322-windows"></a>

##### 1.1.3.2.2. Windows

**Для Windows:** в Проводнике откройте папку Qdrant скачанного Infrastructure и дважды нажмите [qdrant-dck-cmps-up-win.cmd](qdrant-dck-cmps-up-win.cmd).

Если удобнее запустить файл из PowerShell, выполните из корня Infrastructure:

```powershell
.\Qdrant\qdrant-dck-cmps-up-win.cmd
```

**Ожидаемый результат для обеих ОС:** скрипт создаёт `.env` при необходимости, проверяет сеть `app-network`, запускает Qdrant через Docker Compose, ожидает готовности API и открывает Dashboard. В консоли появляется `Qdrant is ready`. При повторном запуске используются существующие контейнер и данные.

<a name="133-вариант-c--команды-для-ручной-установки-и-запуска-qdrant"></a>

#### 1.1.3.3. Вариант C — Команды для ручной установки и запуска Qdrant

Выполните общие шаги [1.1.1. Скачивание Infrastructure](#111-скачивание-infrastructure) и [1.1.2. Подготовка Docker](#112-подготовка-docker). Выберите команды только для своей ОС: [macOS / Linux](#11331-macos--linux) или [Windows](#11332-windows). Команды используют тот же Compose-файл, что и вариант B.

<a name="1331-macos--linux"></a>

##### 1.1.3.3.1. macOS / Linux

**Для macOS / Linux:** откройте Terminal в корне Infrastructure и выполните:

```bash
cd Qdrant
[ -f .env ] || cp .env.example .env
docker network inspect app-network >/dev/null 2>&1 || docker network create app-network
docker compose --env-file .env -f docker-compose.yml up -d
```

<a name="1332-windows"></a>

##### 1.1.3.3.2. Windows

**Для Windows:** откройте PowerShell в корне Infrastructure и выполните:

```powershell
cd Qdrant
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
docker network inspect app-network 2>$null
if ($LASTEXITCODE -ne 0) { docker network create app-network }
docker compose --env-file .env -f docker-compose.yml up -d
```

Docker автоматически скачает образ Qdrant при необходимости. Данные по умолчанию находятся в `Qdrant/.vlm_data`; параметр `QDRANT_DATA_PATH=./.vlm_data` задан в `.env.example`. Существующий `.env` не перезаписывается. Если данные ранее лежали в `Qdrant/Data`, укажите старый путь в `.env` либо перенесите данные после остановки контейнера и резервного копирования. Старый контейнер, созданный отдельной командой docker run, не переносит данные автоматически: не удаляйте его данные и освободите порт 6333 перед запуском Compose.

<a name="14-проверка-и-остановка-qdrant"></a>

### 1.1.4. Проверка и остановка Qdrant

В UI Docker Desktop → Containers проверьте статус Running, логи и кнопку Stop. Для проверки API откройте Dashboard. Для варианта A достаточно проверки и остановки в Docker Desktop и браузере; Compose-файлы проверки и остановки ниже относятся только к вариантам B и C. Для них вернитесь в корень репозитория. Дождитесь готовности Qdrant.

| Действие | Для macOS | Для Windows |
|---|---|---|
| Проверка | [qdrant-check-mac.command](qdrant-check-mac.command) | [qdrant-check-win.cmd](qdrant-check-win.cmd) |
| Остановка | [qdrant-dck-cmps-down-mac.command](qdrant-dck-cmps-down-mac.command) | [qdrant-dck-cmps-down-win.cmd](qdrant-dck-cmps-down-win.cmd) |

**Для macOS:** откройте нужный файл двойным щелчком в Finder.

**Для Windows:** откройте нужный файл двойным щелчком в Проводнике.

Команды для проверки Qdrant:

```bash
docker compose -f Qdrant/docker-compose.yml ps
curl http://localhost:6333/collections
```

**Для Windows:** используйте `curl.exe` вместо `curl`.

Для остановки вручную: `docker compose -f Qdrant/docker-compose.yml down`. Данные сохраняются. Если продолжаете практику RAG, не останавливайте Qdrant — перейдите к [разделу 2](#2-проверка-qdrant-через-ai-agents-lab--rag).

- [REST API](http://localhost:6333)
- [Dashboard](http://localhost:6333/dashboard)
- [Список коллекций](http://localhost:6333/collections)

Параметры подключения:

```text
QDRANT_URL=http://localhost:6333
QDRANT_API_KEY=
```

Локальная база без аутентификации предназначена для учебной среды; не публикуйте её в интернете.

[Техническая документация Qdrant](README_Qdrant.md) · [Официальная инструкция](https://qdrant.tech/documentation/quickstart/)

<a name="2-вариант-2--qdrant-cloud"></a>

## 1.2. Вариант 2 — Qdrant Cloud

<a name="21-создание-кластера-через-qdrant-cloud-console"></a>

### 1.2.1. Создание кластера через Qdrant Cloud Console

1. Откройте [cloud.qdrant.io](https://cloud.qdrant.io/).
2. Зарегистрируйтесь через электронную почту, Google или GitHub.
3. В разделе Clusters выберите **Create a Free Cluster**.
4. Укажите имя `ai-agents-lab`, доступного провайдера и регион.
5. Нажмите **Create Free Cluster** и дождитесь готовности кластера.

   ![Qdrant Cloud Console — форма Create a Free Cluster](assets/qdrant-create-cluster.png)

   *Источник: [официальный курс Qdrant](https://qdrant.tech/course/essentials/day-0/qdrant-cloud/#create-your-cluster). Выбирайте форму Create a Free Cluster, а не Create a Dedicated Cluster. Доступные регионы и параметры бесплатного тарифа могут отличаться от показанных на скриншоте.*

6. Сохраните Database API Key, выданный при создании. Для лабораторной работы нужны права чтения и записи. При необходимости создайте ключ в разделе API Keys кластера.
7. В информации о кластере скопируйте **Cluster Endpoint** целиком, включая порт, если он указан.

<a name="22-параметры-подключения"></a>

### 1.2.2. Параметры подключения

```text
QDRANT_URL=https://YOUR_CLUSTER.cloud.qdrant.io
QDRANT_API_KEY=YOUR_API_KEY
```

Это примеры: замените их своими значениями. Не публикуйте ключ в GitHub, презентациях, скриншотах и общих workflow.

<a name="23-проверка-через-qdrant-dashboard"></a>

### 1.2.3. Проверка через Qdrant Dashboard

Откройте Dashboard из личного кабинета кластера или добавьте `/dashboard` к его URL. В интерфейсе можно управлять коллекциями, смотреть точки, векторы и метаданные, выполнять REST-запросы.

<a name="24-команды-для-проверки-rest-api"></a>

### 1.2.4. Команды для проверки REST API

Выполните в терминале (Windows PowerShell: используйте `curl.exe` вместо `curl`):

```bash
curl -H "api-key: YOUR_API_KEY" "https://YOUR_CLUSTER.cloud.qdrant.io/collections"
```

Подставьте точный Cluster Endpoint. Пример ответа пустой базы:

```json
{"result":{"collections":[]},"status":"ok","time":0.0001}
```

[Официальная инструкция Qdrant Cloud](https://qdrant.tech/documentation/cloud-quickstart/)

После создания кластера перейдите к [проверке через AI Agents Lab — RAG](#2-проверка-qdrant-через-ai-agents-lab--rag). Если браузер блокирует прямые запросы к Qdrant Cloud из-за CORS, используйте Universal HTTP Proxy по инструкции раздела 2. Для серверных запросов n8n Proxy не нужен.

<a name="3-проверка-qdrant-через-ai-agents-lab--rag"></a>

# 2. Проверка Qdrant через AI Agents Lab — RAG

Этот раздел подходит для обоих вариантов Qdrant: Local и Cloud. Проверяется доступ к базе из браузера, без n8n и без настройки модели эмбеддингов.

## 2.1. Настройка подключения к Qdrant

1. Откройте [AI Agents Lab → RAG](https://ai-agents-lab.gkorobkov.ru/?page=rag).
2. Если настройки скрыты, нажмите кнопку <img src="assets/rag-ui/rag-settings.svg" width="26" height="26" alt="Шестерёнка"> **«Настройки RAG»** в верхней части страницы.
3. В блоке **«RAG-система»** выберите свой профиль Qdrant. При необходимости нажмите кнопку <img src="assets/rag-ui/rag-clone.svg" width="26" height="26" alt="Два листа"> **«Клонировать RAG-профиль»**, затем <img src="assets/rag-ui/rag-rename.svg" width="26" height="26" alt="Карандаш"> **«Переименовать RAG-профиль»** и задайте имя копии, например Qdrant Local или Qdrant Cloud. Подтвердите имя клавишей Enter. Это позволит сохранить настройки двух подключений отдельно.
4. Заполните поля блока «RAG-система» для выбранного варианта. **Выберите только один вариант**, соответствующий установленному Qdrant:

| Элемент интерфейса | [Вариант 1 — Qdrant Local](#211-вариант-1--qdrant-local) | [Вариант 2 — Qdrant Cloud](#212-вариант-2--qdrant-cloud) |
|---|---|---|
| REST URL | `http://localhost:6333` | Cluster Endpoint из Qdrant Cloud |
| API-ключ Qdrant | Оставьте пустым (если локальная аутентификация не настроена) | Database API Key вашего кластера |
| use Proxy рядом с REST URL Qdrant | Выключен | Сначала выключен; включите при ошибке CORS |

<a name="31-qdrant-local"></a>

<a name="311-вариант-1--qdrant-local"></a>

### 2.1.1. Вариант 1 — Qdrant Local

Убедитесь, что локальный контейнер запущен и [Dashboard](http://localhost:6333/dashboard) открывается. В блоке «RAG-система» задайте REST URL `http://localhost:6333`, очистите API-ключ Qdrant, если он остался от облачного профиля, и снимите флажок **use Proxy**.

Если браузер запросит разрешение на доступ к локальной сети, разрешите его для доверенного сайта AI Agents Lab. Если соединение не проходит, проверьте доступность localhost и разрешения браузера. Не включайте Proxy для localhost: Universal HTTP Proxy предназначен для публичных внешних API и блокирует локальные адреса.

Перейдите к [разделу 2.2 — проверка подключения](#22-проверка-подключения-и-получение-коллекций).

<a name="32-qdrant-cloud"></a>

<a name="312-вариант-2--qdrant-cloud"></a>

### 2.1.2. Вариант 2 — Qdrant Cloud

В блоке «RAG-система» укажите REST URL кластера (не адрес cloud.qdrant.io личного кабинета) и Database API Key. Сначала оставьте **use Proxy** выключенным и попробуйте выполнить [проверку подключения](#22-проверка-подключения-и-получение-коллекций).

Если браузер блокирует запросы (CORS), выполните следующие действия:

1. Запустите [Universal HTTP Proxy](../proxy/README_proxy_Setup_ru.md#32-вариант-b--файл-установки-и-запуска-proxy). В качестве доверенного origin укажите `https://ai-agents-lab.gkorobkov.ru`.
2. В блоке «RAG-система» рядом с REST URL Qdrant включите флажок **use Proxy**.
3. Нажмите значок <img src="assets/rag-ui/rag-proxy-help.svg" width="26" height="26" alt="Вопросительный знак"> **?** рядом с use Proxy (настройки прокси). В поле **Proxy URL** введите адрес из консоли запущенного Proxy, например `http://localhost:8080`.
4. Нажмите **«Сохранить и проверить»**. Ожидаемый статус — «Прокси подключён». Если браузер запросит доступ к локальной сети, разрешите его для доверенного сайта.
5. Повторите проверку подключения и получение коллекций. Не заменяйте REST URL Qdrant адресом Proxy: это два отдельных поля.

Ключ базы передаётся выбранному сервису и Proxy при его использовании. Не публикуйте его. Адрес Proxy общий для OpenAI API, Tools и RAG, но флажки use Proxy для Qdrant и OpenAI API независимы.

<a name="33-проверка-подключения-и-получение-коллекций"></a>

<a name="32-проверка-подключения-и-получение-коллекций"></a>

## 2.2. Проверка подключения и получение коллекций

1. В блоке «RAG-система» нажмите **«Проверить подключение»**. Ожидаемый результат — сообщение «Готов · Qdrant» с номером версии (либо «Готов · версия недоступна»); запрос `GET /readyz` должен завершиться успешно.
2. Откройте вкладку **«Коллекции»** и нажмите расположенную рядом кнопку <img src="assets/rag-ui/rag-refresh.svg" width="26" height="26" alt="Круговые стрелки"> **«Обновить коллекции»** (название видно при наведении мыши; эта кнопка получает список коллекций). Ожидаемый результат — «Найдено Коллекций: N». Если база новая, результат 0 и сообщение «Коллекций пока нет» означают успешное подключение. Если список уже есть, откроется таблица коллекций.
3. Для проверки только Qdrant не требуется заполнять блок **OpenAI API**, нажимать «Получить список» моделей или создавать коллекцию. Общий индикатор может быть жёлтым, если Qdrant подключён, но провайдер OpenAI API ещё не проверен: это не ошибка Qdrant.

При необходимости полной проверки RAG (создание документов и поиск по смыслу) отдельно настройте OpenAI API и модель эмбеддингов. Для дальнейшей практики откройте [лабораторные работы AI Agents Lab](https://ai-agents-lab.gkorobkov.ru/?page=labs). Для текущей проверки подключения к Qdrant достаточно успешного получения списка коллекций.

*Иконки кнопок взяты из [исходного кода AI Agents Lab](https://github.com/gkorobkov/AI-Agents-Lab/tree/360e3a070373360c1d9f088f54ac8f0f435348d1/ui) (rag-console.js, rag-profiles.js); значок Proxy воспроизведён по local_proxy_controls.js и CSS. Для читаемости в README иконки показаны на тёмной подложке.*

<a name="4-подключение-к-n8n"></a>

<a name="3-подключение-к-n8n"></a>

# 3. Необязательный шаг — Подключение к n8n

**Необязательный шаг.** Выполняйте этот раздел только если планируете использовать Qdrant в n8n. Для установки Qdrant и проверки его работы через AI Agents Lab подключение к n8n не требуется. Если n8n не используется, пропустите этот раздел.

Если вы используете **локальные n8n и Qdrant на одном компьютере с Docker Desktop (macOS или Windows)**, сначала проверьте подключение из n8n по адресу `http://host.docker.internal:6333`. Это простой вариант для учебной среды: если проверка успешна, дополнительно объединять контейнеры в сеть не нужно.

<a name="41-настройка-подключения-к-qdrant"></a>

## 3.1. Настройка подключения к Qdrant

Выберите **только один** вариант подключения в зависимости от того, где запущены n8n и Qdrant.

| Вариант подключения | Qdrant URL в n8n |
|---|---|
| Вариант 1 — локальное подключение к Qdrant на том же компьютере | [Docker Desktop: `http://host.docker.internal:6333`; без Docker: `http://localhost:6333`](#311-вариант-1--локальное-подключение-к-qdrant) |
| Вариант 2 — n8n и Qdrant в общей Docker-сети | [`http://qdrant_cntr:6333`](#312-вариант-2--подключение-через-общую-docker-сеть) |
| Вариант 3 — Qdrant Cloud (n8n локальный или облачный) | [Cluster Endpoint](#313-вариант-3--подключение-к-qdrant-cloud) |

Если n8n работает в Docker, `localhost` внутри него указывает на сам контейнер n8n, а не на компьютер пользователя. Docker Desktop предоставляет специальное DNS-имя `host.docker.internal` для обращения из контейнера к сервисам компьютера. См. [документацию Docker](https://docs.docker.com/desktop/features/networking/networking-how-tos/#connect-a-container-to-a-service-on-the-host).

<a name="41-проверка-локального-подключения-в-n8n"></a>

<a name="411-вариант-1--локальное-подключение-к-qdrant"></a>

### 3.1.1. Вариант 1 — Локальное подключение к Qdrant

Если n8n и Qdrant уже установлены на одном компьютере, выполните проверку без изменения Docker Compose и без создания дополнительных сетей.

1. В Docker Desktop → Containers убедитесь, что оба приложения запущены.
2. В браузере откройте [Qdrant Dashboard](http://localhost:6333/dashboard) или [список коллекций](http://localhost:6333/collections). У новой базы пустой список — нормальный результат.
3. Откройте [локальный n8n](http://localhost:5678/) (если меняли порт, используйте свой адрес).
4. Добавьте в workflow ноду **Qdrant Vector Store**. В поле выбора учётных данных (Credential to connect with) выберите **Create new credential** или откройте уже созданные Qdrant API credentials.
5. На вкладке **Connection** заполните поля:

| Поле | Значение |
|---|---|
| Имя credentials | Local Qdrant account |
| API Key | Оставьте пустым, если локальная аутентификация Qdrant не настроена |
| Qdrant URL | `http://host.docker.internal:6333` |

Если используется n8n непосредственно в ОС, без Docker, в поле Qdrant URL укажите `http://localhost:6333`.

6. Нажмите **Save**. Ожидается зелёное сообщение **Connection tested successfully**. Для повторной проверки нажмите **Retry**, если кнопка отображается.
7. Перейдите к [выбору коллекции в Qdrant Vector Store](#32-выбор-коллекции-в-qdrant-vector-store).

Если тест успешен, переходите к настройке workflow. Другие способы подключения не требуются. Если браузер открывает Qdrant, но n8n не подключается по `host.docker.internal`, проверьте, что n8n и Qdrant запущены на одном компьютере. Доступ через этот адрес зависит от конфигурации Docker Desktop и публикации порта. При необходимости используйте [вариант с общей Docker-сетью](#312-вариант-2--подключение-через-общую-docker-сеть). Не открывайте порт Qdrant на всех сетевых интерфейсах ради подключения.

<a name="42-подключение-через-общую-docker-сеть"></a>

<a name="412-вариант-2--подключение-через-общую-docker-сеть"></a>

### 3.1.2. Вариант 2 — Подключение через общую Docker-сеть

Если предыдущий способ не сработал или вы хотите обращаться к Qdrant напрямую из контейнера n8n, подключите оба контейнера к одной пользовательской Docker-сети.

В Docker Desktop → Containers найдите фактические имена контейнеров n8n и Qdrant. Qdrant, установленный через файлы Infrastructure, называется `qdrant_cntr` и уже подключён к `app-network`. Для установки через Docker Desktop UI имя n8n — `n8n-ui`, если вы использовали предложенные параметры. Для Compose имя n8n зависит от проекта.

**Для macOS:** откройте Terminal.

**Для Windows:** откройте PowerShell.

Если сети `app-network` ещё нет, создайте её:

```bash
docker network create app-network
```

Подключите контейнеры, которые ещё не входят в эту сеть (замените имена фактическими, если они отличаются):

```bash
docker network connect app-network qdrant_cntr
docker network connect app-network N8N_CONTAINER_NAME
```

Проверьте состав сети:

```bash
docker network inspect app-network
```

Оба контейнера должны отображаться в списке Containers. В Qdrant API credentials в n8n укажите `http://qdrant_cntr:6333` (или фактическое имя Qdrant), оставьте API Key пустым для базы без аутентификации и сохраните credentials. Ожидается **Connection tested successfully**.

<a name="43-подключение-к-qdrant-cloud"></a>

<a name="413-вариант-3--подключение-к-qdrant-cloud"></a>

### 3.1.3. Вариант 3 — Подключение к Qdrant Cloud

Если вы используете облачный n8n (например, n8n Cloud или Amvera), а Qdrant запущен на вашем ноутбуке, адреса localhost и host.docker.internal не обеспечат доступ к этой базе. Для такого сценария рекомендуется Qdrant Cloud.

В Qdrant API credentials укажите точный Cluster Endpoint и Database API Key из [раздела 1.2](#12-вариант-2--qdrant-cloud). Нажмите Save и убедитесь, что появилось **Connection tested successfully**. Этот же вариант подходит для локального n8n с облачным Qdrant. Universal HTTP Proxy для серверных запросов n8n не нужен.

<a name="44-выбор-коллекции-в-qdrant-vector-store"></a>

<a name="42-выбор-коллекции-в-qdrant-vector-store"></a>

## 3.2. Выбор коллекции в Qdrant Vector Store

В ноде **Qdrant Vector Store** выберите сохранённые credentials и нужную коллекцию (например, `course_docs`). Размерность векторов коллекции должна соответствовать выбранной модели эмбеддингов. Не смешивайте эмбеддинги разных моделей в одной коллекции.

Установить n8n можно по [отдельной инструкции](../n8n/README_n8n_Setup_ru.md).

<a name="5-troubleshooting--типовые-проблемы"></a>

# 4. Troubleshooting — типовые проблемы

| Проблема | Решение |
|---|---|
| Docker daemon недоступен | Запустите Docker Desktop или Docker Engine |
| Имя qdrant_cntr уже занято | Проверьте `docker ps -a`, проверьте принадлежность существующего контейнера этому проекту |
| Порт 6333 занят | Освободите порт; проверьте, не работает ли другой контейнер Qdrant |
| HTTP 401/403 | Проверьте ключ кластера и его права |
| CORS | Для Cloud см. [настройку Proxy в RAG](#212-вариант-2--qdrant-cloud); для Local проверьте разрешения браузера, Proxy для localhost не используйте |
| n8n в Docker не видит localhost | Для локального Docker Desktop сначала проверьте `http://host.docker.internal:6333`; если не работает, используйте [общую сеть](#312-вариант-2--подключение-через-общую-docker-сеть). Для облачного n8n используйте Qdrant Cloud |
| Ошибка размерности | Сверьте размерность коллекции и модели эмбеддингов |

<a name="6-чек-лист-готовности"></a>

# 5. Чек-лист готовности

- [ ] Выбран Qdrant Local или Qdrant Cloud.
- [ ] База данных запущена.
- [ ] URL и, при необходимости, API Key получены.
- [ ] REST API возвращает список коллекций.
- [ ] Dashboard открывается.
- [ ] В AI Agents Lab → RAG успешно получен список коллекций.
- [ ] Подключение из n8n проверено (только если используется n8n; необязательно).

[К оглавлению Infrastructure](../README_ru.md)
