# Qdrant — установка и настройка

**AI Agents Lab — RAG (Retrieval-Augmented Generation)**

Для практики требуется векторная база данных Qdrant для хранения эмбеддингов и семантического поиска. Выберите **только один** из двух вариантов установки:

1. [**Qdrant Local** — локально через Docker](#1-вариант-1--qdrant-local-через-docker).
2. [**Qdrant Cloud** — облачная база данных без установки Docker](#2-вариант-2--qdrant-cloud).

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

Если Infrastructure уже скачан, пропустите этот шаг. Иначе выберите **только один** способ скачивания: [A — Git](#111-вариант-a--git) или [B — ZIP](#112-вариант-b--zip).

#### 1.1.1. Вариант A — Git

Если Git установлен, откройте Terminal (для macOS) или PowerShell (для Windows) в папке, куда хотите скачать проект:

```bash
git clone https://github.com/gkorobkov/Infrastructure.git
cd Infrastructure
```

#### 1.1.2. Вариант B — ZIP

Откройте [Infrastructure](https://github.com/gkorobkov/Infrastructure), выберите Code → Download ZIP или [скачайте архив](https://github.com/gkorobkov/Infrastructure/archive/refs/heads/main.zip). Распакуйте архив и откройте папку Infrastructure-main в Finder или Проводнике. Терминал не нужен.

Скачайте весь репозиторий. Для остальных компонентов повторное скачивание не требуется.

### 1.2. Подготовка Docker

Если Docker Desktop ещё не установлен, выполните [инструкцию по установке и настройке Docker](../Docker/README_Docker_Setup_ru.md), включая настройку локального доступа (раздел 3 инструкции Docker).

Если Docker Desktop уже установлен и настроен, просто запустите его и дождитесь готовности Docker Engine. Повторно устанавливать или настраивать Docker не нужно.

### 1.3. Установка и запуск Qdrant

Доступны три альтернативных способа. **Выберите только один вариант (A, B или C). Не выполняйте их последовательно.**

- [Вариант A — через Docker Desktop UI, раздел Docker Hub](#131-вариант-a--установка-и-запуск-qdrant-через-docker-desktop-ui) (отдельный контейнер).
- [Вариант B — через файл установки и запуска](#132-вариант-b--файл-установки-и-запуска-qdrant) (Docker Compose).
- [Вариант C — команды для ручной установки и запуска](#133-вариант-c--команды-для-ручной-установки-и-запуска-qdrant) (Docker Compose).

После успешного запуска перейдите к [проверке работы Qdrant](#14-проверка-и-остановка-qdrant), остальные варианты пропустите. Для продолжения лабораторной работы откройте [проверку Qdrant через AI Agents Lab — RAG](#3-проверка-qdrant-через-ai-agents-lab--rag).

#### 1.3.1. Вариант A — Установка и запуск Qdrant через Docker Desktop UI

**Если Qdrant ещё не установлен**

1. Откройте Docker Desktop. В левой панели навигации выберите **Docker Hub**.
2. В разделе Docker Hub введите в поле поиска `qdrant/qdrant`. Откройте образ издателя qdrant — [qdrant/qdrant](https://hub.docker.com/r/qdrant/qdrant).
3. Выберите тег `latest` и нажмите **Pull**, чтобы скачать образ на компьютер. Дождитесь окончания загрузки.

   Если в вашей версии Docker Desktop нет отдельного раздела Docker Hub, найдите тот же образ через поиск в верхней панели Docker Desktop и нажмите Pull.
4. В левой панели выберите **Images** → **Local**. Найдите скачанный образ `qdrant/qdrant:latest` и нажмите **Run** (кнопка запуска рядом с образом). Если образ уже скачан, начните с этого шага.
5. В окне **Run a new container** раскройте **Optional settings** и заполните параметры ниже.

| Поле | Значение |
|---|---|
| Container name | qdrant_cntr |
| Ports — Host port для 6333/tcp | 6333 |
| Ports — Host port для 6334/tcp | 6334 |
| Volumes — Host path | абсолютный путь к локальной папке для данных |
| Volumes — Container path | /qdrant/storage |

Для новой установки в **Host path** выберите пустую папку данных. Если папка `Qdrant/.vlm_data` уже существует и пуста, можно использовать её. Иначе создайте отдельную папку вне Git-репозитория, например `Documents/Qdrant/data`. Укажите её абсолютный путь.

**Для macOS:** откройте Finder и создайте или выберите папку данных. Скрытые папки отображаются по Cmd+Shift+..

**Для Windows:** откройте Проводник и создайте или выберите папку данных. Скрытые папки отображаются через Вид → Показать → Скрытые элементы. Если возникают ошибки совместимости файловой системы bind mount, используйте [Qdrant Cloud](#2-вариант-2--qdrant-cloud) или совместимую Linux-файловую систему.

Не выбирайте папку с чужими данными. Не публикуйте базу без аутентификации на внешних интерфейсах. Если вы не уверены, что Docker настроен на локальную публикацию портов, выберите [вариант B](#132-вариант-b--файл-установки-и-запуска-qdrant) или [вариант C](#133-вариант-c--команды-для-ручной-установки-и-запуска-qdrant): в них привязка к 127.0.0.1 задана явно.

6. Нажмите Run. В разделе Containers дождитесь статуса Running, проверьте Logs и Inspect → NetworkSettings.Ports: HostIp должен быть 127.0.0.1 или ::1, а не 0.0.0.0/::. При небезопасной привязке остановите контейнер.
7. Откройте [Dashboard](http://localhost:6333/dashboard) и [REST API — коллекции](http://localhost:6333/collections). У новой базы список коллекций пустой.

**Если Qdrant уже установлен**

Откройте Docker Desktop → Containers, найдите qdrant_cntr или проект Qdrant и нажмите Start (если остановлен). Проверьте Dashboard. Для остановки используйте Stop, не Delete.

Вариант A через Docker Desktop создаёт отдельный контейнер, а не Compose-проект с сетью app-network. Для интеграции с n8n в Docker проще использовать [файл запуска](#132-вариант-b--файл-установки-и-запуска-qdrant) и [сетевые настройки](#4-подключение-к-n8n). Не запускайте одновременно UI-вариант и Compose: совпадут имя контейнера и порты. При переходе между способами остановите старый контейнер, сохраните данные и удалите только контейнер, если требуется освободить имя; сделайте резервную копию и перенесите данные в Qdrant/.vlm_data либо другой поддерживаемый каталог внутри компонента, явно указанный в .env. Не удаляйте каталог данных. Если вариант A работает, перейдите к [разделу 1.4](#14-проверка-и-остановка-qdrant).

[Docker Desktop — Docker Hub и другие разделы](https://docs.docker.com/desktop/use-desktop/) · [Docker Hub Quickstart](https://docs.docker.com/docker-hub/quickstart/) · [Docker Desktop — Images](https://docs.docker.com/desktop/use-desktop/images/) · [Qdrant Local Quickstart](https://qdrant.tech/documentation/quickstart/) · [Требования к хранилищу](https://qdrant.tech/documentation/install/).

#### 1.3.2. Вариант B — Файл установки и запуска Qdrant

Выберите только свою ОС: [macOS](#1321-macos) или [Windows](#1322-windows). Docker Desktop должен быть запущен.

##### 1.3.2.1. macOS

**Для macOS:** в Finder откройте папку Qdrant скачанного Infrastructure и дважды нажмите [qdrant-dck-cmps-up-mac.command](qdrant-dck-cmps-up-mac.command).

Если Finder не запускает файл или удобнее запускать его из Terminal, выполните из корня Infrastructure:

```bash
sh Qdrant/qdrant-dck-cmps-up-mac.command
```

##### 1.3.2.2. Windows

**Для Windows:** в Проводнике откройте папку Qdrant скачанного Infrastructure и дважды нажмите [qdrant-dck-cmps-up-win.cmd](qdrant-dck-cmps-up-win.cmd).

Если удобнее запустить файл из PowerShell, выполните из корня Infrastructure:

```powershell
.\Qdrant\qdrant-dck-cmps-up-win.cmd
```

**Ожидаемый результат для обеих ОС:** скрипт создаёт `.env` при необходимости, проверяет сеть `app-network`, запускает Qdrant через Docker Compose, ожидает готовности API и открывает Dashboard. В консоли появляется `Qdrant is ready`. При повторном запуске используются существующие контейнер и данные.

#### 1.3.3. Вариант C — Команды для ручной установки и запуска Qdrant

Выполните общие шаги [1.1 — скачивание](#11-скачивание-infrastructure) и [1.2 — подготовка Docker](#12-подготовка-docker). Выберите команды только для своей ОС: [macOS / Linux](#1331-macos--linux) или [Windows](#1332-windows). Команды используют тот же Compose-файл, что и вариант B.

##### 1.3.3.1. macOS / Linux

**Для macOS / Linux:** откройте Terminal в корне Infrastructure и выполните:

```bash
cd Qdrant
[ -f .env ] || cp .env.example .env
docker network inspect app-network >/dev/null 2>&1 || docker network create app-network
docker compose --env-file .env -f docker-compose.yml up -d
```

##### 1.3.3.2. Windows

**Для Windows:** откройте PowerShell в корне Infrastructure и выполните:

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

Для остановки вручную: `docker compose -f Qdrant/docker-compose.yml down`. Данные сохраняются. Если продолжаете практику RAG, не останавливайте Qdrant — перейдите к [разделу 3](#3-проверка-qdrant-через-ai-agents-lab--rag).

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

После создания кластера перейдите к [проверке через AI Agents Lab — RAG](#3-проверка-qdrant-через-ai-agents-lab--rag). Если браузер блокирует прямые запросы к Qdrant Cloud из-за CORS, используйте Universal HTTP Proxy по инструкции раздела 3. Для серверных запросов n8n Proxy не нужен.

## 3. Проверка Qdrant через AI Agents Lab — RAG

Этот раздел подходит для обоих вариантов Qdrant: Local и Cloud. Проверяется доступ к базе из браузера, без n8n и без настройки модели эмбеддингов.

1. Откройте [AI Agents Lab → RAG](https://ai-agents-lab.gkorobkov.ru/?page=rag).
2. Если настройки скрыты, нажмите кнопку с шестерёнкой **«Настройки RAG»** в верхней части страницы.
3. В блоке **«RAG-система»** выберите свой профиль Qdrant. При необходимости нажмите кнопку **«Клонировать RAG-профиль»** (значок двух листов) и переименуйте копию, например в Qdrant Local или Qdrant Cloud. Это позволит сохранить настройки двух подключений отдельно.
4. Заполните поля блока «RAG-система» для выбранного варианта:

| Элемент интерфейса | [Qdrant Local](#31-qdrant-local) | [Qdrant Cloud](#32-qdrant-cloud) |
|---|---|---|
| REST URL | `http://localhost:6333` | Cluster Endpoint из Qdrant Cloud |
| API-ключ Qdrant | Оставьте пустым (если локальная аутентификация не настроена) | Database API Key вашего кластера |
| use Proxy рядом с REST URL Qdrant | Выключен | Сначала выключен; включите при ошибке CORS |

### 3.1. Qdrant Local

Убедитесь, что локальный контейнер запущен и [Dashboard](http://localhost:6333/dashboard) открывается. В блоке «RAG-система» задайте REST URL `http://localhost:6333`, очистите API-ключ Qdrant, если он остался от облачного профиля, и снимите флажок **use Proxy**.

Если браузер запросит разрешение на доступ к локальной сети, разрешите его для доверенного сайта AI Agents Lab. Если соединение не проходит, проверьте доступность localhost и разрешения браузера. Не включайте Proxy для localhost: Universal HTTP Proxy предназначен для публичных внешних API и блокирует локальные адреса.

Перейдите к [разделу 3.3 — проверка подключения](#33-проверка-подключения-и-получение-коллекций).

### 3.2. Qdrant Cloud

В блоке «RAG-система» укажите REST URL кластера (не адрес cloud.qdrant.io личного кабинета) и Database API Key. Сначала оставьте **use Proxy** выключенным и попробуйте выполнить [проверку подключения](#33-проверка-подключения-и-получение-коллекций).

Если браузер блокирует запросы (CORS), выполните следующие действия:

1. Запустите [Universal HTTP Proxy](../proxy/README_proxy_Setup_ru.md#32-вариант-b--файл-установки-и-запуска-proxy). В качестве доверенного origin укажите `https://ai-agents-lab.gkorobkov.ru`.
2. В блоке «RAG-система» рядом с REST URL Qdrant включите флажок **use Proxy**.
3. Нажмите значок **?** рядом с use Proxy (настройки прокси). В поле **Proxy URL** введите адрес из консоли запущенного Proxy, например `http://localhost:8080`.
4. Нажмите **«Сохранить и проверить»**. Ожидаемый статус — «Прокси подключён». Если браузер запросит доступ к локальной сети, разрешите его для доверенного сайта.
5. Повторите проверку подключения и получение коллекций. Не заменяйте REST URL Qdrant адресом Proxy: это два отдельных поля.

Ключ базы передаётся выбранному сервису и Proxy при его использовании. Не публикуйте его. Адрес Proxy общий для OpenAI API, Tools и RAG, но флажки use Proxy для Qdrant и OpenAI API независимы.

### 3.3. Проверка подключения и получение коллекций

1. В блоке «RAG-система» нажмите **«Проверить подключение»**. Ожидаемый результат — сообщение «Готов · Qdrant» с номером версии (либо «Готов · версия недоступна»); запрос `GET /readyz` должен завершиться успешно.
2. Откройте вкладку **«Коллекции»** и нажмите расположенную рядом кнопку со значком круговых стрелок **«Обновить коллекции»** (название видно при наведении мыши; эта кнопка получает список коллекций). Ожидаемый результат — «Найдено Коллекций: N». Если база новая, результат 0 и сообщение «Коллекций пока нет» означают успешное подключение. Если список уже есть, откроется таблица коллекций.
3. Для проверки только Qdrant не требуется заполнять блок **OpenAI API**, нажимать «Получить список» моделей или создавать коллекцию. Общий индикатор может быть жёлтым, если Qdrant подключён, но провайдер OpenAI API ещё не проверен: это не ошибка Qdrant.

При необходимости полной проверки RAG (создание документов и поиск по смыслу) отдельно настройте OpenAI API и модель эмбеддингов. Для текущей проверки подключения к Qdrant достаточно успешного получения списка коллекций.

## 4. Подключение к n8n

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

## 5. Troubleshooting — типовые проблемы

| Проблема | Решение |
|---|---|
| Docker daemon недоступен | Запустите Docker Desktop или Docker Engine |
| Имя qdrant_cntr уже занято | Проверьте `docker ps -a`, проверьте принадлежность существующего контейнера этому проекту |
| Порт 6333 занят | Освободите порт; проверьте, не работает ли другой контейнер Qdrant |
| HTTP 401/403 | Проверьте ключ кластера и его права |
| CORS | Для Cloud см. [настройку Proxy в RAG](#32-qdrant-cloud); для Local проверьте разрешения браузера, Proxy для localhost не используйте |
| n8n не видит localhost | Используйте общую Docker-сеть либо Qdrant Cloud |
| Ошибка размерности | Сверьте размерность коллекции и модели эмбеддингов |

## 6. Чек-лист готовности

- [ ] Выбран Qdrant Local или Qdrant Cloud.
- [ ] База данных запущена.
- [ ] URL и, при необходимости, API Key получены.
- [ ] REST API возвращает список коллекций.
- [ ] Dashboard открывается.
- [ ] В AI Agents Lab → RAG успешно получен список коллекций.
- [ ] Подключение из n8n проверено.

[К оглавлению Infrastructure](../README_ru.md)
