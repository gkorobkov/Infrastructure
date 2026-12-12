@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Install and prepare local Docker Desktop with WSL 2; rerun after reboot.
set "DOCKER_SETUP_SCRIPT=%~f0"
set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" set "PS_EXE=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"
"%PS_EXE%" -NoProfile -Command "$ErrorActionPreference='Stop'; $source=[IO.File]::ReadAllText($env:DOCKER_SETUP_SCRIPT); $marker=[regex]::Match($source,'(?m)^# POWERSHELL_PAYLOAD\r?$'); if(-not $marker.Success){throw 'Setup payload missing'}; & ([scriptblock]::Create($source.Substring($marker.Index+$marker.Length))) -Launcher $env:DOCKER_SETUP_SCRIPT"
set "RC=%ERRORLEVEL%"
echo.
echo Setup exit code: %RC%
pause
exit /b %RC%

# POWERSHELL_PAYLOAD
param([string]$Launcher,[ValidateSet('main','prepare','repair-wsl')][string]$Phase='main',[string]$ReportPath='')
$ErrorActionPreference = 'Stop'
$minimumWsl = [version]'2.1.5'
$guide = 'https://github.com/gkorobkov/Infrastructure/blob/main/Docker/README_Docker_Setup_ru.md'
$installGuide = 'https://docs.docker.com/desktop/setup/install/windows-install/'
$sys = Join-Path $env:SystemRoot 'System32'
$wsl = Join-Path $sys 'wsl.exe'
$report = $ReportPath
if ($Phase -eq 'main') {
    $name = 'report_' + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss-fff') + '_setup_win_' + $PID + '.log'
    $report = Join-Path ([IO.Path]::GetDirectoryName($Launcher)) $name
    try { $f=[IO.File]::Open($report,'CreateNew','Write','Read'); $f.Dispose() }
    catch {
        Write-Host 'WARN: Папка скрипта недоступна для записи. Отчет будет во временной папке.'
        $report=Join-Path ([IO.Path]::GetTempPath()) $name
        try { $f=[IO.File]::Open($report,'CreateNew','Write','Read'); $f.Dispose() }
        catch { Write-Host 'Не удалось создать отчет. Проверьте права на запись и диск.'; exit 1 }
    }
}
Write-Host "Отчет: $report" -ForegroundColor Cyan
if ($Phase -eq 'main') { Write-Host 'Если проверка остановится, откройте этот отчет. Он заполняется по ходу работы.' }
function Detail([string]$Text) {
    try { Add-Content -LiteralPath $report -Value ('['+(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')+'] '+$Text) -Encoding UTF8 }
    catch { Write-Host "WARN: Не удалось записать отчет: $_" -ForegroundColor Yellow }
}
function Row([string]$Status,[string]$Message) {
    $color=switch($Status){'PASS'{'Green'} 'FAIL'{'Red'} 'WARN'{'Yellow'} 'ACTION'{'Yellow'} default{'Cyan'}}
    $line="[$Status] $Message"
    Write-Host $line -ForegroundColor $color
    Detail $line
}
function Goal([string]$Message) { Row 'INFO' $Message }
function Block([string]$Message,[string]$Anchor) {
    Row 'ACTION' $Message
    Row 'ACTION' ($guide+'#'+$Anchor)
    throw 'Setup blocked. Follow the action above.'
}
function Is-Admin {
    $p=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    return $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}
function Quote-NativeArgument {
    param([string]$Value)
    # Windows CRT argument quoting, including literal quotes and trailing backslashes.
    return '"' + ($Value -replace '(\\*)"', '$1$1\"' -replace '(\\+)$', '$1$1') + '"'
}
function Run-Native {
    param([string]$Title, [string]$Exe, [string[]]$Arguments, [int]$Timeout = 30, [switch]$Servicing)
    Detail ("START: " + $Title + " (timeout " + $Timeout + "s)")
    Detail ("RUN: " + $Exe + " " + ($Arguments -join " "))
    $script:lastOutput = ''
    $script:lastCode = -1
    $leaveRunning = $false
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
                if ($Servicing) {
                    $leaveRunning = $true
                    throw "Установщик еще работает (PID $($proc.Id)). Не запускайте файл повторно, пока установка не завершится."
                }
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
        $script:lastCode = $proc.ExitCode
        if (-not $stdout.Wait(1000) -or -not $stderr.Wait(1000)) {
            $script:lastOutput = 'Command timed out while collecting output.'
            Detail $script:lastOutput
            if ($Servicing) { $leaveRunning=$true; throw 'Установщик завершил основной процесс, но вывод еще открыт. Проверьте завершение установки перед повторным запуском.' }
            return $false
        }
        $out = $stdout.Result.Replace([string][char]0,'').Trim()
        $err = $stderr.Result.Replace([string][char]0,'').Trim()
        $script:lastOutput = (@($out,$err) | Where-Object { $_ }) -join [Environment]::NewLine
        if ($script:lastOutput) { Detail $script:lastOutput }
        $script:lastCode = $proc.ExitCode
        Detail ("Exit code: " + $proc.ExitCode)
        return ($proc.ExitCode -eq 0)
    } catch { $script:lastOutput = "$_"; Detail ("FAIL: " + $script:lastOutput); if ($leaveRunning) { throw }; return $false }
    finally {
        if ($null -ne $proc) {
            if ($started -and -not $leaveRunning) { try { if (-not $proc.HasExited) { $proc.Kill() } } catch { Detail "CLI cleanup: $_" } }
            $proc.Dispose()
        }
    }
}

function Wsl-Version {
    if (-not (Test-Path -LiteralPath $wsl)) { return $null }
    if (Run-Native 'Проверка версии WSL' $wsl @('--version') 20) {
        # The first version line is localized; parse the first dotted version, not its label.
        $match=[regex]::Match($script:lastOutput,'(?m)^[^\r\n:]+:\s*(\d+\.\d+\.\d+(?:\.\d+)?)')
        if ($match.Success) { return [version]$match.Groups[1].Value }
    }
    return $null
}
function Reboot-Needed([string]$Message) {
    Row 'ACTION' $Message
    Row 'ACTION' 'Сохраните работу, перезагрузите Windows через меню Пуск, затем повторно запустите docker-setup-win.cmd. Установленные компоненты повторно не устанавливаются.'
    return 3010
}
function Prepare-Windows {
    param([switch]$RepairWsl)
    if (-not (Is-Admin)) { Block 'Подготовка Windows требует администратора. Подтвердите UAC или попросите администратора компьютера.' '2233-проверка-и-включение-компонентов-windows-для-wsl-2' }
    Goal 'Проверяем компоненты Windows и автоматически включаем недостающие.'
    $restart=$false
    $v=Wsl-Version
    foreach ($feature in @('VirtualMachinePlatform','Microsoft-Windows-Subsystem-Linux')) {
        Detail "START: Get-WindowsOptionalFeature $feature"
        $state=(Get-WindowsOptionalFeature -Online -FeatureName $feature).State.ToString()
        Detail "$feature = $state"
        if ($state -eq 'Enabled') { Row PASS "$feature включен."; continue }
        if ($state -eq 'EnablePending' -or $state -eq 'DisablePending') { $restart=$true; Row WARN "$feature ожидает перезагрузки."; continue }
        if ($feature -eq 'Microsoft-Windows-Subsystem-Linux' -and $v -and $v -ge $minimumWsl) {
            Row INFO 'Современный WSL установлен; отдельный legacy-компонент WSL 1 не включаем.'
            continue
        }
        Goal "Включаем $feature (Windows servicing)."
        Detail "START: Enable-WindowsOptionalFeature $feature"
        try {
            $r=Enable-WindowsOptionalFeature -Online -FeatureName $feature -All -NoRestart -ErrorAction Stop
            Detail ($r | Out-String)
            $after=(Get-WindowsOptionalFeature -Online -FeatureName $feature).State.ToString()
            if ($after -notin @('Enabled','EnablePending')) { throw "State after enable: $after" }
            # A reboot after changing the WSL prerequisite is required by this workflow.
            $restart=$true
            Row PASS "$feature включен или подготовлен к включению."
        } catch { Detail "$_"; Block "Не удалось включить $feature. Откройте optionalfeatures.exe от имени администратора, включите компонент или передайте отчет администратору." '2233-проверка-и-включение-компонентов-windows-для-wsl-2' }
    }
    Detail 'START: query hypervisor'
    $machine=Get-CimInstance Win32_ComputerSystem -OperationTimeoutSec 10
    if (-not $machine.HypervisorPresent) {
        if (Run-Native 'Проверка загрузочной конфигурации гипервизора' (Join-Path $sys 'bcdedit.exe') @('/enum','{current}') 15) {
            if ($script:lastOutput -match '(?im)^\s*hypervisorlaunchtype\s+Off\s*$') {
                Row WARN 'Изменение BCD может потребовать ключ восстановления BitLocker. На управляемом ПК согласуйте его с администратором.'
                $answer=Read-Host 'Ключ доступен (если используется BitLocker), изменение разрешено? [y/N]'
                if ($answer -notmatch '^(?i:y|yes|д|да)
                if (-not (Run-Native 'bcdedit hypervisorlaunchtype auto' (Join-Path $sys 'bcdedit.exe') @('/set','hypervisorlaunchtype','auto') 20)) {
                    Block 'Windows не разрешила изменить запуск гипервизора. Обратитесь к администратору. Команда для него: bcdedit /set hypervisorlaunchtype auto' '535-проверка-запуска-гипервизора-windows'
                }
                $restart=$true
                Row PASS 'Запуск гипервизора включен.'
            }
        } else { Row WARN 'Не удалось прочитать BCD. Проверим результат запуска WSL после подготовки.' }
    }
    Detail 'START: Get-Service LanmanServer'
    try {
        $service=Get-Service -Name LanmanServer
        if ($service.StartType -ne 'Automatic') {
            Goal 'Включаем автоматический запуск обязательной службы Windows Server (LanmanServer). Правила брандмауэра не меняем.'
            Set-Service -Name LanmanServer -StartupType Automatic
        }
        if ($service.Status -ne 'Running') {
            Goal 'Запускаем службу LanmanServer.'
            Start-Service -Name LanmanServer
        }
        $service=Get-Service -Name LanmanServer
        if ($service.StartType -ne 'Automatic' -or $service.Status -ne 'Running') { throw 'LanmanServer not ready' }
        Row PASS 'LanmanServer: Running / Automatic.'
    } catch { Detail "$_"; Block 'Не удалось подготовить службу Server (LanmanServer). Если она запрещена политикой, обратитесь к администратору; не отключайте защиту Windows.' '2235-проверка-системной-службы-и-сетевого-доступа' }
    if ($restart) { return (Reboot-Needed 'Компоненты Windows изменены. Требуется перезагрузка перед установкой/запуском WSL.') }
    if (-not $v -or $v -lt $minimumWsl -or $RepairWsl) {
        if (-not (Test-Path -LiteralPath $wsl)) { Block 'wsl.exe отсутствует даже после включения компонентов. Проверьте обновления Windows и перезагрузку.' '2234-установка-и-обновление-wsl-2' }
        if (-not $v) {
            Goal 'Устанавливаем WSL без Ubuntu и других пользовательских дистрибутивов.'
            $ok=Run-Native 'wsl --install --no-distribution' $wsl @('--install','--no-distribution') 600 -Servicing
            if ($script:lastCode -in @(3010,1641)) { return (Reboot-Needed 'Установка WSL требует перезагрузки.') }
            if (-not $ok) {
                Goal 'Обычная установка не завершилась. Пробуем официальный web-download вместо Store.'
                $ok=Run-Native 'wsl --install --no-distribution --web-download' $wsl @('--install','--no-distribution','--web-download') 600 -Servicing
                if ($script:lastCode -in @(3010,1641)) { return (Reboot-Needed 'Установка WSL требует перезагрузки.') }
            }
            $v=Wsl-Version
        }
        if (-not $v -or $v -lt $minimumWsl -or $RepairWsl) {
            Goal 'Обновляем WSL до поддерживаемой версии (в том числе при ошибке состояния).'
            $ok=Run-Native 'wsl --update' $wsl @('--update') 600 -Servicing
            if ($script:lastCode -in @(3010,1641)) { return (Reboot-Needed 'Обновление WSL требует перезагрузки.') }
            if (-not $ok) {
                Goal 'Пробуем обновление WSL через официальный web-download.'
                $ok=Run-Native 'wsl --update --web-download' $wsl @('--update','--web-download') 600 -Servicing
                if ($script:lastCode -in @(3010,1641)) { return (Reboot-Needed 'Обновление WSL требует перезагрузки.') }
            }
            $v=Wsl-Version
        }
        if (-not $v -or $v -lt $minimumWsl) { Block 'Не удалось установить поддерживаемый WSL. Проверьте Интернет, Windows Update и разрешения администратора. Повторите wsl --install --no-distribution или wsl --update --web-download в PowerShell администратора после устранения ошибки.' '2234-установка-и-обновление-wsl-2' }
    }
    Row PASS "WSL $v установлен."
    return 0
}
function Literal([string]$Value) { return "'"+$Value.Replace("'","''")+"'" }
function Invoke-Preparation {
    param([ValidateSet('prepare','repair-wsl')][string]$Mode='prepare')
    # Use one elevated subprocess only for Windows system preparation; keep Desktop in the original user session.
    $source='$p='+ (Literal $Launcher) + ';$r='+ (Literal $report) + ';$s=[IO.File]::ReadAllText($p);$m=[regex]::Match($s,''(?m)^# POWERSHELL_PAYLOAD\r?$'');if(-not $m.Success){exit 1};& ([scriptblock]::Create($s.Substring($m.Index+$m.Length))) -Launcher $p -Phase '+$Mode+' -ReportPath $r'
    $encoded=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($source))
    $params=@{FilePath=(Join-Path $PSHOME 'powershell.exe');ArgumentList=@('-NoProfile','-EncodedCommand',$encoded);PassThru=$true}
    if (-not (Is-Admin)) {
        Goal 'Для недостающих системных компонентов необходимы права администратора. Подтвердите окно UAC.'
        $params.Verb='RunAs'
    }
    try { $p=Start-Process @params }
    catch { Detail "$_"; Block 'Не удалось получить права администратора. Разрешите UAC или обратитесь к администратору, затем запустите файл снова.' '2233-проверка-и-включение-компонентов-windows-для-wsl-2' }
    $clock=[Diagnostics.Stopwatch]::StartNew()
    $notice=0
    while (-not $p.WaitForExit(1000)) {
        if ($clock.Elapsed.TotalSeconds -ge 1200) {
            Block "Подготовка Windows еще выполняется (PID $($p.Id)). Не запускайте установку повторно и не завершайте DISM/WSL принудительно. Откройте окно подготовки и отчет, дождитесь результата." '2233-проверка-и-включение-компонентов-windows-для-wsl-2'
        }
        if ($clock.Elapsed.TotalSeconds -ge $notice) {
            Row WAIT ("Подготовка Windows: {0} сек. Подробности в отчете и окне подготовки." -f [int]$clock.Elapsed.TotalSeconds)
            $notice+=15
        }
    }
    $code=$p.ExitCode
    $p.Dispose()
    if ($code -ne 0) {
        $actions=Get-Content -LiteralPath $report -Tail 100 | Where-Object { $_ -match '\[ACTION\]' } | Select-Object -Last 5
        foreach ($action in $actions) { Write-Host $action -ForegroundColor Yellow }
    }
    return $code
}
function Find-Desktop {
    $paths=@(
        (Join-Path $env:LOCALAPPDATA 'Programs\DockerDesktop\Docker Desktop.exe'),
        (Join-Path $env:ProgramFiles 'Docker\Docker\Docker Desktop.exe')
    )
    foreach ($key in @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Docker Desktop','HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Docker Desktop')) {
        $entry=Get-ItemProperty -LiteralPath $key -ErrorAction SilentlyContinue
        if ($entry -and $entry.InstallLocation) { $paths+=Join-Path $entry.InstallLocation 'Docker Desktop.exe' }
    }
    return ($paths | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1)
}
function Find-Docker([string]$Desktop) {
    if ($Desktop) {
        $candidate=Join-Path ([IO.Path]::GetDirectoryName($Desktop)) 'resources\bin\docker.exe'
        if (Test-Path -LiteralPath $candidate) { return $candidate }
    }
    $cmd=Get-Command docker.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}
function Local-Context([string]$Docker) {
    # Do not silently run containers on a remote endpoint or change persistent context.
    if ($env:DOCKER_HOST -or $env:DOCKER_CONTEXT) {
        Row WARN 'Заданы DOCKER_HOST/DOCKER_CONTEXT. Для установки используем явный проверенный локальный context; переменные пользователя не меняем.'
    }
    foreach ($ctx in @('desktop-linux','default')) {
        if (Run-Native "Проверка локального контекста $ctx" $Docker @('context','inspect',$ctx,'--format','{{.Endpoints.docker.Host}}') 15) {
            $endpoint=$script:lastOutput.Trim()
            if ($endpoint -match '^npipe:////\./pipe/(dockerDesktopLinuxEngine|docker_engine)$') { return $ctx }
        }
    }
    return $null
}
function Install-Desktop([string]$Arch) {
    $url='https://desktop.docker.com/win/main/'+$Arch+'/Docker%20Desktop%20Installer.exe'
    $dir=Join-Path ([IO.Path]::GetTempPath()) ('docker-setup-'+[guid]::NewGuid().ToString('N'))
    $null=New-Item -ItemType Directory -Path $dir
    $installer=Join-Path $dir 'Docker Desktop Installer.exe'
    Goal 'Docker Desktop не установлен. Скачиваем официальный установщик (загрузка может занимать несколько минут).'
    $curl=Get-Command curl.exe -ErrorAction SilentlyContinue
    $downloaded=$false
    if ($curl) {
        $downloaded=Run-Native 'Скачивание Docker Desktop' $curl.Source @('--fail','--location','--proto','=https','--proto-redir','=https','--connect-timeout','15','--max-time','900','--output',$installer,$url) 920
    }
    if (-not $downloaded) {
        Goal 'Первый способ загрузки недоступен. Пробуем Windows PowerShell HTTPS.'
        Detail "START: Invoke-WebRequest $url"
        try { Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $installer -TimeoutSec 900; $downloaded=$true }
        catch { Detail "$_"; $downloaded=$false }
    }
    if (-not $downloaded) {
        Block "Не удалось скачать Docker автоматически. Откройте $installGuide, скачайте установщик для $Arch, установите с WSL 2 и повторите запуск." '2236-установка-и-первый-запуск-docker-desktop'
    }
    Detail 'START: verify installer Authenticode'
    $sig=Get-AuthenticodeSignature -LiteralPath $installer
    $signer=if ($sig.SignerCertificate) {$sig.SignerCertificate.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$false)} else {''}
    Detail "Signature: $($sig.Status); publisher: $signer"
    if ($sig.Status -ne 'Valid' -or $signer -notmatch '^Docker,? Inc\.?$') { Block "Подпись установщика не подтверждена ($($sig.Status), $signer). Файл не запускаем. Проверьте дату, сертификаты и скачайте официальный установщик вручную." '2236-установка-и-первый-запуск-docker-desktop' }
    Row PASS 'Цифровая подпись Docker подтверждена.'
    Goal 'Устанавливаем Docker Desktop для текущего пользователя с WSL 2. Условия лицензии пользователь принимает при первом запуске.'
    $ok=Run-Native 'Установка Docker Desktop' $installer @('install','--user','--backend=wsl-2','--quiet') 900 -Servicing
    if ($script:lastCode -in @(3010,1641)) { return (Reboot-Needed 'Установщик Docker запросил перезагрузку.') }
    if (-not $ok) {
        Block "Автоматическая установка не завершилась. Запустите проверенный установщик: $installer ; выберите WSL 2, завершите установку и повторите запуск." '2236-установка-и-первый-запуск-docker-desktop'
    }
    # Remove only the temporary installer created by this invocation, not Docker data.
    Remove-Item -LiteralPath $installer -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $dir -ErrorAction SilentlyContinue
    return 0
}
function Main {
    Goal 'Проверяем Windows, архитектуру и аппаратную виртуализацию. Оперативную память не проверяем.'
    Detail 'START: operating system and CPU'
    $os=Get-CimInstance Win32_OperatingSystem -OperationTimeoutSec 10
    $machine=Get-CimInstance Win32_ComputerSystem -OperationTimeoutSec 10
    $cpu=@(Get-CimInstance Win32_Processor -OperationTimeoutSec 10)
    $arch=if ($env:PROCESSOR_ARCHITEW6432) {$env:PROCESSOR_ARCHITEW6432} else {$env:PROCESSOR_ARCHITECTURE}
    $build=[int]$os.BuildNumber
    Detail "$($os.Caption); build=$build; ProductType=$($os.ProductType); architecture=$arch"
    if ($os.ProductType -ne 1 -or $arch -notin @('AMD64','ARM64') -or ($build -lt 22631 -and $build -ne 19045)) {
        Block "Эта версия или архитектура Windows не подходит для данного установщика. Обновите Windows до поддерживаемой 64-разрядной версии: $installGuide" '2231-проверка-системных-требований'
    }
    if ($build -lt 22631) { Row WARN 'Windows 10: проверьте актуальную поддержку выпуска по требованиям Docker; рекомендуется Windows 11.' }
    Row PASS "$($os.Caption), build $build, $arch."
    $hypervisor=[bool]$machine.HypervisorPresent
    $firmware=($cpu.Count -gt 0 -and @($cpu | Where-Object {$_.VirtualizationFirmwareEnabled -eq $true}).Count -gt 0)
    $slat=($cpu.Count -gt 0 -and @($cpu | Where-Object {$_.SecondLevelAddressTranslationExtensions -eq $true}).Count -gt 0)
    Detail "HypervisorPresent=$hypervisor; Firmware=$firmware; SLAT=$slat"
    if ($hypervisor) { Row PASS 'Гипервизор уже активен. BIOS менять не нужно.' }
    elseif ($firmware -and $slat) { Row PASS 'Аппаратная виртуализация и SLAT доступны.' }
    else { Row WARN 'Виртуализация/SLAT пока не подтверждены. Сначала проверим и восстановим программные компоненты Windows.' }
    Detail 'START: disk space'
    try {
        $drive=Get-PSDrive -Name ($env:SystemDrive.TrimEnd(':')) -ErrorAction Stop
        $free=[math]::Round($drive.Free/1GB,1)
        if ($free -lt 20) { Row WARN "На системном диске свободно $free GiB. Для курса рекомендуется около 20 GiB; установка может потребовать освободить место." }
        else { Row PASS "На системном диске свободно $free GiB." }
    } catch { Detail "$_"; Row WARN 'Не удалось определить свободное место.' }
    $v=Wsl-Version
    $featureOK=$false
    try {
        Detail 'START: Windows optional features'
        $features=@(Get-CimInstance Win32_OptionalFeature -Filter "Name='VirtualMachinePlatform' OR Name='Microsoft-Windows-Subsystem-Linux'" -OperationTimeoutSec 10)
        Detail ($features | Select-Object Name,InstallState | Out-String)
        $vmp=$features | Where-Object Name -eq 'VirtualMachinePlatform' | Select-Object -First 1
        $featureOK=($vmp -and $vmp.InstallState -eq 1)
    } catch { Detail "$_" }
    $serviceOK=$false
    try {
        $service=Get-Service -Name LanmanServer
        $serviceOK=($service.Status -eq 'Running' -and $service.StartType -eq 'Automatic')
    } catch { Detail "$_" }
    if ($featureOK -and $v -and $v -ge $minimumWsl -and $serviceOK -and $hypervisor) {
        Row PASS "Virtual Machine Platform, WSL $v и LanmanServer готовы. UAC и установка не нужны."
    } else {
        $prep=Invoke-Preparation
        if ($prep -ne 0) { return $prep }
    }
    # Recheck from the original account, not the elevated user's WSL environment.
    $v=Wsl-Version
    if (-not $v -or $v -lt $minimumWsl) {
        Block 'WSL не доступен в текущей учетной записи после подготовки. Перезагрузите Windows, войдите в свою учетную запись и запустите файл повторно. Если ошибка остается, проверьте WSL с администратором.' '2234-установка-и-обновление-wsl-2'
    }
    if (-not (Run-Native 'Проверка состояния WSL' $wsl @('--status') 30)) {
        if (-not $hypervisor -and (-not $firmware -or -not $slat)) {
            Block 'После программной подготовки WSL не запускается. Откройте Диспетчер задач > Производительность > ЦП > Виртуализация. Если отключено, включите AMD SVM/Intel VT-x в BIOS/UEFI (при BitLocker сначала сохраните ключ восстановления). Если Windows внутри VM, попросите администратора хоста включить nested virtualization. Затем перезагрузитесь.' '2232-проверка-аппаратной-виртуализации-и-гипервизора'
        }
        Goal 'WSL установлен, но состояние не читается. Пробуем автоматически обновить/восстановить WSL.'
        $repair=Invoke-Preparation 'repair-wsl'
        if ($repair -ne 0) { return $repair }
        if (-not (Run-Native 'Повторная проверка состояния WSL' $wsl @('--status') 30)) {
            Block 'После попытки восстановления WSL все еще не отвечает. Сохраните работу, перезагрузите Windows и повторите запуск. Если не помогло, приложите отчет. Не удаляйте дистрибутивы.' '2234-установка-и-обновление-wsl-2'
        }
        $v=Wsl-Version
        if (-not $v -or $v -lt $minimumWsl) { Block 'После восстановления версия WSL не подтверждена. Перезагрузите Windows и повторите запуск.' '2234-установка-и-обновление-wsl-2' }
        if (-not (Run-Native 'Проверка настройки WSL' $wsl @('--status') 30)) { Block 'WSL не отвечает стабильно. Перезагрузите Windows и повторите запуск.' '2234-установка-и-обновление-wsl-2' }
    }
    if ($script:lastOutput -notmatch '(?m)^[^\r\n:]+:\s*2\s*$') {
        Goal 'Настраиваем WSL 2 по умолчанию для новых дистрибутивов текущего пользователя.'
        if (-not (Run-Native 'wsl --set-default-version 2' $wsl @('--set-default-version','2') 30)) { Block 'Не удалось выбрать WSL 2. Проверьте компоненты Windows и виртуализацию, перезагрузите систему.' '2234-установка-и-обновление-wsl-2' }
    }
    Row PASS "WSL $v отвечает."
    $curl=Get-Command curl.exe -ErrorAction SilentlyContinue
    if ($curl) {
        if ((Run-Native 'HTTPS Docker Registry из Windows' $curl.Source @('--connect-timeout','8','--max-time','15','-sS','-o','NUL','-w','HTTP %{http_code}\n','https://registry-1.docker.io/v2/') 20) -and $script:lastOutput -match 'HTTP 401') { Row PASS 'Docker Registry доступен из Windows (HTTP 401 ожидается).' }
        else { Row WARN 'Не подтвержден доступ к Registry из Windows. Все равно попробуем скачивание через Engine.' }
    }
    $desktop=Find-Desktop
    if (-not $desktop) {
        if (Is-Admin) {
            Block 'Системные компоненты готовы. Для установки Docker в вашу обычную учетную запись закройте окно администратора и запустите docker-setup-win.cmd обычным двойным щелчком.' '2236-установка-и-первый-запуск-docker-desktop'
        }
        $install=Install-Desktop $arch.ToLowerInvariant()
        if ($install -ne 0) { return $install }
        $desktop=Find-Desktop
        if (-not $desktop) { Block 'Установщик завершился, но Docker Desktop не найден. Проверьте завершение установки и перезагрузку, затем запустите файл снова.' '2236-установка-и-первый-запуск-docker-desktop' }
    }
    Row PASS 'Docker Desktop установлен; существующую установку не переустанавливаем.'
    $docker=Find-Docker $desktop
    if (-not $docker) { Block 'Docker CLI не найден. Завершите установку Docker Desktop или восстановите ее официальным установщиком; затем повторите запуск.' '2237-проверка-cli-локального-контекста-и-docker-engine' }
    if (-not (Run-Native 'Docker CLI' $docker @('--version') 20)) { Block 'Docker CLI не отвечает. Восстановите установку Docker Desktop.' '52-проверка-docker-cli-и-engine' }
    Row PASS $script:lastOutput
    if (-not (Run-Native 'Docker Compose' $docker @('compose','version') 20)) { Block 'Docker Compose отсутствует или не отвечает. Обновите Docker Desktop официальным установщиком.' '52-проверка-docker-cli-и-engine' }
    Row PASS $script:lastOutput
    # Use the known local endpoint explicitly; avoid changing the user's global Docker context.
    $context=Local-Context $docker
    $ready=$false
    if ($context) {
        $ready=(Run-Native 'Проверка существующего Engine' $docker @('--context',$context,'info','--format','{{.OSType}}') 15) -and $script:lastOutput.Trim() -eq 'linux'
    }
    if (-not $ready) {
        if (-not (Get-Process -Name 'Docker Desktop' -ErrorAction SilentlyContinue)) {
            if (Is-Admin) { Block 'Системная подготовка завершена. Запустите Docker Desktop из меню Пуск под обычным пользователем и повторите этот файл без запуска от администратора.' '2236-установка-и-первый-запуск-docker-desktop' }
            Goal 'Запускаем Docker Desktop.'
            Start-Process -FilePath $desktop
        }
        Row INFO 'Если Docker покажет соглашение или первоначальную настройку, прочитайте и подтвердите их в окне Docker. Скрипт не принимает лицензию за вас.'
        $timer=[Diagnostics.Stopwatch]::StartNew()
        while ($timer.Elapsed.TotalSeconds -lt 180) {
            if (-not $context -or $context -eq 'default') { $context=Local-Context $docker }
            if ($context -and (Run-Native 'Ожидание Docker Engine' $docker @('--context',$context,'info','--format','{{.OSType}}') 15)) {
                if ($script:lastOutput.Trim() -eq 'linux') { $ready=$true; break }
                if ($script:lastOutput.Trim() -eq 'windows') { Block 'Docker запущен в режиме Windows containers. В меню значка Docker выберите Switch to Linux containers, затем повторите запуск.' '2236-установка-и-первый-запуск-docker-desktop' }
            }
            Row WAIT ("Docker Engine: {0} сек. Проверьте окно Docker Desktop." -f [int]$timer.Elapsed.TotalSeconds)
            Start-Sleep -Seconds 5
        }
    }
    if (-not $ready -and -not $hypervisor -and (-not $firmware -or -not $slat)) {
        Block 'Windows и WSL подготовлены, но Engine не стартовал и виртуализация не подтверждена. Проверьте Диспетчер задач > Производительность > ЦП > Виртуализация. Если отключена, включите AMD SVM/Intel VT-x в BIOS/UEFI после сохранения ключа BitLocker, либо nested virtualization на хосте VM. Перезагрузитесь.' '2232-проверка-аппаратной-виртуализации-и-гипервизора'
    }
    if (-not $ready) { Block 'Docker Engine не запустился. Проверьте окно Docker Desktop (лицензия, WSL 2 backend, Linux containers, конкретная ошибка). Если требуется перезагрузка, выполните ее. Для подробной диагностики запустите docker-check-win.cmd; отчет установки уже сохранен.' '53-windows--восстановление-wsl-2-и-виртуализации' }
    Row PASS "Docker Engine работает (Linux, локальный context $context)."
    if (Run-Native 'Проверка Docker WSL-дистрибутива' $wsl @('--list','--verbose') 20) {
        if ($script:lastOutput -match '(?im)^\s*\*?\s*docker-desktop\s+.+\s+2\s*
    $prefix=@('--context',$context)
    Goal 'Скачиваем официальный hello-world и проверяем доступ Engine к Docker Hub.'
    if (-not (Run-Native 'docker pull hello-world' $docker ($prefix+@('pull','hello-world')) 180)) { Block 'Не удалось скачать hello-world. Проверьте интернет, DNS, настройки прокси Docker Desktop и ограничения Docker Hub; повторите запуск. Подробная ошибка в отчете.' '55-не-скачиваются-образы' }
    Row PASS 'hello-world скачан или уже актуален.'
    Goal 'Создаем и запускаем тестовый контейнер из скачанного образа.'
    if (-not (Run-Native 'docker run hello-world' $docker ($prefix+@('run','--rm','--pull=never','hello-world')) 60) -or $script:lastOutput -notmatch 'Hello from Docker!') { Block 'Контейнер не прошел тест. Запустите docker-check-win.cmd и проверьте ошибку контейнера в отчете. Не удаляйте данные Docker.' '56-не-запускаются-контейнеры' }
    Row PASS 'Hello from Docker! (exit 0)'
    if ($env:DOCKER_HOST -or $env:DOCKER_CONTEXT) {
        Row WARN 'Тест выполнен в явно заданном локальном context. Перед установкой n8n/Qdrant проверьте свои DOCKER_HOST/DOCKER_CONTEXT; они могут указывать на другой Engine.'
    } elseif (Run-Native 'Проверка активного Docker Context' $docker @('context','show') 15) {
        if ($script:lastOutput.Trim() -ne $context) { Row WARN "Перед установкой n8n/Qdrant выберите локальный context: docker context use $context. Существующий context не изменен." }
    }
    Row PASS 'Docker is ready. Можно переходить к n8n и Qdrant.'
    return 0
}
$code=1
try {
    if ($Phase -eq 'prepare') { $code=Prepare-Windows }
    elseif ($Phase -eq 'repair-wsl') { $code=Prepare-Windows -RepairWsl }
    else { $code=Main }
} catch {
    Detail "ERROR: $_"
    Row FAIL "$_"
    if ($Phase -eq 'main') { Row ACTION 'Если автоматическое исправление не завершилось, откройте отчет и выполните указанный шаг. Не сбрасывайте Docker и не удаляйте WSL-дистрибутивы.' }
}
finally {
    Detail "END: $Phase; exit code $code"
    Write-Host "Отчет: $report"
}
exit $code
) { Block 'Запуск гипервизора отключен. После подготовки ключа восстановления разрешите изменение BCD и запустите файл снова.' '535-проверка-запуска-гипервизора-windows' }
                Goal 'Включаем запуск гипервизора Windows при следующей загрузке.'
                if (-not (Run-Native 'bcdedit hypervisorlaunchtype auto' (Join-Path $sys 'bcdedit.exe') @('/set','hypervisorlaunchtype','auto') 20)) {
                    Block 'Windows не разрешила изменить запуск гипервизора. Обратитесь к администратору. Команда для него: bcdedit /set hypervisorlaunchtype auto' '535-проверка-запуска-гипервизора-windows'
                }
                $restart=$true
                Row PASS 'Запуск гипервизора включен.'
            }
        } else { Row WARN 'Не удалось прочитать BCD. Проверим результат запуска WSL после подготовки.' }
    }
    Detail 'START: Get-Service LanmanServer'
    try {
        $service=Get-Service -Name LanmanServer
        if ($service.StartType -ne 'Automatic') {
            Goal 'Включаем автоматический запуск обязательной службы Windows Server (LanmanServer). Правила брандмауэра не меняем.'
            Set-Service -Name LanmanServer -StartupType Automatic
        }
        if ($service.Status -ne 'Running') {
            Goal 'Запускаем службу LanmanServer.'
            Start-Service -Name LanmanServer
        }
        $service=Get-Service -Name LanmanServer
        if ($service.StartType -ne 'Automatic' -or $service.Status -ne 'Running') { throw 'LanmanServer not ready' }
        Row PASS 'LanmanServer: Running / Automatic.'
    } catch { Detail "$_"; Block 'Не удалось подготовить службу Server (LanmanServer). Если она запрещена политикой, обратитесь к администратору; не отключайте защиту Windows.' '2235-проверка-системной-службы-и-сетевого-доступа' }
    if ($restart) { return (Reboot-Needed 'Компоненты Windows изменены. Требуется перезагрузка перед установкой/запуском WSL.') }
    if (-not $v -or $v -lt $minimumWsl) {
        if (-not (Test-Path -LiteralPath $wsl)) { Block 'wsl.exe отсутствует даже после включения компонентов. Проверьте обновления Windows и перезагрузку.' '2234-установка-и-обновление-wsl-2' }
        if (-not $v) {
            Goal 'Устанавливаем WSL без Ubuntu и других пользовательских дистрибутивов.'
            $ok=Run-Native 'wsl --install --no-distribution' $wsl @('--install','--no-distribution') 600 -Servicing
            if ($script:lastCode -in @(3010,1641)) { return (Reboot-Needed 'Установка WSL требует перезагрузки.') }
            if (-not $ok) {
                Goal 'Обычная установка не завершилась. Пробуем официальный web-download вместо Store.'
                $ok=Run-Native 'wsl --install --no-distribution --web-download' $wsl @('--install','--no-distribution','--web-download') 600 -Servicing
                if ($script:lastCode -in @(3010,1641)) { return (Reboot-Needed 'Установка WSL требует перезагрузки.') }
            }
            $v=Wsl-Version
        }
        if (-not $v -or $v -lt $minimumWsl) {
            Goal 'Обновляем WSL до поддерживаемой версии.'
            $ok=Run-Native 'wsl --update' $wsl @('--update') 600 -Servicing
            if ($script:lastCode -in @(3010,1641)) { return (Reboot-Needed 'Обновление WSL требует перезагрузки.') }
            if (-not $ok) {
                Goal 'Пробуем обновление WSL через официальный web-download.'
                $ok=Run-Native 'wsl --update --web-download' $wsl @('--update','--web-download') 600 -Servicing
                if ($script:lastCode -in @(3010,1641)) { return (Reboot-Needed 'Обновление WSL требует перезагрузки.') }
            }
            $v=Wsl-Version
        }
        if (-not $v -or $v -lt $minimumWsl) { Block 'Не удалось установить поддерживаемый WSL. Проверьте Интернет, Windows Update и разрешения администратора. Повторите wsl --install --no-distribution или wsl --update --web-download в PowerShell администратора после устранения ошибки.' '2234-установка-и-обновление-wsl-2' }
    }
    Row PASS "WSL $v установлен."
    return 0
}
function Literal([string]$Value) { return "'"+$Value.Replace("'","''")+"'" }
function Invoke-Preparation {
    # Use one elevated subprocess only for Windows system preparation; keep Desktop in the original user session.
    $source='$p='+ (Literal $Launcher) + ';$r='+ (Literal $report) + ';$s=[IO.File]::ReadAllText($p);$m=[regex]::Match($s,''(?m)^# POWERSHELL_PAYLOAD\r?$'');if(-not $m.Success){exit 1};& ([scriptblock]::Create($s.Substring($m.Index+$m.Length))) -Launcher $p -Phase prepare -ReportPath $r'
    $encoded=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($source))
    $params=@{FilePath=(Join-Path $PSHOME 'powershell.exe');ArgumentList=@('-NoProfile','-EncodedCommand',$encoded);PassThru=$true}
    if (-not (Is-Admin)) {
        Goal 'Для недостающих системных компонентов необходимы права администратора. Подтвердите окно UAC.'
        $params.Verb='RunAs'
    }
    try { $p=Start-Process @params }
    catch { Detail "$_"; Block 'Не удалось получить права администратора. Разрешите UAC или обратитесь к администратору, затем запустите файл снова.' '2233-проверка-и-включение-компонентов-windows-для-wsl-2' }
    $clock=[Diagnostics.Stopwatch]::StartNew()
    $notice=0
    while (-not $p.WaitForExit(1000)) {
        if ($clock.Elapsed.TotalSeconds -ge 1200) {
            Block "Подготовка Windows еще выполняется (PID $($p.Id)). Не запускайте установку повторно и не завершайте DISM/WSL принудительно. Откройте окно подготовки и отчет, дождитесь результата." '2233-проверка-и-включение-компонентов-windows-для-wsl-2'
        }
        if ($clock.Elapsed.TotalSeconds -ge $notice) {
            Row WAIT ("Подготовка Windows: {0} сек. Подробности в отчете и окне подготовки." -f [int]$clock.Elapsed.TotalSeconds)
            $notice+=15
        }
    }
    $code=$p.ExitCode
    $p.Dispose()
    if ($code -ne 0) {
        $actions=Get-Content -LiteralPath $report -Tail 100 | Where-Object { $_ -match '\[ACTION\]' } | Select-Object -Last 5
        foreach ($action in $actions) { Write-Host $action -ForegroundColor Yellow }
    }
    return $code
}
function Find-Desktop {
    $paths=@(
        (Join-Path $env:LOCALAPPDATA 'Programs\DockerDesktop\Docker Desktop.exe'),
        (Join-Path $env:ProgramFiles 'Docker\Docker\Docker Desktop.exe')
    )
    foreach ($key in @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Docker Desktop','HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Docker Desktop')) {
        $entry=Get-ItemProperty -LiteralPath $key -ErrorAction SilentlyContinue
        if ($entry -and $entry.InstallLocation) { $paths+=Join-Path $entry.InstallLocation 'Docker Desktop.exe' }
    }
    return ($paths | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1)
}
function Find-Docker([string]$Desktop) {
    if ($Desktop) {
        $candidate=Join-Path ([IO.Path]::GetDirectoryName($Desktop)) 'resources\bin\docker.exe'
        if (Test-Path -LiteralPath $candidate) { return $candidate }
    }
    $cmd=Get-Command docker.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}
function Local-Context([string]$Docker) {
    # Do not silently run containers on a remote endpoint or change persistent context.
    if ($env:DOCKER_HOST -or $env:DOCKER_CONTEXT) {
        Row WARN 'Заданы DOCKER_HOST/DOCKER_CONTEXT. Для установки используем явный проверенный локальный context; переменные пользователя не меняем.'
    }
    foreach ($ctx in @('desktop-linux','default')) {
        if (Run-Native "Проверка локального контекста $ctx" $Docker @('context','inspect',$ctx,'--format','{{.Endpoints.docker.Host}}') 15) {
            $endpoint=$script:lastOutput.Trim()
            if ($endpoint -match '^npipe:////\./pipe/(dockerDesktopLinuxEngine|docker_engine)$') { return $ctx }
        }
    }
    return $null
}
function Install-Desktop([string]$Arch) {
    $url='https://desktop.docker.com/win/main/'+$Arch+'/Docker%20Desktop%20Installer.exe'
    $dir=Join-Path ([IO.Path]::GetTempPath()) ('docker-setup-'+[guid]::NewGuid().ToString('N'))
    $null=New-Item -ItemType Directory -Path $dir
    $installer=Join-Path $dir 'Docker Desktop Installer.exe'
    Goal 'Docker Desktop не установлен. Скачиваем официальный установщик (загрузка может занимать несколько минут).'
    $curl=Get-Command curl.exe -ErrorAction SilentlyContinue
    $downloaded=$false
    if ($curl) {
        $downloaded=Run-Native 'Скачивание Docker Desktop' $curl.Source @('--fail','--location','--proto','=https','--proto-redir','=https','--connect-timeout','15','--max-time','900','--output',$installer,$url) 920
    }
    if (-not $downloaded) {
        Goal 'Первый способ загрузки недоступен. Пробуем Windows PowerShell HTTPS.'
        Detail "START: Invoke-WebRequest $url"
        try { Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $installer -TimeoutSec 900; $downloaded=$true }
        catch { Detail "$_"; $downloaded=$false }
    }
    if (-not $downloaded) {
        Block "Не удалось скачать Docker автоматически. Откройте $installGuide, скачайте установщик для $Arch, установите с WSL 2 и повторите запуск." '2236-установка-и-первый-запуск-docker-desktop'
    }
    Detail 'START: verify installer Authenticode'
    $sig=Get-AuthenticodeSignature -LiteralPath $installer
    $signer=if ($sig.SignerCertificate) {$sig.SignerCertificate.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$false)} else {''}
    Detail "Signature: $($sig.Status); publisher: $signer"
    if ($sig.Status -ne 'Valid' -or $signer -notmatch '^Docker,? Inc\.?$') { Block "Подпись установщика не подтверждена ($($sig.Status), $signer). Файл не запускаем. Проверьте дату, сертификаты и скачайте официальный установщик вручную." '2236-установка-и-первый-запуск-docker-desktop' }
    Row PASS 'Цифровая подпись Docker подтверждена.'
    Goal 'Устанавливаем Docker Desktop для текущего пользователя с WSL 2. Условия лицензии пользователь принимает при первом запуске.'
    $ok=Run-Native 'Установка Docker Desktop' $installer @('install','--user','--backend=wsl-2','--quiet') 900 -Servicing
    if ($script:lastCode -in @(3010,1641)) { return (Reboot-Needed 'Установщик Docker запросил перезагрузку.') }
    if (-not $ok) {
        Block "Автоматическая установка не завершилась. Запустите проверенный установщик: $installer ; выберите WSL 2, завершите установку и повторите запуск." '2236-установка-и-первый-запуск-docker-desktop'
    }
    # Remove only the temporary installer created by this invocation, not Docker data.
    Remove-Item -LiteralPath $installer -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $dir -ErrorAction SilentlyContinue
    return 0
}
function Main {
    Goal 'Проверяем Windows, архитектуру и аппаратную виртуализацию. Оперативную память не проверяем.'
    Detail 'START: operating system and CPU'
    $os=Get-CimInstance Win32_OperatingSystem -OperationTimeoutSec 10
    $machine=Get-CimInstance Win32_ComputerSystem -OperationTimeoutSec 10
    $cpu=@(Get-CimInstance Win32_Processor -OperationTimeoutSec 10)
    $arch=if ($env:PROCESSOR_ARCHITEW6432) {$env:PROCESSOR_ARCHITEW6432} else {$env:PROCESSOR_ARCHITECTURE}
    $build=[int]$os.BuildNumber
    Detail "$($os.Caption); build=$build; ProductType=$($os.ProductType); architecture=$arch"
    if ($os.ProductType -ne 1 -or $arch -notin @('AMD64','ARM64') -or ($build -lt 22631 -and $build -ne 19045)) {
        Block "Эта версия или архитектура Windows не подходит для данного установщика. Обновите Windows до поддерживаемой 64-разрядной версии: $installGuide" '2231-проверка-системных-требований'
    }
    if ($build -lt 22631) { Row WARN 'Windows 10: проверьте актуальную поддержку выпуска по требованиям Docker; рекомендуется Windows 11.' }
    Row PASS "$($os.Caption), build $build, $arch."
    $hypervisor=[bool]$machine.HypervisorPresent
    $firmware=($cpu.Count -gt 0 -and @($cpu | Where-Object {$_.VirtualizationFirmwareEnabled -eq $true}).Count -gt 0)
    $slat=($cpu.Count -gt 0 -and @($cpu | Where-Object {$_.SecondLevelAddressTranslationExtensions -eq $true}).Count -gt 0)
    Detail "HypervisorPresent=$hypervisor; Firmware=$firmware; SLAT=$slat"
    if ($hypervisor) { Row PASS 'Гипервизор уже активен. BIOS менять не нужно.' }
    elseif ($firmware -and $slat) { Row PASS 'Аппаратная виртуализация и SLAT доступны.' }
    else { Row WARN 'Виртуализация/SLAT пока не подтверждены. Сначала проверим и восстановим программные компоненты Windows.' }
    Detail 'START: disk space'
    try {
        $drive=Get-PSDrive -Name ($env:SystemDrive.TrimEnd(':')) -ErrorAction Stop
        $free=[math]::Round($drive.Free/1GB,1)
        if ($free -lt 20) { Row WARN "На системном диске свободно $free GiB. Для курса рекомендуется около 20 GiB; установка может потребовать освободить место." }
        else { Row PASS "На системном диске свободно $free GiB." }
    } catch { Detail "$_"; Row WARN 'Не удалось определить свободное место.' }
    $v=Wsl-Version
    $featureOK=$false
    try {
        Detail 'START: Windows optional features'
        $features=@(Get-CimInstance Win32_OptionalFeature -Filter "Name='VirtualMachinePlatform' OR Name='Microsoft-Windows-Subsystem-Linux'" -OperationTimeoutSec 10)
        Detail ($features | Select-Object Name,InstallState | Out-String)
        $vmp=$features | Where-Object Name -eq 'VirtualMachinePlatform' | Select-Object -First 1
        $featureOK=($vmp -and $vmp.InstallState -eq 1)
    } catch { Detail "$_" }
    $serviceOK=$false
    try {
        $service=Get-Service -Name LanmanServer
        $serviceOK=($service.Status -eq 'Running' -and $service.StartType -eq 'Automatic')
    } catch { Detail "$_" }
    if ($featureOK -and $v -and $v -ge $minimumWsl -and $serviceOK -and $hypervisor) {
        Row PASS "Virtual Machine Platform, WSL $v и LanmanServer готовы. UAC и установка не нужны."
    } else {
        $prep=Invoke-Preparation
        if ($prep -ne 0) { return $prep }
    }
    # Recheck from the original account, not the elevated user's WSL environment.
    $v=Wsl-Version
    if (-not $v -or $v -lt $minimumWsl) {
        Block 'WSL не доступен в текущей учетной записи после подготовки. Перезагрузите Windows, войдите в свою учетную запись и запустите файл повторно. Если ошибка остается, проверьте WSL с администратором.' '2234-установка-и-обновление-wsl-2'
    }
    if (-not (Run-Native 'Проверка состояния WSL' $wsl @('--status') 30)) {
        if (-not $hypervisor -and (-not $firmware -or -not $slat)) {
            Block 'После программной подготовки WSL не запускается. Откройте Диспетчер задач > Производительность > ЦП > Виртуализация. Если отключено, включите AMD SVM/Intel VT-x в BIOS/UEFI (при BitLocker сначала сохраните ключ восстановления). Если Windows внутри VM, попросите администратора хоста включить nested virtualization. Затем перезагрузитесь.' '2232-проверка-аппаратной-виртуализации-и-гипервизора'
        }
        Block 'WSL установлен, но не отвечает. Проверьте перезагрузку Windows и текст ошибки в отчете; не удаляйте дистрибутивы.' '2234-установка-и-обновление-wsl-2'
    }
    if ($script:lastOutput -notmatch '(?m)^[^\r\n:]+:\s*2\s*$') {
        Goal 'Настраиваем WSL 2 по умолчанию для новых дистрибутивов текущего пользователя.'
        if (-not (Run-Native 'wsl --set-default-version 2' $wsl @('--set-default-version','2') 30)) { Block 'Не удалось выбрать WSL 2. Проверьте компоненты Windows и виртуализацию, перезагрузите систему.' '2234-установка-и-обновление-wsl-2' }
    }
    Row PASS "WSL $v отвечает."
    $curl=Get-Command curl.exe -ErrorAction SilentlyContinue
    if ($curl) {
        if ((Run-Native 'HTTPS Docker Registry из Windows' $curl.Source @('--connect-timeout','8','--max-time','15','-sS','-o','NUL','-w','HTTP %{http_code}\n','https://registry-1.docker.io/v2/') 20) -and $script:lastOutput -match 'HTTP 401') { Row PASS 'Docker Registry доступен из Windows (HTTP 401 ожидается).' }
        else { Row WARN 'Не подтвержден доступ к Registry из Windows. Все равно попробуем скачивание через Engine.' }
    }
    $desktop=Find-Desktop
    if (-not $desktop) {
        if (Is-Admin) {
            Block 'Системные компоненты готовы. Для установки Docker в вашу обычную учетную запись закройте окно администратора и запустите docker-setup-win.cmd обычным двойным щелчком.' '2236-установка-и-первый-запуск-docker-desktop'
        }
        $install=Install-Desktop $arch.ToLowerInvariant()
        if ($install -ne 0) { return $install }
        $desktop=Find-Desktop
        if (-not $desktop) { Block 'Установщик завершился, но Docker Desktop не найден. Проверьте завершение установки и перезагрузку, затем запустите файл снова.' '2236-установка-и-первый-запуск-docker-desktop' }
    }
    Row PASS 'Docker Desktop установлен; существующую установку не переустанавливаем.'
    $docker=Find-Docker $desktop
    if (-not $docker) { Block 'Docker CLI не найден. Завершите установку Docker Desktop или восстановите ее официальным установщиком; затем повторите запуск.' '2237-проверка-cli-локального-контекста-и-docker-engine' }
    if (-not (Run-Native 'Docker CLI' $docker @('--version') 20)) { Block 'Docker CLI не отвечает. Восстановите установку Docker Desktop.' '52-проверка-docker-cli-и-engine' }
    Row PASS $script:lastOutput
    if (-not (Run-Native 'Docker Compose' $docker @('compose','version') 20)) { Block 'Docker Compose отсутствует или не отвечает. Обновите Docker Desktop официальным установщиком.' '52-проверка-docker-cli-и-engine' }
    Row PASS $script:lastOutput
    # Use the known local endpoint explicitly; avoid changing the user's global Docker context.
    $context=Local-Context $docker
    $ready=$false
    if ($context) {
        $ready=(Run-Native 'Проверка существующего Engine' $docker @('--context',$context,'info','--format','{{.OSType}}') 15) -and $script:lastOutput.Trim() -eq 'linux'
    }
    if (-not $ready) {
        if (-not (Get-Process -Name 'Docker Desktop' -ErrorAction SilentlyContinue)) {
            if (Is-Admin) { Block 'Системная подготовка завершена. Запустите Docker Desktop из меню Пуск под обычным пользователем и повторите этот файл без запуска от администратора.' '2236-установка-и-первый-запуск-docker-desktop' }
            Goal 'Запускаем Docker Desktop.'
            Start-Process -FilePath $desktop
        }
        Row INFO 'Если Docker покажет соглашение или первоначальную настройку, прочитайте и подтвердите их в окне Docker. Скрипт не принимает лицензию за вас.'
        $timer=[Diagnostics.Stopwatch]::StartNew()
        while ($timer.Elapsed.TotalSeconds -lt 180) {
            if (-not $context -or $context -eq 'default') { $context=Local-Context $docker }
            if ($context -and (Run-Native 'Ожидание Docker Engine' $docker @('--context',$context,'info','--format','{{.OSType}}') 15)) {
                if ($script:lastOutput.Trim() -eq 'linux') { $ready=$true; break }
                if ($script:lastOutput.Trim() -eq 'windows') { Block 'Docker запущен в режиме Windows containers. В меню значка Docker выберите Switch to Linux containers, затем повторите запуск.' '2236-установка-и-первый-запуск-docker-desktop' }
            }
            Row WAIT ("Docker Engine: {0} сек. Проверьте окно Docker Desktop." -f [int]$timer.Elapsed.TotalSeconds)
            Start-Sleep -Seconds 5
        }
    }
    if (-not $ready) { Block 'Docker Engine не запустился. Проверьте окно Docker Desktop (лицензия, WSL 2 backend, Linux containers, конкретная ошибка). Если требуется перезагрузка, выполните ее. Для подробной диагностики запустите docker-check-win.cmd; отчет установки уже сохранен.' '53-windows--восстановление-wsl-2-и-виртуализации' }
    Row PASS "Docker Engine работает (Linux, локальный context $context)."
    $prefix=@('--context',$context)
    Goal 'Скачиваем официальный hello-world и проверяем доступ Engine к Docker Hub.'
    if (-not (Run-Native 'docker pull hello-world' $docker ($prefix+@('pull','hello-world')) 180)) { Block 'Не удалось скачать hello-world. Проверьте интернет, DNS, настройки прокси Docker Desktop и ограничения Docker Hub; повторите запуск. Подробная ошибка в отчете.' '55-не-скачиваются-образы' }
    Row PASS 'hello-world скачан или уже актуален.'
    Goal 'Создаем и запускаем тестовый контейнер из скачанного образа.'
    if (-not (Run-Native 'docker run hello-world' $docker ($prefix+@('run','--rm','--pull=never','hello-world')) 60) -or $script:lastOutput -notmatch 'Hello from Docker!') { Block 'Контейнер не прошел тест. Запустите docker-check-win.cmd и проверьте ошибку контейнера в отчете. Не удаляйте данные Docker.' '56-не-запускаются-контейнеры' }
    Row PASS 'Hello from Docker! (exit 0)'
    Row PASS 'Docker is ready. Можно переходить к n8n и Qdrant.'
    return 0
}
$code=1
try {
    if ($Phase -eq 'prepare') { $code=Prepare-Windows }
    else { $code=Main }
} catch {
    Detail "ERROR: $_"
    Row FAIL "$_"
    if ($Phase -eq 'main') { Row ACTION 'Если автоматическое исправление не завершилось, откройте отчет и выполните указанный шаг. Не сбрасывайте Docker и не удаляйте WSL-дистрибутивы.' }
}
finally {
    Detail "END: $Phase; exit code $code"
    Write-Host "Отчет: $report"
}
exit $code
) { Row PASS 'Docker WSL: дистрибутив версии 2 найден.' }
        else { Row WARN 'Дистрибутив docker-desktop версии 2 не подтвержден; возможно используется другой Linux backend. Работающий Engine не перенастраиваем.' }
    } else { Row WARN 'Не удалось прочитать список WSL-дистрибутивов; Engine уже работает.' }
    $prefix=@('--context',$context)
    Goal 'Скачиваем официальный hello-world и проверяем доступ Engine к Docker Hub.'
    if (-not (Run-Native 'docker pull hello-world' $docker ($prefix+@('pull','hello-world')) 180)) { Block 'Не удалось скачать hello-world. Проверьте интернет, DNS, настройки прокси Docker Desktop и ограничения Docker Hub; повторите запуск. Подробная ошибка в отчете.' '55-не-скачиваются-образы' }
    Row PASS 'hello-world скачан или уже актуален.'
    Goal 'Создаем и запускаем тестовый контейнер из скачанного образа.'
    if (-not (Run-Native 'docker run hello-world' $docker ($prefix+@('run','--rm','--pull=never','hello-world')) 60) -or $script:lastOutput -notmatch 'Hello from Docker!') { Block 'Контейнер не прошел тест. Запустите docker-check-win.cmd и проверьте ошибку контейнера в отчете. Не удаляйте данные Docker.' '56-не-запускаются-контейнеры' }
    Row PASS 'Hello from Docker! (exit 0)'
    Row PASS 'Docker is ready. Можно переходить к n8n и Qdrant.'
    return 0
}
$code=1
try {
    if ($Phase -eq 'prepare') { $code=Prepare-Windows }
    elseif ($Phase -eq 'repair-wsl') { $code=Prepare-Windows -RepairWsl }
    else { $code=Main }
} catch {
    Detail "ERROR: $_"
    Row FAIL "$_"
    if ($Phase -eq 'main') { Row ACTION 'Если автоматическое исправление не завершилось, откройте отчет и выполните указанный шаг. Не сбрасывайте Docker и не удаляйте WSL-дистрибутивы.' }
}
finally {
    Detail "END: $Phase; exit code $code"
    Write-Host "Отчет: $report"
}
exit $code
) { Block 'Запуск гипервизора отключен. После подготовки ключа восстановления разрешите изменение BCD и запустите файл снова.' '535-проверка-запуска-гипервизора-windows' }
                Goal 'Включаем запуск гипервизора Windows при следующей загрузке.'
                if (-not (Run-Native 'bcdedit hypervisorlaunchtype auto' (Join-Path $sys 'bcdedit.exe') @('/set','hypervisorlaunchtype','auto') 20)) {
                    Block 'Windows не разрешила изменить запуск гипервизора. Обратитесь к администратору. Команда для него: bcdedit /set hypervisorlaunchtype auto' '535-проверка-запуска-гипервизора-windows'
                }
                $restart=$true
                Row PASS 'Запуск гипервизора включен.'
            }
        } else { Row WARN 'Не удалось прочитать BCD. Проверим результат запуска WSL после подготовки.' }
    }
    Detail 'START: Get-Service LanmanServer'
    try {
        $service=Get-Service -Name LanmanServer
        if ($service.StartType -ne 'Automatic') {
            Goal 'Включаем автоматический запуск обязательной службы Windows Server (LanmanServer). Правила брандмауэра не меняем.'
            Set-Service -Name LanmanServer -StartupType Automatic
        }
        if ($service.Status -ne 'Running') {
            Goal 'Запускаем службу LanmanServer.'
            Start-Service -Name LanmanServer
        }
        $service=Get-Service -Name LanmanServer
        if ($service.StartType -ne 'Automatic' -or $service.Status -ne 'Running') { throw 'LanmanServer not ready' }
        Row PASS 'LanmanServer: Running / Automatic.'
    } catch { Detail "$_"; Block 'Не удалось подготовить службу Server (LanmanServer). Если она запрещена политикой, обратитесь к администратору; не отключайте защиту Windows.' '2235-проверка-системной-службы-и-сетевого-доступа' }
    if ($restart) { return (Reboot-Needed 'Компоненты Windows изменены. Требуется перезагрузка перед установкой/запуском WSL.') }
    if (-not $v -or $v -lt $minimumWsl) {
        if (-not (Test-Path -LiteralPath $wsl)) { Block 'wsl.exe отсутствует даже после включения компонентов. Проверьте обновления Windows и перезагрузку.' '2234-установка-и-обновление-wsl-2' }
        if (-not $v) {
            Goal 'Устанавливаем WSL без Ubuntu и других пользовательских дистрибутивов.'
            $ok=Run-Native 'wsl --install --no-distribution' $wsl @('--install','--no-distribution') 600 -Servicing
            if ($script:lastCode -in @(3010,1641)) { return (Reboot-Needed 'Установка WSL требует перезагрузки.') }
            if (-not $ok) {
                Goal 'Обычная установка не завершилась. Пробуем официальный web-download вместо Store.'
                $ok=Run-Native 'wsl --install --no-distribution --web-download' $wsl @('--install','--no-distribution','--web-download') 600 -Servicing
                if ($script:lastCode -in @(3010,1641)) { return (Reboot-Needed 'Установка WSL требует перезагрузки.') }
            }
            $v=Wsl-Version
        }
        if (-not $v -or $v -lt $minimumWsl) {
            Goal 'Обновляем WSL до поддерживаемой версии.'
            $ok=Run-Native 'wsl --update' $wsl @('--update') 600 -Servicing
            if ($script:lastCode -in @(3010,1641)) { return (Reboot-Needed 'Обновление WSL требует перезагрузки.') }
            if (-not $ok) {
                Goal 'Пробуем обновление WSL через официальный web-download.'
                $ok=Run-Native 'wsl --update --web-download' $wsl @('--update','--web-download') 600 -Servicing
                if ($script:lastCode -in @(3010,1641)) { return (Reboot-Needed 'Обновление WSL требует перезагрузки.') }
            }
            $v=Wsl-Version
        }
        if (-not $v -or $v -lt $minimumWsl) { Block 'Не удалось установить поддерживаемый WSL. Проверьте Интернет, Windows Update и разрешения администратора. Повторите wsl --install --no-distribution или wsl --update --web-download в PowerShell администратора после устранения ошибки.' '2234-установка-и-обновление-wsl-2' }
    }
    Row PASS "WSL $v установлен."
    return 0
}
function Literal([string]$Value) { return "'"+$Value.Replace("'","''")+"'" }
function Invoke-Preparation {
    # Use one elevated subprocess only for Windows system preparation; keep Desktop in the original user session.
    $source='$p='+ (Literal $Launcher) + ';$r='+ (Literal $report) + ';$s=[IO.File]::ReadAllText($p);$m=[regex]::Match($s,''(?m)^# POWERSHELL_PAYLOAD\r?$'');if(-not $m.Success){exit 1};& ([scriptblock]::Create($s.Substring($m.Index+$m.Length))) -Launcher $p -Phase prepare -ReportPath $r'
    $encoded=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($source))
    $params=@{FilePath=(Join-Path $PSHOME 'powershell.exe');ArgumentList=@('-NoProfile','-EncodedCommand',$encoded);PassThru=$true}
    if (-not (Is-Admin)) {
        Goal 'Для недостающих системных компонентов необходимы права администратора. Подтвердите окно UAC.'
        $params.Verb='RunAs'
    }
    try { $p=Start-Process @params }
    catch { Detail "$_"; Block 'Не удалось получить права администратора. Разрешите UAC или обратитесь к администратору, затем запустите файл снова.' '2233-проверка-и-включение-компонентов-windows-для-wsl-2' }
    $clock=[Diagnostics.Stopwatch]::StartNew()
    $notice=0
    while (-not $p.WaitForExit(1000)) {
        if ($clock.Elapsed.TotalSeconds -ge 1200) {
            Block "Подготовка Windows еще выполняется (PID $($p.Id)). Не запускайте установку повторно и не завершайте DISM/WSL принудительно. Откройте окно подготовки и отчет, дождитесь результата." '2233-проверка-и-включение-компонентов-windows-для-wsl-2'
        }
        if ($clock.Elapsed.TotalSeconds -ge $notice) {
            Row WAIT ("Подготовка Windows: {0} сек. Подробности в отчете и окне подготовки." -f [int]$clock.Elapsed.TotalSeconds)
            $notice+=15
        }
    }
    $code=$p.ExitCode
    $p.Dispose()
    if ($code -ne 0) {
        $actions=Get-Content -LiteralPath $report -Tail 100 | Where-Object { $_ -match '\[ACTION\]' } | Select-Object -Last 5
        foreach ($action in $actions) { Write-Host $action -ForegroundColor Yellow }
    }
    return $code
}
function Find-Desktop {
    $paths=@(
        (Join-Path $env:LOCALAPPDATA 'Programs\DockerDesktop\Docker Desktop.exe'),
        (Join-Path $env:ProgramFiles 'Docker\Docker\Docker Desktop.exe')
    )
    foreach ($key in @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Docker Desktop','HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Docker Desktop')) {
        $entry=Get-ItemProperty -LiteralPath $key -ErrorAction SilentlyContinue
        if ($entry -and $entry.InstallLocation) { $paths+=Join-Path $entry.InstallLocation 'Docker Desktop.exe' }
    }
    return ($paths | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1)
}
function Find-Docker([string]$Desktop) {
    if ($Desktop) {
        $candidate=Join-Path ([IO.Path]::GetDirectoryName($Desktop)) 'resources\bin\docker.exe'
        if (Test-Path -LiteralPath $candidate) { return $candidate }
    }
    $cmd=Get-Command docker.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}
function Local-Context([string]$Docker) {
    # Do not silently run containers on a remote endpoint or change persistent context.
    if ($env:DOCKER_HOST -or $env:DOCKER_CONTEXT) {
        Row WARN 'Заданы DOCKER_HOST/DOCKER_CONTEXT. Для установки используем явный проверенный локальный context; переменные пользователя не меняем.'
    }
    foreach ($ctx in @('desktop-linux','default')) {
        if (Run-Native "Проверка локального контекста $ctx" $Docker @('context','inspect',$ctx,'--format','{{.Endpoints.docker.Host}}') 15) {
            $endpoint=$script:lastOutput.Trim()
            if ($endpoint -match '^npipe:////\./pipe/(dockerDesktopLinuxEngine|docker_engine)$') { return $ctx }
        }
    }
    return $null
}
function Install-Desktop([string]$Arch) {
    $url='https://desktop.docker.com/win/main/'+$Arch+'/Docker%20Desktop%20Installer.exe'
    $dir=Join-Path ([IO.Path]::GetTempPath()) ('docker-setup-'+[guid]::NewGuid().ToString('N'))
    $null=New-Item -ItemType Directory -Path $dir
    $installer=Join-Path $dir 'Docker Desktop Installer.exe'
    Goal 'Docker Desktop не установлен. Скачиваем официальный установщик (загрузка может занимать несколько минут).'
    $curl=Get-Command curl.exe -ErrorAction SilentlyContinue
    $downloaded=$false
    if ($curl) {
        $downloaded=Run-Native 'Скачивание Docker Desktop' $curl.Source @('--fail','--location','--proto','=https','--proto-redir','=https','--connect-timeout','15','--max-time','900','--output',$installer,$url) 920
    }
    if (-not $downloaded) {
        Goal 'Первый способ загрузки недоступен. Пробуем Windows PowerShell HTTPS.'
        Detail "START: Invoke-WebRequest $url"
        try { Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $installer -TimeoutSec 900; $downloaded=$true }
        catch { Detail "$_"; $downloaded=$false }
    }
    if (-not $downloaded) {
        Block "Не удалось скачать Docker автоматически. Откройте $installGuide, скачайте установщик для $Arch, установите с WSL 2 и повторите запуск." '2236-установка-и-первый-запуск-docker-desktop'
    }
    Detail 'START: verify installer Authenticode'
    $sig=Get-AuthenticodeSignature -LiteralPath $installer
    $signer=if ($sig.SignerCertificate) {$sig.SignerCertificate.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName,$false)} else {''}
    Detail "Signature: $($sig.Status); publisher: $signer"
    if ($sig.Status -ne 'Valid' -or $signer -notmatch '^Docker,? Inc\.?$') { Block "Подпись установщика не подтверждена ($($sig.Status), $signer). Файл не запускаем. Проверьте дату, сертификаты и скачайте официальный установщик вручную." '2236-установка-и-первый-запуск-docker-desktop' }
    Row PASS 'Цифровая подпись Docker подтверждена.'
    Goal 'Устанавливаем Docker Desktop для текущего пользователя с WSL 2. Условия лицензии пользователь принимает при первом запуске.'
    $ok=Run-Native 'Установка Docker Desktop' $installer @('install','--user','--backend=wsl-2','--quiet') 900 -Servicing
    if ($script:lastCode -in @(3010,1641)) { return (Reboot-Needed 'Установщик Docker запросил перезагрузку.') }
    if (-not $ok) {
        Block "Автоматическая установка не завершилась. Запустите проверенный установщик: $installer ; выберите WSL 2, завершите установку и повторите запуск." '2236-установка-и-первый-запуск-docker-desktop'
    }
    # Remove only the temporary installer created by this invocation, not Docker data.
    Remove-Item -LiteralPath $installer -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $dir -ErrorAction SilentlyContinue
    return 0
}
function Main {
    Goal 'Проверяем Windows, архитектуру и аппаратную виртуализацию. Оперативную память не проверяем.'
    Detail 'START: operating system and CPU'
    $os=Get-CimInstance Win32_OperatingSystem -OperationTimeoutSec 10
    $machine=Get-CimInstance Win32_ComputerSystem -OperationTimeoutSec 10
    $cpu=@(Get-CimInstance Win32_Processor -OperationTimeoutSec 10)
    $arch=if ($env:PROCESSOR_ARCHITEW6432) {$env:PROCESSOR_ARCHITEW6432} else {$env:PROCESSOR_ARCHITECTURE}
    $build=[int]$os.BuildNumber
    Detail "$($os.Caption); build=$build; ProductType=$($os.ProductType); architecture=$arch"
    if ($os.ProductType -ne 1 -or $arch -notin @('AMD64','ARM64') -or ($build -lt 22631 -and $build -ne 19045)) {
        Block "Эта версия или архитектура Windows не подходит для данного установщика. Обновите Windows до поддерживаемой 64-разрядной версии: $installGuide" '2231-проверка-системных-требований'
    }
    if ($build -lt 22631) { Row WARN 'Windows 10: проверьте актуальную поддержку выпуска по требованиям Docker; рекомендуется Windows 11.' }
    Row PASS "$($os.Caption), build $build, $arch."
    $hypervisor=[bool]$machine.HypervisorPresent
    $firmware=($cpu.Count -gt 0 -and @($cpu | Where-Object {$_.VirtualizationFirmwareEnabled -eq $true}).Count -gt 0)
    $slat=($cpu.Count -gt 0 -and @($cpu | Where-Object {$_.SecondLevelAddressTranslationExtensions -eq $true}).Count -gt 0)
    Detail "HypervisorPresent=$hypervisor; Firmware=$firmware; SLAT=$slat"
    if ($hypervisor) { Row PASS 'Гипервизор уже активен. BIOS менять не нужно.' }
    elseif ($firmware -and $slat) { Row PASS 'Аппаратная виртуализация и SLAT доступны.' }
    else { Row WARN 'Виртуализация/SLAT пока не подтверждены. Сначала проверим и восстановим программные компоненты Windows.' }
    Detail 'START: disk space'
    try {
        $drive=Get-PSDrive -Name ($env:SystemDrive.TrimEnd(':')) -ErrorAction Stop
        $free=[math]::Round($drive.Free/1GB,1)
        if ($free -lt 20) { Row WARN "На системном диске свободно $free GiB. Для курса рекомендуется около 20 GiB; установка может потребовать освободить место." }
        else { Row PASS "На системном диске свободно $free GiB." }
    } catch { Detail "$_"; Row WARN 'Не удалось определить свободное место.' }
    $v=Wsl-Version
    $featureOK=$false
    try {
        Detail 'START: Windows optional features'
        $features=@(Get-CimInstance Win32_OptionalFeature -Filter "Name='VirtualMachinePlatform' OR Name='Microsoft-Windows-Subsystem-Linux'" -OperationTimeoutSec 10)
        Detail ($features | Select-Object Name,InstallState | Out-String)
        $vmp=$features | Where-Object Name -eq 'VirtualMachinePlatform' | Select-Object -First 1
        $featureOK=($vmp -and $vmp.InstallState -eq 1)
    } catch { Detail "$_" }
    $serviceOK=$false
    try {
        $service=Get-Service -Name LanmanServer
        $serviceOK=($service.Status -eq 'Running' -and $service.StartType -eq 'Automatic')
    } catch { Detail "$_" }
    if ($featureOK -and $v -and $v -ge $minimumWsl -and $serviceOK -and $hypervisor) {
        Row PASS "Virtual Machine Platform, WSL $v и LanmanServer готовы. UAC и установка не нужны."
    } else {
        $prep=Invoke-Preparation
        if ($prep -ne 0) { return $prep }
    }
    # Recheck from the original account, not the elevated user's WSL environment.
    $v=Wsl-Version
    if (-not $v -or $v -lt $minimumWsl) {
        Block 'WSL не доступен в текущей учетной записи после подготовки. Перезагрузите Windows, войдите в свою учетную запись и запустите файл повторно. Если ошибка остается, проверьте WSL с администратором.' '2234-установка-и-обновление-wsl-2'
    }
    if (-not (Run-Native 'Проверка состояния WSL' $wsl @('--status') 30)) {
        if (-not $hypervisor -and (-not $firmware -or -not $slat)) {
            Block 'После программной подготовки WSL не запускается. Откройте Диспетчер задач > Производительность > ЦП > Виртуализация. Если отключено, включите AMD SVM/Intel VT-x в BIOS/UEFI (при BitLocker сначала сохраните ключ восстановления). Если Windows внутри VM, попросите администратора хоста включить nested virtualization. Затем перезагрузитесь.' '2232-проверка-аппаратной-виртуализации-и-гипервизора'
        }
        Block 'WSL установлен, но не отвечает. Проверьте перезагрузку Windows и текст ошибки в отчете; не удаляйте дистрибутивы.' '2234-установка-и-обновление-wsl-2'
    }
    if ($script:lastOutput -notmatch '(?m)^[^\r\n:]+:\s*2\s*$') {
        Goal 'Настраиваем WSL 2 по умолчанию для новых дистрибутивов текущего пользователя.'
        if (-not (Run-Native 'wsl --set-default-version 2' $wsl @('--set-default-version','2') 30)) { Block 'Не удалось выбрать WSL 2. Проверьте компоненты Windows и виртуализацию, перезагрузите систему.' '2234-установка-и-обновление-wsl-2' }
    }
    Row PASS "WSL $v отвечает."
    $curl=Get-Command curl.exe -ErrorAction SilentlyContinue
    if ($curl) {
        if ((Run-Native 'HTTPS Docker Registry из Windows' $curl.Source @('--connect-timeout','8','--max-time','15','-sS','-o','NUL','-w','HTTP %{http_code}\n','https://registry-1.docker.io/v2/') 20) -and $script:lastOutput -match 'HTTP 401') { Row PASS 'Docker Registry доступен из Windows (HTTP 401 ожидается).' }
        else { Row WARN 'Не подтвержден доступ к Registry из Windows. Все равно попробуем скачивание через Engine.' }
    }
    $desktop=Find-Desktop
    if (-not $desktop) {
        if (Is-Admin) {
            Block 'Системные компоненты готовы. Для установки Docker в вашу обычную учетную запись закройте окно администратора и запустите docker-setup-win.cmd обычным двойным щелчком.' '2236-установка-и-первый-запуск-docker-desktop'
        }
        $install=Install-Desktop $arch.ToLowerInvariant()
        if ($install -ne 0) { return $install }
        $desktop=Find-Desktop
        if (-not $desktop) { Block 'Установщик завершился, но Docker Desktop не найден. Проверьте завершение установки и перезагрузку, затем запустите файл снова.' '2236-установка-и-первый-запуск-docker-desktop' }
    }
    Row PASS 'Docker Desktop установлен; существующую установку не переустанавливаем.'
    $docker=Find-Docker $desktop
    if (-not $docker) { Block 'Docker CLI не найден. Завершите установку Docker Desktop или восстановите ее официальным установщиком; затем повторите запуск.' '2237-проверка-cli-локального-контекста-и-docker-engine' }
    if (-not (Run-Native 'Docker CLI' $docker @('--version') 20)) { Block 'Docker CLI не отвечает. Восстановите установку Docker Desktop.' '52-проверка-docker-cli-и-engine' }
    Row PASS $script:lastOutput
    if (-not (Run-Native 'Docker Compose' $docker @('compose','version') 20)) { Block 'Docker Compose отсутствует или не отвечает. Обновите Docker Desktop официальным установщиком.' '52-проверка-docker-cli-и-engine' }
    Row PASS $script:lastOutput
    # Use the known local endpoint explicitly; avoid changing the user's global Docker context.
    $context=Local-Context $docker
    $ready=$false
    if ($context) {
        $ready=(Run-Native 'Проверка существующего Engine' $docker @('--context',$context,'info','--format','{{.OSType}}') 15) -and $script:lastOutput.Trim() -eq 'linux'
    }
    if (-not $ready) {
        if (-not (Get-Process -Name 'Docker Desktop' -ErrorAction SilentlyContinue)) {
            if (Is-Admin) { Block 'Системная подготовка завершена. Запустите Docker Desktop из меню Пуск под обычным пользователем и повторите этот файл без запуска от администратора.' '2236-установка-и-первый-запуск-docker-desktop' }
            Goal 'Запускаем Docker Desktop.'
            Start-Process -FilePath $desktop
        }
        Row INFO 'Если Docker покажет соглашение или первоначальную настройку, прочитайте и подтвердите их в окне Docker. Скрипт не принимает лицензию за вас.'
        $timer=[Diagnostics.Stopwatch]::StartNew()
        while ($timer.Elapsed.TotalSeconds -lt 180) {
            if (-not $context -or $context -eq 'default') { $context=Local-Context $docker }
            if ($context -and (Run-Native 'Ожидание Docker Engine' $docker @('--context',$context,'info','--format','{{.OSType}}') 15)) {
                if ($script:lastOutput.Trim() -eq 'linux') { $ready=$true; break }
                if ($script:lastOutput.Trim() -eq 'windows') { Block 'Docker запущен в режиме Windows containers. В меню значка Docker выберите Switch to Linux containers, затем повторите запуск.' '2236-установка-и-первый-запуск-docker-desktop' }
            }
            Row WAIT ("Docker Engine: {0} сек. Проверьте окно Docker Desktop." -f [int]$timer.Elapsed.TotalSeconds)
            Start-Sleep -Seconds 5
        }
    }
    if (-not $ready) { Block 'Docker Engine не запустился. Проверьте окно Docker Desktop (лицензия, WSL 2 backend, Linux containers, конкретная ошибка). Если требуется перезагрузка, выполните ее. Для подробной диагностики запустите docker-check-win.cmd; отчет установки уже сохранен.' '53-windows--восстановление-wsl-2-и-виртуализации' }
    Row PASS "Docker Engine работает (Linux, локальный context $context)."
    $prefix=@('--context',$context)
    Goal 'Скачиваем официальный hello-world и проверяем доступ Engine к Docker Hub.'
    if (-not (Run-Native 'docker pull hello-world' $docker ($prefix+@('pull','hello-world')) 180)) { Block 'Не удалось скачать hello-world. Проверьте интернет, DNS, настройки прокси Docker Desktop и ограничения Docker Hub; повторите запуск. Подробная ошибка в отчете.' '55-не-скачиваются-образы' }
    Row PASS 'hello-world скачан или уже актуален.'
    Goal 'Создаем и запускаем тестовый контейнер из скачанного образа.'
    if (-not (Run-Native 'docker run hello-world' $docker ($prefix+@('run','--rm','--pull=never','hello-world')) 60) -or $script:lastOutput -notmatch 'Hello from Docker!') { Block 'Контейнер не прошел тест. Запустите docker-check-win.cmd и проверьте ошибку контейнера в отчете. Не удаляйте данные Docker.' '56-не-запускаются-контейнеры' }
    Row PASS 'Hello from Docker! (exit 0)'
    Row PASS 'Docker is ready. Можно переходить к n8n и Qdrant.'
    return 0
}
$code=1
try {
    if ($Phase -eq 'prepare') { $code=Prepare-Windows }
    else { $code=Main }
} catch {
    Detail "ERROR: $_"
    Row FAIL "$_"
    if ($Phase -eq 'main') { Row ACTION 'Если автоматическое исправление не завершилось, откройте отчет и выполните указанный шаг. Не сбрасывайте Docker и не удаляйте WSL-дистрибутивы.' }
}
finally {
    Detail "END: $Phase; exit code $code"
    Write-Host "Отчет: $report"
}
exit $code
