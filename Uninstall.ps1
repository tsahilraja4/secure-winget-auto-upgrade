#Requires -Version 5.1
#Requires -RunAsAdministrator

[CmdletBinding()]
param(
    [switch]$KeepLogs
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$taskName = 'Secure WinGet Auto Upgrade'
$installDirectory = Join-Path $env:ProgramFiles 'SecureWingetAutoUpgrade'
$dataDirectory = Join-Path $env:ProgramData 'SecureWingetAutoUpgrade'

if (Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue) {
    Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
    Write-Host "Removed scheduled task: $taskName"
}

if (Test-Path -LiteralPath $installDirectory) {
    Remove-Item -LiteralPath $installDirectory -Recurse -Force
    Write-Host "Removed protected payload: $installDirectory"
}

if (-not $KeepLogs -and (Test-Path -LiteralPath $dataDirectory)) {
    Remove-Item -LiteralPath $dataDirectory -Recurse -Force
    Write-Host "Removed logs: $dataDirectory"
}

Write-Host 'Secure WinGet Auto Upgrade has been uninstalled.'
