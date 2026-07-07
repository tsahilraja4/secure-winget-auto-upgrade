# Security policy

## Design goals

Secure WinGet Auto Upgrade is deliberately small and inspectable. Its goals are to reduce the window of exposure to known application vulnerabilities, avoid unattended privilege boundaries that depend on user-writable files, and keep enough local evidence to diagnose failures.

The installer therefore:

1. requires an explicit one-time administrator action;
2. copies the runtime script into a protected directory;
3. limits modification rights to SYSTEM and Administrators;
4. constrains upgrades to the official WinGet source;
5. avoids force-installing packages or upgrading packages with unknown versions; and
6. records results in timestamped logs.

## Trust boundaries

This project trusts:

- the local Windows administrator;
- Windows Task Scheduler and PowerShell;
- Microsoft WinGet and its official source;
- package manifests accepted by WinGet; and
- the upstream software vendors and installers selected by those manifests.

An upstream compromise can still distribute a harmful but apparently valid update. For high-risk systems, use staged rollouts, allowlists, application control, EDR, backups, and centrally managed patching.

## Reporting a vulnerability

Please use GitHub's **Report a vulnerability** option in the repository Security tab. Do not disclose exploitable details in a public issue before a fix is available.

Include the affected version or commit, reproduction steps, expected and actual behavior, and security impact. Secrets, access tokens, personal data, and production logs should be removed from reports.

## Supported versions

Security fixes are applied to the latest version on the default branch. Older snapshots are not maintained.
