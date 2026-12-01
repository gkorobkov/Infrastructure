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

### 1.1. Подготовка Docker

Сначала установите Docker Desktop по [инструкции для macOS и Windows](../Docker/README_Docker_Setup_ru.md). Если Docker уже работает, повторно устанавливать его не нужно.

### 1.2. Скачивание Infrastructure

Для установки исключительно через Docker Desktop скачивать репозиторий не обязательно (создайте каталог данных в удобном месте). Для файлов запуска или Compose скачайте Infrastructure. Если Infrastructure уже скачан, пропустите этот шаг. Иначе выберите один способ: Git (предпочтительно) или ZIP. Оба выполнять не нужно.

**Git:**

```bash
git clone https://github.com/gkorobkov/Infrastructure.git
cd Infrastructure
```

**ZIP:** [скачайте архив](https://github.com/gkorobkov/Infrastructure/archive/refs/heads/main.zip), распакуйте и откройте папку Infrastructure-main в Finder или Проводнике. Терминал понадобится только для команд.

### 1.3. Установка и запуск Qdrant через UI

**Если Qdrant ещё не установлен**

1. Откройте Docker Desktop и дождитесь запуска Engine.
2. Убедитесь, что порты будут опубликованы только на localhost (см. настройки ниже).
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

Для Host path используйте существующую папку Qdrant/.vlm_data (в Finder скрытые папки отображаются через Cmd+Shift+., в Windows — Вид → Показать → Скрытые элементы). Если её ещё нет, создайте через Finder или Проводник пустую папку Qdrant/ui-data и выберите её; это отдельный каталог для UI-варианта. Не выбирайте папку с чужими данными. На Windows Qdrant предупреждает о возможной несовместимости файловой системы bind mount; при ошибках хранения используйте Qdrant Cloud или совместимую Linux-файловую систему, не отключая проверку.

6. Нажмите Run. В разделе Containers дождитесь статуса Running, проверьте Logs и привязку портов в Inspect.
7. Откройте [Dashboard](http://localhost:6333/dashboard) и [REST API — коллекции](http://localhost:6333/collections). У новой базы список коллекций пустой.

**Настройка локального доступа (выполнить до Run)**

Перед первым запуском проверьте, что Docker публикует порты только на localhost. В Docker Desktop откройте Settings → Resources → Network (в некоторых версиях Settings → Network). Если есть настройка ограничения публикации портов, выберите режим localhost-only (local-only port binding). Если такой настройки нет, в Settings → Docker Engine добавьте в существующий JSON свойство `"ip": "127.0.0.1"` на верхнем уровне, не удаляя остальные настройки, и нажмите Apply & restart. Это настройка по умолчанию для сети bridge; она влияет на новые контейнеры, а перезапуск Docker может прервать работающие приложения. Если изменить настройку нельзя или локальная привязка не обеспечена, используйте файл запуска из следующего раздела: в нём адрес задан явно. Не запускайте незащищённую базу или n8n на всех сетевых интерфейсах.

После запуска откройте Containers → контейнер → Inspect и проверьте, что в NetworkSettings.Ports у опубликованных портов HostIp равен 127.0.0.1 (или ::1 для IPv6). Если видите 0.0.0.0 или ::, остановите контейнер и исправьте настройки, прежде чем вводить данные.

[Настройки Docker Desktop](https://docs.docker.com/desktop/settings-and-maintenance/settings/) · [Привязка портов к localhost](https://docs.docker.com/engine/network/port-publishing/).

**Если Qdrant уже установлен**

Откройте Docker Desktop → Containers, найдите qdrant_cntr или проект Qdrant и нажмите Start (если остановлен). Проверьте Dashboard. Для остановки используйте Stop, не Delete.

UI-вариант создаёт отдельный контейнер, а не Compose-проект с сетью app-network. Для интеграции с n8n в Docker проще использовать файл запуска и сетевые настройки из раздела 3. Не запускайте одновременно UI-вариант и Compose: совпадут имя контейнера и порты. При переходе между способами остановите старый контейнер, сохраните данные и удалите только контейнер, если требуется освободить имя; явно укажите прежний путь хранения в .env. Не удаляйте каталог данных. Если выбрали UI и всё работает, следующие варианты запуска пропустите.

[Docker Desktop — Images](https://docs.docker.com/desktop/use-desktop/images/) · [Qdrant Local Quickstart](https://qdrant.tech/documentation/quickstart/) · [Требования к хранилищу](https://qdrant.tech/documentation/install/).

### 1.4. Файл запуска Qdrant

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

### 1.5. Команды для установки и запуска Qdrant

Если выбрали UI или файл запуска, пропустите этот раздел. Команды выполняют те же действия с тем же Compose-файлом.

**Windows — PowerShell:**

```powershell
cd Qdrant
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
docker network inspect app-network 2>$null
if ($LASTEXITCODE -ne 0) { docker network create app-network }
docker compose --env-file .env -f docker-compose.yml up -d
```

**macOS / Linux — Terminal:**

```bash
cd Qdrant
[ -f .env ] || cp .env.example .env
docker network inspect app-network >/dev/null 2>&1 || docker network create app-network
docker compose --env-file .env -f docker-compose.yml up -d
```

Docker автоматически скачает образ Qdrant при необходимости. Данные по умолчанию находятся в `Qdrant/.vlm_data`; параметр `QDRANT_DATA_PATH=./.vlm_data` задан в `.env.example`. Существующий `.env` не перезаписывается. Если данные ранее лежали в `Qdrant/Data`, укажите старый путь в `.env` либо перенесите данные после остановки контейнера и резервного копирования. Старый контейнер, созданный отдельной командой docker run, не переносит данные автоматически: не удаляйте его данные и освободите порт 6333 перед запуском Compose.

### 1.6. Проверка и остановка

В UI Docker Desktop → Containers проверьте статус Running, логи и кнопку Stop. Для проверки API откройте Dashboard. Для файлов и команд проверки и остановки ниже вернитесь в корень репозитория. Дождитесь готовности Qdrant.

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

### 2.1. Регистрация и создание кластера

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

### 2.3. Проверка через Dashboard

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

Замените `n8n` фактическим именем контейнера. Qdrant уже подключён к app-network через Compose. Если n8n уже в этой сети, пропустите команду. Используйте URL `http://qdrant_cntr:6333`.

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
