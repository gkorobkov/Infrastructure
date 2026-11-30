# Docker — установка и настройка

Docker Desktop позволяет запускать приложения в контейнерах. Для локальных n8n и Qdrant в Infrastructure нужен работающий Docker с Docker Compose v2.

В учебной группе AI Agents Lab большинство пользователей работают на Mac, поэтому **сначала приведена инструкция для macOS** (Apple Silicon и Intel), затем для Windows. Выберите только свою ОС. Docker устанавливается один раз на компьютер и используется всеми локальными приложениями.

Docker не нужен для Qdrant Cloud, облачного n8n и Universal HTTP Proxy.

## 1. macOS — основной вариант

1. Откройте меню Apple → «Об этом Mac» и проверьте тип процессора: Apple Silicon (M-серия) или Intel.
2. Откройте [официальную страницу установки Docker Desktop для Mac](https://docs.docker.com/desktop/setup/install/mac-install/). Проверьте поддерживаемую версию macOS и скачайте DMG для своего процессора.
3. Откройте скачанный DMG и перетащите Docker.app в Applications («Программы»).
4. Запустите Docker из Applications. Если система запрашивает разрешение, ознакомьтесь с запросом и подтвердите необходимые настройки. Примите условия Docker Desktop, если согласны.
5. Дождитесь готовности Docker Engine. Не закрывайте Docker Desktop, пока используете контейнеры.

Для курса Homebrew не требуется. На Apple Silicon выбирайте нативный Docker Desktop, не Intel-версию.

Откройте Terminal (Программы → Утилиты → Терминал):

```bash
docker --version
docker compose version
docker info
docker run --rm hello-world
```

Ожидается сообщение `Hello from Docker!`. Если команда docker не найдена, проверьте настройки установки CLI в Docker Desktop и откройте новый Terminal.

## 2. Windows

Используйте поддерживаемый Docker Desktop выпуск Windows, предпочтительно Windows 11. Проверьте актуальные требования на [официальной странице](https://docs.docker.com/desktop/setup/install/windows-install/). Для WSL 2 нужна аппаратная виртуализация; для учебного компьютера с Windows рекомендуется не менее 8 ГБ ОЗУ.

### 2.1. Подготовка WSL 2

Откройте PowerShell и проверьте WSL:

```powershell
wsl --version
wsl --status
```

Если WSL отсутствует, откройте PowerShell от имени администратора и выполните:

```powershell
wsl --install
```

При необходимости перезагрузите компьютер. Затем обновите WSL:

```powershell
wsl --update
wsl --version
```

### 2.2. Установка Docker Desktop

1. Скачайте установщик с [официальной страницы Docker Desktop для Windows](https://docs.docker.com/desktop/setup/install/windows-install/) для архитектуры вашего компьютера.
2. Запустите установщик, выберите WSL 2 backend и завершите установку. Для включения компонентов Windows могут потребоваться права администратора.
3. Запустите Docker Desktop из меню «Пуск». Примите условия использования, если согласны, и дождитесь запуска Linux Engine.
4. При запросе перезапуска Windows сохраните работу и выполните перезагрузку.

### 2.3. Проверка

Откройте PowerShell:

```powershell
docker --version
docker compose version
docker info
docker run --rm hello-world
```

Ожидается сообщение `Hello from Docker!`.

## 3. Если Docker не работает

| Проблема | Что делать |
|---|---|
| docker: command not found | Проверьте установку CLI, перезапустите терминал |
| Cannot connect to the Docker daemon | Запустите Docker Desktop, дождитесь готовности |
| docker compose недоступен | Установите или обновите Docker Desktop |
| WSL 2 не запускается | Проверьте WSL, виртуализацию в BIOS/UEFI и перезагрузку |
| Образ не скачивается | Проверьте интернет и доступ к реестру образов |

Для Linux (Ubuntu) используйте [официальную инструкцию Docker Engine](https://docs.docker.com/engine/install/ubuntu/) с Compose plugin.

## 4. Следующие шаги

После успешной проверки Docker можно устанавливать необходимые приложения в любом порядке:

- [n8n — установка и запуск](../n8n/README_n8n_Setup_ru.md).
- [Qdrant — установка и настройка](../Qdrant/README_Qdrant_Setup_ru.md).
- [Universal HTTP Proxy](../proxy/README_proxy_Setup_ru.md) — независимый инструмент, Docker не требуется.

Для учебного использования проверьте [условия лицензирования Docker Desktop](https://docs.docker.com/subscription/desktop-license/). Не удаляйте данные контейнеров при обычном перезапуске.

[К оглавлению Infrastructure](../README_ru.md)
