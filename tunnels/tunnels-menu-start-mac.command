#!/bin/bash
# Interactive macOS tunnel menu (Bash 3.2, Apple Silicon and Intel).
# Usage: double-click in Finder or bash tunnels/tunnels-menu-start-mac.command
set -e
set -o pipefail
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

fail() { printf 'Ошибка: %s\n' "$*" >&2; exit 1; }
[[ -t 0 && -t 1 ]] || fail 'Запустите файл в Terminal.'
[[ $(uname -s) == Darwin ]] || fail 'Этот файл предназначен для macOS.'
command -v curl >/dev/null || fail 'Не найдена команда curl.'
selected=0
menu() {
    local title=$1 current=$2 key tail i
    shift 2
    local items=("$@")
    while :; do
        printf '\033[2J\033[H'
        printf '\033[36mInfrastructure / HTTPS Tunnels\033[0m\n\n%s\n\n' "$title"
        for ((i=0;i<${#items[@]};i++)); do
            if [[ $i -eq $current ]]; then
                printf '\033[7m > %s \033[0m\n' "${items[$i]}"
            else
                printf '   %s\n' "${items[$i]}"
            fi
        done
        printf '\n↑/↓ — выбор | Enter — подтвердить | Esc — назад / выход\n'
        key=''
        IFS= read -rsn1 key || return 1
        case "$key" in
            '') selected=$current; return 0 ;;
            $'\e')
                tail=''
                if IFS= read -rsn1 -t 1 tail; then
                    case "$tail" in
                        '['|'O')
                            IFS= read -rsn1 -t 1 tail || continue
                            case "$tail" in
                                A) current=$(( (current+${#items[@]}-1)%${#items[@]} )) ;;
                                B) current=$(( (current+1)%${#items[@]} )) ;;
                            esac ;;
                    esac
                else
                    return 1
                fi ;;
        esac
    done
}

# Installation is optional and requires separate consent. Do not install Homebrew itself.
require_client() {
    local bin=$1 package=$2 url=$3 answer
    if command -v "$bin" >/dev/null; then
        printf 'Найден: %s\n' "$bin"
        return
    fi
    printf 'Не найден %s. Официальная инструкция: %s\n' "$bin" "$url"
    if command -v brew >/dev/null; then
        printf 'Установить через Homebrew (%s)? [y/N]: ' "$package"
        IFS= read -r answer || exit 1
        case "$answer" in
            y|Y|yes|YES) brew install "$package" ;;
            *) fail 'Установка отменена.' ;;
        esac
    else
        printf 'Открыть официальную инструкцию установки? [y/N]: '
        IFS= read -r answer || exit 1
        case "$answer" in y|Y|yes|YES) open "$url" ;; esac
        fail 'Установите клиент самостоятельно и запустите меню снова.'
    fi
    command -v "$bin" >/dev/null || fail 'Клиент не найден после установки. Откройте новый Terminal.'
}

while :; do
    menu 'Выберите провайдера туннеля' 0 \
        'Cloudflare Quick Tunnel — без аккаунта' \
        'ngrok — аккаунт и токен' \
        'localtunnel — Node.js / npx' 'Выход' || exit 0
    provider=$selected
    [[ $provider -ne 3 ]] || exit 0
    printf '\nЛокальный HTTP URL или порт [http://localhost:18743/]: '
    IFS= read -r input || exit 0
    input=${input:-http://localhost:18743/}
    if [[ $input =~ ^[0-9]{1,5}$ ]]; then input="http://localhost:$input/"; fi
    pattern='^http://(localhost|127\.0\.0\.1|\[::1\])(:([0-9]{1,5}))?(/.*)?$'
    if ! [[ $input =~ $pattern ]]; then
        printf 'Некорректный URL. Нажмите Enter для возврата.'
        IFS= read -r unused || exit 0
        continue
    fi
    host=${BASH_REMATCH[1]}
    port=${BASH_REMATCH[3]:-80}
    webhook_path=${BASH_REMATCH[4]:-/}
    if (( 10#$port < 1 || 10#$port > 65535 )) || [[ $webhook_path == //* || $webhook_path == *[[:space:][:cntrl:]]* || $webhook_path == *'#'* || $webhook_path == *\\* || $webhook_path =~ %0[aAdD] ]]; then
        printf 'Некорректный порт или путь. Нажмите Enter для возврата.'
        IFS= read -r unused || exit 0
        continue
    fi
    port=$((10#$port))
    target="http://$host:$port"
    local_host="$host"
    [[ $host != '[::1]' ]] || local_host='::1'
    menu "Публичный доступ ко всему HTTP-серверу $target (путь: $webhook_path). Убедитесь, что приложение защищено." 1 \
        'Да, запустить туннель' 'Нет, вернуться к выбору' || continue
    [[ $selected -eq 0 ]] && break
done

printf '\nПроверка локального сервера: %s\n' "$target"
# HEAD is a safe connectivity check; any HTTP response proves only reachability.
status=$(curl --noproxy '*' -sS -I --connect-timeout 2 --max-time 5 -o /dev/null -w '%{http_code}' "$target/") || fail 'Локальный сервер недоступен. Запустите приложение.'
[[ $status != 000 ]] || fail 'Локальный сервер недоступен.'
printf 'Получен HTTP %s. Это не проверка webhook.\n' "$status"
printf 'Публичный адрес появится в выводе клиента; добавьте путь $webhook_path. Для остановки — Ctrl+C.\n\n'

# Run foreground clients directly. Never kill unrelated processes or write tokens to disk.
case "$provider" in
    0)
        if [[ -e "$HOME/.cloudflared/config.yml" || -e "$HOME/.cloudflared/config.yaml" ]]; then
            fail 'Обнаружен существующий конфиг cloudflared; Quick Tunnel может конфликтовать с ним. Конфиг не изменён.'
        fi
        require_client cloudflared cloudflared https://developers.cloudflare.com/tunnel/downloads/
        exec cloudflared tunnel --url "$target"
        ;;
    1)
        require_client ngrok ngrok https://ngrok.com/download/mac-os
        # Explicit environment token only; no config edits or secrets in command arguments.
        if [[ -z "${NGROK_AUTHTOKEN:-}" ]]; then
            printf 'Введите ngrok authtoken (ввод скрыт; токен не сохраняется): '
            IFS= read -rs NGROK_AUTHTOKEN || exit 1
            printf '\n'
            [[ -n $NGROK_AUTHTOKEN ]] || fail 'Токен не введён.'
            export NGROK_AUTHTOKEN
        fi
        exec ngrok http "$target"
        ;;
    2)
        require_client npx node https://nodejs.org/en/download
        printf 'Разрешить npx загрузить и запустить пакет localtunnel из npm? [y/N]: '
        IFS= read -r answer || exit 1
        case "$answer" in y|Y|yes|YES) ;; *) fail 'Запуск отменён.' ;; esac
        exec npx --yes --registry=https://registry.npmjs.org --package=localtunnel -- lt --port "$port" --local-host "$local_host"
        ;;
esac
