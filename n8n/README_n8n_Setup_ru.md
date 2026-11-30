# n8n — установка и настройка

n8n — платформа автоматизации workflow и создания AI-агентов. Для AI Agents Lab можно использовать локальный n8n либо уже доступный облачный экземпляр. Если вы работаете с облачным n8n, локальная установка не обязательна.

Локальные скрипты Infrastructure запускают n8n и отдельный task runner через Docker Compose, сохраняют workflows, учётные данные и SQLite на диске. Сервер, домен, Kubernetes и отдельный PostgreSQL не нужны.

## 1. Подготовка

Установите и запустите Docker Desktop по [отдельной инструкции](../Docker/README_Docker_Setup_ru.md). Если Docker уже работает, повторная установка не нужна.

Скачайте Infrastructure только одним способом (если он уже скачан — пропустите этот шаг):

**Git (предпочтительно):**

```bash
git clone https://github.com/gkorobkov/Infrastructure.git
cd Infrastructure
```

**ZIP:** [скачайте архив](https://github.com/gkorobkov/Infrastructure/archive/refs/heads/main.zip), распакуйте и откройте терминал в корневой папке Infrastructure-main.

## 2. Запуск одной командой (рекомендуется)

Выберите только свою ОС. Все команды этого раздела выполняются из корня Infrastructure. Сохраните все файлы папки n8n вместе.

### macOS — Terminal

```bash
bash n8n/n8n-docker-compose-deploy-mac.sh
```

Альтернатива тому же запуску через Finder: после выдачи права на исполнение откройте `n8n-docker-compose-deploy-mac.command` двойным щелчком.

```bash
chmod +x n8n/n8n-docker-compose-deploy-mac.command
```

Скрипт запускает Docker Desktop, проверяет настройки, скачивает образы, запускает n8n и task runner, проверяет готовность и открывает браузер. Если Docker отсутствует, он предложит открыть официальную страницу установки; завершите установку вручную и запустите скрипт снова.

### Windows 11 — PowerShell

```powershell
.\n8n\n8n-docker-compose-deploy-win.cmd
```

Можно также открыть этот CMD двойным щелчком. Скрипт проверяет WSL и Docker Desktop, при необходимости подготавливает компоненты Windows, затем запускает n8n. Подтверждайте системные запросы только после ознакомления с ними. Если требуется перезагрузка, сохраните работу и перезагрузите компьютер самостоятельно; предусмотрено продолжение запуска после входа в Windows.

### Первый запуск

Откройте [http://localhost:5678/](http://localhost:5678/) (или URL, указанный скриптом). Создайте локальную учётную запись владельца n8n. Используйте эти данные для следующих входов.

При повторном запуске используйте тот же скрипт: настройки, workflows и credentials сохраняются.

## 3. Альтернативный вариант — Docker Compose вручную

Основной скрипт предпочтителен при первой установке: он создаёт `.env.local` и безопасно генерирует отдельные секреты. На macOS можно выполнить только подготовку конфигурации из корня:

```bash
bash n8n/n8n-docker-compose-deploy-mac.sh check
```

На Windows отдельного режима инициализации конфигурации в текущем CMD нет: для первого запуска используйте раздел 2. Для ручного управления уже настроенным экземпляром необходимо иметь существующий `.env.local` с действительными секретами (не шаблон).

После подготовки конфигурации и запуска Docker Desktop выполняйте одинаковые команды в Terminal или PowerShell:

```bash
cd n8n
docker --context desktop-linux compose --env-file .env.local -f n8n-compose-local.yaml -p n8n-cmpsprj pull
docker --context desktop-linux compose --env-file .env.local -f n8n-compose-local.yaml -p n8n-cmpsprj up -d
docker --context desktop-linux compose --env-file .env.local -f n8n-compose-local.yaml -p n8n-cmpsprj ps
```

Если меняли `N8N_PROJECT_NAME`, подставьте его вместо `n8n-cmpsprj`. Дождитесь готовности n8n, затем откройте URL. Ручной вариант не повторяет автоматическую подготовку ОС, установку Docker и ожидание готовности из основного скрипта.

## 4. Проверка и остановка

Откройте [http://localhost:5678/healthz/readiness](http://localhost:5678/healthz/readiness). При успешной готовности ожидается HTTP 200.

Для остановки без удаления данных (из корня Infrastructure):

```bash
cd n8n
docker --context desktop-linux compose --env-file .env.local -f n8n-compose-local.yaml -p n8n-cmpsprj down
```

Подставьте свой project name, если меняли его. Ctrl+C в окне скрипта не заменяет остановку уже запущенных контейнеров.

## 5. Настройки и хранение данных

| Параметр | Назначение |
|---|---|
| `N8N_PORT` | 5678 по умолчанию |
| `N8N_PROJECT_NAME` | n8n-cmpsprj по умолчанию |
| `N8N_VERSION` | Версия образов из .env.local |
| `N8N_DATA_PATH` | ./VLM_DATA |
| `N8N_OPEN_BROWSER` | Автоматическое открытие браузера |
| `N8N_ENCRYPTION_KEY` | Ключ шифрования credentials |
| `N8N_RUNNERS_AUTH_TOKEN` | Токен task runner |

Настройки изменяются в `n8n/.env.local`. Не публикуйте этот файл и не заменяйте существующий ключ шифрования. Для резервной копии остановите n8n и сохраните вместе `.env.local` и `VLM_DATA`.

## 6. Дополнительные компоненты

- Для RAG установите [Qdrant](../Qdrant/README_Qdrant_Setup_ru.md). Если обе системы запущены в Docker, используйте общую Docker-сеть согласно инструкции Qdrant.
- Для внешних webhook-запросов к localhost см. [инструкции по туннелям](../tunnels/tunnels-readme.md). Обычный localhost не доступен из интернета.
- Universal HTTP Proxy нужен для браузерных запросов к публичным API при CORS, а не для вызова локальных webhook или для серверных запросов n8n.

## 7. Если запуск не удался

Проверьте, работает ли Docker Desktop. Если порт 5678 занят, измените `N8N_PORT` в .env.local и повторите запуск. Если n8n не готов, проверьте логи контейнеров в Docker Desktop.

Диагностика macOS из корня: `bash n8n/n8n-docker-compose-deploy-mac.sh status`. В Windows: `.\n8n\n8n-docker-compose-deploy-win.cmd status`. Не удаляйте данные и ключ шифрования для исправления ошибки.

[Техническая документация n8n (EN)](n8n-readme.md) · [К оглавлению Infrastructure](../README_ru.md)
