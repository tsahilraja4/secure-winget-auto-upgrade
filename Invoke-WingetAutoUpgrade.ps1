#Requires -Version 5.1

[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$logDirectory = Join-Path $env:ProgramData 'SecureWingetAutoUpgrade\Logs'
$logFile = Join-Path $logDirectory ("upgrade-{0}.log" -f (Get-Date -Format 'yyyy-MM-dd'))
$mutex = $null

function Write-Log {
    param([Parameter(Mandatory)][string]$Message)

    $line = '[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message
    $line | Tee-Object -FilePath $logFile -Append
}

try {
    New-Item -ItemType Directory -Path $logDirectory -Force | Out-Null

    Get-ChildItem -LiteralPath $logDirectory -Filter 'upgrade-*.log' -File -ErrorAction SilentlyContinue |
        Where-Object LastWriteTime -lt (Get-Date).AddDays(-30) |
        Remove-Item -Force -ErrorAction SilentlyContinue

    $mutex = [System.Threading.Mutex]::new($false, 'Local\SecureWingetAutoUpgrade')
    if (-not $mutex.WaitOne(0)) {
        Write-Log 'Another upgrade run is already active; exiting.'
        exit 0
    }

    $winget = Get-Command winget.exe -ErrorAction Stop
    Write-Log 'Starting unattended upgrade from the official WinGet source.'

    $arguments = @(
        'upgrade'
        '--all'
        '--source', 'winget'
        '--silent'
        '--disable-interactivity'
        '--accept-package-agreements'
        '--accept-source-agreements'
    )

    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    & $winget.Source @arguments 2>&1 | Tee-Object -FilePath $logFile -Append
    $exitCode = $LASTEXITCODE
    $ErrorActionPreference = $previousPreference

    if ($exitCode -ne 0) {
        throw "WinGet exited with code $exitCode. Review $logFile for details."
    }

    Write-Log 'Unattended WinGet upgrade completed successfully.'
    exit 0
}
catch {
    if (-not (Test-Path -LiteralPath $logDirectory)) {
        New-Item -ItemType Directory -Path $logDirectory -Force | Out-Null
    }
    Write-Log "ERROR: $($_.Exception.Message)"
    exit 1
}
finally {
    if ($null -ne $mutex) {
        try { $mutex.ReleaseMutex() } catch { }
        $mutex.Dispose()
    }
}
