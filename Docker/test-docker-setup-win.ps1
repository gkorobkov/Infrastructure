# Windows PowerShell 5.1; no installation or real system modifications.
$ErrorActionPreference='Stop'
$source=[IO.File]::ReadAllText((Join-Path $PSScriptRoot 'docker-setup-win.cmd'))
$marker=[regex]::Match($source,'(?m)^# POWERSHELL_PAYLOAD\r?$')
if (-not $marker.Success) { throw 'Payload not found' }
$tokens=$null; $errors=$null
$ast=[System.Management.Automation.Language.Parser]::ParseInput($source.Substring($marker.Index+$marker.Length),[ref]$tokens,[ref]$errors)
if ($errors.Count) { throw (($errors | ForEach-Object { "Line $($_.Extent.StartLineNumber): $($_.Message)" }) -join [Environment]::NewLine) }
foreach ($definition in $ast.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.FunctionDefinitionAst] }) {
    . ([scriptblock]::Create($definition.Extent.Text))
}
function Assert([bool]$Condition,[string]$Message) { if (-not $Condition) { throw $Message } }
function Detail([string]$Text) {}
function Row([string]$Status,[string]$Message) {}
function Goal([string]$Message) {}
function Block([string]$Message,[string]$Anchor) { throw $Message }
$ps=Join-Path $PSHOME 'powershell.exe'
Assert (Run-Native 'exit 0' $ps @('-NoProfile','-Command','Write-Output "test"; exit 0') 20) 'Native process success'
Assert ($script:lastOutput -eq 'test') 'Native stdout capture or quoting failed'
Assert (-not (Run-Native 'exit 7' $ps @('-NoProfile','-Command','exit 7') 20)) 'Native process failure not detected'
Assert ($script:lastCode -eq 7) 'Native exit code lost'
$timer=[Diagnostics.Stopwatch]::StartNew()
Assert (-not (Run-Native 'timeout' $ps @('-NoProfile','-Command','Start-Sleep -Seconds 30') 1)) 'Timeout not detected'
Assert ($timer.Elapsed.TotalSeconds -lt 12) 'Timeout cleanup blocked'
# Replace every mutating command with a local mock before calling preparation.
$minimumWsl=[version]'2.1.5'
$wsl=$ps
$script:states=@{}
$script:calls=@()
$script:version=$null
$script:serviceState='Stopped'
$script:serviceType='Disabled'
function Is-Admin { return $true }
function Wsl-Version { return $script:version }
function Get-WindowsOptionalFeature { param([switch]$Online,[string]$FeatureName) [pscustomobject]@{State=$script:states[$FeatureName]} }
function Enable-WindowsOptionalFeature {
    param([switch]$Online,[string]$FeatureName,[switch]$All,[switch]$NoRestart,[object]$ErrorAction)
    $script:calls+="enable:$FeatureName"
    $script:states[$FeatureName]='EnablePending'
    [pscustomobject]@{RestartNeeded=$true}
}
function Get-CimInstance { param([string]$ClassName,[int]$OperationTimeoutSec) [pscustomobject]@{HypervisorPresent=$true} }
function Get-Service { param([string]$Name) [pscustomobject]@{Status=$script:serviceState;StartType=$script:serviceType} }
function Set-Service { param([string]$Name,[string]$StartupType) $script:calls+='service:auto';$script:serviceType=$StartupType }
function Start-Service { param([string]$Name) $script:calls+='service:start';$script:serviceState='Running' }
function Run-Native {
    param([string]$Title,[string]$Exe,[string[]]$Arguments,[int]$Timeout,[switch]$Servicing)
    $command=$Arguments -join ' '
    $script:calls+=$command
    $script:lastCode=0
    if ($command -eq '--install --no-distribution') { $script:lastCode=1;return $false }
    if ($command -eq '--install --no-distribution --web-download') { $script:version=[version]'3.0.5';return $true }
    if ($command -eq '--update') { $script:version=[version]'3.0.5';return $true }
    throw "Unexpected native call in mock: $command"
}
$script:states=@{VirtualMachinePlatform='Disabled';'Microsoft-Windows-Subsystem-Linux'='Disabled'}
Assert ((Prepare-Windows) -eq 3010) 'Missing features must require reboot'
Assert ($script:calls -contains 'enable:VirtualMachinePlatform') 'VMP not enabled'
Assert ($script:calls -contains 'enable:Microsoft-Windows-Subsystem-Linux') 'WSL feature not enabled'
Assert ($script:calls -contains 'service:auto' -and $script:calls -contains 'service:start') 'Service not repaired'
Assert (-not ($script:calls -match '^--install')) 'WSL installation started before reboot'
$script:states=@{VirtualMachinePlatform='Enabled';'Microsoft-Windows-Subsystem-Linux'='Enabled'}
$script:calls=@()
Assert ((Prepare-Windows) -eq 0) 'WSL fallback installation failed'
Assert ($script:calls -contains '--install --no-distribution --web-download') 'Store fallback not attempted'
$script:states['Microsoft-Windows-Subsystem-Linux']='Disabled'
$script:calls=@()
Assert ((Prepare-Windows) -eq 0) 'Healthy modern WSL must not require legacy feature'
Assert ($script:calls.Count -eq 0) 'Healthy prerequisites were unnecessarily changed'
$script:version=[version]'2.0.0'
$script:states['Microsoft-Windows-Subsystem-Linux']='Enabled'
Assert ((Prepare-Windows) -eq 0) 'Outdated WSL update failed'
Assert ($script:calls -contains '--update') 'WSL update not attempted'
Write-Host 'Docker setup: payload parser, native process timeout and mocked prerequisite scenarios PASS.'
