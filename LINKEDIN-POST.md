# LinkedIn post draft

I turned a repetitive Windows maintenance task into a small security automation project: **Secure WinGet Auto Upgrade**.

Why build it? Application patching is easy to postpone, and every postponed update can extend exposure to known vulnerabilities. This project creates a daily Windows Scheduled Task that upgrades supported applications through WinGet—silently, consistently, and with local audit logs.

The interesting part was not merely scheduling `winget upgrade --all`. An elevated task should never execute a script from a user-writable folder. The installer therefore copies the runtime payload into a protected directory under Program Files, restricts modification rights, uses only the official WinGet source, prevents overlapping runs, and avoids force-upgrading ambiguous packages.

The repository includes:

- one-time installation and clean uninstallation;
- a security threat model and architecture flowchart;
- protected payload and log locations;
- missed-run recovery and 30-day logs; and
- transparent PowerShell that is easy to inspect.

Automation is most valuable when it removes routine work **without quietly creating a new privilege boundary**.

Project: https://github.com/tsahilraja4/secure-winget-auto-upgrade

#PowerShell #Windows #CyberSecurity #Automation #WinGet #OpenSource #PatchManagement
