# Universal HTTP Proxy — установка и запуск

## 1. Назначение

При обращении к публичным внешним API из браузера возможны ограничения CORS. Один из примеров в AI Agents Lab — Qdrant Cloud. Локальный Universal HTTP Proxy передаёт запросы к публичным внешним HTTP(S) API:

```mermaid
flowchart LR
    A[AI Agents Lab / Browser] --> B[Local Proxy :8080]
    B --> C[Qdrant Cloud REST API]
```

Proxy не требует Docker, регистрации или собственного API Key. Он проверяет Node.js и при необходимости предлагает локальную установку. Не сохраняет ключи и тела запросов. При этом сайт, в который вводится API Key, имеет доступ к этому ключу: используйте только доверенный интерфейс.

## 2. Скачивание Infrastructure

Если Infrastructure уже скачан, пропустите этот шаг. Иначе выберите **только один** способ скачивания: [A — Git](#21-вариант-a--git) или [B — ZIP](#22-вариант-b--zip).

### 2.1. Вариант A — Git

Если Git установлен, откройте Terminal или PowerShell в папке, куда хотите скачать проект:

```bash
git clone https://github.com/gkorobkov/Infrastructure.git
cd Infrastructure
```

### 2.2. Вариант B — ZIP

Откройте [Infrastructure](https://github.com/gkorobkov/Infrastructure), выберите Code → Download ZIP или [скачайте архив](https://github.com/gkorobkov/Infrastructure/archive/refs/heads/main.zip). Распакуйте архив и откройте папку Infrastructure-main в Finder или Проводнике. Терминал не нужен.

Скачайте весь репозиторий. Для остальных компонентов повторное скачивание не требуется.

## 3. Установка и запуск Proxy

Графическая установка и запуск недоступны. [Вариант A](#31-вариант-a--подготовка-в-finder-или-проводнике-и-проверка-в-браузере-графическая-установка-недоступна) описывает только подготовку и проверку в графическом интерфейсе. **Для установки и запуска выберите только один из двух доступных вариантов: [B — файл запуска](#32-вариант-b--файл-установки-и-запуска-proxy) или [C — ручная установка и команды](#33-вариант-c--команды-для-ручной-установки-и-запуска-proxy). Не выполняйте оба.**

### 3.1. Вариант A — Подготовка в Finder или Проводнике и проверка в браузере (графическая установка недоступна)

У Proxy нет графического установщика и собственного интерфейса запуска. Поэтому установить и запустить именно Proxy исключительно через UI нельзя. Откройте скачанную папку Infrastructure в Finder или Проводнике. Для первого запуска перейдите к варианту B или C. Если Proxy уже запущен, откройте /health в браузере и настройте его адрес в доверенном Web UI.

### 3.2. Вариант B — Файл установки и запуска Proxy

**Для macOS:** в Finder откройте [proxy-interactive-start-mac.command](proxy-interactive-start-mac.command) двойным щелчком.

**Для Windows:** в Проводнике откройте [proxy-interactive-start-win.cmd](proxy-interactive-start-win.cmd) двойным щелчком.

Введите origin доверенного сайта, например `https://ai-agents-lab.gkorobkov.ru`. Пустой ввод оставляет доступ только для loopback-origin. При необходимости подтвердите установку Node.js. Ожидается адрес Proxy в консоли и ответ /health со статусом ok. Не закрывайте окно, пока используете Proxy.

**Запуск того же файла с параметрами из терминала (не требуется после двойного щелчка)**

Если Proxy уже запущен, второй экземпляр не нужен. Используйте репозиторий из раздела 2. Выполните из корневой папки скачанного репозитория (Infrastructure или Infrastructure-main). Параметр `--allow-origin` явно разрешает запросы с выбранного доверенного сайта. Ниже пример для AI Agents Lab; для другого клиента укажите его точный origin (схема, домен и порт, если есть). Этот сайт не предразрешён по умолчанию.

macOS:

```bash
sh proxy/proxy-start-mac.command --allow-origin https://ai-agents-lab.gkorobkov.ru
```

Windows (PowerShell):

```powershell
.\proxy\proxy-start-win.cmd --allow-origin https://ai-agents-lab.gkorobkov.ru
```

Linux:

```bash
sh proxy/proxy-start-unix.sh --allow-origin https://ai-agents-lab.gkorobkov.ru
```

При первом запуске скрипт проверяет Node.js 22+. Если его нет, предлагает скачать локальную версию Node.js с проверкой SHA-256. Нажмите Enter для согласия. Для автоматической установки на macOS требуется macOS 13.5+; на более старых системах нужен совместимый Node.js 22+ или обновление ОС.

По умолчанию Proxy запускается на `http://localhost:8080`. Если порт занят, возможен другой порт: используйте URL из консоли. Не закрывайте терминал во время работы. Для остановки нажмите Ctrl+C.

### 3.3. Вариант C — Команды для ручной установки и запуска Proxy

Если выбран вариант B, пропустите этот раздел. Используйте скачанный в разделе 2 репозиторий.

#### 3.3.1. Установка Node.js вручную

1. Откройте [официальную страницу Node.js](https://nodejs.org/en/download) и выберите поддерживаемую LTS версию 22 или выше.
2. macOS: скачайте установщик .pkg для своей архитектуры, откройте его и пройдите установку. Windows: скачайте .msi для своей архитектуры, запустите и оставьте добавление Node.js в PATH включённым. Откройте новый Terminal или PowerShell.
3. Откройте скачанный в разделе 2 Infrastructure.

#### 3.3.2. Команды для запуска Proxy через Node.js

Из корня репозитория проверьте версию и запустите Proxy напрямую вместо скрипта:

```bash
node --version
cd proxy
node src/proxy-cli.js --allow-origin https://ai-agents-lab.gkorobkov.ru
```

Ожидается Node.js версии 22+ и URL Proxy в консоли. Команды подходят для Terminal и PowerShell. Если Node.js отсутствует, используйте основной скрипт или установите поддерживаемый Node.js с [официального сайта](https://nodejs.org/). npm install для запуска исходного Proxy не нужен.

## 4. Проверка Proxy

Откройте [http://localhost:8080/health](http://localhost:8080/health). Пример ответа:

```json
{"status":"ok","service":"universal-http-proxy","version":"1.0.0"}
```

Проверка обращения к публичному API без API Key (в PowerShell — `curl.exe`):

```bash
curl -i "http://localhost:8080/proxy" -H "Origin: https://ai-agents-lab.gkorobkov.ru" -H "X-Proxy-Target-URL: https://example.com/"
```

Дополнительный пример запроса к Qdrant Cloud (в PowerShell — `curl.exe`; [настройка Qdrant](../Qdrant/README_Qdrant_Setup_ru.md)):

```bash
curl -i "http://localhost:8080/proxy" -H "Origin: https://ai-agents-lab.gkorobkov.ru" -H "X-Proxy-Target-URL: https://YOUR_CLUSTER.cloud.qdrant.io/collections" -H "api-key: YOUR_API_KEY"
```

Подставьте свой URL, ключ и фактический порт прокси. Заголовок Origin должен соответствовать разрешённому источнику. Прокси возвращает статус и тело ответа Qdrant.

## 5. Когда использовать Proxy

| Сценарий | Proxy |
|---|---|
| Браузер → Qdrant Cloud, прямой запрос работает | OFF |
| Браузер → Qdrant Cloud, ошибка CORS | ON |
| Браузер → Qdrant Local | OFF |
| n8n → Qdrant | Не нужен для CORS |

**Важно:** Proxy блокирует localhost и приватные IP-адреса в качестве целей запросов. Не используйте его для локального Qdrant. Браузер может запросить разрешение на доступ к локальной сети; разрешайте его только доверенному сайту. HTTP localhost поддерживается не во всех браузерных конфигурациях. Proxy не является туннелем и не предоставляет облачному n8n доступ к локальному Qdrant.

[Техническая документация Proxy (EN)](README_proxy.md) · [К оглавлению Infrastructure](../README_ru.md)


## 6. Troubleshooting

| Проблема | Решение |
|---|---|
| Proxy недоступен | Проверьте /health и фактический порт из консоли |
| CORS | Проверьте точный origin, разрешённый при запуске |
| 401/403 | Проверьте ключ внешнего API |
| Local Network Access | Разрешайте доступ только доверенному сайту |
| Private destination blocked | Используйте прямой доступ к локальному сервису; не отключайте защиту Proxy |
