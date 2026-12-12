# Table of contents

- [1. Скачивание Infrastructure](#1-скачивание-infrastructure)
  - [1.1. Вариант A — Git](#11-вариант-a--git)
  - [1.2. Вариант B — ZIP](#12-вариант-b--zip)
- [2. Установка и запуск Docker Desktop](#2-установка-и-запуск-docker-desktop)
  - [2.1. macOS](#21-macos)
    - [2.1.1. Вариант A — Установка Docker через графический установщик macOS (DMG)](#211-вариант-a--установка-docker-через-графический-установщик-macos-dmg)
    - [2.1.2. Вариант B — Файл установки, запуска и проверки Docker](#212-вариант-b--файл-установки-запуска-и-проверки-docker)
    - [2.1.3. Вариант C — Ручная установка Docker и команды для проверки](#213-вариант-c--ручная-установка-docker-и-команды-для-проверки)
  - [2.2. Windows](#22-windows)
    - [2.2.1. Вариант A — Установка Docker через графический установщик Windows (EXE)](#221-вариант-a--установка-docker-через-графический-установщик-windows-exe)
    - [2.2.2. Вариант B — Файл установки, запуска и проверки Docker](#222-вариант-b--файл-установки-запуска-и-проверки-docker)
    - [2.2.3. Вариант C — Ручная установка Docker и команды для проверки](#223-вариант-c--ручная-установка-docker-и-команды-для-проверки)
      - [2.2.3.1. Проверка системных требований](#2231-проверка-системных-требований)
      - [2.2.3.2. Проверка аппаратной виртуализации и гипервизора](#2232-проверка-аппаратной-виртуализации-и-гипервизора)
      - [2.2.3.3. Проверка и включение компонентов Windows для WSL 2](#2233-проверка-и-включение-компонентов-windows-для-wsl-2)
      - [2.2.3.4. Установка и обновление WSL 2](#2234-установка-и-обновление-wsl-2)
      - [2.2.3.5. Проверка системной службы и сетевого доступа](#2235-проверка-системной-службы-и-сетевого-доступа)
      - [2.2.3.6. Установка и первый запуск Docker Desktop](#2236-установка-и-первый-запуск-docker-desktop)
      - [2.2.3.7. Проверка CLI, локального контекста и Docker Engine](#2237-проверка-cli-локального-контекста-и-docker-engine)
      - [2.2.3.8. Чек-лист готовности к проверке контейнеров](#2238-чек-лист-готовности-к-проверке-контейнеров)
- [3. Проверка запуска контейнеров](#3-проверка-запуска-контейнеров)
  - [3.1. Вариант A — Проверка через Docker Desktop UI](#31-вариант-a--проверка-через-docker-desktop-ui)
  - [3.2. Вариант B — Файл диагностики Docker](#32-вариант-b--файл-диагностики-docker)
  - [3.3. Вариант C — Проверка командами Terminal или PowerShell](#33-вариант-c--проверка-командами-terminal-или-powershell)
- [4. Необязательный шаг — Настройка локального доступа через Docker Desktop UI](#4-необязательный-шаг--настройка-локального-доступа-через-docker-desktop-ui)
- [5. Troubleshooting — если Docker не работает](#5-troubleshooting--если-docker-не-работает)
  - [5.1. Определение причины ошибки](#51-определение-причины-ошибки)
  - [5.2. Проверка Docker CLI и Engine](#52-проверка-docker-cli-и-engine)
  - [5.3. Windows — восстановление WSL 2 и виртуализации](#53-windows--восстановление-wsl-2-и-виртуализации)
    - [5.3.1. Проверка аппаратной виртуализации](#531-проверка-аппаратной-виртуализации)
    - [5.3.2. Включение виртуализации в BIOS/UEFI](#532-включение-виртуализации-в-biosuefi)
    - [5.3.3. Проверка компонентов Windows](#533-проверка-компонентов-windows)
    - [5.3.4. Установка и обновление WSL 2](#534-установка-и-обновление-wsl-2)
    - [5.3.5. Проверка запуска гипервизора Windows](#535-проверка-запуска-гипервизора-windows)
    - [5.3.6. Windows внутри виртуальной машины](#536-windows-внутри-виртуальной-машины)
    - [5.3.7. Повторный запуск Docker Desktop](#537-повторный-запуск-docker-desktop)
  - [5.4. macOS — диагностика запуска Docker](#54-macos--диагностика-запуска-docker)
  - [5.5. Не скачиваются образы](#55-не-скачиваются-образы)
  - [5.6. Не запускаются контейнеры](#56-не-запускаются-контейнеры)
  - [5.7. Ошибка конкретного приложения](#57-ошибка-конкретного-приложения)
  - [5.8. Сбор диагностики для обращения за помощью](#58-сбор-диагностики-для-обращения-за-помощью)
- [6. Следующие шаги](#6-следующие-шаги)

<a name="docker--установка-и-настройка"></a>

**Docker — установка и настройка**

Docker Desktop позволяет запускать приложения в контейнерах. Для локальных n8n и Qdrant в Infrastructure нужен работающий Docker с Docker Compose v2.

Инструкция для macOS (Apple Silicon и Intel) приведена первой, затем для Windows. Выберите только свою ОС. Docker устанавливается один раз на компьютер и используется всеми локальными приложениями.

Docker не нужен для Qdrant Cloud, облачного n8n и Universal HTTP Proxy.

# 1. Скачивание Infrastructure

Если Infrastructure уже скачан, используйте существующую копию и при необходимости обновите её способом, которым она была получена. Выберите **только один** способ: [A — Git](#11-вариант-a--git) или [B — ZIP](#12-вариант-b--zip).

## 1.1. Вариант A — Git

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

## 1.2. Вариант B — ZIP

Откройте [Infrastructure](https://github.com/gkorobkov/Infrastructure), выберите Code → Download ZIP или [скачайте архив](https://github.com/gkorobkov/Infrastructure/archive/refs/heads/main.zip). Распакуйте архив и откройте папку Infrastructure-main в Finder или Проводнике. Терминал не нужен.

Если репозиторий ранее скачан как ZIP и требуется обновление, скачайте свежий архив и распакуйте его в отдельную папку. Не перезаписывайте локальные настройки и данные. Для ZIP-копии команда `git pull` не применяется.

Скачайте весь репозиторий. Для остальных компонентов повторное скачивание не требуется.

# 2. Установка и запуск Docker Desktop

Выберите свою ОС: [macOS](#21-macos) или [Windows](#22-windows), затем **только один** вариант установки внутри неё. Если Docker Desktop уже установлен, запустите его и проверьте готовность Engine; повторная установка не нужна.

## 2.1. macOS

Доступны три альтернативных способа. **Выберите только один вариант (A, B или C). Не выполняйте их последовательно.**

- [Вариант A — через официальный графический установщик macOS (DMG) и Docker Desktop](#211-вариант-a--установка-docker-через-графический-установщик-macos-dmg).
- [Вариант B — через файл установки и проверки Docker](#212-вариант-b--файл-установки-запуска-и-проверки-docker).
- [Вариант C — ручная установка дистрибутива и проверка командами в Terminal](#213-вариант-c--ручная-установка-docker-и-команды-для-проверки).

После установки и запуска Docker Desktop перейдите к обязательному [разделу 3. Проверка запуска контейнеров](#3-проверка-запуска-контейнеров). Остальные варианты установки пропустите.

### 2.1.1. Вариант A — Установка Docker через графический установщик macOS (DMG)

1. Откройте меню Apple → «Об этом Mac» и проверьте тип процессора: Apple Silicon (M-серия) или Intel.
2. Откройте [официальную страницу установки Docker Desktop для Mac](https://docs.docker.com/desktop/setup/install/mac-install/). Проверьте поддерживаемую версию macOS и скачайте DMG для своего процессора.
3. Откройте скачанный DMG и перетащите Docker.app в Applications («Программы»).
4. Запустите Docker из Applications. Если система запрашивает разрешение, ознакомьтесь с запросом и подтвердите необходимые настройки. Примите условия Docker Desktop, если согласны.
5. Дождитесь готовности Docker Engine. Не закрывайте Docker Desktop, пока используете контейнеры.

Для курса Homebrew не требуется. На Apple Silicon выбирайте нативный Docker Desktop, не Intel-версию.

**Проверка через Docker Desktop UI**

Откройте Docker Desktop из Launchpad или папки «Программы». Дождитесь, пока интерфейс показывает, что Docker Engine запущен. Затем выполните [проверку запуска контейнера через Docker Desktop UI](#31-вариант-a--проверка-через-docker-desktop-ui).

### 2.1.2. Вариант B — Файл установки, запуска и проверки Docker

**Для macOS:** в Finder откройте папку Docker репозитория и дважды нажмите [docker-setup-mac.command](docker-setup-mac.command). Скрипт предложит официальную установку при отсутствии Docker, дождётся запуска Docker Engine, проверит Docker CLI и Docker Compose, скачает официальный образ hello-world и запустит тестовый контейнер. При запросе системных разрешений завершите установку через UI; скрипт не принимает лицензию за вас. Если Finder не запускает файл, выполните `sh Docker/docker-setup-mac.command` из корня репозитория.

Ожидаются сообщения `Hello from Docker!` и `Docker is ready.`

### 2.1.3. Вариант C — Ручная установка Docker и команды для проверки

Если Docker ещё не установлен и вы хотите установить его вручную, скачайте DMG нужной архитектуры с [официальной страницы](https://docs.docker.com/desktop/setup/install/mac-install/), откройте его, перенесите Docker.app в Applications и завершите первоначальную настройку. Для проверки откройте Terminal (Программы → Утилиты → Терминал):

```bash
docker --version
docker compose version
docker info
```

Ожидается вывод версий Docker и Docker Compose, а также информации о работающем Docker Engine без ошибок. Если команда docker не найдена, проверьте настройки установки CLI в Docker Desktop и откройте новый Terminal. Затем выполните [проверку запуска контейнера командами](#33-вариант-c--проверка-командами-terminal-или-powershell).

## 2.2. Windows

Доступны три альтернативных способа. **Выберите только один вариант (A, B или C). Не выполняйте их последовательно.**

- [Вариант A — через официальный графический установщик Windows (EXE) и Docker Desktop](#221-вариант-a--установка-docker-через-графический-установщик-windows-exe).
- [Вариант B — через файл установки и проверки Docker](#222-вариант-b--файл-установки-запуска-и-проверки-docker).
- [Вариант C — ручная установка WSL 2 и Docker Desktop с проверкой командами PowerShell](#223-вариант-c--ручная-установка-docker-и-команды-для-проверки).

После установки и запуска Docker Desktop перейдите к обязательному [разделу 3. Проверка запуска контейнеров](#3-проверка-запуска-контейнеров). Остальные варианты установки пропустите.

Для всех вариантов Windows действуют одинаковые системные требования и предварительные условия. Если компьютер еще не подготовлен или Docker не запускается, проверьте [2.2.3.1. Проверка системных требований](#2231-проверка-системных-требований) и пункты 2.2.3.2–2.2.3.5 (виртуализация, компоненты Windows, WSL 2 и сеть). Это общая подготовка, а не требование повторно выполнять установку через вариант C. Используйте поддерживаемый Docker Desktop выпуск Windows, предпочтительно Windows 11; минимум 8 ГБ ОЗУ по требованиям Docker.

### 2.2.1. Вариант A — Установка Docker через графический установщик Windows (EXE)

1. Скачайте [Docker Desktop для Windows](https://docs.docker.com/desktop/setup/install/windows-install/) для своей архитектуры.
2. Запустите установщик, выберите WSL 2 backend, подтвердите запросы администратора при необходимости. При запросе перезагрузите Windows.
3. Откройте Docker Desktop через меню «Пуск». Прочитайте условия использования и подтвердите их, если согласны. Дождитесь запуска Linux Engine.
4. В Docker Desktop убедитесь, что Engine запущен. Затем выполните [проверку запуска контейнера через Docker Desktop UI](#31-вариант-a--проверка-через-docker-desktop-ui).

### 2.2.2. Вариант B — Файл установки, запуска и проверки Docker

**Для Windows:** в Проводнике откройте папку Docker и дважды нажмите [docker-setup-win.cmd](docker-setup-win.cmd). Скрипт открывает официальную страницу, если Docker не установлен; после установки и возможной перезагрузки запустите файл повторно. Если Docker уже установлен, скрипт запускает Engine, проверяет CLI и Compose, скачивает официальный образ hello-world и запускает тестовый контейнер.

**Ожидаемый пример вывода при успешном выполнении:**

```text
C:\Project_files\Infrastructure\Docker>docker-setup-win.cmd
Goal: Start Docker Desktop if needed
Goal: Wait for Docker Engine
Goal: Verify Docker and Compose
Docker version 29.10.1, build c48360f
Docker Compose version v5.8.1
Goal: Download the official hello-world image
Using default tag: latest
latest: Pulling from library/hello-world
Digest: sha256:8c1bdbe92e92a6c632bd8ece95b3547a40c7607df1e44fd91f649a030a4abdd1
Status: Image is up to date for hello-world:latest
docker.io/library/hello-world:latest
Goal: Verify container creation and execution

Hello from Docker!
This message shows that your installation appears to be working correctly.

To generate this message, Docker took the following steps:
 1. The Docker client contacted the Docker daemon.
 2. The Docker daemon pulled the "hello-world" image from the Docker Hub.
    (amd64)
 3. The Docker daemon created a new container from that image which runs the
    executable that produces the output you are currently reading.
 4. The Docker daemon streamed that output to the Docker client, which sent it
    to your terminal.

To try something more ambitious, you can run an Ubuntu container with:
 $ docker run -it ubuntu bash

Share images, automate workflows, and more with a free Docker ID:
 https://hub.docker.com/

For more examples and ideas, visit:
 https://docs.docker.com/get-started/

Docker is ready.
Press any key to continue . . .
```

Это пример реального успешного вывода, а не требования к версиям Docker, Compose, digest, архитектуре или пути. При первом скачивании вместо Image is up to date может появиться Downloaded newer image. Ключевые признаки успеха — Hello from Docker! и Docker is ready. Предложенную самим тестовым образом команду запуска Ubuntu выполнять не нужно. Если проверка не прошла, перейдите к [Troubleshooting](#5-troubleshooting--если-docker-не-работает).

### 2.2.3. Вариант C — Ручная установка Docker и команды для проверки

Этот вариант позволяет вручную подготовить Windows, установить Docker Desktop с WSL 2 backend и убедиться, что Docker Engine отвечает, без запуска каких-либо файлов из Infrastructure. Подходит также, если Docker уже установлен, но не запускается. Выполняйте пункты последовательно. **Не переходите к следующему шагу, пока не выполнено условие успеха текущего шага.** Если условие уже выполнено, не повторяйте установку или изменение настроек.

Для изменения компонентов Windows нужны права администратора. Для обычной работы с Docker после установки используется PowerShell от своего пользователя. Команды копируйте без символов приглашения терминала, выполняйте по одной и проверяйте результат. При ошибке сохраните ее полный текст.

#### 2.2.3.1. Проверка системных требований

Откройте Пуск → Параметры → Система → О системе. Дополнительно нажмите Win+R, введите `winver` и нажмите Enter. Сравните сведения с таблицей.

| Параметр | Требование для работы с Docker Desktop и WSL 2 |
|---|---|
| ОС | Поддерживаемая 64-разрядная Windows 11; актуальные выпуски и редакции уточняйте в требованиях Docker |
| Процессор | Совместимый 64-разрядный CPU с аппаратной виртуализацией и SLAT; Intel/AMD x86-64 либо поддерживаемый Arm64 |
| ОЗУ | От 8 ГБ по требованиям Docker; для одновременной работы n8n и Qdrant желательно 16 ГБ |
| Диск | Для учебной работы рекомендуется иметь не менее 20 ГБ свободного места на диске хранения Docker; это запас для образов и данных, не официальный минимум |
| Сеть | Доступ к загрузкам Docker Desktop, обновлениям WSL и Docker Hub по HTTPS |
| Права | Возможность включить системные компоненты и перезагрузить Windows; на управляемом ПК — помощь администратора |

Актуальные версии Windows и архитектуры проверяйте на [официальной странице системных требований Docker Desktop](https://docs.docker.com/desktop/setup/install/windows-install/). Windows Home допускает работу с Linux-контейнерами через WSL 2, если используемая версия Docker Desktop поддерживает данную конфигурацию; режим Windows containers здесь не нужен. Документация Docker отдельно перечисляет поддерживаемые редакции и сборки, поэтому проверяйте их перед установкой. Windows Server не является поддерживаемой платформой Docker Desktop.

В обычном PowerShell выполните:

```powershell
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, BuildNumber, OSArchitecture
Get-CimInstance Win32_ComputerSystem | Select-Object SystemType, @{Name='RAM_GiB';Expression={[math]::Round($_.TotalPhysicalMemory / 1GB, 1)}}
Get-CimInstance Win32_Processor | Select-Object Name
Get-PSDrive -Name C | Select-Object Name, @{Name='Free_GiB';Expression={[math]::Round($_.Free / 1GB, 1)}}
```

**Ожидаемый результат:** поддерживаемая 64-разрядная ОС, подходящая архитектура, достаточно памяти и места. Если Docker хранит данные на другом диске, проверьте его свободное место также. Если ОС не поддерживается, обновите Windows или используйте совместимый компьютер. Не пытайтесь исправить неподдерживаемый процессор установкой дополнительных виртуальных машин.

#### 2.2.3.2. Проверка аппаратной виртуализации и гипервизора

1. Нажмите Ctrl+Shift+Esc → Диспетчер задач → Производительность → ЦП.
2. Найдите строку «Виртуализация» (Virtualization). Должно быть «Включено» (Enabled).
3. В PowerShell выполните:

```powershell
Get-CimInstance Win32_ComputerSystem | Select-Object HypervisorPresent
Get-CimInstance Win32_Processor | Select-Object Name, VirtualizationFirmwareEnabled, VMMonitorModeExtensions, SecondLevelAddressTranslationExtensions
systeminfo.exe
```

**Ожидаемый результат:** виртуализация включена, либо Windows сообщает, что гипервизор уже обнаружен. `HypervisorPresent = True` — признак активного гипервизора. При активном гипервизоре отдельные поля CPU могут быть False или отсутствовать: это не повод менять BIOS.

Если виртуализация отключена в Диспетчере задач, сохраните работу и перейдите в BIOS/UEFI: Параметры → Система → Восстановление → Расширенные параметры запуска → Перезагрузить сейчас → Поиск и устранение неисправностей → Дополнительные параметры → Параметры встроенного ПО UEFI. Включите Intel VT-x или AMD SVM, сохраните настройки и перезагрузите компьютер. Перед изменениями проверьте доступность ключа восстановления BitLocker, если шифрование включено. Не меняйте TPM, Secure Boot и параметры накопителя. Если меню отсутствует, используйте инструкцию производителя. Подробности: [5.3.2. Включение виртуализации в BIOS/UEFI](#532-включение-виртуализации-в-biosuefi).

Если Windows запущена внутри другой VM, может потребоваться вложенная виртуализация на хосте. См. [5.3.6. Windows внутри виртуальной машины](#536-windows-внутри-виртуальной-машины).

Дополнительно откройте PowerShell **от имени администратора**: Пуск → найдите Windows PowerShell → правой кнопкой → Запуск от имени администратора → подтвердите UAC. Выполните:

```powershell
bcdedit /enum '{current}' | findstr /i hypervisorlaunchtype
```

Если показано `hypervisorlaunchtype Off` и гипервизор не активен, согласуйте изменение на управляемом ПК и выполните:

```powershell
bcdedit /set hypervisorlaunchtype auto
```

Сохраните работу, перезагрузите Windows и повторите проверку. Если строка отсутствует, это само по себе не означает ошибку. Не меняйте загрузочную конфигурацию при уже работающем гипервизоре.

#### 2.2.3.3. Проверка и включение компонентов Windows для WSL 2

В PowerShell **от имени администратора** выполните:

```powershell
Get-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform
Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux
```

**Ожидаемый результат** для стандартного пути подготовки Windows в этой инструкции:

```text
FeatureName : VirtualMachinePlatform
State       : Enabled

FeatureName : Microsoft-Windows-Subsystem-Linux
State       : Enabled
```

Если оба компонента включены, переходите к следующему пункту. Если хотя бы один отключен, включите отсутствующие компоненты соответствующими командами:

```powershell
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
```

После каждой команды должен быть результат об успешном выполнении. Ошибка 740 означает, что требуется запуск PowerShell с повышенными правами. Если DISM сообщает другую ошибку, сохраните текст и не продолжайте до ее устранения.

**Перезагрузка обязательна после включения компонентов.** Сохраните работу и перезагрузите компьютер через меню Пуск. Затем повторно откройте PowerShell от имени администратора и проверьте обе команды Get-WindowsOptionalFeature. При состоянии EnablePending сначала завершите перезагрузку.

Вместо DISM можно использовать Win+R → `optionalfeatures.exe` → отметить «Платформа виртуальной машины» и «Подсистема Windows для Linux» → OK → перезагрузка. Это альтернативный способ выполнить тот же шаг, повторять оба не требуется.

Полный компонент Hyper-V, VirtualBox и VMware для WSL 2 не требуются. Современная установка WSL из Store может работать без отдельного legacy-компонента WSL 1; не считайте его выключенное состояние доказательством неисправности, если WSL 2 и Docker уже работают. Здесь описан стандартный ручной способ подготовки нового окружения. Источник: [Microsoft — ручная подготовка WSL](https://learn.microsoft.com/en-us/windows/wsl/install-manual).

#### 2.2.3.4. Установка и обновление WSL 2

В PowerShell от имени администратора проверьте:

```powershell
wsl --status
wsl --version
```

Если WSL не установлен, выполните:

```powershell
wsl --install --no-distribution
```

Если команда требует перезагрузку, сохраните работу и перезагрузите Windows. Если WSL уже установлен, повторная установка не нужна. Затем выполните по одной:

```powershell
wsl --update
wsl --set-default-version 2
wsl --status
wsl --version
```

Пример успешного результата (номера могут отличаться):

```text
Default Version: 2

WSL version: 3.0.5.0
Kernel version: 6.x.x
...
```

**Ожидаемый результат:** WSL отвечает, версия не ниже 2.1.5 по требованиям Docker, версия по умолчанию для новых дистрибутивов — 2. Рекомендуется актуальная версия WSL. Не путайте версию пакета WSL (например 3.0.5.0) и режим дистрибутива WSL 2.

Проверьте список дистрибутивов:

```powershell
wsl --list --verbose
```

До установки Docker список может быть пустым — это нормально. Ubuntu отдельно устанавливать не нужно: Docker Desktop создает собственное окружение `docker-desktop`. Команда set-default-version не преобразует существующие дистрибутивы и не удаляет их.

Если обновление через Microsoft Store не удается, попробуйте `wsl --update --web-download`. Если wsl --version не распознается, обновите WSL по [инструкции Microsoft](https://learn.microsoft.com/en-us/windows/wsl/install). При 0x80370102 или HCS_E_HYPERV_NOT_INSTALLED перепроверьте виртуализацию, Virtual Machine Platform и перезагрузку; при 0x8007019e — состояние компонентов Windows. См. [диагностику WSL](https://learn.microsoft.com/en-us/windows/wsl/troubleshooting). Не выполняйте wsl --unregister: это удаляет данные дистрибутива.

#### 2.2.3.5. Проверка системной службы и сетевого доступа

Откройте PowerShell от имени администратора:

```powershell
Get-Service -Name LanmanServer | Select-Object Name, Status, StartType
```

Docker указывает для Windows службу Server (LanmanServer) с автоматическим запуском. Ожидается Running / Automatic. Если служба отключена или остановлена, проверьте причину с администратором; на личном ПК, если это разрешено политикой безопасности, можно восстановить ее:

```powershell
Set-Service -Name LanmanServer -StartupType Automatic
Start-Service -Name LanmanServer
```

Не открывайте SMB-порты в брандмауэре ради Docker. Если службу запрещено включать политикой организации, обратитесь к администратору.

В обычном PowerShell проверьте DNS и HTTPS:

```powershell
Resolve-DnsName registry-1.docker.io
Test-NetConnection registry-1.docker.io -Port 443
curl.exe --connect-timeout 10 --max-time 20 -I https://registry-1.docker.io/v2/
```

**Ожидаемый результат:** DNS возвращает адреса, TcpTestSucceeded = True, реестр отвечает HTTP 401 Unauthorized без учетных данных. Это нормальный ответ доступного реестра, а не ошибка Docker. Проверка из Windows не гарантирует, что Engine имеет тот же сетевой доступ; скачивание образа проверяется отдельно в разделе 3.

Если сеть недоступна, проверьте интернет, DNS, корпоративный прокси и время Windows. Не отключайте TLS, антивирус или брандмауэр. См. [5.5. Не скачиваются образы](#55-не-скачиваются-образы).

#### 2.2.3.6. Установка и первый запуск Docker Desktop

Если Docker Desktop уже установлен, не удаляйте его: сразу проверьте запуск и настройки backend ниже. При необходимости обновления используйте официальный установщик и сохраните существующие данные.

1. Откройте [Docker Desktop для Windows](https://docs.docker.com/desktop/setup/install/windows-install/) и скачайте установщик для архитектуры компьютера (x86-64/AMD64 для Intel/AMD, Arm64 для поддерживаемого Windows on Arm).
2. Запустите Docker Desktop Installer.exe. Выберите установку для своего пользователя или всех пользователей согласно условиям компьютера. Для системных компонентов могут потребоваться права администратора.
3. В настройках установщика выберите WSL 2 backend (Use WSL 2 instead of Hyper-V или WSL 2). Не выбирайте Windows containers для n8n и Qdrant.
4. Завершите установку, перезагрузите Windows при запросе.
5. Откройте Docker Desktop из меню Пуск. Прочитайте и примите условия использования, если согласны. Дождитесь завершения первоначальной настройки.
6. В Docker Desktop → Settings → General проверьте Use the WSL 2 based engine, если настройка доступна; примените изменение при необходимости. При единственном поддерживаемом backend этот пункт может отсутствовать.
7. Убедитесь, что выбран режим Linux containers. Если в меню значка Docker в области уведомлений предлагается Switch to Linux containers, выберите его. Если предлагается Switch to Windows containers, Linux-режим уже выбран.
8. Дождитесь статуса Engine running (или аналогичного зеленого индикатора).

Отдельно устанавливать Docker Engine, Docker Compose, Ubuntu или включать интеграцию со сторонним WSL-дистрибутивом не нужно. Если ранее устанавливался отдельный Docker Engine внутри пользовательского WSL-дистрибутива, возможен конфликт; сначала выясните, какой Engine используется, и сохраните данные перед удалением чего-либо.

Если Docker Desktop не запускается, не переустанавливайте его сразу. Вернитесь к проверке компонентов Windows и WSL. Дополнительные действия описаны в [5.3. Windows — восстановление WSL 2 и виртуализации](#53-windows--восстановление-wsl-2-и-виртуализации).

#### 2.2.3.7. Проверка CLI, локального контекста и Docker Engine

Закройте старый терминал и откройте **новый обычный PowerShell под своим пользователем**, не от имени администратора. Docker Desktop должен быть запущен.

Выполните по одной:

```powershell
docker --version
docker compose version
docker context ls
docker context show
```

Пример результата:

```text
Docker version 29.10.1, build c48360f
Docker Compose version v5.8.1
desktop-linux
```

Версии приведены только для примера. Если docker не найден, откройте новый PowerShell после установки, проверьте `Get-Command docker.exe` и наличие Docker Desktop. Не скачивайте отдельные неофициальные CLI.

Убедитесь, что выбран локальный контекст Docker Desktop, а не удаленный сервер. Обычно он называется desktop-linux. Проверьте endpoint:

```powershell
docker context inspect desktop-linux --format '{{.Endpoints.docker.Host}}'
Get-Item Env:DOCKER_HOST, Env:DOCKER_CONTEXT -ErrorAction SilentlyContinue
```

Пример локального endpoint: `npipe:////./pipe/dockerDesktopLinuxEngine`. Если desktop-linux отсутствует, проверьте список контекстов и запуск Docker Desktop; не создавайте произвольный endpoint. Если переменные переопределяют адрес и вы намеренно хотите работать с локальным Docker Desktop, сбросьте их только в текущем PowerShell и выберите существующий локальный контекст:

```powershell
Remove-Item Env:DOCKER_HOST -ErrorAction SilentlyContinue
Remove-Item Env:DOCKER_CONTEXT -ErrorAction SilentlyContinue
docker context use desktop-linux
```

Не выполняйте это при намеренной работе с удаленным Docker. Далее проверьте Engine:

```powershell
docker version
```

**Ожидаемый результат:** выводятся оба блока Client и Server без ошибок. Затем отдельно:

```powershell
docker info --format '{{.OSType}}'
```

Ожидается `linux`. Для подробностей при необходимости выполните `docker info`.

После запуска Docker Desktop проверьте:

```powershell
wsl --list --verbose
```

Пример для WSL 2 backend:

```text
  NAME              STATE           VERSION
  docker-desktop    Running         2
```

Другие дистрибутивы могут присутствовать. Отсутствие docker-desktop-data не является ошибкой в современных установках Docker Desktop.

Если docker version выводит только Client, пишет Cannot connect to the Docker daemon либо запрос Engine не завершается примерно за 30–60 секунд, остановите **только текущую команду** через Ctrl+C. Не переходите к скачиванию образа. Проверьте, что Docker Desktop закончил запуск и что WSL 2 доступен. Для повторного запуска: сохраните работу во всех WSL-дистрибутивах, выйдите из Docker Desktop через Quit, выполните `wsl --shutdown` (остановит все WSL-дистрибутивы), снова откройте Docker Desktop и повторите проверку Client/Server. Если ошибка сохраняется, см. [5.2. Проверка Docker CLI и Engine](#52-проверка-docker-cli-и-engine) и [5.3. Windows — восстановление WSL 2 и виртуализации](#53-windows--восстановление-wsl-2-и-виртуализации).

#### 2.2.3.8. Чек-лист готовности к проверке контейнеров

- [ ] Windows и процессор поддерживаются, памяти и свободного места достаточно.
- [ ] Аппаратная виртуализация доступна.
- [ ] WSL 2 установлен, обновлен и отвечает; необходимые компоненты Windows включены, перезагрузки завершены.
- [ ] Docker Desktop запущен в режиме Linux containers с WSL 2 backend.
- [ ] Docker CLI и Compose показывают версии.
- [ ] Выбран локальный контекст; docker version показывает Client и Server; docker info возвращает linux.
- [ ] Сетевой доступ к Docker Hub из Windows проверен.

**Установка и подготовка завершены.** Теперь обязательно выполните [3.3. Вариант C — Проверка командами Terminal или PowerShell](#33-вариант-c--проверка-командами-terminal-или-powershell): там отдельно проверяются скачивание официального образа hello-world и создание контейнера. Только после успешного теста переходите к n8n или Qdrant.

<a name="23-проверка-запуска-контейнеров"></a>

# 3. Проверка запуска контейнеров

**Обязательный этап после установки Docker Desktop.** Выполняется независимо от выбранной ОС и способа установки. Выберите один из трёх способов проверки ниже. Если установочный файл уже успешно выполнил тест hello-world и вывел Docker is ready, этот этап пройден; повторять тест не нужно. Если проверка не пройдена, не переходите к установке n8n или Qdrant — сначала устраните ошибку в разделе [5. Troubleshooting — если Docker не работает](#5-troubleshooting--если-docker-не-работает).

Статус Engine Running и успешный docker info не гарантируют скачивание образов и запуск контейнеров. Используйте официальный образ [hello-world](https://hub.docker.com/_/hello-world). Он не требует портов или томов и завершается самостоятельно.

Выберите **только один** способ:

- [3.1. Вариант A — Проверка через Docker Desktop UI](#31-вариант-a--проверка-через-docker-desktop-ui).
- [3.2. Вариант B — Файл диагностики Docker](#32-вариант-b--файл-диагностики-docker) — рекомендуется при проблемах с Docker.
- [3.3. Вариант C — Проверка командами Terminal или PowerShell](#33-вариант-c--проверка-командами-terminal-или-powershell).

При ошибке можно запустить отдельный файл диагностики, не повторяя установку.

<a name="231-вариант-a--проверка-через-docker-desktop-ui"></a>

## 3.1. Вариант A — Проверка через Docker Desktop UI

1. Откройте Docker Desktop → Docker Hub или поиск образов в верхней панели.
2. Найдите официальный образ hello-world (Docker Official Image), тег latest, нажмите Pull.
3. В Images → Local найдите hello-world:latest, нажмите Run, оставьте Optional settings пустыми и подтвердите запуск.
4. В Containers откройте созданный контейнер → Logs. Ожидается Hello from Docker! Статус Exited (0) означает успех.
5. При желании удалите только созданный тестовый контейнер. Образ можно оставить для диагностики.

<a name="232-вариант-b--файл-диагностики-docker"></a>

## 3.2. Вариант B — Файл диагностики Docker

Файл предназначен для проверки уже установленного Docker, в том числе когда Docker Desktop вообще не запускается. Не требует прав администратора; отдельные сведения Windows могут быть недоступны без них. По возможности сначала запустите Docker Desktop, но если он не запускается, всё равно выполните диагностику.

**Для macOS:** в Finder откройте папку Docker и дважды нажмите [docker-check-mac.command](docker-check-mac.command). Если Finder не запускает файл, из корня Infrastructure выполните:

```bash
/bin/sh Docker/docker-check-mac.command
```

**Для Windows:** в Проводнике откройте папку Docker и дважды нажмите [docker-check-win.cmd](docker-check-win.cmd). Это самостоятельный CMD-файл: скачивать дополнительные скрипты не требуется. Встроенная диагностика использует штатный Windows PowerShell. Или из корня Infrastructure в PowerShell:

```powershell
.\Docker\docker-check-win.cmd
```

Проверяются:

| Этап | Что проверяется |
|---|---|
| Окружение ОС | Версия ОС, архитектура, оперативная память, свободное место |
| Виртуализация | Windows: CPU, SLAT, гипервизор, компоненты WSL и Virtual Machine Platform, состояние и версия WSL, boot setting (если доступен); macOS: поддержка гипервизора |
| Docker CLI и Compose | Наличие и версии |
| Docker context и Linux Engine | Локальный endpoint, доступность Engine и режим Linux-контейнеров, ресурсы и использование диска Docker |
| Docker Hub | HTTPS из ОС (HTTP 401 без токена — ожидаемый ответ), отдельно скачивание официального hello-world через Engine |
| Контейнер | Запуск hello-world из скачанного образа, код возврата и сообщение Hello from Docker! |

В консоли отображается компактная диагностика: одна строка на проверку, понятный результат и рекомендация при ошибке. Полный вывод системных команд, служебные значения, digest образа и текст hello-world записываются только в подробный отчёт.

Пример вывода для Windows (версии и ресурсы приведены для примера):

```text
Отчет диагностики: C:\Project_files\Infrastructure\Docker\report_2026-12-12_12-34-56-123_win_4321.log
Отчет уже создан и пополняется во время проверки.
Если проверка зависла, откройте этот файл и отправьте преподавателю после проверки на чувствительные данные.

=== Docker Desktop diagnostics (Windows) ===
System and virtualization
[INFO] Windows                Microsoft Windows 11 Pro, build 26300; 64-bit
[INFO] RAM                    1.1 / 15.8 GiB free
[INFO] CPU                    Intel(R) Core(TM) i7-10510U CPU @ 1.80GHz
[INFO] System disk            C: 138.9 GiB free
[PASS] Virtualization         Hypervisor active; raw CPU flags are not conclusive.
[PASS] Virtual Machine Platform Enabled
[PASS] WSL feature            Enabled
[PASS] WSL                    WSL version: 3.0.5.0
[INFO] Docker WSL             docker-desktop Running 2
[PASS] Docker Desktop         Process detected

Docker and container checks
[PASS] Registry HTTPS (host)   HTTP 401 (expected)
[PASS] Docker CLI             Docker version 29.10.1, build c48360f
[PASS] Compose                Docker Compose version v5.8.1
[PASS] Local context          desktop-linux
[PASS] Linux Engine           Running (Linux)
Checking hello-world (Docker Hub and container runtime)...
[PASS] Image download         hello-world available from Docker Hub
[PASS] Container execution    Hello from Docker! (exit 0)

[PASS] RESULT                 Docker is ready. (6/6 core checks passed)
Отчет диагностики: C:\Project_files\Infrastructure\Docker\report_2026-12-12_12-34-56-123_win_4321.log
```

PASS — успех; FAIL — ошибка или неподтверждённый локальный контекст; SKIP — проверка пропущена; WARN — дополнительная проверка не пройдена или недоступна; INFO — информационное сообщение. Код завершения 0 означает успех всех шести основных проверок, 1 — неполную или неуспешную диагностику. Системные сведения и проверка HTTPS из ОС являются дополнительными, не самостоятельными критериями успеха. При активном гипервизоре значения False в WMI-флагах CPU не означают, что виртуализация отключена. Наличие работающего Linux Engine и успешный запуск контейнера подтверждают работоспособность виртуализированного окружения Docker.

Если консоль показывает Local context PASS, но долго нет результата Linux Engine, клиент ожидает ответ Docker Engine, а не скачивание образа. Диагностика Windows выводит WAIT с истекшим временем и ограничивает запрос Engine 30 секундами (плюс короткое завершение клиента/чтение вывода). При таймауте печатается FAIL, дальнейшие проверки образа и контейнера получают SKIP, сохраняется отчёт. Если одновременно отключены Virtual Machine Platform или WSL, для используемого в этой инструкции WSL 2 backend сначала выполните [5.3.3. Проверка компонентов Windows](#533-проверка-компонентов-windows) и [5.3.4. Установка и обновление WSL 2](#534-установка-и-обновление-wsl-2). Не меняйте BIOS только из-за ошибки Engine, если гипервизор уже активен.

Если скачивание не удалось, но образ уже есть локально, скрипт проверит запуск из кеша: Image download может быть FAIL, а Container execution — PASS. Если Engine недоступен, проверки образа и контейнера будут SKIP.

Скрипт не устанавливает программы, не меняет настройки Windows, WSL, BIOS или Docker, не перезапускает Engine, не удаляет существующие контейнеры, образы или тома. Скачивает только официальный hello-world, а --rm удаляет только созданный тестовый контейнер. Проверка не выполняется в удалённом или неизвестном Docker-контексте. Если установлен DOCKER_HOST, тест Engine пропускается; проверьте настройки вручную по [5.2](#52-проверка-docker-cli-и-engine).

**Отчёт диагностики создаётся до начала проверок**, в папке `Docker`, рядом с запущенным скриптом. Полный путь выводится в начале и в конце. Имя содержит дату и время запуска, ОС и идентификатор процесса: например, `report_2026-12-12_12-34-56-123_win_4321.log` для Windows или `report_2026-12-12_12-34-56_mac_4321.log` для macOS. Если папка недоступна для записи, используется временная папка ОС; скрипт предупреждает об этом и сразу показывает фактический путь. Если не удаётся создать отчёт и там, проверка завершается с ошибкой. Каждый запуск создаёт новый файл, старые отчёты сохраняются. Файлы `*.log` исключены из Git.

Отчёт дополняется во время работы: перед каждым диагностическим вызовом записывается `START`, затем результат, а при ожидании Windows — также `WAIT`. Если проверка зависла или окно было закрыто, откройте уже созданный отчёт по указанному в начале пути: последняя запись `START` или `WAIT` поможет понять, на какой проверке произошла остановка. Вывод команды записывается после её завершения, поэтому незавершённая команда может не иметь результата в отчёте. Перед отправкой преподавателю просмотрите файл: в нём могут быть имена, пути и сведения из ошибок. При FAIL или SKIP в конце выводится блок **ЧТО ДЕЛАТЬ ДАЛЬШЕ** на русском языке: конкретные действия и команды, когда необходимы права администратора и перезагрузка, ожидаемый результат и прямая ссылка на нужный раздел инструкции. Выполняйте только шаги, соответствующие выявленной ошибке. Скрипт сам не исправляет системные настройки.

Например, если на Windows гипервизор активен, но Virtual Machine Platform и WSL отключены, а Engine не отвечает, скрипт предложит открыть PowerShell от имени администратора, выполнить:

```powershell
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
```

Затем сохранить работу, перезагрузить Windows, проверить/установить WSL (только если отсутствует), обновить его, запустить Docker Desktop с WSL 2 backend и повторно выполнить docker-check-win.cmd. Не нужно менять BIOS, если гипервизор активен. Подробности: [5.3.3. Проверка компонентов Windows](#533-проверка-компонентов-windows), [5.3.4. Установка и обновление WSL 2](#534-установка-и-обновление-wsl-2).

При других ошибках скрипт покажет свои рекомендации; полная инструкция доступна в [Troubleshooting](#5-troubleshooting--если-docker-не-работает).

<a name="232-вариант-b--проверка-командами-terminal-или-powershell"></a>

<a name="233-вариант-c--проверка-командами-terminal-или-powershell"></a>

## 3.3. Вариант C — Проверка командами Terminal или PowerShell

Docker Desktop должен быть запущен. Для macOS откройте Terminal, для Windows — обычный PowerShell. Если на Windows Engine еще не работает, выполните [ручную подготовку и проверку Engine](#223-вариант-c--ручная-установка-docker-и-команды-для-проверки).

Выполняйте команды по одной. Если предыдущая проверка не прошла, не переходите к следующей. При зависании отдельной команды нажмите Ctrl+C и сохраните ее название и текст ошибки.

**Шаг 1. Проверка CLI, Compose и Engine**

```bash
docker --version
docker compose version
docker context ls
docker context show
docker version
docker info --format '{{.OSType}}'
```

Ожидается вывод версий, локальный Docker Desktop context (обычно desktop-linux), блоки Client и Server, затем linux. При неизвестном или удаленном контексте не запускайте тест, пока не убедитесь, что выбран локальный Docker Desktop. При ошибке подключения или отсутствии ответа Engine в течение примерно 30–60 секунд нажмите Ctrl+C, перейдите к [5.2. Проверка Docker CLI и Engine](#52-проверка-docker-cli-и-engine).

**Шаг 2. Скачивание официального образа**

```bash
docker pull hello-world
```

Ожидается один из вариантов: Downloaded newer image либо Image is up to date, затем docker.io/library/hello-world:latest. Это проверяет доступ Engine к Docker Hub. При ошибке не переходите к запуску; см. [5.5. Не скачиваются образы](#55-не-скачиваются-образы). Если загрузка не продвигается несколько минут, прервите текущую команду Ctrl+C и проверьте сеть.

**Шаг 3. Создание и выполнение контейнера из скачанного образа**

```bash
docker run --rm --pull=never hello-world
```

Ожидается:

```text
Hello from Docker!
This message shows that your installation appears to be working correctly.
```

Сразу после выполнения проверьте код завершения:

Windows (PowerShell):

```powershell
$LASTEXITCODE
```

macOS (Terminal):

```bash
echo $?
```

Ожидается 0. --pull=never не скачивает образ повторно; --rm удаляет только созданный тестовый контейнер после его завершения. hello-world завершается самостоятельно, поэтому отсутствие работающего тестового контейнера в Docker Desktop — нормальный результат. Не выполняйте предложенную образом команду запуска Ubuntu.

Если скачивание успешно, но контейнер не запускается, см. [5.6. Не запускаются контейнеры](#56-не-запускаются-контейнеры). При длительном ожидании нажмите Ctrl+C и проверьте, не остался ли именно тестовый контейнер, через docker ps -a. Не удаляйте другие контейнеры или тома.

**Результат:** если все три шага завершены успешно, Docker готов к установке n8n и Qdrant. Если хотя бы один не пройден, сначала устраните ошибку.

<a name="3-настройка-локального-доступа-через-docker-desktop-ui"></a>

<a name="3-необязательный-шаг--настройка-локального-доступа-через-docker-desktop-ui"></a>

# 4. Необязательный шаг — Настройка локального доступа через Docker Desktop UI

Этот шаг нужен только если требуется ограничить публикацию портов новых контейнеров локальным интерфейсом. Для обычной установки Docker Desktop менять настройки Docker Engine не требуется.

В Docker Desktop откройте Settings → Resources → Network (в некоторых версиях Settings → Network). Если есть настройка ограничения публикации портов, выберите режим localhost-only (local-only port binding). Если такой настройки нет и вам действительно нужна глобальная настройка, в Settings → Docker Engine добавьте в существующий JSON свойство `"ip": "127.0.0.1"` на верхнем уровне, не удаляя остальные настройки, и нажмите Apply & restart. Это настройка по умолчанию для сети bridge; она влияет на новые контейнеры, а перезапуск Docker может прервать работающие приложения. Для отдельных приложений предпочтительнее использовать их Compose-файлы с явной привязкой к loopback.

После запуска контейнера в Containers → контейнер → Inspect → NetworkSettings.Ports можно проверить публикацию портов. Значения HostIp `0.0.0.0` и `::` означают публикацию на всех интерфейсах и являются обычным результатом Docker Desktop; `127.0.0.1` и `::1` ограничивают доступ loopback. Не открывайте незащищённые сервисы в Интернет или недоверенные сети.

[Настройки Docker Desktop](https://docs.docker.com/desktop/settings-and-maintenance/settings/) · [Привязка портов к localhost](https://docs.docker.com/engine/network/port-publishing/).

<a name="4-troubleshooting--если-docker-не-работает"></a>

# 5. Troubleshooting — если Docker не работает

Определите этап сбоя: CLI → Engine → скачивание образа → запуск контейнера → конкретное приложение. Выполняйте только подходящие действия. Не переустанавливайте Docker и не сбрасывайте данные сразу.

<a name="41-определение-причины-ошибки"></a>

## 5.1. Определение причины ошибки

| Симптом | Раздел |
|---|---|
| Docker CLI не найден, Cannot connect to the Docker daemon, ошибка socket или dockerDesktopLinuxEngine | [5.2. Проверка Docker CLI и Engine](#52-проверка-docker-cli-и-engine) |
| Virtualization support not detected, 0x80370102, 0x8007019e, HCS_E_HYPERV_NOT_INSTALLED | [5.3. Windows — восстановление WSL 2 и виртуализации](#53-windows--восстановление-wsl-2-и-виртуализации) |
| Docker Desktop не запускается на Mac | [5.4. macOS — диагностика запуска Docker](#54-macos--диагностика-запуска-docker) |
| Pull не работает: timeout, DNS, TLS, 429 | [5.5. Не скачиваются образы](#55-не-скачиваются-образы) |
| Pull успешен, run не работает | [5.6. Не запускаются контейнеры](#56-не-запускаются-контейнеры) |
| hello-world работает, n8n или Qdrant не работает | [5.7. Ошибка конкретного приложения](#57-ошибка-конкретного-приложения) |

<a name="42-проверка-docker-cli-и-engine"></a>

## 5.2. Проверка Docker CLI и Engine

Откройте Docker Desktop, завершите первоначальную настройку. В Terminal или PowerShell:

```bash
docker --version
docker compose version
docker context ls
docker context show
docker version
docker info
```

Если CLI не найден, откройте новый терминал; на Windows проверьте PATH, на macOS настройки установки CLI. Если docker version показывает Client, но Server недоступен, проверьте Engine и контекст. Для локального Docker Desktop с Linux-контейнерами, если контекст desktop-linux существует, проверьте docker --context desktop-linux info. Проверьте, не переопределён ли адрес Engine переменными DOCKER_HOST или DOCKER_CONTEXT. Не переключайте удалённые контексты без необходимости.

В Docker Desktop используйте Troubleshoot → Restart Docker Desktop (это прервёт работу контейнеров). Не используйте Clean / Purge data или Reset to factory defaults как обычную диагностику.

<a name="43-windows--восстановление-wsl-2-и-виртуализации"></a>

## 5.3. Windows — восстановление WSL 2 и виртуализации

Docker Desktop запускает Linux-контейнеры через виртуализированное окружение. Устанавливать отдельно VirtualBox или VMware не требуется. Сначала проверьте [системные требования Docker Desktop](https://docs.docker.com/desktop/setup/install/windows-install/).

<a name="431-проверка-аппаратной-виртуализации"></a>

### 5.3.1. Проверка аппаратной виртуализации

1. Ctrl+Shift+Esc → Диспетчер задач → Производительность → ЦП → Виртуализация (Virtualization).
2. Если «Включено», переходите к [5.3.3. Проверка компонентов Windows](#533-проверка-компонентов-windows).
3. Если «Отключено», выполните следующий подраздел.

Дополнительно выполните systeminfo.exe. Если гипервизор запущен, Windows может показать сообщение об обнаруженном гипервизоре вместо отдельных требований Hyper-V.

<a name="432-включение-виртуализации-в-biosuefi"></a>

### 5.3.2. Включение виртуализации в BIOS/UEFI

Перед изменением настроек убедитесь, что доступен ключ восстановления BitLocker, если шифрование включено. На управляемом компьютере согласуйте изменения с администратором.

1. Windows 11 → Параметры → Система → Восстановление → Расширенные параметры запуска → Перезагрузить сейчас.
2. Поиск и устранение неисправностей → Дополнительные параметры → Параметры встроенного ПО UEFI → Перезагрузить. Если пункта нет, используйте клавишу входа в BIOS/UEFI по инструкции производителя (например F2, Del, Esc или F10).
3. В Advanced, CPU Configuration, Security или аналогичном разделе найдите Intel Virtualization Technology / VT-x для Intel либо SVM Mode / AMD-V для AMD.
4. Установите Enabled, сохраните настройки (Save & Exit, часто F10) и перезагрузите компьютер.
5. Повторно проверьте «Виртуализация: Включено» в Диспетчере задач.

Не меняйте Secure Boot, TPM, режим накопителя или другие параметры BIOS ради Docker. Если настройка отсутствует или заблокирована, уточните модель компьютера и поддержку виртуализации процессором.

<a name="433-проверка-компонентов-windows"></a>

### 5.3.3. Проверка компонентов Windows

Win+R → optionalfeatures.exe. Включите «Платформа виртуальной машины» (Virtual Machine Platform) и «Подсистема Windows для Linux» (Windows Subsystem for Linux). Полный компонент Hyper-V для WSL 2 отдельно не требуется.

Альтернативно в PowerShell **от имени администратора** проверьте:

```powershell
Get-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform
Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux
```

Если отключены, выполните:

```powershell
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
```

Сохраните работу и перезагрузите Windows.

<a name="434-установка-и-обновление-wsl-2"></a>

### 5.3.4. Установка и обновление WSL 2

```powershell
wsl --status
wsl --version
wsl --list --verbose
```

Если WSL отсутствует, в PowerShell от имени администратора выполните wsl --install --no-distribution, перезагрузите компьютер при необходимости. Отдельный Ubuntu для Docker Desktop не нужен. Если WSL установлен, обновите его:

```powershell
wsl --update
wsl --set-default-version 2
```

Если Store недоступен и команда поддерживается, попробуйте wsl --update --web-download. Проверьте требования к WSL по [официальной инструкции](https://docs.docker.com/desktop/features/wsl/). Отсутствие пользовательских Linux-дистрибутивов до первого запуска Docker не означает ошибку.

<a name="435-проверка-запуска-гипервизора-windows"></a>

### 5.3.5. Проверка запуска гипервизора Windows

В PowerShell от имени администратора:

```powershell
bcdedit /enum | findstr -i hypervisorlaunchtype
```

Если указан Off, включите запуск гипервизора:

```powershell
bcdedit /set hypervisorlaunchtype auto
```

Перезагрузите Windows. Если строка отсутствует, это само по себе не доказывает отключение гипервизора. При сохраняющейся ошибке следуйте [диагностике WSL Microsoft](https://learn.microsoft.com/en-us/windows/wsl/troubleshooting). На управляемом компьютере согласуйте изменения с администратором.

<a name="436-windows-внутри-виртуальной-машины"></a>

### 5.3.6. Windows внутри виртуальной машины

Если Windows работает в VMware, VirtualBox, Hyper-V, облачной VM или VDI, гостевой ОС нужна вложенная виртуализация (Nested Virtualization). Настройка выполняется на хосте администратором гипервизора. Проверьте [поддержку Docker Desktop в VM/VDI](https://docs.docker.com/desktop/setup/vm-vdi/). Если вложенная виртуализация недоступна, используйте совместимый физический компьютер либо облачные n8n и Qdrant.

<a name="437-повторный-запуск-docker-desktop"></a>

### 5.3.7. Повторный запуск Docker Desktop

1. Завершите Docker Desktop через Quit. Сохраните работу во всех WSL-дистрибутивах: следующая команда остановит их.
2. В PowerShell выполните wsl --shutdown.
3. Запустите Docker Desktop. В Settings → General проверьте WSL 2 based engine, если настройка доступна. Убедитесь, что выбран режим Linux containers.
4. Выполните docker-check-win.cmd или выберите другой способ проверки из [раздела 3](#3-проверка-запуска-контейнеров).

Не выполняйте wsl --unregister docker-desktop или docker-desktop-data: это может привести к потере данных. См. [диагностику Docker Desktop](https://docs.docker.com/desktop/troubleshoot-and-support/troubleshoot/topics/) и [диагностику WSL](https://learn.microsoft.com/en-us/windows/wsl/troubleshooting).

<a name="44-macos--диагностика-запуска-docker"></a>

## 5.4. macOS — диагностика запуска Docker

В меню Apple → «Об этом Mac» проверьте модель процессора и версию macOS. Установщик должен соответствовать Apple Silicon или Intel. Проверьте [системные требования macOS](https://docs.docker.com/desktop/setup/install/mac-install/).

```bash
uname -m
sw_vers
sysctl kern.hv_support
```

Если последний параметр доступен и равен 0, среда не предоставляет поддержку гипервизора. Если параметр отсутствует, не делайте вывод только по нему. На Apple Silicon не требуется входить в BIOS и включать VT-x. Если Mac виртуализирован, проверьте поддержку вложенной виртуализации. Завершите Docker Desktop и запустите снова. При повторном сбое используйте [сбор диагностики Docker Desktop](https://docs.docker.com/desktop/troubleshoot-and-support/troubleshoot/), без сброса данных.

<a name="45-не-скачиваются-образы"></a>

## 5.5. Не скачиваются образы

Выполните docker pull hello-world отдельно. При timeout или DNS error проверьте доступ к Docker Hub. На Windows:

```powershell
Resolve-DnsName registry-1.docker.io
Test-NetConnection registry-1.docker.io -Port 443
```

На macOS:

```bash
nslookup registry-1.docker.io
curl -I https://registry-1.docker.io/v2/
```

HTTP 401 без токена является нормальным ответом реестра и подтверждает доступ к endpoint из ОС, но не гарантирует доступ из Engine. Проверьте прокси в настройках Docker Desktop. При 429 дождитесь снятия лимита либо войдите в Docker Hub. При TLS/x509 проверьте дату, сертификаты и корпоративный прокси; не отключайте TLS и не используйте неизвестные зеркала.

<a name="46-не-запускаются-контейнеры"></a>

## 5.6. Не запускаются контейнеры

Если pull успешен:

```bash
docker image inspect hello-world
docker run --rm --pull=never hello-world
docker ps -a
docker system df
```

При OCI runtime error, failed to create shim task или ошибках файловой системы сохраните полный текст ошибки, проверьте свободное место и перезапустите Docker Desktop. При exec format error или no matching manifest проверьте архитектуру и режим Linux containers. При нехватке памяти проверьте ресурсы компьютера и лимиты Docker/WSL. Не запускайте docker system prune -a --volumes и не удаляйте существующие данные для устранения проблемы.

<a name="47-ошибка-конкретного-приложения"></a>

## 5.7. Ошибка конкретного приложения

Если hello-world успешно завершился с кодом 0, базовый запуск Linux-контейнера работает. Отдельно проверьте Containers → Logs, порты, пути томов и Compose по [инструкции n8n](../n8n/README_n8n_Setup_ru.md) или [инструкции Qdrant](../Qdrant/README_Qdrant_Setup_ru.md). hello-world не проверяет публикацию портов, bind mounts или работоспособность конкретного приложения.

<a name="48-сбор-диагностики-для-обращения-за-помощью"></a>

## 5.8. Сбор диагностики для обращения за помощью

Сначала выполните [файл диагностики Docker](#32-вариант-b--файл-диагностики-docker) и приложите его отчёт после проверки на чувствительные данные. Если проблема сохраняется, отправьте преподавателю ОС и версию, модель процессора, версию Docker Desktop, полный текст ошибки или скриншот, результаты docker version, docker info, docker pull hello-world и docker run --rm --pull=never hello-world. Для Windows дополнительно приложите статус виртуализации из Диспетчера задач, wsl --status, wsl --version и wsl --list --verbose. Не публикуйте токены, пароли, ключи или другие чувствительные данные из логов. См. [официальную инструкцию по диагностике](https://docs.docker.com/desktop/troubleshoot-and-support/troubleshoot/).

Для Linux (Ubuntu) используйте [инструкцию Docker Engine](https://docs.docker.com/engine/install/ubuntu/) с Compose plugin.

<a name="5-следующие-шаги"></a>

# 6. Следующие шаги

После успешной проверки Docker можно устанавливать необходимые приложения в любом порядке:

- [n8n — установка и запуск](../n8n/README_n8n_Setup_ru.md).
- [Qdrant — установка и настройка](../Qdrant/README_Qdrant_Setup_ru.md).
- [Universal HTTP Proxy](../proxy/README_proxy_Setup_ru.md) — независимый инструмент, Docker не требуется.

Для учебного использования проверьте [условия лицензирования Docker Desktop](https://docs.docker.com/subscription-billing/desktop-license/). Не удаляйте данные контейнеров при обычном перезапуске.

[К оглавлению Infrastructure](../README_ru.md)
