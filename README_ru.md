# Infrastructure — инструкции по установке

[English](README.md) · **Русский**

Репозиторий содержит инструменты для локальной работы с AI-агентами, автоматизацией, RAG и внешними API.

## С чего начать

1. Скачайте репозиторий одним из способов ниже.
2. Если планируете локально запускать n8n или Qdrant, сначала установите Docker Desktop. В группе AI Agents Lab большинство пользователей работают на macOS, поэтому инструкции для Mac приведены в первую очередь.
3. Установите только необходимые приложения. n8n и Qdrant можно запускать независимо. Proxy и туннели не требуют установки Docker сами по себе. Если используете облачные n8n и Qdrant, Docker для них не нужен.

## Скачать Infrastructure

**Вариант 1 — Git (предпочтительно):**

```bash
git clone https://github.com/gkorobkov/Infrastructure.git
cd Infrastructure
```

**Вариант 2 — ZIP:** [скачайте архив](https://github.com/gkorobkov/Infrastructure/archive/refs/heads/main.zip), распакуйте и откройте терминал в папке Infrastructure-main.

Выберите только один вариант. Если репозиторий уже скачан, повторно скачивать его для каждого приложения не нужно. Для существующего Git-клона можно получить обновления через `git pull` из его корня.

## Компоненты

| Компонент | Назначение | Инструкция |
|---|---|---|
| Docker | Среда запуска локальных контейнеров | [Установка Docker](Docker/README_Docker_Setup_ru.md) |
| n8n | Автоматизация workflow и AI-агенты | [Установка n8n](n8n/README_n8n_Setup_ru.md) |
| Qdrant | Векторная база данных для RAG; Local или Cloud | [Установка Qdrant](Qdrant/README_Qdrant_Setup_ru.md) |
| proxy | Запросы из браузера к внешним API при ограничениях CORS | [Установка Proxy](proxy/README_proxy_Setup_ru.md) |
| tunnels | Публичные HTTPS-туннели к локальным приложениям | [Настройка туннелей](tunnels/README_tunnels_Setup_ru.md) |

## Материалы курса AI Agents Lab

[Лабораторные работы](https://ai-agents-lab.gkorobkov.ru/?page=labs) · [GitHub курса](https://github.com/gkorobkov/AI-Agents-Lab)

Для локальных контейнеров используется собственный `.env` в папке компонента (создаётся из `.env.example`, если отсутствует). Путь к данным по умолчанию — `./.vlm_data`. Существующие данные не переносятся автоматически. Инструкции описывают установку и запуск через UI, файлы и команды для конкретных действий, а также устранение ошибок (Troubleshooting).
