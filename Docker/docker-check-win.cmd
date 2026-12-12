@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Standalone Docker diagnostics. PowerShell payload is embedded below.
set "DOCKER_CHECK_SCRIPT=%~f0"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $source=[IO.File]::ReadAllText($env:DOCKER_CHECK_SCRIPT); $marker=[regex]::Match($source,'(?m)^# POWERSHELL_PAYLOAD\r?$'); if(-not $marker.Success){throw 'Diagnostic payload missing'}; & ([scriptblock]::Create($source.Substring($marker.Index+$marker.Length))); exit $LASTEXITCODE"
set "RC=%ERRORLEVEL%"
echo.
echo Diagnostic exit code: %RC%
pause
exit /b %RC%

# POWERSHELL_PAYLOAD
# Windows PowerShell 5.1+; diagnostics only except the hello-world smoke test.
$ErrorActionPreference = 'Stop'
# Reserve a unique report next to this CMD, before any system queries.
$reportName = 'report_' + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss-fff') + '_win_' + $PID + '.log'
$scriptDir = [IO.Path]::GetDirectoryName($env:DOCKER_CHECK_SCRIPT)
$report = Join-Path $scriptDir $reportName
try {
    $stream = [IO.File]::Open($report,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::Read)
    $stream.Dispose()
} catch {
    Write-Host 'WARN: Не удалось создать отчет рядом со скриптом. Используется временная папка Windows.' -ForegroundColor Yellow
    $report = Join-Path ([IO.Path]::GetTempPath()) $reportName
    try {
        $stream = [IO.File]::Open($report,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::Read)
        $stream.Dispose()
    } catch {
        Write-Host 'FAIL: Не удалось создать файл отчета. Проверьте права на запись и свободное место.' -ForegroundColor Red
        exit 1
    }
}
Write-Host "Отчет диагностики: $report" -ForegroundColor Cyan
Write-Host 'Отчет уже создан и пополняется во время проверки.'
Write-Host 'Если проверка зависла, откройте этот файл и отправьте преподавателю после проверки на чувствительные данные.'
Write-Host ''
$script:logOK = $true
function Detail {
    param([string]$Text)
    if ($script:logOK) {
        try { Add-Content -LiteralPath $report -Value ('[' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '] ' + $Text) -Encoding UTF8 }
        catch { $script:logOK=$false; Write-Host 'WARN: Cannot write diagnostic report.' -ForegroundColor Yellow }
    }
}
function Row {
    param([string]$Status,[string]$Name,[string]$Message)
    $color = switch ($Status) { 'PASS' {'Green'} 'FAIL' {'Red'} 'WARN' {'Yellow'} 'SKIP' {'DarkYellow'} default {'Cyan'} }
    $line = '[{0,-4}] {1,-22} {2}' -f $Status,$Name,$Message
    Write-Host $line -ForegroundColor $color
    Detail $line
}
function Brief {
    param([string]$Text)
    $line = (($Text -replace '\x00','' -split '\r?\n' | Where-Object { $_.Trim() } | Select-Object -First 1) -as [string]).Trim()
    if ($line.Length -gt 150) { return $line.Substring(0,147)+'...' }
    return $line
}
function Failure {
    param([string]$Text,[string]$Fallback)
    switch -Regex ($Text) {
        'timed out|timeout|deadline exceeded' { return 'Timeout; check connectivity or Engine availability.' }
        'no such host|could not resolve|name resolution|DNS' { return 'DNS resolution failed; check network and DNS.' }
        'x509|certificate|TLS handshake' { return 'TLS/certificate error; check clock and proxy.' }
        '429|toomanyrequests|rate limit' { return 'Docker Hub rate limit; sign in or retry later.' }
        'no space left|not enough disk' { return 'Insufficient disk space.' }
        'unauthorized|authentication required|access denied' { return 'Access denied; check permissions or registry login.' }
        'cannot connect|error during connect|pipe.*not found|system cannot find' { return 'Engine unavailable; start Docker Desktop and check WSL.' }
        'exec format|no matching manifest' { return 'Image architecture or container mode mismatch.' }
        'OCI runtime|shim task|failed to create' { return 'Container runtime error; see full report.' }
        default { return $Fallback }
    }
}
Detail '=== Docker Desktop diagnostics (Windows) ==='
Detail ('Report: ' + $report)
Detail 'START: System and virtualization'
$results = [ordered]@{}
$wslFeaturesDisabled = $false
$hypervisorActive = $false
$firmwareEnabled = $false
$bootOff = $false
$pullError = ''
$runError = ''
$script:lastOutput = ''
function Quote-NativeArgument {
    param([string]$Value)
    # Windows CRT argument quoting, including literal quotes and trailing backslashes.
    return '"' + ($Value -replace '(\\*)"', '$1$1\"' -replace '(\\+)$', '$1$1') + '"'
}
function Run-Native {
    param([string]$Title, [string]$Exe, [string[]]$Arguments, [int]$Timeout = 30)
    Detail ("START: " + $Title + " (timeout " + $Timeout + "s)")
    $script:lastOutput = ''
    $proc = $null
    $started = $false
    try {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $Exe
        $psi.Arguments = (($Arguments | ForEach-Object { Quote-NativeArgument $_ }) -join ' ')
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $proc = New-Object System.Diagnostics.Process
        $proc.StartInfo = $psi
        $clock = [Diagnostics.Stopwatch]::StartNew()
        $started = $proc.Start()
        if (-not $started) { throw 'Unable to start command.' }
        # Drain both pipes concurrently. Never wait indefinitely for a PS job
        # or a blocked Docker/WSL client during timeout cleanup.
        $stdout = $proc.StandardOutput.ReadToEndAsync()
        $stderr = $proc.StandardError.ReadToEndAsync()
        $nextNotice = 5
        while (-not $proc.WaitForExit(250)) {
            if ($clock.Elapsed.TotalSeconds -ge $Timeout) {
                $script:lastOutput = "Command timed out after $Timeout seconds."
                Detail $script:lastOutput
                try { $proc.Kill() } catch { Detail "CLI termination: $_" }
                return $false
            }
            if ($clock.Elapsed.TotalSeconds -ge $nextNotice) {
                $notice = "[WAIT] {0} ({1}/{2}s)" -f $Title,[int]$clock.Elapsed.TotalSeconds,$Timeout
                Detail $notice
                Write-Host $notice -ForegroundColor Cyan
                $nextNotice += 10
            }
        }
        # Child processes can inherit output handles, so bound pipe draining too.
        if (-not $stdout.Wait(1000) -or -not $stderr.Wait(1000)) {
            $script:lastOutput = 'Command timed out while collecting output.'
            Detail $script:lastOutput
            return $false
        }
        $out = $stdout.Result.Replace([string][char]0,'').Trim()
        $err = $stderr.Result.Replace([string][char]0,'').Trim()
        $script:lastOutput = (@($out,$err) | Where-Object { $_ }) -join [Environment]::NewLine
        if ($script:lastOutput) { Detail $script:lastOutput }
        Detail ("Exit code: " + $proc.ExitCode)
        return ($proc.ExitCode -eq 0)
    } catch { $script:lastOutput = "$_"; Detail ("FAIL: " + $script:lastOutput); return $false }
    finally {
        if ($null -ne $proc) {
            if ($started) { try { if (-not $proc.HasExited) { $proc.Kill() } } catch { Detail "CLI cleanup: $_" } }
            $proc.Dispose()
        }
    }
}
function Record {
    param([string]$Name, [bool]$Ok, [string]$Message)
    $results[$Name] = if ($Ok) { 'PASS' } else { 'FAIL' }
    Row $results[$Name] $Name $Message
}
function Note-Cim {
    param([string]$Class, [string[]]$Properties)
    try {
        Detail ("START: " + $Class)
        $items = @(Get-CimInstance -ClassName $Class -OperationTimeoutSec 10 | Select-Object -Property $Properties)
        Detail ("--- " + $Class + " ---")
        Detail ($items | Format-List | Out-String)
        return $items
    } catch { Detail "WARN: $Class unavailable: $($_.Exception.Message)"; return $null }
}
function Guide {
    param([string]$Text)
    Write-Host $Text -ForegroundColor Cyan
    Detail $Text
}
function Help-Link {
    param([string]$Anchor)
    Guide ('Инструкция: https://github.com/gkorobkov/Infrastructure/blob/main/Docker/README_Docker_Setup_ru.md#' + $Anchor)
}
function Show-Recovery {
    Write-Host ''
    Write-Host '=== ЧТО ДЕЛАТЬ ДАЛЬШЕ ===' -ForegroundColor Yellow
    Detail '=== ЧТО ДЕЛАТЬ ДАЛЬШЕ ==='
    if ($results['Docker CLI'] -ne 'PASS' -or $results['Compose'] -ne 'PASS') {
        Guide '1. Откройте Docker Desktop. Если он не установлен, скачайте официальный установщик Windows.'
        Guide '   https://docs.docker.com/desktop/setup/install/windows-install/'
        Guide '2. Завершите установку/обновление, откройте новый PowerShell и повторите docker-check-win.cmd.'
        Help-Link '22-windows'
        return
    }
    if ($results['Local context'] -ne 'PASS') {
        Guide '1. Откройте новый PowerShell, запустите Docker Desktop и выберите режим Linux containers.'
        Guide '2. Проверьте локальный контекст следующими командами:'
        Guide '   docker context ls'
        Guide '   docker context show'
        Guide '3. Если desktop-linux есть в списке, для локальной работы выберите его:'
        Guide '   Remove-Item Env:DOCKER_HOST -ErrorAction SilentlyContinue'
        Guide '   Remove-Item Env:DOCKER_CONTEXT -ErrorAction SilentlyContinue'
        Guide '   docker context use desktop-linux'
        Guide '4. В этом же окне повторите docker-check-win.cmd. Не переключайте контекст, если намеренно работаете с удаленным Docker.'
        Help-Link '52-проверка-docker-cli-и-engine'
        return
    }
    if ($results['Linux Engine'] -ne 'PASS') {
        if ($wslFeaturesDisabled) {
            Guide 'Причина: не включены компоненты Windows для WSL 2; Docker Engine не отвечает.'
            if ($hypervisorActive) { Guide 'Гипервизор уже активен. В BIOS ничего менять не нужно.' }
            Guide '1. Закройте Docker Desktop. Откройте Пуск, найдите PowerShell и выберите "Запуск от имени администратора".'
            Guide '2. Выполните обе команды по очереди. Дождитесь сообщения об успешном выполнении каждой:'
            Guide '   dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart'
            Guide '   dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart'
            Guide '3. Сохраните работу и ПЕРЕЗАГРУЗИТЕ компьютер через меню Пуск.'
            Guide '4. После перезагрузки снова откройте PowerShell от имени администратора:'
            Guide '   wsl --status'
            Guide '   Если WSL отсутствует, выполните:'
            Guide '   wsl --install --no-distribution'
            Guide '   Если запрошена перезагрузка, выполните ее, затем:'
            Guide '   wsl --update'
            Guide '   wsl --set-default-version 2'
            Guide '   wsl --version'
            Guide '5. Откройте Docker Desktop. Settings > General > Use the WSL 2 based engine (если пункт доступен).'
            Guide '   Дождитесь запуска Engine. Установите режим Linux containers, если используется другой.'
            Guide '6. Повторно запустите docker-check-win.cmd. Ожидается Docker is ready.'
            Guide 'Если команда завершилась ошибкой, сохраните ее текст. Не удаляйте WSL-дистрибутивы и не сбрасывайте Docker.'
            Help-Link '533-проверка-компонентов-windows'
            Help-Link '534-установка-и-обновление-wsl-2'
            return
        }
        if ($bootOff -and -not $hypervisorActive) {
            Guide 'Гипервизор отключен в загрузочной конфигурации.'
            Guide '1. Откройте PowerShell от имени администратора (на управляемом ПК согласуйте с администратором).'
            Guide '   bcdedit /set hypervisorlaunchtype auto'
            Guide '2. Сохраните работу, перезагрузите Windows, запустите Docker Desktop и повторите проверку.'
            Help-Link '535-проверка-запуска-гипервизора-windows'
            return
        }
        if (-not $hypervisorActive -and -not $firmwareEnabled) {
            Guide 'Виртуализация не подтверждена. Сначала проверьте: Ctrl+Shift+Esc > Производительность > ЦП > Виртуализация.'
            Guide 'Если отключена, включите AMD SVM / Intel VT-x в BIOS/UEFI по инструкции производителя.'
            Guide 'Перед изменениями убедитесь, что доступен ключ восстановления BitLocker, если включено шифрование.'
            Guide 'Сохраните настройки, перезагрузите Windows и повторите проверку.'
            Guide 'Если виртуализация включена, не меняйте BIOS; проверьте WSL и гипервизор по инструкции.'
            Help-Link '531-проверка-аппаратной-виртуализации'
            Help-Link '532-включение-виртуализации-в-biosuefi'
            return
        }
        Guide '1. Проверьте, что Docker Desktop открыт, первоначальная настройка завершена и выбран режим Linux containers.'
        Guide '2. Закройте Docker Desktop через Quit. Сохраните работу во ВСЕХ WSL-дистрибутивах.'
        Guide '3. В PowerShell выполните (остановит все WSL-дистрибутивы):'
        Guide '   wsl --shutdown'
        Guide '   wsl --status'
        Guide '   wsl --version'
        Guide '   wsl --update'
        Guide '4. Запустите Docker Desktop и повторите docker-check-win.cmd.'
        Guide 'Если WSL отсутствует или компоненты выключены, выполните инструкции 5.3.3 и 5.3.4.'
        Guide 'Не используйте Reset to factory defaults или wsl --unregister.'
        Help-Link '537-повторный-запуск-docker-desktop'
        Help-Link '534-установка-и-обновление-wsl-2'
        return
    }
    if ($results['Image download'] -ne 'PASS') {
        Guide 'Engine работает, но скачивание hello-world не прошло.'
        if ($pullError -match '429|toomanyrequests|rate limit') {
            Guide 'Docker Hub ограничил скачивания. Войдите в Docker Hub через Docker Desktop или повторите позже.'
        } elseif ($pullError -match 'x509|certificate|TLS') {
            Guide 'Проверьте системную дату, доверенные сертификаты и настройки прокси Docker Desktop. Не отключайте TLS.'
        } elseif ($pullError -match 'no space left|not enough disk') {
            Guide 'Освободите место на диске без удаления пользовательских томов и данных Docker.'
        } else {
            Guide '1. Проверьте интернет, DNS и доступ к Docker Hub. В PowerShell:'
            Guide '   Resolve-DnsName registry-1.docker.io'
            Guide '   Test-NetConnection registry-1.docker.io -Port 443'
            Guide '2. Проверьте прокси в Docker Desktop > Settings > Resources > Proxies (название зависит от версии).'
        }
        Guide 'Повторите в PowerShell: docker pull hello-world'
        Help-Link '55-не-скачиваются-образы'
    }
    if ($results['Container execution'] -eq 'FAIL') {
        Guide 'Образ доступен, но запуск контейнера не прошел.'
        if ($runError -match 'exec format|no matching manifest') { Guide 'Проверьте архитектуру образа и режим Linux containers.' }
        elseif ($runError -match 'no space left|not enough disk') { Guide 'Проверьте свободное место на диске.' }
        else { Guide 'Сохраните работу, перезапустите Docker Desktop через Troubleshoot > Restart (остановит контейнеры).' }
        Guide 'В PowerShell выполните:'
        Guide '   docker run --rm --pull=never hello-world'
        Guide 'Если ошибка повторяется, приложите полный текст и отчет диагностики. Не удаляйте тома и данные.'
        Help-Link '56-не-запускаются-контейнеры'
    }
    Guide 'После исправления снова запустите docker-check-win.cmd.'
}
$code = 1
try {
    Write-Host '=== Docker Desktop diagnostics (Windows) ==='
    Write-Host 'System and virtualization'
    $os = @(Note-Cim Win32_OperatingSystem @('Caption','Version','BuildNumber','OSArchitecture','FreePhysicalMemory'))
    $machine = @(Note-Cim Win32_ComputerSystem @('Manufacturer','Model','HypervisorPresent','TotalPhysicalMemory'))
    $cpu = @(Note-Cim Win32_Processor @('Name','VirtualizationFirmwareEnabled','VMMonitorModeExtensions','SecondLevelAddressTranslationExtensions'))
    $disks = @(Note-Cim Win32_LogicalDisk @('DeviceID','DriveType','FreeSpace','Size'))
    if ($os[0] -and $machine[0]) {
        Row INFO 'Windows' ("{0}, build {1}; {2}" -f $os[0].Caption,$os[0].BuildNumber,$os[0].OSArchitecture)
        Row INFO 'RAM' ("{0:N1} / {1:N1} GiB free" -f ($os[0].FreePhysicalMemory / 1MB),($machine[0].TotalPhysicalMemory / 1GB))
    } else { Row WARN 'Windows / RAM' 'System details unavailable; see report.' }
    if ($cpu[0]) { Row INFO 'CPU' ($cpu[0].Name.Trim()) }
    $drive = $disks | Where-Object { $_.DeviceID -eq $env:SystemDrive } | Select-Object -First 1
    if ($drive) { Row INFO 'System disk' ("{0} {1:N1} GiB free" -f $drive.DeviceID,($drive.FreeSpace / 1GB)) }
    $hypervisorActive = [bool]($machine[0] -and $machine[0].HypervisorPresent -eq $true)
    $firmwareEnabled = [bool]($cpu[0] -and $cpu[0].VirtualizationFirmwareEnabled -eq $true)
    if ($hypervisorActive) {
        Row PASS 'Virtualization' 'Hypervisor active; raw CPU flags are not conclusive.'
    } elseif ($cpu[0] -and $cpu[0].VirtualizationFirmwareEnabled -eq $true) {
        Row PASS 'Virtualization' 'Firmware virtualization enabled.'
    } else {
        Row WARN 'Virtualization' 'Not confirmed. Check Task Manager > CPU > Virtualization (README 5.3).'
    }
    try {
        Detail "START: Windows optional features"
        $features = @(Get-CimInstance Win32_OptionalFeature -Filter "Name='VirtualMachinePlatform' OR Name='Microsoft-Windows-Subsystem-Linux'" -OperationTimeoutSec 10 | Select-Object Name,InstallState)
        Detail ($features | Format-Table -AutoSize | Out-String)
        foreach ($name in @('VirtualMachinePlatform','Microsoft-Windows-Subsystem-Linux')) {
            $feature = $features | Where-Object Name -eq $name | Select-Object -First 1
            $label = if ($name -eq 'VirtualMachinePlatform') {'Virtual Machine Platform'} else {'WSL feature'}
            if ($feature -and $feature.InstallState -eq 1) { Row PASS $label 'Enabled' }
            elseif ($feature -and $feature.InstallState -eq 2) { $wslFeaturesDisabled = $true; Row WARN $label 'Disabled; see README 5.3.3 if using WSL 2.' }
            else { Row WARN $label 'Not confirmed; see report.' }
        }
    } catch { Detail "$_"; Row WARN 'Windows features' 'Unable to query; see README 5.3.3.' }
    $wsl = Get-Command wsl.exe -ErrorAction SilentlyContinue
    if ($wsl) {
        $wslStatus = Run-Native 'WSL status' $wsl.Source @('--status')
        $wslVersion = Run-Native 'WSL version' $wsl.Source @('--version')
        $versionText = Brief $script:lastOutput
        $wslList = Run-Native 'WSL distributions' $wsl.Source @('--list','--verbose')
        $dockerWsl = ($script:lastOutput -split '\r?\n' | Where-Object { $_ -match '^\s*\*?\s*docker-desktop\s+' } | Select-Object -First 1)
        if ($wslStatus -and $wslVersion) { Row PASS 'WSL' $versionText }
        else { Row WARN 'WSL' 'Status/version check incomplete; see README 5.3.4.' }
        if ($wslList -and $dockerWsl) { Row INFO 'Docker WSL' (($dockerWsl.Trim()) -replace '\s+',' ') }
        elseif (-not $wslList) { Row WARN 'WSL distributions' 'Could not list distributions; see report.' }
    } else { Row WARN 'WSL' 'Not found; see README 5.3.4 if using WSL 2.' }
    $bcd = Get-Command bcdedit.exe -ErrorAction SilentlyContinue
    if ($bcd) {
        try {
            $bootOk = Run-Native 'Hypervisor boot setting' $bcd.Source @('/enum','{current}') 15
            if ($bootOk) {
                $line = $script:lastOutput -split '\r?\n' | Select-String 'hypervisorlaunchtype'
                Detail ($line | Out-String)
                if ($line -match 'hypervisorlaunchtype\s+Off') { $bootOff = $true; Row WARN 'Hypervisor boot' 'Off; see README 5.3.5.' }
            } else { Detail 'Hypervisor boot setting unavailable without elevation.' }
        } catch { Detail "Hypervisor boot setting unavailable: $_" }
    }
    $desktop = Get-Process -Name 'Docker Desktop','com.docker.backend' -ErrorAction SilentlyContinue
    if ($desktop) { Row PASS 'Docker Desktop' 'Process detected' }
    else { Row WARN 'Docker Desktop' 'Not detected; start Docker Desktop manually.' }
    Write-Host ''
    Write-Host 'Docker and container checks'
    $curl = Get-Command curl.exe -ErrorAction SilentlyContinue
    if ($curl) {
        $http = Run-Native 'Registry HTTPS from host' $curl.Source @('--connect-timeout','8','--max-time','15','-sS','-o','NUL','-w','HTTP %{http_code}\n','https://registry-1.docker.io/v2/') 20
        if ($http -and $script:lastOutput -match 'HTTP 401') { Row PASS 'Registry HTTPS (host)' 'HTTP 401 (expected)' }
        else { Row WARN 'Registry HTTPS (host)' (Failure $script:lastOutput 'Unexpected response; see report. Engine networking may differ.') }
    }
    $docker = Get-Command docker.exe -ErrorAction SilentlyContinue
    if (-not $docker) {
        Record 'Docker CLI' $false 'Not found; install Docker Desktop or reopen terminal.'
        foreach ($stage in @('Compose','Local context','Linux Engine','Image download','Container execution')) { $results[$stage]='SKIP' }
        foreach ($stage in @('Compose','Local context','Linux Engine','Image download','Container execution')) { Row SKIP $stage 'Docker CLI unavailable' }
    } else {
        $exe = $docker.Source
        $ok = Run-Native 'Docker CLI version' $exe @('--version')
        Record 'Docker CLI' $ok $(if ($ok) { Brief $script:lastOutput } else { 'Version check failed; see report.' })
        $ok = Run-Native 'Docker Compose version' $exe @('compose','version')
        Record 'Compose' $ok $(if ($ok) { Brief $script:lastOutput } else { 'Compose unavailable; update Docker Desktop.' })
        $local = $false
        if ($env:DOCKER_HOST) {
            Detail 'DOCKER_HOST set; Engine skipped.'
        } elseif (Run-Native 'Active Docker context' $exe @('context','show')) {
            $context = $script:lastOutput.Trim()
            if ($context -match '^[A-Za-z0-9][A-Za-z0-9_.-]*$' -and
                (Run-Native 'Context endpoint' $exe @('context','inspect',$context,'--format','{{.Endpoints.docker.Host}}'))) {
                $local = $script:lastOutput.Trim() -match '^npipe:////\./pipe/(docker_engine|dockerDesktopLinuxEngine)$'
            }
        }
        Record 'Local context' $local $(if ($local) { $context } else { 'Not verified; check DOCKER_HOST/context (README 5.2).' })
        if (-not $local) {
            foreach ($stage in @('Linux Engine','Image download','Container execution')) { $results[$stage]='SKIP'; Row SKIP $stage 'Local context not verified' }
        } else {
            $prefix = @('--context',$context)
            Write-Host '[WAIT] Checking Docker Engine (up to 30 seconds)...' -ForegroundColor Cyan
            $engine = Run-Native 'Docker Engine' $exe ($prefix + @('info','--format','{{.OSType}}')) 30
            $engine = $engine -and ($script:lastOutput.Trim() -eq 'linux')
            $engineMessage = if ($engine) { 'Running (Linux)' }
                elseif ($wslFeaturesDisabled) { 'WSL / Virtual Machine Platform disabled; see recovery steps below.' }
                else { Failure $script:lastOutput 'Engine unavailable or not in Linux mode; see README 5.3.' }
            Record 'Linux Engine' $engine $engineMessage
            if (-not $engine) {
                $results['Image download']='SKIP'; $results['Container execution']='SKIP'
                Row SKIP 'Image download' 'Linux Engine unavailable'
                Row SKIP 'Container execution' 'Linux Engine unavailable'
            } else {
                [void](Run-Native 'Engine resources' $exe ($prefix + @('info','--format','Server={{.ServerVersion}} OS={{.OSType}} Arch={{.Architecture}} CPUs={{.NCPU}} MemoryBytes={{.MemTotal}} Containers={{.Containers}} Running={{.ContainersRunning}} Images={{.Images}}')))
                [void](Run-Native 'Docker storage usage' $exe ($prefix + @('system','df')) 30)
                Write-Host 'Checking hello-world (Docker Hub and container runtime)...'
                $pull = Run-Native 'Download official hello-world image' $exe ($prefix + @('pull','hello-world')) 180
                $pullError = $script:lastOutput
                Record 'Image download' $pull $(if ($pull) { 'hello-world available from Docker Hub' } else { Failure $script:lastOutput 'Download failed; see README 5.5 and report.' })
                if ($pull -or (Run-Native 'Check cached hello-world image' $exe ($prefix + @('image','inspect','--format','{{.Id}}','hello-world')))) {
                    $ran = Run-Native 'Create and execute hello-world container' $exe ($prefix + @('run','--rm','--pull=never','hello-world')) 60
                    $runError = $script:lastOutput
                    $passed = $ran -and ($script:lastOutput -match 'Hello from Docker!')
                    Record 'Container execution' $passed $(if ($passed) { 'Hello from Docker! (exit 0)' } else { Failure $script:lastOutput 'Container test failed; see README 5.6 and report.' })
                } else { $results['Container execution']='SKIP'; Row SKIP 'Container execution' 'hello-world image unavailable' }
            }
        }
    }
    if ($results.Count -eq 6 -and @($results.Values | Where-Object { $_ -ne 'PASS' }).Count -eq 0) { $code=0 }
} catch { Detail "Unexpected diagnostic error: $_"; Row FAIL 'Diagnostic script' 'Unexpected error; see report.'; $code=1 }
finally {
    Write-Host ''
    $passed = @($results.Values | Where-Object { $_ -eq 'PASS' }).Count
    if ($code -eq 0) { Row PASS 'RESULT' "Docker is ready. ($passed/6 core checks passed)" }
    else { Row FAIL 'RESULT' "$passed/6 core checks passed. Follow failed steps; README section 5." }
    if ($code -ne 0) { try { Show-Recovery } catch { Detail "Recovery output error: $_"; Guide 'Откройте раздел Troubleshooting инструкции Docker и приложите отчет.' } }
    else { Guide 'Docker готов. Можно переходить к установке n8n или Qdrant.' }
    Detail ('END: diagnostic exit code ' + $code)
    if ($script:logOK) { Write-Host "Отчет диагностики: $report"; Guide 'Если исправление не помогло, отправьте преподавателю отчет после проверки на чувствительные данные.' }
}
exit $code
