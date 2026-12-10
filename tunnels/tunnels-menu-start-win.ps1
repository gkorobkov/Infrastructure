<#
.SYNOPSIS
Интерактивный выбор туннеля стрелками и подтверждение запуска.
.EXAMPLE
Запустите tunnels-menu-start-win.cmd двойным щелчком.
#>
[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Select-TunnelMenu {
    param(
        [string]$Title,
        [string[]]$Items,
        [string[]]$Message = @(),
        [int]$DefaultIndex = 0
    )

    $selected = $DefaultIndex
    while ($true) {
        Clear-Host
        Write-Host '==============================================' -ForegroundColor Cyan
        Write-Host '  Infrastructure / HTTPS Tunnels' -ForegroundColor Cyan
        Write-Host '==============================================' -ForegroundColor Cyan
        Write-Host ''
        Write-Host $Title -ForegroundColor White
        Write-Host ''
        foreach ($line in $Message) {
            Write-Host $line -ForegroundColor Yellow
        }
        Write-Host ''
        for ($i = 0; $i -lt $Items.Count; $i++) {
            if ($i -eq $selected) {
                Write-Host ('  > ' + $Items[$i] + '  ') -ForegroundColor White -BackgroundColor DarkCyan
            } else {
                Write-Host ('    ' + $Items[$i])
            }
        }
        Write-Host ''
        Write-Host '  ↑ / ↓ — выбор | Enter — подтвердить | Esc — назад / выход' -ForegroundColor Gray

        $key = [Console]::ReadKey($true).Key
        switch ($key.ToString()) {
            'UpArrow'   { $selected = ($selected + $Items.Count - 1) % $Items.Count }
            'DownArrow' { $selected = ($selected + 1) % $Items.Count }
            'Home'      { $selected = 0 }
            'End'       { $selected = $Items.Count - 1 }
            'Enter'     { return $selected }
            'Escape'    { return -1 }
        }
    }
}

try {
    . (Join-Path $PSScriptRoot 'tunnels-common.ps1')
    if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected) {
        throw 'Для интерактивного меню нужна обычная консоль Windows. Используйте tunnels-select-start-win.cmd как альтернативу.'
    }

    $providers = @(
        @{ Name = 'Cloudflare Quick Tunnel'; File = 'tunnels-start-cloudflare.ps1'; Label = 'Cloudflare Quick Tunnel — без аккаунта' },
        @{ Name = 'ngrok'; File = 'tunnels-start-ngrok.ps1'; Label = 'ngrok — требуется аккаунт и токен' },
        @{ Name = 'localtunnel'; File = 'tunnels-start-localtunnel.ps1'; Label = 'localtunnel — через Node.js / npx' }
    )
    $items = @($providers | ForEach-Object { $_.Label }) + @('Выход')

    while ($true) {
        $choice = Select-TunnelMenu -Title 'Выберите провайдера туннеля' -Items $items -Message @(
            'Сначала запустите и защитите локальное приложение.',
            'Туннель открывает публичный доступ ко всему локальному HTTP-серверу.'
        )
        if ($choice -lt 0 -or $choice -eq $providers.Count) {
            Write-Host 'Запуск отменён. Туннель не создан.'
            exit 0
        }

        $provider = $providers[$choice]
        $targetInput = Read-Host 'Локальный HTTP URL или порт [http://localhost:18743/]'
        if ([string]::IsNullOrWhiteSpace($targetInput)) { $targetInput = 'http://localhost:18743/' }
        try { $target = Resolve-TunnelTarget $targetInput } catch {
            Write-Host $_.Exception.Message -ForegroundColor Yellow
            continue
        }
        $origin = Get-TunnelOrigin $target.LocalHost $target.Port

        $scriptPath = Join-Path $PSScriptRoot $provider.File
        if (-not (Test-Path -LiteralPath $scriptPath -PathType Leaf)) {
            throw ('Не найден файл: ' + $scriptPath)
        }

        $confirm = Select-TunnelMenu -Title ('Запустить ' + $provider.Name + '?') -Items @(
            'Да, запустить туннель',
            'Нет, вернуться к выбору'
        ) -DefaultIndex 1 -Message @(
            "Локальный сервер: $origin$($target.WebhookPath)",
            'Публичный URL будет доступен внешним клиентам.',
            'Убедитесь, что приложение защищено и не содержит открытых секретов.'
        )
        if ($confirm -ne 0) { continue }

        Clear-Host
        Write-Host ('Провайдер: ' + $provider.Name) -ForegroundColor Cyan
        Write-Host ('Запуск: ' + $provider.File)
        Write-Host 'Для остановки туннеля нажмите Ctrl+C.'
        Write-Host ''
        # Delegate all provider checks, installation consent and cleanup to the
        # original launcher. Do not pass InstallIfMissing or SkipPublicCheck.
        & $scriptPath @target
        if (-not $?) { exit 1 }
        exit 0
    }
} catch {
    Write-Host ('[ERROR] ' + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
