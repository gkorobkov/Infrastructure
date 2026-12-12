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
$script:logOK = $true
function Detail {
    param([string]$Text)
    if ($script:logOK) {
        try { Add-Content -LiteralPath $report -Value $Text -Encoding UTF8 }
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
$results = [ordered]@{}
$script:lastOutput = ''
function Run-Native {
    param([string]$Title, [string]$Exe, [string[]]$Arguments, [int]$Timeout = 30)
    Detail ("--- " + $Title + " ---")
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
            $script:lastOutput = "Command timed out after $Timeout seconds."
            Detail $script:lastOutput
            return $false
        }
        $r = Receive-Job -Job $job -ErrorAction Stop
        if ($job.State -ne 'Completed' -or $null -eq $r) { throw 'No command result' }
        $script:lastOutput = ([string]$r.Output).Replace([string][char]0, '')
        if ($script:lastOutput) { Detail $script:lastOutput }
        Detail ("Exit code: " + $r.Code)
        return ($r.Code -eq 0)
    } catch { $script:lastOutput = "$_"; Detail ("FAIL: " + $script:lastOutput); return $false }
    finally { if ($null -ne $job) { Remove-Job -Job $job -Force -ErrorAction SilentlyContinue } }
}
function Record {
    param([string]$Name, [bool]$Ok, [string]$Message)
    $results[$Name] = if ($Ok) { 'PASS' } else { 'FAIL' }
    Row $results[$Name] $Name $Message
}
function Note-Cim {
    param([string]$Class, [string[]]$Properties)
    try {
        $items = @(Get-CimInstance -ClassName $Class -OperationTimeoutSec 10 | Select-Object -Property $Properties)
        Detail ("--- " + $Class + " ---")
        Detail ($items | Format-List | Out-String)
        return $items
    } catch { Detail "WARN: $Class unavailable: $($_.Exception.Message)"; return $null }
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
    if ($machine[0] -and $machine[0].HypervisorPresent -eq $true) {
        Row PASS 'Virtualization' 'Hypervisor active; raw CPU flags are not conclusive.'
    } elseif ($cpu[0] -and $cpu[0].VirtualizationFirmwareEnabled -eq $true) {
        Row PASS 'Virtualization' 'Firmware virtualization enabled.'
    } else {
        Row WARN 'Virtualization' 'Not confirmed. Check Task Manager > CPU > Virtualization (README 5.3).'
    }
    try {
        $features = @(Get-CimInstance Win32_OptionalFeature -Filter "Name='VirtualMachinePlatform' OR Name='Microsoft-Windows-Subsystem-Linux'" -OperationTimeoutSec 10 | Select-Object Name,InstallState)
        Detail ($features | Format-Table -AutoSize | Out-String)
        foreach ($name in @('VirtualMachinePlatform','Microsoft-Windows-Subsystem-Linux')) {
            $feature = $features | Where-Object Name -eq $name | Select-Object -First 1
            $label = if ($name -eq 'VirtualMachinePlatform') {'Virtual Machine Platform'} else {'WSL feature'}
            if ($feature -and $feature.InstallState -eq 1) { Row PASS $label 'Enabled' }
            elseif ($feature -and $feature.InstallState -eq 2) { Row WARN $label 'Disabled; see README 5.3.3 if using WSL 2.' }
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
            $boot = & $bcd.Source /enum '{current}' 2>&1
            if ($LASTEXITCODE -eq 0) {
                $line = $boot | Select-String 'hypervisorlaunchtype'
                Detail ($line | Out-String)
                if ($line -match 'hypervisorlaunchtype\s+Off') { Row WARN 'Hypervisor boot' 'Off; see README 5.3.5.' }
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
            $engine = Run-Native 'Engine OS' $exe ($prefix + @('info','--format','{{.OSType}}'))
            $engine = $engine -and ($script:lastOutput.Trim() -eq 'linux')
            Record 'Linux Engine' $engine $(if ($engine) { 'Running (Linux)' } else { Failure $script:lastOutput 'Engine unavailable or not in Linux mode; see README 5.3.' })
            if (-not $engine) {
                $results['Image download']='SKIP'; $results['Container execution']='SKIP'
                Row SKIP 'Image download' 'Linux Engine unavailable'
                Row SKIP 'Container execution' 'Linux Engine unavailable'
            } else {
                [void](Run-Native 'Engine resources' $exe ($prefix + @('info','--format','Server={{.ServerVersion}} OS={{.OSType}} Arch={{.Architecture}} CPUs={{.NCPU}} MemoryBytes={{.MemTotal}} Containers={{.Containers}} Running={{.ContainersRunning}} Images={{.Images}}')))
                [void](Run-Native 'Docker storage usage' $exe ($prefix + @('system','df')) 30)
                Write-Host 'Checking hello-world (Docker Hub and container runtime)...'
                $pull = Run-Native 'Download official hello-world image' $exe ($prefix + @('pull','hello-world')) 180
                Record 'Image download' $pull $(if ($pull) { 'hello-world available from Docker Hub' } else { Failure $script:lastOutput 'Download failed; see README 5.5 and report.' })
                if ($pull -or (Run-Native 'Check cached hello-world image' $exe ($prefix + @('image','inspect','--format','{{.Id}}','hello-world')))) {
                    $ran = Run-Native 'Create and execute hello-world container' $exe ($prefix + @('run','--rm','--pull=never','hello-world')) 60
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
    if ($script:logOK) { Write-Host "Detailed report: $report"; Write-Host 'Review before sharing.' }
}
exit $code
