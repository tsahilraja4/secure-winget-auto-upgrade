# Secure WinGet Auto Upgrade

Keep supported Windows applications patched with a transparent, unattended daily WinGet task.

The project addresses a mundane but important security problem: applications are often left vulnerable because updates depend on someone remembering to click through them. After one intentional administrator-approved installation, Windows Task Scheduler performs future upgrades without prompts.

> [!IMPORTANT]
> Automatic updating reduces exposure to known vulnerabilities, but it does not eliminate software supply-chain risk. Review the [security model](SECURITY.md) before deployment.

## What it does

- Runs `winget upgrade --all` every day at 03:00 by default.
- Uses only the official `winget` source.
- Requests silent, non-interactive installers and accepts package/source agreements.
- Does **not** use `--force` or `--include-unknown`.
- Stores the executable script under administrator-protected `Program Files`.
- Runs at the highest privilege available to the installing user.
- Starts later if the computer missed its scheduled time.
- Keeps 30 days of timestamped logs for troubleshooting and audit.
- Prevents overlapping upgrade runs.

## Security architecture

```mermaid
flowchart TD
    A["Administrator runs Install.ps1 once"] --> B["Validate WinGet and payload"]
    B --> C["Copy updater into protected Program Files directory"]
    C --> D["Apply ACL: SYSTEM and Administrators may modify"]
    D --> E["Register daily Windows Scheduled Task"]
    E --> F{"Daily trigger or missed-start recovery"}
    F --> G["Check network and prevent overlapping runs"]
    G --> H["Query official WinGet source only"]
    H --> I["Run supported installers silently"]
    I --> J["Write result to protected rolling logs"]
    J --> F
```

The protected-copy step matters. Pointing an elevated scheduled task at a script in Downloads, Desktop, or another user-writable folder creates a privilege-escalation opportunity: anything able to replace that script can inherit the task's privileges on its next run.

## Requirements

- Windows 10 version 1809 or later, or Windows 11
- WinGet (included with current Microsoft App Installer releases)
- Windows PowerShell 5.1+
- Administrator approval for the one-time installation
- The installing user signed in when the task runs

## Install

Download or clone the repository, open **PowerShell as Administrator**, and run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1
```

To choose another daily time:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1 -DailyAt '18:30'
```

The execution-policy bypass applies only to that PowerShell process; it does not permanently change the machine policy.

## Verify or test

```powershell
Get-ScheduledTask -TaskName 'Secure WinGet Auto Upgrade'
Get-ScheduledTaskInfo -TaskName 'Secure WinGet Auto Upgrade'
Start-ScheduledTask -TaskName 'Secure WinGet Auto Upgrade'
```

Logs are written to:

```text
C:\ProgramData\SecureWingetAutoUpgrade\Logs
```

## Uninstall

From an Administrator PowerShell window:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Uninstall.ps1
```

Preserve existing logs with `-KeepLogs`.

## Threat model and trade-offs

| Concern | Mitigation | Remaining trade-off |
|---|---|---|
| User-writable task payload | Payload copied to a protected directory with restricted ACLs | Administrators can still modify it by design |
| Untrusted package feeds | Updates constrained to the official `winget` source | Upstream repository or vendor compromise remains possible |
| Forced or ambiguous upgrades | No `--force` and no `--include-unknown` | Some applications may remain manual |
| Hidden failures | Daily logs retained for 30 days | This project does not send alerts |
| Concurrent task executions | Named mutex plus Task Scheduler `IgnoreNew` setting | A stuck installer can delay later updates for up to six hours |
| Unexpected application changes | Silent installers only; auditable command and logs | Automatic updates can introduce regressions |

This project is intended for personal workstations and small, directly managed environments. Enterprises should prefer centrally governed patch management, staged deployment rings, monitoring, and rollback controls.

## LinkedIn

A ready-to-edit project announcement is available in [LINKEDIN-POST.md](LINKEDIN-POST.md).

## License

[MIT](LICENSE)
