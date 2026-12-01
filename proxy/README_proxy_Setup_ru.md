# Universal HTTP Proxy — установка и запуск

## 1. Назначение

При обращении к публичным внешним API из браузера возможны ограничения CORS. Один из примеров в AI Agents Lab — Qdrant Cloud. Локальный Universal HTTP Proxy передаёт запросы к публичным внешним HTTP(S) API:

```mermaid
flowchart LR
    A[AI Agents Lab / Browser] --> B[Local Proxy :8080]
    B --> C[Qdrant Cloud REST API]
```

Proxy не требует Docker, регистрации или собственного API Key. Он проверяет Node.js и при необходимости предлагает локальную установку. Не сохраняет ключи и тела запросов. При этом сайт, в который вводится API Key, имеет доступ к этому ключу: используйте только доверенный интерфейс.

## 2. Скачать Infrastructure

Выберите **один из двух альтернативных способов** скачивания. Выполнять оба не нужно. Если репозиторий уже скачан, переходите к запуску Proxy.

#### Вариант 1 — через Git (если Git установлен)

Откройте PowerShell (Windows) или Terminal (macOS/Linux) в папке, куда хотите скачать проект:

```bash
git clone https://github.com/gkorobkov/Infrastructure.git
cd Infrastructure
```

#### Вариант 2 — скачать ZIP (если Git не установлен)

1. Откройте [Infrastructure](https://github.com/gkorobkov/Infrastructure).
2. Нажмите **Code → Download ZIP** или [скачайте ZIP напрямую](https://github.com/gkorobkov/Infrastructure/archive/refs/heads/main.zip).
3. Распакуйте архив.
4. Откройте PowerShell или Terminal в распакованной папке `Infrastructure-main` (имя может отличаться).

В обоих случаях необходимо скачать весь репозиторий, а не отдельный скрипт. После скачивания переходите к разделу 3.

## 3. Работа через UI

У Proxy нет собственного графического интерфейса. После запуска откройте страницу /health в браузере и включите Proxy в настройках доверенного Web UI, если он поддерживает такой режим. Для запуска без командной строки используйте файл запуска Proxy.

## 4. Файл запуска Proxy

- macOS: в Finder откройте [proxy-interactive-start-mac.command](proxy-interactive-start-mac.command) двойным щелчком.
- Windows: в Проводнике откройте [proxy-interactive-start-win.cmd](proxy-interactive-start-win.cmd) двойным щелчком.

Введите origin доверенного сайта, например `https://ai-agents-lab.gkorobkov.ru`. Пустой ввод оставляет доступ только для loopback-origin. При необходимости подтвердите установку Node.js. Ожидается адрес Proxy в консоли и ответ /health со статусом ok. Не закрывайте окно, пока используете Proxy.

## 5. Команды для запуска Proxy

Выполните из корневой папки скачанного репозитория (Infrastructure или Infrastructure-main). Параметр `--allow-origin` явно разрешает запросы с выбранного доверенного сайта. Ниже пример для AI Agents Lab; для другого клиента укажите его точный origin (схема, домен и порт, если есть). Этот сайт не предразрешён по умолчанию.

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

### Команды для запуска Proxy через Node.js

Если Node.js версии 22+ уже установлен самостоятельно, можно запустить Proxy напрямую вместо скрипта. Проверьте версию и выполните из корня репозитория:

```bash
node --version
cd proxy
node src/proxy-cli.js --allow-origin https://ai-agents-lab.gkorobkov.ru
```

Команды подходят для Terminal и PowerShell. Если Node.js отсутствует, используйте основной скрипт или установите поддерживаемый Node.js с [официального сайта](https://nodejs.org/). npm install для запуска исходного Proxy не нужен.

## 6. Проверка Proxy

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

## 7. Когда использовать Proxy

| Сценарий | Proxy |
|---|---|
| Браузер → Qdrant Cloud, прямой запрос работает | OFF |
| Браузер → Qdrant Cloud, ошибка CORS | ON |
| Браузер → Qdrant Local | OFF |
| n8n → Qdrant | Не нужен для CORS |

**Важно:** Proxy блокирует localhost и приватные IP-адреса в качестве целей запросов. Не используйте его для локального Qdrant. Браузер может запросить разрешение на доступ к локальной сети; разрешайте его только доверенному сайту. HTTP localhost поддерживается не во всех браузерных конфигурациях. Proxy не является туннелем и не предоставляет облачному n8n доступ к локальному Qdrant.

[Техническая документация Proxy (EN)](README_proxy.md) · [К оглавлению Infrastructure](../README_ru.md)


## 8. Troubleshooting

| Проблема | Решение |
|---|---|
| Proxy недоступен | Проверьте /health и фактический порт из консоли |
| CORS | Проверьте точный origin, разрешённый при запуске |
| 401/403 | Проверьте ключ внешнего API |
| Local Network Access | Разрешайте доступ только доверенному сайту |
| Private destination blocked | Используйте прямой доступ к локальному сервису; не отключайте защиту Proxy |
