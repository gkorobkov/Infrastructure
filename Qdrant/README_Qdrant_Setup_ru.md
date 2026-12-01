# Qdrant — установка и настройка

**AI Agents Lab — RAG (Retrieval-Augmented Generation)**

Для практики требуется векторная база данных Qdrant для хранения эмбеддингов и семантического поиска. Выберите **только один** из двух вариантов установки:

1. **Qdrant Local** — локально через Docker.
2. **Qdrant Cloud** — облачная база данных без установки Docker.

- [Лабораторные работы](https://ai-agents-lab.gkorobkov.ru/?page=labs)
- [AI Agents Lab — GitHub](https://github.com/gkorobkov/AI-Agents-Lab)
- [Infrastructure — GitHub](https://github.com/gkorobkov/Infrastructure)

| Параметр | **1) Qdrant Local** | **2) Qdrant Cloud** |
|---|---|---|
| Размещение | Компьютер пользователя | Облако |
| Стоимость | Бесплатно | Бесплатный тариф при доступности |
| Регистрация | Нет | Да |
| Docker | Нужен | Не нужен |
| API Key | По умолчанию нет | Нужен |
| URL | HTTP | HTTPS |
| Облачный n8n | Требует отдельной настройки | Доступен напрямую |

Для облачного n8n рекомендуется Qdrant Cloud, для локального n8n можно выбрать Qdrant Local.

## 1. Вариант 1 — Qdrant Local через Docker

### 1.1. Скачивание Infrastructure

Если Infrastructure уже скачан, пропустите этот шаг. Иначе выберите **только один** способ скачивания: Git или ZIP.

**Вариант A — Git** (если Git установлен). Откройте Terminal или PowerShell в папке, куда хотите скачать проект:

```bash
git clone https://github.com/gkorobkov/Infrastructure.git
cd Infrastructure
```

**Вариант B — ZIP.** Откройте [Infrastructure](https://github.com/gkorobkov/Infrastructure), выберите Code → Download ZIP или [скачайте архив](https://github.com/gkorobkov/Infrastructure/archive/refs/heads/main.zip). Распакуйте архив и откройте папку Infrastructure-main в Finder или Проводнике. Терминал не нужен.

Скачайте весь репозиторий. Для остальных компонентов повторное скачивание не требуется.

### 1.2. Подготовка Docker

Сначала установите Docker Desktop по [инструкции для macOS и Windows](../Docker/README_Docker_Setup_ru.md). Если Docker уже работает, повторно устанавливать его не нужно.

### 1.3. Установка и запуск Qdrant

Доступны три альтернативных способа. **Выберите только один вариант (A, B или C). Не выполняйте их последовательно.**

- Вариант A — через Docker Desktop UI (отдельный контейнер).
- Вариант B — через файл установки и запуска (Docker Compose).
- Вариант C — вручную через Terminal или PowerShell (Docker Compose).

После успешного запуска перейдите к проверке работы приложения.

#### 1.3.1. Вариант A — Установка и запуск Qdrant через Docker Desktop UI

**Если Qdrant ещё не установлен**

1. Откройте Docker Desktop и дождитесь запуска Engine.
2. До запуска настройте [публикацию портов только на localhost](../Docker/README_Docker_Setup_ru.md#3-настройка-локального-доступа-через-docker-desktop-ui). Это общая настройка Docker Desktop через UI.
3. Через поиск Docker Desktop найдите официальный образ [qdrant/qdrant](https://hub.docker.com/r/qdrant/qdrant). Выберите тег latest и нажмите Pull. Если образ уже скачан, откройте Images → Local.
4. В строке qdrant/qdrant:latest нажмите Run и раскройте Optional settings.
5. Введите параметры контейнера:

| Поле | Значение |
|---|---|
| Container name | qdrant_cntr |
| Ports — Host port для 6333/tcp | 6333 |
| Ports — Host port для 6334/tcp | 6334 |
| Volumes — Host path | абсолютный путь к локальной папке для данных |
| Volumes — Container path | /qdrant/storage |

Для новой установки в Host path выберите пустую папку для данных. Если репозиторий скачан и Qdrant/.vlm_data уже существует и пуста, можно выбрать её. Иначе создайте через Finder или Проводник отдельную папку вне Git-репозитория, например Documents/Qdrant/data. Скрытые папки показываются в Finder через Cmd+Shift+., в Windows — Вид → Показать → Скрытые элементы. Не выбирайте папку с чужими данными. На Windows Qdrant предупреждает о возможной несовместимости файловой системы bind mount; при ошибках хранения используйте Qdrant Cloud или совместимую Linux-файловую систему, не отключая проверку.

6. Нажмите Run. В разделе Containers дождитесь статуса Running, проверьте Logs и Inspect → NetworkSettings.Ports: HostIp должен быть 127.0.0.1 или ::1, а не 0.0.0.0/::. При небезопасной привязке остановите контейнер.
7. Откройте [Dashboard](http://localhost:6333/dashboard) и [REST API — коллекции](http://localhost:6333/collections). У новой базы список коллекций пустой.

**Если Qdrant уже установлен**

Откройте Docker Desktop → Containers, найдите qdrant_cntr или проект Qdrant и нажмите Start (если остановлен). Проверьте Dashboard. Для остановки используйте Stop, не Delete.

Вариант A через Docker Desktop создаёт отдельный контейнер, а не Compose-проект с сетью app-network. Для интеграции с n8n в Docker проще использовать файл запуска и сетевые настройки из раздела 3. Не запускайте одновременно UI-вариант и Compose: совпадут имя контейнера и порты. При переходе между способами остановите старый контейнер, сохраните данные и удалите только контейнер, если требуется освободить имя; сделайте резервную копию и перенесите данные в Qdrant/.vlm_data либо другой поддерживаемый каталог внутри компонента, явно указанный в .env. Не удаляйте каталог данных. Если вариант A работает, перейдите к разделу 1.4.

[Docker Desktop — Images](https://docs.docker.com/desktop/use-desktop/images/) · [Qdrant Local Quickstart](https://qdrant.tech/documentation/quickstart/) · [Требования к хранилищу](https://qdrant.tech/documentation/install/).

#### 1.3.2. Вариант B — Файл установки и запуска Qdrant

Запустите Docker Desktop и дождитесь готовности. В Finder откройте папку Qdrant и дважды нажмите [qdrant-dck-cmps-up-mac.command](qdrant-dck-cmps-up-mac.command); в Проводнике Windows — [qdrant-dck-cmps-up-win.cmd](qdrant-dck-cmps-up-win.cmd). Скрипт создаёт .env при необходимости, запускает контейнер, ждёт готовности API и открывает Dashboard. Ожидается Qdrant is ready.

Если удобнее запускать файл из терминала, из корня репозитория:

**macOS — Terminal:**

```bash
sh Qdrant/qdrant-dck-cmps-up-mac.command
```

**Windows — PowerShell:**

```powershell
.\Qdrant\qdrant-dck-cmps-up-win.cmd
```

Скрипт создаёт сеть app-network при необходимости и запускает Qdrant через Docker Compose. При повторном запуске используется тот же контейнер и данные.

#### 1.3.3. Вариант C — Команды для ручной установки и запуска Qdrant

Выполните общие шаги 1.1–1.2 и откройте терминал в корне Infrastructure. Команды выполняют те же действия с тем же Compose-файлом.

**macOS / Linux — Terminal:**

```bash
cd Qdrant
[ -f .env ] || cp .env.example .env
docker network inspect app-network >/dev/null 2>&1 || docker network create app-network
docker compose --env-file .env -f docker-compose.yml up -d
```

**Windows — PowerShell:**

```powershell
cd Qdrant
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
docker network inspect app-network 2>$null
if ($LASTEXITCODE -ne 0) { docker network create app-network }
docker compose --env-file .env -f docker-compose.yml up -d
```

Docker автоматически скачает образ Qdrant при необходимости. Данные по умолчанию находятся в `Qdrant/.vlm_data`; параметр `QDRANT_DATA_PATH=./.vlm_data` задан в `.env.example`. Существующий `.env` не перезаписывается. Если данные ранее лежали в `Qdrant/Data`, укажите старый путь в `.env` либо перенесите данные после остановки контейнера и резервного копирования. Старый контейнер, созданный отдельной командой docker run, не переносит данные автоматически: не удаляйте его данные и освободите порт 6333 перед запуском Compose.

### 1.4. Проверка и остановка Qdrant

В UI Docker Desktop → Containers проверьте статус Running, логи и кнопку Stop. Для проверки API откройте Dashboard. Для варианта A достаточно проверки и остановки в Docker Desktop и браузере; Compose-файлы проверки и остановки ниже относятся только к вариантам B и C. Для них вернитесь в корень репозитория. Дождитесь готовности Qdrant.

| Действие | Windows (PowerShell) | macOS (Terminal) |
|---|---|---|
| Проверка | `.\Qdrant\qdrant-check-win.cmd` | `sh Qdrant/qdrant-check-mac.command` |
| Остановка | `.\Qdrant\qdrant-dck-cmps-down-win.cmd` | `sh Qdrant/qdrant-dck-cmps-down-mac.command` |

Команды для проверки Qdrant:

```bash
docker compose -f Qdrant/docker-compose.yml ps
curl http://localhost:6333/collections
```

В Windows используйте curl.exe. Для остановки вручную: `docker compose -f Qdrant/docker-compose.yml down`. Данные сохраняются.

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

## 2. Вариант 2 — Qdrant Cloud

### 2.1. Создание кластера через Qdrant Cloud Console

1. Откройте [cloud.qdrant.io](https://cloud.qdrant.io/).
2. Зарегистрируйтесь через электронную почту, Google или GitHub.
3. В разделе Clusters выберите **Create a Free Cluster**.
4. Укажите имя `ai-agents-lab`, доступного провайдера и регион.
5. Нажмите **Create Free Cluster** и дождитесь готовности кластера.
6. Сохраните Database API Key, выданный при создании. Для лабораторной работы нужны права чтения и записи. При необходимости создайте ключ в разделе API Keys кластера.
7. В информации о кластере скопируйте **Cluster Endpoint** целиком, включая порт, если он указан.

### 2.2. Параметры подключения

```text
QDRANT_URL=https://YOUR_CLUSTER.cloud.qdrant.io
QDRANT_API_KEY=YOUR_API_KEY
```

Это примеры: замените их своими значениями. Не публикуйте ключ в GitHub, презентациях, скриншотах и общих workflow.

### 2.3. Проверка через Qdrant Dashboard

Откройте Dashboard из личного кабинета кластера или добавьте `/dashboard` к его URL. В интерфейсе можно управлять коллекциями, смотреть точки, векторы и метаданные, выполнять REST-запросы.

### 2.4. Команды для проверки REST API

Выполните в терминале (Windows PowerShell: используйте `curl.exe` вместо `curl`):

```bash
curl -H "api-key: YOUR_API_KEY" "https://YOUR_CLUSTER.cloud.qdrant.io/collections"
```

Подставьте точный Cluster Endpoint. Пример ответа пустой базы:

```json
{"result":{"collections":[]},"status":"ok","time":0.0001}
```

[Официальная инструкция Qdrant Cloud](https://qdrant.tech/documentation/cloud-quickstart/)

Если браузер блокирует прямые запросы к Qdrant Cloud из-за CORS, воспользуйтесь [инструкцией по запуску Universal HTTP Proxy](../proxy/README_proxy_Setup_ru.md). Для локальной базы и серверных запросов n8n Proxy не нужен.

## 3. Подключение к n8n

Используйте ноду **Qdrant Vector Store**. Создайте Qdrant credentials с URL и API Key. Для локальной базы без аутентификации ключ не нужен; если конкретная версия n8n требует заполнить поле, настройте локальную аутентификацию или используйте совместимый вариант подключения.

| Параметр | Local | Cloud |
|---|---|---|
| Qdrant URL | `http://localhost:6333` | Cluster Endpoint |
| API Key | Не нужен по умолчанию | Database API Key |
| Collection Name | `course_docs` (пример) | `course_docs` (пример) |

Размерность векторов коллекции должна соответствовать выбранной модели эмбеддингов. Не смешивайте эмбеддинги разных моделей в одной коллекции.

Установить n8n можно по [отдельной инструкции](../n8n/README_n8n_Setup_ru.md).

Если n8n работает в Docker, localhost внутри n8n — это сам контейнер n8n. Подключите оба контейнера к одной Docker-сети:

```bash
docker network connect app-network n8n
```

Замените `n8n` фактическим именем контейнера. Qdrant уже подключён к app-network при установке через Compose. Если выбран UI-вариант, сначала создайте app-network, если её ещё нет, командой `docker network create app-network`, затем подключите Qdrant командой `docker network connect app-network qdrant_cntr`. Если контейнер уже в этой сети, повторно подключать его не нужно. Для n8n, созданного через UI, имя контейнера — n8n-ui. Если n8n уже в этой сети, пропустите команду. Используйте URL `http://qdrant_cntr:6333`.

Для облачного n8n рекомендуется облачный Qdrant.

## 4. Troubleshooting — типовые проблемы

| Проблема | Решение |
|---|---|
| Docker daemon недоступен | Запустите Docker Desktop или Docker Engine |
| Имя qdrant_cntr уже занято | Проверьте `docker ps -a`, проверьте принадлежность существующего контейнера этому проекту |
| Порт 6333 занят | Освободите порт; проверьте, не работает ли другой контейнер Qdrant |
| HTTP 401/403 | Проверьте ключ кластера и его права |
| CORS | Для публичного API см. [инструкцию Proxy](../proxy/README_proxy_Setup_ru.md) |
| n8n не видит localhost | Используйте общую Docker-сеть либо Qdrant Cloud |
| Ошибка размерности | Сверьте размерность коллекции и модели эмбеддингов |

## 5. Чек-лист готовности

- [ ] Выбран Qdrant Local или Qdrant Cloud.
- [ ] База данных запущена.
- [ ] URL и, при необходимости, API Key получены.
- [ ] REST API возвращает список коллекций.
- [ ] Dashboard открывается.
- [ ] Подключение из n8n проверено.

[К оглавлению Infrastructure](../README_ru.md)
