#Requires -Version 5.1
#Requires -RunAsAdministrator

[CmdletBinding()]
param(
    [ValidatePattern('^(?:[01]\d|2[0-3]):[0-5]\d$')]
    [string]$DailyAt = '03:00'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$taskName = 'Secure WinGet Auto Upgrade'
$installDirectory = Join-Path $env:ProgramFiles 'SecureWingetAutoUpgrade'
$installedScript = Join-Path $installDirectory 'Invoke-WingetAutoUpgrade.ps1'
$sourceScript = Join-Path $PSScriptRoot 'Invoke-WingetAutoUpgrade.ps1'

if (-not (Test-Path -LiteralPath $sourceScript -PathType Leaf)) {
    throw "Required payload not found: $sourceScript"
}

if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
    throw 'WinGet is not available. Install or update Microsoft App Installer first.'
}

Write-Host 'Installing protected updater payload...'
New-Item -ItemType Directory -Path $installDirectory -Force | Out-Null
Copy-Item -LiteralPath $sourceScript -Destination $installedScript -Force

# Remove inherited write access. Only SYSTEM and Administrators can modify the
# installed payload; regular authenticated users can read and execute it.
$acl = [System.Security.AccessControl.DirectorySecurity]::new()
$acl.SetAccessRuleProtection($true, $false)
$inheritance = [System.Security.AccessControl.InheritanceFlags]'ContainerInherit, ObjectInherit'
$propagation = [System.Security.AccessControl.PropagationFlags]::None
$allow = [System.Security.AccessControl.AccessControlType]::Allow
$rules = @(
    [System.Security.AccessControl.FileSystemAccessRule]::new(
        [System.Security.Principal.SecurityIdentifier]'S-1-5-18',
        [System.Security.AccessControl.FileSystemRights]::FullControl,
        $inheritance, $propagation, $allow
    ),
    [System.Security.AccessControl.FileSystemAccessRule]::new(
        [System.Security.Principal.SecurityIdentifier]'S-1-5-32-544',
        [System.Security.AccessControl.FileSystemRights]::FullControl,
        $inheritance, $propagation, $allow
    ),
    [System.Security.AccessControl.FileSystemAccessRule]::new(
        [System.Security.Principal.SecurityIdentifier]'S-1-5-11',
        [System.Security.AccessControl.FileSystemRights]'ReadAndExecute, Synchronize',
        $inheritance, $propagation, $allow
    )
)
foreach ($rule in $rules) {
    $acl.AddAccessRule($rule)
}
Set-Acl -LiteralPath $installDirectory -AclObject $acl

$powerShell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$arguments = '-NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "{0}"' -f $installedScript
$action = New-ScheduledTaskAction -Execute $powerShell -Argument $arguments
$trigger = New-ScheduledTaskTrigger -Daily -At ([datetime]::ParseExact($DailyAt, 'HH:mm', $null))
$settings = New-ScheduledTaskSettingsSet `
    -StartWhenAvailable `
    -RunOnlyIfNetworkAvailable `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -MultipleInstances IgnoreNew `
    -ExecutionTimeLimit (New-TimeSpan -Hours 6)
$principal = New-ScheduledTaskPrincipal `
    -UserId ([System.Security.Principal.WindowsIdentity]::GetCurrent().Name) `
    -LogonType Interactive `
    -RunLevel Highest

Register-ScheduledTask `
    -TaskName $taskName `
    -Action $action `
    -Trigger $trigger `
    -Settings $settings `
    -Principal $principal `
    -Description 'Installs security and maintenance updates from the official WinGet source without interactive prompts.' `
    -Force | Out-Null

$task = Get-ScheduledTask -TaskName $taskName
Write-Host "Installed scheduled task: $($task.TaskName)"
Write-Host "Daily schedule: $DailyAt (runs later when a scheduled start was missed)"
Write-Host "Protected payload: $installedScript"
Write-Host "Logs: $env:ProgramData\SecureWingetAutoUpgrade\Logs"
