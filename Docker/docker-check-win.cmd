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
$report = Join-Path ([IO.Path]::GetTempPath()) ('docker-check-win-' + [guid]::NewGuid().ToString('N') + '.log')
$transcript = $false
try { Start-Transcript -Path $report | Out-Null; $transcript = $true } catch { Write-Host "WARN: Cannot create report: $_" }
$results = [ordered]@{}
$script:lastOutput = ''
function Run-Native {
    param([string]$Title, [string]$Exe, [string[]]$Arguments, [int]$Timeout = 30)
    Write-Host ''
    Write-Host "--- $Title ---"
    $script:lastOutput = ''
    $job = $null
    try {
        $job = Start-Job -ArgumentList ([pscustomobject]@{Exe=$Exe; Arguments=$Arguments}) -ScriptBlock {
            param($request)
            $ErrorActionPreference = 'Continue'
            $nativeArgs = @($request.Arguments)
            $lines = @(& $request.Exe @nativeArgs 2>&1 | ForEach-Object { "$_" })
            [pscustomobject]@{Code=$LASTEXITCODE; Output=($lines -join [Environment]::NewLine)}
        }
        if (-not (Wait-Job -Job $job -Timeout $Timeout)) {
            Write-Host "FAIL: Command timed out after $Timeout seconds."
            return $false
        }
        $r = Receive-Job -Job $job -ErrorAction Stop
        if ($job.State -ne 'Completed' -or $null -eq $r) { throw 'No command result' }
        $script:lastOutput = ([string]$r.Output).Replace([string][char]0, '')
        if ($script:lastOutput) { Write-Host $script:lastOutput }
        Write-Host ("Exit code: " + $r.Code)
        return ($r.Code -eq 0)
    } catch { Write-Host "FAIL: $_"; return $false }
    finally { if ($null -ne $job) { Remove-Job -Job $job -Force -ErrorAction SilentlyContinue } }
}
function Record {
    param([string]$Name, [bool]$Ok)
    $results[$Name] = if ($Ok) { 'PASS' } else { 'FAIL' }
}
function Note-Cim {
    param([string]$Class, [string[]]$Properties)
    try {
        Get-CimInstance -ClassName $Class -OperationTimeoutSec 10 |
            Select-Object -Property $Properties | Format-List | Out-String | Write-Host
    } catch { Write-Host "WARN: $Class unavailable: $($_.Exception.Message)" }
}
$code = 1
try {
    Write-Host '=== Docker Desktop diagnostics (Windows) ==='
    Write-Host 'No automatic repairs, restarts or data cleanup. Review report before sharing.'
    Note-Cim Win32_OperatingSystem @('Caption','Version','BuildNumber','OSArchitecture','FreePhysicalMemory')
    Note-Cim Win32_ComputerSystem @('Manufacturer','Model','HypervisorPresent','TotalPhysicalMemory')
    Note-Cim Win32_Processor @('Name','VirtualizationFirmwareEnabled','VMMonitorModeExtensions','SecondLevelAddressTranslationExtensions')
    Note-Cim Win32_LogicalDisk @('DeviceID','DriveType','FreeSpace','Size')
    Write-Host 'Virtualization fields can be misleading while a hypervisor is active; confirm in Task Manager.'
    try {
        Get-CimInstance Win32_OptionalFeature -Filter "Name='VirtualMachinePlatform' OR Name='Microsoft-Windows-Subsystem-Linux'" -OperationTimeoutSec 10 |
            Select-Object Name,InstallState | Format-Table -AutoSize | Out-String | Write-Host
        Write-Host 'InstallState: 1=enabled, 2=disabled, 3=absent, 4=unknown.'
    } catch { Write-Host "WARN: Windows features unavailable: $_" }
    $wsl = Get-Command wsl.exe -ErrorAction SilentlyContinue
    if ($wsl) {
        [void](Run-Native 'WSL status' $wsl.Source @('--status'))
        [void](Run-Native 'WSL version' $wsl.Source @('--version'))
        [void](Run-Native 'WSL distributions' $wsl.Source @('--list','--verbose'))
    } else { Write-Host 'WARN: WSL executable not found.' }
    $bcd = Get-Command bcdedit.exe -ErrorAction SilentlyContinue
    if ($bcd) {
        Write-Host '--- Hypervisor boot setting (may require administrator) ---'
        try {
            $boot = & $bcd.Source /enum '{current}' 2>&1
            if ($LASTEXITCODE -eq 0) {
                $line = $boot | Select-String 'hypervisorlaunchtype'
                if ($line) { Write-Host ($line | Out-String) } else { Write-Host 'Not explicitly set; this alone does not mean disabled.' }
            } else { Write-Host 'WARN: Cannot read boot setting without elevation.' }
        } catch { Write-Host "WARN: Cannot read boot setting: $_" }
    }
    $desktop = Get-Process -Name 'Docker Desktop','com.docker.backend' -ErrorAction SilentlyContinue
    if ($desktop) { Write-Host ('Docker Desktop processes: ' + (($desktop.ProcessName | Sort-Object -Unique) -join ', ')) }
    else { Write-Host 'WARN: Docker Desktop processes not detected. Start Docker Desktop manually.' }
    $curl = Get-Command curl.exe -ErrorAction SilentlyContinue
    if ($curl) {
        [void](Run-Native 'Registry HTTPS from host (401 expected without authentication)' $curl.Source @('--connect-timeout','8','--max-time','15','-sS','-o','NUL','-w','HTTP %{http_code}\n','https://registry-1.docker.io/v2/') 20)
        Write-Host 'Host connectivity is informational; Engine networking may differ.'
    }
    $docker = Get-Command docker.exe -ErrorAction SilentlyContinue
    if (-not $docker) {
        $results['Docker CLI']='FAIL'
        foreach ($stage in @('Compose','Local context','Linux Engine','Image download','Container execution')) { $results[$stage]='SKIP' }
        Write-Host 'Install Docker Desktop or reopen the terminal to refresh PATH.'
    } else {
        $exe = $docker.Source
        Record 'Docker CLI' (Run-Native 'Docker CLI version' $exe @('--version'))
        Record 'Compose' (Run-Native 'Docker Compose version' $exe @('compose','version'))
        $local = $false
        if ($env:DOCKER_HOST) {
            Write-Host 'WARN: DOCKER_HOST is set. Skipping Engine and smoke test to avoid contacting an unintended endpoint.'
        } elseif (Run-Native 'Active Docker context' $exe @('context','show')) {
            $context = $script:lastOutput.Trim()
            if ($context -match '^[A-Za-z0-9][A-Za-z0-9_.-]*$' -and
                (Run-Native 'Context endpoint' $exe @('context','inspect',$context,'--format','{{.Endpoints.docker.Host}}'))) {
                $local = $script:lastOutput.Trim() -match '^npipe:////\./pipe/(docker_engine|dockerDesktopLinuxEngine)$'
            }
        }
        Record 'Local context' $local
        if (-not $local) {
            Write-Host 'Select a local Docker Desktop Linux context manually; see README section 5.2.'
            foreach ($stage in @('Linux Engine','Image download','Container execution')) { $results[$stage]='SKIP' }
        } else {
            $prefix = @('--context',$context)
            $engine = Run-Native 'Engine OS' $exe ($prefix + @('info','--format','{{.OSType}}'))
            $engine = $engine -and ($script:lastOutput.Trim() -eq 'linux')
            Record 'Linux Engine' $engine
            if (-not $engine) {
                $results['Image download']='SKIP'; $results['Container execution']='SKIP'
                Write-Host 'Start Docker Desktop in Linux containers mode. Check WSL and virtualization (README section 5.3).'
            } else {
                [void](Run-Native 'Engine resources' $exe ($prefix + @('info','--format','Server={{.ServerVersion}} OS={{.OSType}} Arch={{.Architecture}} CPUs={{.NCPU}} MemoryBytes={{.MemTotal}} Containers={{.Containers}} Running={{.ContainersRunning}} Images={{.Images}}')))
                [void](Run-Native 'Docker storage usage' $exe ($prefix + @('system','df')) 30)
                $pull = Run-Native 'Download official hello-world image' $exe ($prefix + @('pull','hello-world')) 180
                Record 'Image download' $pull
                if ($pull -or (Run-Native 'Check cached hello-world image' $exe ($prefix + @('image','inspect','--format','{{.Id}}','hello-world')))) {
                    $ran = Run-Native 'Create and execute hello-world container' $exe ($prefix + @('run','--rm','--pull=never','hello-world')) 60
                    Record 'Container execution' ($ran -and ($script:lastOutput -match 'Hello from Docker!'))
                } else { $results['Container execution']='SKIP' }
                if (-not $pull) { Write-Host 'Image download failed; see README section 5.5.' }
                if ($results['Container execution'] -ne 'PASS') { Write-Host 'Container test incomplete or failed; see README section 5.6.' }
            }
        }
    }
    if ($results.Count -eq 6 -and @($results.Values | Where-Object { $_ -ne 'PASS' }).Count -eq 0) { $code=0 }
} catch { Write-Host "Unexpected diagnostic error: $_"; $code=1 }
finally {
    Write-Host ''
    Write-Host '=== RESULT ==='
    foreach ($name in $results.Keys) { Write-Host ("{0,-24} {1}" -f $name,$results[$name]) }
    if ($code -eq 0) { Write-Host 'Docker is ready.' } else { Write-Host 'Docker check incomplete or failed. Follow Docker/README_Docker_Setup_ru.md - Troubleshooting.' }
    if ($transcript) { Write-Host "Report: $report"; Stop-Transcript | Out-Null }
}
exit $code
