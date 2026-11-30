<#
.SYNOPSIS
Выбор туннеля цифрой с подтверждением Enter.
.EXAMPLE
Запустите tunnels-select-start-win.cmd двойным щелчком.
#>
[CmdletBinding()]
param()
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
try {
    $providers = @{
        '1' = @{ Name = 'Cloudflare Quick Tunnel'; File = 'tunnels-start-cloudflare.ps1' }
        '2' = @{ Name = 'ngrok'; File = 'tunnels-start-ngrok.ps1' }
        '3' = @{ Name = 'localtunnel'; File = 'tunnels-start-localtunnel.ps1' }
    }
    while ($true) {
        Write-Host ''
        Write-Host 'Infrastructure / HTTPS Tunnels' -ForegroundColor Cyan
        Write-Host '1. Cloudflare Quick Tunnel'
        Write-Host '2. ngrok'
        Write-Host '3. localtunnel'
        Write-Host '0. Выход'
        $choice = Read-Host 'Введите номер и нажмите Enter'
        if ($choice -eq '0' -or [string]::IsNullOrWhiteSpace($choice)) { exit 0 }
        if (-not $providers.ContainsKey($choice)) {
            Write-Host 'Выберите 1, 2, 3 или 0.' -ForegroundColor Yellow
            continue
        }
        $provider = $providers[$choice]
        Write-Host ('Провайдер: ' + $provider.Name)
        Write-Host 'Туннель открывает публичный доступ ко всему локальному HTTP-серверу на 127.0.0.1:5678.' -ForegroundColor Yellow
        Write-Host 'Сначала запустите и защитите локальное приложение.'
        $confirm = Read-Host 'Запустить? [y/N] (Enter — нет)'
        if ($confirm -notmatch '^(y|yes)$') { continue }
        $path = Join-Path $PSScriptRoot $provider.File
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw ('Не найден файл: ' + $path) }
        & $path
        if (-not $?) { exit 1 }
        exit 0
    }
} catch {
    Write-Host ('[ERROR] ' + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
