<#
.SYNOPSIS
??????? HTTPS-??????? ngrok ? ?????????? HTTP-???????.
.DESCRIPTION
????????? ??????, ?????????? ????????? ??????? ? ??????? WEBHOOK URL.
??????? ???????? ?? Ctrl+C. ?? ???????? ????????? ?????????? ? ?? ?????????? POST.
.EXAMPLE
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tunnels-start-ngrok.ps1 -Port 5678 -WebhookPath /webhook/my-agent
.EXAMPLE
.\tunnels-start-ngrok.ps1 -Port 8000 -WebhookPath '/api/hook?mode=demo' -InstallIfMissing
#>
[CmdletBinding()]
param(
    [ValidateRange(1, 65535)][int]$Port = 18743,
    [string]$WebhookPath = '/',
    [string]$LocalHost = 'localhost',
    [switch]$InstallIfMissing,
    [switch]$SkipPublicCheck,
    [switch]$VerboseOutput,

    [ValidateRange(0, 65535)][int]$NgrokApiPort = 0,
    [string]$NgrokConfig = '',
    [string]$Url,
    [string]$HealthPath = '/',
    [ValidateRange(1, 600)][int]$StartupTimeoutSeconds = 90
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
try {
    . (Join-Path $PSScriptRoot 'tunnels-common.ps1')
    if ($PSBoundParameters.ContainsKey('Url')) {
        foreach ($name in @('Port', 'LocalHost', 'WebhookPath')) {
            if ($PSBoundParameters.ContainsKey($name)) { throw '-Url cannot be combined with -Port, -LocalHost or -WebhookPath.' }
        }
        $target = Resolve-TunnelTarget $Url
        $Port = $target.Port
        $LocalHost = $target.LocalHost
        $WebhookPath = $target.WebhookPath
    }
    $sessionParameters = @{
        Provider = 'ngrok'; Port = $Port; WebhookPath = $WebhookPath; LocalHost = $LocalHost
        InstallIfMissing = $InstallIfMissing; SkipPublicCheck = $SkipPublicCheck
        VerboseOutput = $VerboseOutput; HealthPath = $HealthPath; StartupTimeoutSeconds = $StartupTimeoutSeconds
    }
    $sessionParameters.NgrokApiPort = $NgrokApiPort
    $sessionParameters.NgrokConfig = $NgrokConfig
    Start-TunnelSession @sessionParameters
} catch {
    # Known errors are authored messages; native process output is never echoed.
    Write-Host ('[ERROR] ' + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
